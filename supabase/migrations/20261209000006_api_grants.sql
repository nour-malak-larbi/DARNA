-- ============================================================================
-- Darna — Phase 6: table permissions for signed-in app users
-- ============================================================================
-- Newer Supabase projects no longer give the API roles access to tables
-- created with SQL ("permission denied for table ..."). Signed-in users
-- (role `authenticated`) need basic table access; the RLS policies from
-- migrations 3–5 still decide which rows each user may read or change.
-- Signed-out visitors (role `anon`) get nothing.
-- ============================================================================

GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON
    public.profiles,
    public.households,
    public.household_members,
    public.household_invitations,
    public.bills,
    public.bill_payments,
    public.expenses,
    public.tasks,
    public.device_tokens
TO authenticated;

-- The server-side admin role (never used by the app) keeps full access.
GRANT USAGE ON SCHEMA public TO service_role;
GRANT ALL ON
    public.profiles,
    public.households,
    public.household_members,
    public.household_invitations,
    public.bills,
    public.bill_payments,
    public.expenses,
    public.tasks,
    public.device_tokens
TO service_role;
