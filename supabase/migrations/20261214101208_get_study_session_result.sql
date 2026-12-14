
-- =====================================================
-- FASEH: GET STUDY SESSION RESULT
-- Migration: 20261214101208_get_study_session_result.sql
-- =====================================================

CREATE OR REPLACE FUNCTION public.get_study_session_result(
    p_session_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_session RECORD;

    v_total_words INTEGER;
    v_new_words INTEGER;
    v_review_words INTEGER;
    v_completed_words INTEGER;

    v_total_points INTEGER;
    v_accuracy NUMERIC(5, 2);
BEGIN
    -- =================================================
    -- 1. AUTHENTICATION
    -- =================================================

    v_user_id := (SELECT auth.uid());

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    IF p_session_id IS NULL THEN
        RAISE EXCEPTION 'Session ID is required';
    END IF;


    -- =================================================
    -- 2. GET SESSION
    -- =================================================

    SELECT
        s.id,
        s.status,
        s.started_at,
        s.completed_at,
        s.duration_seconds,
        s.completion_timezone,
        s.activity_date
    INTO v_session
    FROM public.study_sessions AS s
    WHERE
        s.id = p_session_id
        AND s.user_id = v_user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Study session not found';
    END IF;

    IF v_session.status <> 'completed' THEN
        RAISE EXCEPTION 'Study session is not completed yet';
    END IF;


    -- =================================================
    -- 3. GET SESSION WORD COUNTS AND RATING POINTS
    -- =================================================

    SELECT
        COUNT(*)::INTEGER,

        COUNT(*) FILTER (
            WHERE sw.word_type = 'new'
        )::INTEGER,

        COUNT(*) FILTER (
            WHERE sw.word_type = 'review'
        )::INTEGER,

        COUNT(*) FILTER (
            WHERE sw.status = 'completed'
        )::INTEGER,

        COALESCE(
            SUM(
                CASE sw.rating
                    WHEN 'again' THEN 2
                    WHEN 'hard'  THEN 3
                    WHEN 'good'  THEN 4
                    WHEN 'easy'  THEN 5
                    ELSE 0
                END
            ),
            0
        )::INTEGER

    INTO
        v_total_words,
        v_new_words,
        v_review_words,
        v_completed_words,
        v_total_points

    FROM public.study_session_words AS sw
    WHERE sw.session_id = p_session_id;


    -- =================================================
    -- 4. VALIDATE SESSION DATA
    -- =================================================

    IF v_total_words = 0 THEN
        RAISE EXCEPTION 'Study session has no words';
    END IF;

    IF v_completed_words <> v_total_words THEN
        RAISE EXCEPTION 'Study session contains incomplete words';
    END IF;


    -- =================================================
    -- 5. CALCULATE ACCURACY
    -- =================================================

    v_accuracy := ROUND(
        (v_total_points::NUMERIC / (v_total_words * 5)) * 100,
        2
    );


    -- =================================================
    -- 6. RETURN SESSION RESULT
    -- =================================================

    RETURN JSONB_BUILD_OBJECT(
        'session_id', v_session.id,
        'status', v_session.status,
        'started_at', v_session.started_at,
        'completed_at', v_session.completed_at,
        'duration_seconds', v_session.duration_seconds,
        'completion_timezone', v_session.completion_timezone,
        'activity_date', v_session.activity_date,

        'total_words', v_total_words,
        'new_words', v_new_words,
        'review_words', v_review_words,

        'accuracy', v_accuracy
    );
END;
$$;


-- =====================================================
-- 7. FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.get_study_session_result(UUID)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.get_study_session_result(UUID)
TO authenticated;
