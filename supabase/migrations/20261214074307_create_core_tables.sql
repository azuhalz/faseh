
-- =====================================================
-- FASEH: CORE TABLES
-- Migration: 20261214074307_create_core_tables.sql
-- =====================================================


-- =====================================================
-- 1. PROFILES
-- Stores additional user profile information.
-- Supabase Auth remains responsible for authentication.
-- =====================================================

CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) 5ON DELETE CASCADE,
    full_name TEXT NOT NULL DEFAULT '',
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- Automatically create a profile when a user registers.

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', '')
    );

    RETURN NEW;
END;
$$;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- Automatically update updated_at whenever a profile changes.

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER on_profile_updated
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();


-- =====================================================
-- 2. WORDS
-- Shared master vocabulary for all users.
-- =====================================================

CREATE TABLE public.words (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    word TEXT NOT NULL UNIQUE,
    meaning TEXT NOT NULL,
    part_of_speech TEXT NOT NULL,
    example_sentence TEXT NOT NULL,
    example_translation TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- =====================================================
-- 3. USER WORD PROGRESS
-- Stores each user's learning progress for each word.
-- One record per user and word.
-- =====================================================

CREATE TABLE public.user_word_progress (
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    word_id BIGINT NOT NULL REFERENCES public.words(id) ON DELETE RESTRICT,

    last_rating TEXT NOT NULL
        CHECK (last_rating IN ('again', 'hard', 'good', 'easy')),

    next_review_at TIMESTAMPTZ NOT NULL,
    last_reviewed_at TIMESTAMPTZ NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (user_id, word_id)
);

CREATE INDEX idx_user_word_progress_next_review
ON public.user_word_progress (user_id, next_review_at);


-- =====================================================
-- 4. STUDY SESSIONS
-- Stores each user's study session.
-- Word counts are calculated from study_session_words.
-- =====================================================

CREATE TABLE public.study_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

    status TEXT NOT NULL DEFAULT 'in_progress'
        CHECK (status IN ('in_progress', 'completed')),

    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,

    duration_seconds INTEGER
        CHECK (duration_seconds IS NULL OR duration_seconds >= 0),

    completion_timezone TEXT,
    activity_date DATE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT study_sessions_completion_check CHECK (
        (
            status = 'in_progress'
            AND completed_at IS NULL
            AND duration_seconds IS NULL
            AND completion_timezone IS NULL
            AND activity_date IS NULL
        )
        OR
        (
            status = 'completed'
            AND completed_at IS NOT NULL
            AND duration_seconds IS NOT NULL
            AND completion_timezone IS NOT NULL
            AND activity_date IS NOT NULL
        )
    )
);


-- Only one active session per user.

CREATE UNIQUE INDEX idx_study_sessions_one_active_per_user
ON public.study_sessions (user_id)
WHERE status = 'in_progress';

CREATE INDEX idx_study_sessions_user_activity
ON public.study_sessions (user_id, activity_date DESC)
WHERE status = 'completed';


-- =====================================================
-- 5. STUDY SESSION WORDS
-- Stores the words selected for each study session.
-- word_type preserves whether a word was new or review.
-- =====================================================

CREATE TABLE public.study_session_words (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    session_id UUID NOT NULL
        REFERENCES public.study_sessions(id) ON DELETE CASCADE,

    word_id BIGINT NOT NULL
        REFERENCES public.words(id) ON DELETE RESTRICT,

    position INTEGER NOT NULL CHECK (position > 0),

    word_type TEXT NOT NULL
        CHECK (word_type IN ('new', 'review')),

    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'completed')),

    rating TEXT
        CHECK (rating IN ('again', 'hard', 'good', 'easy')),

    completed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT study_session_words_completion_check CHECK (
        (
            status = 'pending'
            AND rating IS NULL
            AND completed_at IS NULL
        )
        OR
        (
            status = 'completed'
            AND rating IS NOT NULL
            AND completed_at IS NOT NULL
        )
    ),

    CONSTRAINT study_session_words_unique_word
        UNIQUE (session_id, word_id),

    CONSTRAINT study_session_words_unique_position
        UNIQUE (session_id, position)
);


-- =====================================================
-- 6. ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.words ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_word_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.study_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.study_session_words ENABLE ROW LEVEL SECURITY;


-- PROFILES: users can read and update their own profile.

CREATE POLICY "Users can read their own profile"
ON public.profiles
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = id);

CREATE POLICY "Users can update their own profile"
ON public.profiles
FOR UPDATE
TO authenticated
USING ((SELECT auth.uid()) = id)
WITH CHECK ((SELECT auth.uid()) = id);


-- WORDS: authenticated users can read the vocabulary.

CREATE POLICY "Authenticated users can read words"
ON public.words
FOR SELECT
TO authenticated
USING (true);


-- USER WORD PROGRESS: users can read their own progress.

CREATE POLICY "Users can read their own word progress"
ON public.user_word_progress
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = user_id);


-- STUDY SESSIONS: users can read their own sessions.

CREATE POLICY "Users can read their own study sessions"
ON public.study_sessions
FOR SELECT
TO authenticated
USING ((SELECT auth.uid()) = user_id);


-- STUDY SESSION WORDS: users can read words
-- belonging to their own sessions.

CREATE POLICY "Users can read their own session words"
ON public.study_session_words
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.study_sessions
        WHERE study_sessions.id = study_session_words.session_id
        AND study_sessions.user_id = (SELECT auth.uid())
    )
);


-- =====================================================
-- 7. TABLE PERMISSIONS
-- Write operations for learning data will be handled
-- through controlled database functions (RPC).
-- =====================================================

GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT
ON public.profiles
TO authenticated;

GRANT UPDATE (full_name, avatar_url)
ON public.profiles
TO authenticated;

GRANT SELECT
ON public.words,
   public.user_word_progress,
   public.study_sessions,
   public.study_session_words
TO authenticated;

REVOKE ALL ON FUNCTION public.handle_new_user()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.set_updated_at()
FROM PUBLIC, anon, authenticated;