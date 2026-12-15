
-- =====================================================
-- FASEH: AVATAR STORAGE
-- Migration: 20261215124100_create_avatar_storage.sql
-- =====================================================


-- =====================================================
-- 1. CREATE PRIVATE AVATAR BUCKET
-- =====================================================

INSERT INTO storage.buckets (
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
)
VALUES (
    'avatars',
    'avatars',
    false,
    5242880,
    ARRAY[
        'image/jpeg',
        'image/png',
        'image/webp'
    ]
)
ON CONFLICT (id) DO UPDATE
SET
    name = EXCLUDED.name,
    public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;


-- =====================================================
-- 2. UPLOAD AVATAR
-- Users can upload only to their own folder.
-- Example: user-uuid/avatar.jpg
-- =====================================================

CREATE POLICY "Users can upload their own avatar"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
);


-- =====================================================
-- 3. READ AVATAR
-- Users can read only files in their own folder.
-- Required for download and signed URL creation.
-- =====================================================

CREATE POLICY "Users can read their own avatar"
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
);


-- =====================================================
-- 4. UPDATE AVATAR
-- Required when uploading with upsert = true.
-- =====================================================

CREATE POLICY "Users can update their own avatar"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
)
WITH CHECK (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
);


-- =====================================================
-- 5. DELETE AVATAR
-- Users can delete only files in their own folder.
-- =====================================================

CREATE POLICY "Users can delete their own avatar"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'avatars'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
);
