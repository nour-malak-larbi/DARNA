# `send-push`: server push notifications

When someone joins a household with an invite code, the other members get a push notification in their app language:

> **New member in Benali household**
> Karim Haddad joined with your invite code.

Tapping it opens the Family tab. If the app is open, the household refreshes on its own.

## How it works

```
join_household_by_code()  →  INSERT into household_members
  →  trigger on_household_member_joined  (migration 7)
  →  pg_net POST to this Edge Function, with the shared secret
  →  the function reads the other members' tokens in device_tokens (service role)
  →  Firebase Cloud Messaging HTTP v1 API, one message per phone
  →  tokens Firebase no longer knows are deleted
```

- `index.ts`: checks the secret, reads the household, the joiner and the tokens, gets a Google access token from the service account (a JWT signed with RS256), and sends the messages.
- `messages.ts`: the texts (en / fr / ar) and the FCM message. `data.type = "member_joined"` is what the app reacts to (`PushData` in `lib/core/services/notification_service.dart`).

Until the secrets below exist, joins work exactly as before and nothing is sent. A failed notification never stops a join.

## Setup (once)

You need to be signed in to the Firebase console (project `darna-app-1209`) and the Supabase dashboard. **Never commit any of these keys.**

### 1. Firebase service account key
Firebase console → ⚙️ *Project settings* → *Service accounts* → **Generate new private key**. A `.json` file downloads. Keep it outside the repository.

### 2. A shared secret
A long random text that only the database and the function know. In PowerShell:
```powershell
[guid]::NewGuid().ToString("N") + [guid]::NewGuid().ToString("N")
```

### 3. Deploy the function
From the repository root, with the Supabase CLI through `npx`. Your project ref is the `xxxx` in `https://xxxx.supabase.co`.
```powershell
npx supabase login
npx supabase functions deploy send-push --project-ref <project-ref> --no-verify-jwt
```
`--no-verify-jwt` is needed because the database calls the function with the shared secret, not with a user's login.

*Without the CLI:* Dashboard → *Edge Functions* → *Deploy a new function* → *Via Editor* → name it `send-push`. Add both files (`index.ts`, `messages.ts`) with the same contents, then *Deploy*. In the function's *Details*, turn **Enforce JWT verification** off.

### 4. Function secrets
Dashboard → *Edge Functions* → *Secrets* → add:

| Name | Value |
|---|---|
| `FCM_SERVICE_ACCOUNT` | the **whole content** of the `.json` file from step 1 |
| `PUSH_WEBHOOK_SECRET` | the text from step 2 |

### 5. Database
In the SQL Editor:
1. Run `supabase/migrations/20261212000007_member_joined_push.sql`.
2. Save the function's address and the same secret in Vault:
   ```sql
   select vault.create_secret('https://<project-ref>.supabase.co/functions/v1/send-push', 'push_function_url');
   select vault.create_secret('<the text from step 2>', 'push_webhook_secret');
   ```
3. Run `supabase/tests/rls_verification.sql`. Every line must read PASS.

### 6. The app
Install a new build (`flutter build apk --release --dart-define-from-file=supabase_env.json`). It saves the app language with the device token at sign-in.

## Test
1. **Phone:** sign in as Amina. Profile → Settings → Notifications: *Allowed*. Family → Invite → copy or share the code.
2. **PC:** `flutter run -d windows --dart-define-from-file=supabase_env.json`, register Karim, then Family → *Join a household* with the code.
3. The phone shows "New member in …". Tap it: the Family tab opens with Karim.

## If nothing arrives
- *Edge Functions → send-push → Logs*: was it called? `401` means the two secrets differ. `FCM 403` or a Google token error means a wrong `FCM_SERVICE_ACCOUNT`.
- The database's calls: `select status_code, content, created from net._http_response order by created desc limit 5;`
- Is the phone's token saved? `select user_id, language, updated_at from device_tokens;`. Sign out and in again to save it.
- Vault: `select name from vault.decrypted_secrets;` should list `push_function_url` and `push_webhook_secret`.
