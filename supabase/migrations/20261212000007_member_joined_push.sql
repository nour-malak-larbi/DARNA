-- ============================================================================
-- Darna — Push notifications sent by the server: "someone joined"
-- ============================================================================
-- When someone joins a household (join_household_by_code adds a row to
-- household_members), the other members get a push notification:
-- "New member in Benali household — Karim Haddad joined with your invite
-- code." It is sent by the Edge Function `send-push`
-- (supabase/functions/send-push), in each phone's app language.
--
-- This migration:
--   1. stores the app language with each device token;
--   2. turns on pg_net, which lets the database call a URL;
--   3. adds the trigger that calls the Edge Function after a join.
--
-- The function's address and a shared secret are kept in Supabase Vault,
-- not in this file (see supabase/functions/send-push/README.md):
--   select vault.create_secret('https://<project>.supabase.co/functions/v1/send-push', 'push_function_url');
--   select vault.create_secret('<a long random text>', 'push_webhook_secret');
-- Until both exist, joins work exactly as before and nothing is sent. A
-- failed notification never stops a join.
-- ============================================================================

-- 1. The language of server messages for each phone (the app saves it with
--    the token, and again when the user changes language).
ALTER TABLE public.device_tokens
    ADD COLUMN IF NOT EXISTS language TEXT NOT NULL DEFAULT 'en'
        CHECK (language IN ('en', 'fr', 'ar'));

-- 2. HTTP calls from the database (asynchronous: the request is sent after
--    the join's transaction commits, and is dropped if it rolls back).
CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

-- 3. After a join: ask the Edge Function to tell the other members.
CREATE OR REPLACE FUNCTION public.notify_member_joined()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions, pg_temp
AS $$
DECLARE
    v_url TEXT;
    v_secret TEXT;
BEGIN
    -- The creator of a new household is its first member: nobody to tell.
    IF NOT EXISTS (
        SELECT 1 FROM public.household_members
        WHERE household_id = NEW.household_id AND user_id <> NEW.user_id
    ) THEN
        RETURN NEW;
    END IF;

    SELECT decrypted_secret INTO v_url
    FROM vault.decrypted_secrets WHERE name = 'push_function_url';
    SELECT decrypted_secret INTO v_secret
    FROM vault.decrypted_secrets WHERE name = 'push_webhook_secret';
    IF v_url IS NULL OR v_secret IS NULL THEN
        RETURN NEW; -- push not set up yet
    END IF;

    PERFORM net.http_post(
        url := v_url,
        body := jsonb_build_object(
            'type', 'member_joined',
            'household_id', NEW.household_id,
            'user_id', NEW.user_id
        ),
        headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'x-darna-secret', v_secret
        )
    );
    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    -- Only a notification: the join itself must still succeed.
    RAISE WARNING 'notify_member_joined: %', SQLERRM;
    RETURN NEW;
END;
$$;

-- Only the trigger runs it (it reads Vault secrets).
REVOKE ALL ON FUNCTION public.notify_member_joined() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS on_household_member_joined ON public.household_members;
CREATE TRIGGER on_household_member_joined
    AFTER INSERT ON public.household_members
    FOR EACH ROW EXECUTE FUNCTION public.notify_member_joined();
