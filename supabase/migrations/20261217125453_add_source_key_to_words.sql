
-- =====================================================
-- FASEH: ADD SOURCE KEY TO WORDS
-- Provides stable identity for Oxford vocabulary entries.
-- =====================================================

ALTER TABLE public.words
ADD COLUMN source_key TEXT;

ALTER TABLE public.words
ADD CONSTRAINT words_source_key_key UNIQUE (source_key);
