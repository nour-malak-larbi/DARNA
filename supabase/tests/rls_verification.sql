-- ============================================================================
-- Darna — Multi-user security (RLS) verification
-- ============================================================================
-- How to run: paste this whole file into the Supabase SQL Editor and click
-- Run (after migrations 1 -> 7). The result is a table with one line per
-- check. Every line must read PASS.
--
-- Nothing is kept: the test users, households and rows are created inside a
-- sub-transaction that is always undone at the end.
--
-- Why it is written this way: an earlier version raised its own
-- "SECURITY FAILURE" error with the same error type it was catching, so a
-- real failure was reported as PASS. Here a check only passes when the
-- expected thing happens (the exact error, or 0 rows), and every result is
-- shown in the table instead of in notices that the editor hides.
-- ============================================================================

CREATE OR REPLACE FUNCTION pg_temp.darna_security_checks()
RETURNS TABLE (n INT, check_name TEXT, result TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    amina   CONSTANT UUID := '11111111-1111-1111-1111-111111111111';
    karim   CONSTANT UUID := '22222222-2222-2222-2222-222222222222';
    yasmine CONSTANT UUID := '33333333-3333-3333-3333-333333333333';
    benali  CONSTANT UUID := 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
    villa   CONSTANT UUID := 'cccccccc-cccc-cccc-cccc-cccccccccccc';
    names TEXT[] := '{}';
    oks BOOLEAN[] := '{}';
    v_ok BOOLEAN;
    v_count BIGINT;
    v_text TEXT;
    v_uuid UUID;
BEGIN
    BEGIN -- everything in this block is undone at the end
        -- ------------------------------------------------------------------
        -- 1. Three accounts; the sign-up trigger creates their profiles
        -- ------------------------------------------------------------------
        INSERT INTO auth.users (id, email, raw_user_meta_data)
        VALUES
            (amina, 'amina@example.com',
             '{"full_name": "Amina Benali", "phone": "0550 12 34 56"}'),
            (karim, 'karim@example.com', '{"full_name": "Karim"}'),
            (yasmine, 'yasmine@example.com', '{"full_name": "Yasmine"}');

        SELECT count(*) INTO v_count FROM public.profiles
        WHERE id IN (amina, karim, yasmine);
        names := array_append(names, 'Sign-up creates a profile for each account'::TEXT);
        oks := array_append(oks, (v_count = 3));

        SELECT full_name || ' / ' || phone INTO v_text
        FROM public.profiles WHERE id = amina;
        names := array_append(names, 'Profile gets the name and phone from sign-up'::TEXT);
        oks := array_append(oks, (v_text = 'Amina Benali / 0550 12 34 56'));

        -- From here on, act as a signed-in app user (not as the admin).
        SET LOCAL ROLE authenticated;

        -- ------------------------------------------------------------------
        -- 2. Amina creates "Maison Benali" and its data
        -- ------------------------------------------------------------------
        PERFORM set_config('request.jwt.claim.sub', amina::TEXT, true);
        PERFORM set_config('request.jwt.claims',
            json_build_object('sub', amina, 'role', 'authenticated')::TEXT, true);

        INSERT INTO public.households (id, name, created_by)
        VALUES (benali, 'Maison Benali', amina);

        SELECT role INTO v_text FROM public.household_members
        WHERE household_id = benali AND user_id = amina;
        names := array_append(names, 'Creating a household makes you its owner'::TEXT);
        oks := array_append(oks, (v_text = 'owner'));

        INSERT INTO public.household_members (household_id, user_id, role)
        VALUES (benali, yasmine, 'admin');

        INSERT INTO public.bills
            (id, household_id, created_by, title, category, recurrence, default_amount)
        VALUES ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', benali, amina,
                'Sonelgaz Electricity', 'Electricity', 'monthly', 4500.00);
        INSERT INTO public.bill_payments (bill_id, household_id, amount, due_date, status)
        VALUES ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', benali, 4500.00,
                CURRENT_DATE + 7, 'pending');
        INSERT INTO public.expenses (household_id, created_by, title, category, amount)
        VALUES (benali, amina, 'Weekly Groceries', 'Groceries', 6200.00);
        INSERT INTO public.tasks (household_id, created_by, assigned_to, title, status)
        VALUES (benali, amina, yasmine, 'Pay water bill', 'pending');
        INSERT INTO public.household_invitations (household_id, code, role, created_by)
        VALUES (benali, 'DARNA-TEST-2026', 'member', amina);
        INSERT INTO public.device_tokens (token, user_id, language)
        VALUES ('test-token-amina', amina, 'fr');

        SELECT language INTO v_text
        FROM public.device_tokens WHERE token = 'test-token-amina';
        names := array_append(names, 'A device token keeps the app language for server messages'::TEXT);
        oks := array_append(oks, (v_text = 'fr'));

        v_ok := false;
        BEGIN
            INSERT INTO public.device_tokens (token, user_id, language)
            VALUES ('test-token-bad-language', amina, 'de');
        EXCEPTION WHEN check_violation THEN
            v_ok := true;
        END;
        names := array_append(names, 'Only en, fr or ar are accepted as the token language'::TEXT);
        oks := array_append(oks, v_ok);

        SELECT count(*) INTO v_count FROM pg_trigger
        WHERE tgname = 'on_household_member_joined'
          AND tgrelid = 'public.household_members'::regclass;
        names := array_append(names, 'A join triggers the "someone joined" push (migration 7)'::TEXT);
        oks := array_append(oks, (v_count = 1));

        -- ------------------------------------------------------------------
        -- 3. Karim (another household) sees and changes nothing of Benali
        -- ------------------------------------------------------------------
        PERFORM set_config('request.jwt.claim.sub', karim::TEXT, true);
        PERFORM set_config('request.jwt.claims',
            json_build_object('sub', karim, 'role', 'authenticated')::TEXT, true);

        INSERT INTO public.households (id, name, created_by)
        VALUES (villa, 'Villa Karim', karim);

        SELECT count(*) INTO v_count FROM public.households;
        names := array_append(names, 'Outsider sees only their own household'::TEXT);
        oks := array_append(oks, (v_count = 1));

        SELECT (SELECT count(*) FROM public.bills)
             + (SELECT count(*) FROM public.bill_payments)
             + (SELECT count(*) FROM public.expenses)
             + (SELECT count(*) FROM public.tasks)
        INTO v_count;
        names := array_append(names, 'Outsider sees no bills, payments, expenses or tasks'::TEXT);
        oks := array_append(oks, (v_count = 0));

        SELECT count(*) INTO v_count FROM public.profiles;
        names := array_append(names, 'Outsider sees only their own profile'::TEXT);
        oks := array_append(oks, (v_count = 1));

        SELECT count(*) INTO v_count FROM public.household_invitations;
        names := array_append(names, 'Outsider cannot read invite codes'::TEXT);
        oks := array_append(oks, (v_count = 0));

        SELECT count(*) INTO v_count FROM public.device_tokens;
        names := array_append(names, 'Outsider cannot read other people''s device tokens'::TEXT);
        oks := array_append(oks, (v_count = 0));

        v_ok := false;
        BEGIN
            INSERT INTO public.expenses (household_id, created_by, title, category, amount)
            VALUES (benali, karim, 'Unauthorized', 'Other', 100.00);
        EXCEPTION WHEN insufficient_privilege THEN
            v_ok := true;
        END;
        names := array_append(names, 'Outsider cannot add an expense to another household'::TEXT);
        oks := array_append(oks, v_ok);

        v_ok := false;
        BEGIN
            INSERT INTO public.household_members (household_id, user_id, role)
            VALUES (benali, karim, 'member');
        EXCEPTION WHEN insufficient_privilege THEN
            v_ok := true;
        END;
        names := array_append(names, 'Outsider cannot add themselves to another household'::TEXT);
        oks := array_append(oks, v_ok);

        DELETE FROM public.households WHERE id = benali;
        GET DIAGNOSTICS v_count = ROW_COUNT;
        names := array_append(names, 'Outsider cannot delete another household'::TEXT);
        oks := array_append(oks, (v_count = 0));

        -- ------------------------------------------------------------------
        -- 4. Yasmine (admin) cannot make herself owner or remove the owner
        -- ------------------------------------------------------------------
        PERFORM set_config('request.jwt.claim.sub', yasmine::TEXT, true);
        PERFORM set_config('request.jwt.claims',
            json_build_object('sub', yasmine, 'role', 'authenticated')::TEXT, true);

        v_ok := false;
        BEGIN
            UPDATE public.household_members SET role = 'owner'
            WHERE household_id = benali AND user_id = yasmine;
        EXCEPTION WHEN insufficient_privilege THEN
            v_ok := true;
        END;
        names := array_append(names, 'Admin cannot promote themselves to owner'::TEXT);
        oks := array_append(oks, v_ok);

        DELETE FROM public.household_members
        WHERE household_id = benali AND user_id = amina;
        GET DIAGNOSTICS v_count = ROW_COUNT;
        names := array_append(names, 'Admin cannot remove the owner'::TEXT);
        oks := array_append(oks, (v_count = 0));

        -- ------------------------------------------------------------------
        -- 5. The last owner cannot leave; ownership transfer works
        -- ------------------------------------------------------------------
        PERFORM set_config('request.jwt.claim.sub', amina::TEXT, true);
        PERFORM set_config('request.jwt.claims',
            json_build_object('sub', amina, 'role', 'authenticated')::TEXT, true);

        v_ok := false;
        BEGIN
            DELETE FROM public.household_members
            WHERE household_id = benali AND user_id = amina;
        EXCEPTION WHEN raise_exception THEN
            v_ok := SQLERRM LIKE '%last owner%';
        END;
        names := array_append(names, 'The last owner cannot leave'::TEXT);
        oks := array_append(oks, v_ok);

        PERFORM public.transfer_household_ownership(benali, yasmine);
        SELECT string_agg(role, ',' ORDER BY user_id) INTO v_text
        FROM public.household_members WHERE household_id = benali;
        names := array_append(names, 'Ownership transfer: Yasmine owner, Amina admin'::TEXT);
        oks := array_append(oks, (v_text = 'admin,owner'));

        -- ------------------------------------------------------------------
        -- 6. Invite codes: join once, never twice; members can't invite
        -- ------------------------------------------------------------------
        PERFORM set_config('request.jwt.claim.sub', karim::TEXT, true);
        PERFORM set_config('request.jwt.claims',
            json_build_object('sub', karim, 'role', 'authenticated')::TEXT, true);

        SELECT public.join_household_by_code('DARNA-TEST-2026') INTO v_uuid;
        names := array_append(names, 'A valid invite code joins the household'::TEXT);
        oks := array_append(oks, (v_uuid = benali));

        SELECT count(*) INTO v_count FROM public.household_members
        WHERE household_id = benali;
        names := array_append(names, 'After joining, the member list is visible (3 people)'::TEXT);
        oks := array_append(oks, (v_count = 3));

        SELECT count(*) INTO v_count FROM public.profiles;
        names := array_append(names, 'After joining, co-members'' profiles are visible'::TEXT);
        oks := array_append(oks, (v_count = 3));

        v_ok := false;
        BEGIN
            PERFORM public.join_household_by_code('DARNA-TEST-2026');
        EXCEPTION WHEN raise_exception THEN
            v_ok := SQLERRM LIKE 'Invalid or expired%';
        END;
        names := array_append(names, 'An invite code cannot be used twice'::TEXT);
        oks := array_append(oks, v_ok);

        v_ok := false;
        BEGIN
            INSERT INTO public.household_invitations (household_id, code, role, created_by)
            VALUES (benali, 'DARNA-BY-MEMBER', 'member', karim);
        EXCEPTION WHEN insufficient_privilege THEN
            v_ok := true;
        END;
        names := array_append(names, 'A plain member cannot create invite codes'::TEXT);
        oks := array_append(oks, v_ok);

        -- Undo everything above (the results are kept in the arrays).
        RAISE EXCEPTION USING ERRCODE = 'DT001', MESSAGE = 'undo test data';
    EXCEPTION WHEN SQLSTATE 'DT001' THEN
        NULL;
    END;

    FOR i IN 1 .. coalesce(array_length(names, 1), 0) LOOP
        n := i;
        check_name := names[i];
        result := CASE WHEN oks[i] THEN 'PASS' ELSE 'FAIL' END;
        RETURN NEXT;
    END LOOP;
END;
$$;

SELECT * FROM pg_temp.darna_security_checks();
