
-- =====================================================
-- FASEH: REMOVE UNIQUE CONSTRAINT FROM WORDS.WORD
-- Allows multiple vocabulary entries with the same word.
-- =====================================================

ALTER TABLE public.words
DROP CONSTRAINT IF EXISTS words_word_key;
