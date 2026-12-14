
-- =====================================================
-- FASEH: GET USER LEARNING STATS
-- Migration: 20261214103235_get_user_learning_stats.sql
-- =====================================================

CREATE OR REPLACE FUNCTION public.get_user_learning_stats(
    p_timezone TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_total_words_learned INTEGER;
    v_current_streak INTEGER := 0;
    v_today DATE;
    v_last_activity_date DATE;
BEGIN
    -- =================================================
    -- 1. AUTHENTICATION
    -- =================================================

    v_user_id := (SELECT auth.uid());

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;


    -- =================================================
    -- 2. VALIDATE TIMEZONE
    -- =================================================

    IF p_timezone IS NULL OR BTRIM(p_timezone) = '' THEN
        RAISE EXCEPTION 'Timezone is required';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_timezone_names AS tz
        WHERE tz.name = p_timezone
    ) THEN
        RAISE EXCEPTION 'Invalid timezone: %', p_timezone;
    END IF;

    v_today := (
        statement_timestamp() AT TIME ZONE p_timezone
    )::DATE;


    -- =================================================
    -- 3. TOTAL WORDS LEARNED
    -- =================================================

    SELECT COUNT(*)::INTEGER
    INTO v_total_words_learned
    FROM public.user_word_progress AS uwp
    WHERE uwp.user_id = v_user_id;


    -- =================================================
    -- 4. GET LAST ACTIVITY DATE
    -- =================================================

    SELECT MAX(
        (s.completed_at AT TIME ZONE p_timezone)::DATE
    )
    INTO v_last_activity_date
    FROM public.study_sessions AS s
    WHERE
        s.user_id = v_user_id
        AND s.status = 'completed';


    -- =================================================
    -- 5. CALCULATE CURRENT STREAK
    -- =================================================

    IF v_last_activity_date IS NOT NULL
       AND v_last_activity_date >= v_today - 1
       AND v_last_activity_date <= v_today
    THEN

        WITH activity_dates AS (
            SELECT DISTINCT
                (s.completed_at AT TIME ZONE p_timezone)::DATE
                    AS activity_date
            FROM public.study_sessions AS s
            WHERE
                s.user_id = v_user_id
                AND s.status = 'completed'
        ),
        ranked_dates AS (
            SELECT
                activity_date,
                ROW_NUMBER() OVER (
                    ORDER BY activity_date DESC
                ) AS day_number
            FROM activity_dates
        )
        SELECT COUNT(*)::INTEGER
        INTO v_current_streak
        FROM ranked_dates
        WHERE activity_date = (
            v_last_activity_date - (day_number::INTEGER - 1)
        );

    ELSE
        v_current_streak := 0;
    END IF;


    -- =================================================
    -- 6. RETURN LEARNING STATS
    -- =================================================

    RETURN JSONB_BUILD_OBJECT(
        'total_words_learned', v_total_words_learned,
        'current_streak', v_current_streak,
        'today', v_today,
        'timezone', p_timezone
    );
END;
$$;


-- =====================================================
-- 7. FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.get_user_learning_stats(TEXT)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.get_user_learning_stats(TEXT)
TO authenticated;
