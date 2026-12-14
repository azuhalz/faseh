
-- =====================================================
-- FASEH: START STUDY SESSION
-- Creates a new session or resumes an active session.
-- =====================================================

CREATE OR REPLACE FUNCTION public.start_study_session()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_session_id UUID;
    v_started_at TIMESTAMPTZ;

    v_total_words INTEGER;
    v_completed_words INTEGER;
    v_remaining_words INTEGER;

    v_words JSONB;
BEGIN
    -- 1. Validate authenticated user.

    v_user_id := (SELECT auth.uid());

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;


    -- 2. Lock the user's auth row.
    -- This prevents concurrent session creation for the same user.

    PERFORM 1
    FROM auth.users AS u
    WHERE u.id = v_user_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Authenticated user not found';
    END IF;


    -- 3. Check for an existing active session.

    SELECT
        ss.id,
        ss.started_at
    INTO
        v_session_id,
        v_started_at
    FROM public.study_sessions AS ss
    WHERE ss.user_id = v_user_id
      AND ss.status = 'in_progress'
    LIMIT 1;


    -- 4. Create a new session if none exists.

    IF v_session_id IS NULL THEN

        -- Do not create an empty session if vocabulary
        -- has not been inserted yet.

        IF NOT EXISTS (
            SELECT 1
            FROM public.words
        ) THEN
            RETURN jsonb_build_object(
                'status', 'no_words',
                'words', '[]'::jsonb
            );
        END IF;


        INSERT INTO public.study_sessions (
            user_id
        )
        VALUES (
            v_user_id
        )
        RETURNING
            id,
            started_at
        INTO
            v_session_id,
            v_started_at;


        -- 5. Select up to 20 words.
        -- Priority: New -> Due -> Upcoming.

        WITH candidates AS (

            -- New words: never studied by this user.

            SELECT
                w.id AS word_id,
                'new'::TEXT AS word_type,
                1 AS priority,
                NULL::TIMESTAMPTZ AS sort_at
            FROM public.words AS w
            WHERE NOT EXISTS (
                SELECT 1
                FROM public.user_word_progress AS p
                WHERE p.user_id = v_user_id
                  AND p.word_id = w.id
            )

            UNION ALL

            -- Due words: scheduled review time has arrived.

            SELECT
                w.id AS word_id,
                'review'::TEXT AS word_type,
                2 AS priority,
                p.next_review_at AS sort_at
            FROM public.user_word_progress AS p
            INNER JOIN public.words AS w
                ON w.id = p.word_id
            WHERE p.user_id = v_user_id
              AND p.next_review_at <= NOW()

            UNION ALL

            -- Upcoming words: scheduled review time is later.

            SELECT
                w.id AS word_id,
                'review'::TEXT AS word_type,
                3 AS priority,
                p.next_review_at AS sort_at
            FROM public.user_word_progress AS p
            INNER JOIN public.words AS w
                ON w.id = p.word_id
            WHERE p.user_id = v_user_id
              AND p.next_review_at > NOW()
        ),

        selected_words AS (
            SELECT
                c.word_id,
                c.word_type,
                c.priority,
                c.sort_at
            FROM candidates AS c
            ORDER BY
                c.priority ASC,
                c.sort_at ASC NULLS FIRST,
                c.word_id ASC
            LIMIT 20
        ),

        numbered_words AS (
            SELECT
                sw.word_id,
                sw.word_type,
                ROW_NUMBER() OVER (
                    ORDER BY
                        sw.priority ASC,
                        sw.sort_at ASC NULLS FIRST,
                        sw.word_id ASC
                )::INTEGER AS position
            FROM selected_words AS sw
        )

        INSERT INTO public.study_session_words (
            session_id,
            word_id,
            position,
            word_type
        )
        SELECT
            v_session_id,
            nw.word_id,
            nw.position,
            nw.word_type
        FROM numbered_words AS nw;

    END IF;


    -- 6. Calculate session counts.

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
    WHERE ssw.session_id = v_session_id;

-- Validate active session integrity.

    IF v_total_words = 0 THEN
        RAISE EXCEPTION
            'Active study session has no words. Session ID: %',
            v_session_id;
    END IF;

    IF v_remaining_words = 0 THEN
        RAISE EXCEPTION
            'Active study session has no pending words. Session ID: %',
            v_session_id;
    END IF;

    -- 7. Get pending words in their original order.

    SELECT
        COALESCE(
            jsonb_agg(
                jsonb_build_object(
                    'word_id', w.id,
                    'word', w.word,
                    'meaning', w.meaning,
                    'part_of_speech', w.part_of_speech,
                    'example_sentence', w.example_sentence,
                    'example_translation', w.example_translation,
                    'word_type', ssw.word_type,
                    'status', ssw.status,
                    'position', ssw.position
                )
                ORDER BY ssw.position
            ),
            '[]'::jsonb
        )
    INTO v_words
    FROM public.study_session_words AS ssw
    INNER JOIN public.words AS w
        ON w.id = ssw.word_id
    WHERE ssw.session_id = v_session_id
      AND ssw.status = 'pending';


    -- 8. Return session data.

    RETURN jsonb_build_object(
        'status', 'in_progress',
        'session_id', v_session_id,
        'started_at', v_started_at,
        'total_words', v_total_words,
        'completed_words', v_completed_words,
        'remaining_words', v_remaining_words,
        'words', v_words
    );

END;
$$;


-- =====================================================
-- 9. FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.start_study_session()
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.start_study_session()
TO authenticated;
