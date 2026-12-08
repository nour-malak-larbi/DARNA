-- ============================================================================
-- Darna — Phase 6: align the backend with the Flutter app
-- ============================================================================
--   1. profiles.phone (the app's profile screen has a phone number).
--   2. handle_new_user() also copies the phone from the sign-up data.
--   3. device_tokens: one row per phone, for Firebase Cloud Messaging (Phase 8).
-- ============================================================================

-- 1. Phone number on the profile
ALTER TABLE public.profiles
    ADD COLUMN IF NOT EXISTS phone TEXT NOT NULL DEFAULT '';

-- 2. Copy full_name and phone from the sign-up metadata
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, email, avatar_url, phone)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
        COALESCE(NEW.email, ''),
        NEW.raw_user_meta_data ->> 'avatar_url',
        COALESCE(NEW.raw_user_meta_data ->> 'phone', '')
    );
    RETURN NEW;
END;
$$;

-- 3. Push-notification tokens (each user manages only their own)
CREATE TABLE IF NOT EXISTS public.device_tokens (
    token TEXT PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    platform TEXT NOT NULL DEFAULT 'android'
        CHECK (platform IN ('android', 'ios', 'web')),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_device_tokens_user_id
    ON public.device_tokens(user_id);

ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own device tokens"
    ON public.device_tokens FOR SELECT
    TO authenticated
    USING (user_id = auth.uid());

CREATE POLICY "Users can add own device tokens"
    ON public.device_tokens FOR INSERT
    TO authenticated
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can update own device tokens"
    ON public.device_tokens FOR UPDATE
    TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Users can delete own device tokens"
    ON public.device_tokens FOR DELETE
    TO authenticated
    USING (user_id = auth.uid());
