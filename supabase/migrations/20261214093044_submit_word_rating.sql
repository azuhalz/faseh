
-- =====================================================
-- FASEH: SUBMIT WORD RATING
-- Saves a word rating and updates learning progress.
-- Automatically completes the session when all words
-- have been rated.
-- =====================================================

CREATE OR REPLACE FUNCTION public.submit_word_rating(
    p_session_id UUID,
    p_word_id BIGINT,
    p_rating TEXT,
    p_timezone TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;

    v_session_status TEXT;
    v_started_at TIMESTAMPTZ;
    v_session_completed_at TIMESTAMPTZ;
    v_duration_seconds INTEGER;
    v_completion_timezone TEXT;
    v_activity_date DATE;

    v_word_status TEXT;
    v_existing_rating TEXT;

    v_now TIMESTAMPTZ;
    v_next_review_at TIMESTAMPTZ;

    v_total_words INTEGER;
    v_completed_words INTEGER;
    v_remaining_words INTEGER;

    v_updated_rows INTEGER;
BEGIN
    -- =================================================
    -- 1. VALIDATE INPUT
    -- =================================================

    IF p_session_id IS NULL THEN
        RAISE EXCEPTION 'Session ID is required';
    END IF;

    IF p_word_id IS NULL THEN
        RAISE EXCEPTION 'Word ID is required';
    END IF;

    IF p_rating IS NULL
       OR p_rating NOT IN ('again', 'hard', 'good', 'easy') THEN
        RAISE EXCEPTION 'Invalid rating';
    END IF;


    -- =================================================
    -- 2. VALIDATE AUTHENTICATED USER
    -- =================================================

    v_user_id := (SELECT auth.uid());

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;


    -- =================================================
    -- 3. LOCK USER ROW
    -- Must use the same lock convention as
    -- start_study_session().
    -- =================================================

    PERFORM 1
    FROM auth.users AS u
    WHERE u.id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Authenticated user not found';
    END IF;


    -- =================================================
    -- 4. VALIDATE AND LOCK SESSION
    -- =================================================

    SELECT
        ss.status,
        ss.started_at,
        ss.completed_at,
        ss.duration_seconds,
        ss.completion_timezone,
        ss.activity_date
    INTO
        v_session_status,
        v_started_at,
        v_session_completed_at,
        v_duration_seconds,
        v_completion_timezone,
        v_activity_date
    FROM public.study_sessions AS ss
    WHERE ss.id = p_session_id
      AND ss.user_id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Study session not found or access denied';
    END IF;


    -- =================================================
    -- 5. VALIDATE SESSION CONSISTENCY
    -- =================================================

    SELECT
        COUNT(*)::INTEGER,
        COUNT(*) FILTER (
            WHERE ssw.status = 'completed'
        )::INTEGER,
        COUNT(*) FILTER (
            WHERE ssw.status = 'pending'
        )::INTEGER
    INTO
        v_total_words,
        v_completed_words,
        v_remaining_words
    FROM public.study_session_words AS ssw
    WHERE ssw.session_id = p_session_id;

    IF v_total_words = 0 THEN
        RAISE EXCEPTION
            'Study session contains no words';
    END IF;

    IF v_session_status = 'in_progress'
       AND v_remaining_words = 0 THEN
        RAISE EXCEPTION
            'Invalid session state: active session has no pending words';
    END IF;

    IF v_session_status = 'completed'
       AND v_remaining_words > 0 THEN
        RAISE EXCEPTION
            'Invalid session state: completed session has pending words';
    END IF;


    -- =================================================
    -- 6. VALIDATE AND LOCK SESSION WORD
    -- =================================================

    SELECT
        ssw.status,
        ssw.rating
    INTO
        v_word_status,
        v_existing_rating
    FROM public.study_session_words AS ssw
    WHERE ssw.session_id = p_session_id
      AND ssw.word_id = p_word_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Word does not belong to this study session';
    END IF;


    -- =================================================
    -- 7. HANDLE DUPLICATE SUBMISSION
    -- Same rating: return existing result.
    -- Different rating: reject the request.
    -- =================================================

    IF v_word_status = 'completed' THEN

        IF v_existing_rating <> p_rating THEN
            RAISE EXCEPTION
                'Word has already been rated differently';
        END IF;

        RETURN jsonb_build_object(
            'status', v_session_status,
            'already_submitted', TRUE,
            'session_id', p_session_id,
            'word_id', p_word_id,
            'rating', v_existing_rating,
            'total_words', v_total_words,
            'completed_words', v_completed_words,
            'remaining_words', v_remaining_words,
            'completed_at', v_session_completed_at,
            'duration_seconds', v_duration_seconds,
            'completion_timezone', v_completion_timezone,
            'activity_date', v_activity_date
        );

    END IF;


    -- =================================================
    -- 8. ENSURE SESSION IS ACTIVE
    -- =================================================

    IF v_session_status <> 'in_progress' THEN
        RAISE EXCEPTION
            'Study session is not active';
    END IF;


    -- =================================================
    -- 9. CAPTURE RATING TIME AND REVIEW SCHEDULE
    -- =================================================

    v_now := clock_timestamp();

    v_next_review_at := v_now + CASE p_rating
        WHEN 'again' THEN INTERVAL '1 day'
        WHEN 'hard'  THEN INTERVAL '2 days'
        WHEN 'good'  THEN INTERVAL '7 days'
        WHEN 'easy'  THEN INTERVAL '30 days'
    END;


    -- =================================================
    -- 10. COMPLETE SESSION WORD
    -- =================================================

    UPDATE public.study_session_words
    SET
        status = 'completed',
        rating = p_rating,
        completed_at = v_now
    WHERE session_id = p_session_id
      AND word_id = p_word_id
      AND status = 'pending';

    GET DIAGNOSTICS v_updated_rows = ROW_COUNT;

    IF v_updated_rows <> 1 THEN
        RAISE EXCEPTION
            'Unable to complete study session word';
    END IF;


    -- =================================================
    -- 11. UPSERT USER WORD PROGRESS
    -- =================================================

    INSERT INTO public.user_word_progress (
        user_id,
        word_id,
        last_rating,
        next_review_at,
        last_reviewed_at
    )
    VALUES (
        v_user_id,
        p_word_id,
        p_rating,
        v_next_review_at,
        v_now
    )
    ON CONFLICT (user_id, word_id)
    DO UPDATE SET
        last_rating = EXCLUDED.last_rating,
        next_review_at = EXCLUDED.next_review_at,
        last_reviewed_at = EXCLUDED.last_reviewed_at,
        updated_at = v_now;


    -- =================================================
    -- 12. RECALCULATE SESSION COUNTS
    -- =================================================

    SELECT
        COUNT(*)::INTEGER,
        COUNT(*) FILTER (
            WHERE ssw.status = 'completed'
        )::INTEGER,
        COUNT(*) FILTER (
            WHERE ssw.status = 'pending'
        )::INTEGER
    INTO
        v_total_words,
        v_completed_words,
        v_remaining_words
    FROM public.study_session_words AS ssw
    WHERE ssw.session_id = p_session_id;


    -- =================================================
    -- 13. COMPLETE SESSION WHEN ALL WORDS ARE RATED
    -- =================================================

    IF v_remaining_words = 0 THEN

        -- Validate the device's timezone.

        IF p_timezone IS NULL
           OR btrim(p_timezone) = ''
           OR NOT EXISTS (
                SELECT 1
                FROM pg_catalog.pg_timezone_names AS tz
                WHERE tz.name = p_timezone
           ) THEN
            RAISE EXCEPTION
                'Invalid or missing timezone';
        END IF;


        -- Calculate completion information.

        v_session_completed_at := v_now;

        v_duration_seconds := GREATEST(
            0,
            FLOOR(
                EXTRACT(
                    EPOCH FROM (v_now - v_started_at)
                )
            )::INTEGER
        );

        v_completion_timezone := p_timezone;

        v_activity_date := (
            v_now AT TIME ZONE p_timezone
        )::DATE;


        -- Persist session completion.

        UPDATE public.study_sessions
        SET
            status = 'completed',
            completed_at = v_session_completed_at,
            duration_seconds = v_duration_seconds,
            completion_timezone = v_completion_timezone,
            activity_date = v_activity_date
        WHERE id = p_session_id
          AND user_id = v_user_id
          AND status = 'in_progress';

        GET DIAGNOSTICS v_updated_rows = ROW_COUNT;

        IF v_updated_rows <> 1 THEN
            RAISE EXCEPTION
                'Unable to complete study session';
        END IF;

        v_session_status := 'completed';

    END IF;


    -- =================================================
    -- 14. RETURN RESULT
    -- =================================================

    RETURN jsonb_build_object(
        'status', v_session_status,
        'already_submitted', FALSE,
        'session_id', p_session_id,
        'word_id', p_word_id,
        'rating', p_rating,
        'total_words', v_total_words,
        'completed_words', v_completed_words,
        'remaining_words', v_remaining_words,
        'next_review_at', v_next_review_at,
        'completed_at', v_session_completed_at,
        'duration_seconds', v_duration_seconds,
        'completion_timezone', v_completion_timezone,
        'activity_date', v_activity_date
    );

END;
$$;


-- =====================================================
-- 15. FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.submit_word_rating(
    UUID,
    BIGINT,
    TEXT,
    TEXT
)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.submit_word_rating(
    UUID,
    BIGINT,
    TEXT,
    TEXT
)
TO authenticated;
