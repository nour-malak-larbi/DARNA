// Darna — Edge Function `send-push`
//
// Called by the database (migration 7) after someone joins a household:
//   POST { "type": "member_joined", "household_id": "...", "user_id": "..." }
//   header x-darna-secret: <the push_webhook_secret from Vault>
// It sends "New member in <household>" to every other member's phones
// through Firebase Cloud Messaging (HTTP v1 API), in each phone's language,
// and deletes tokens Firebase no longer knows (app uninstalled).
//
// Secrets (Edge Functions → Secrets; never in the app or in Git):
//   FCM_SERVICE_ACCOUNT  the Firebase service-account JSON (whole file)
//   PUSH_WEBHOOK_SECRET  the same text as push_webhook_secret in Vault
// SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are provided by Supabase.
//
// Deploy with JWT verification off (the database calls it with the shared
// secret, not with a user's login): see README.md next to this file.

import { createClient } from "jsr:@supabase/supabase-js@2";
import { languageOf, memberJoinedMessage } from "./messages.ts";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "POST only" }, 405);
  const secret = Deno.env.get("PUSH_WEBHOOK_SECRET");
  if (!secret || req.headers.get("x-darna-secret") !== secret) {
    return json({ error: "not allowed" }, 401);
  }

  let payload: { type?: string; household_id?: string; user_id?: string };
  try {
    payload = await req.json();
  } catch {
    return json({ error: "bad JSON" }, 400);
  }
  const { type, household_id: householdId, user_id: userId } = payload;
  if (type !== "member_joined" || !householdId || !userId) {
    return json({ error: "unknown message" }, 400);
  }

  try {
    return json(await sendMemberJoined(householdId, userId));
  } catch (e) {
    console.error("send-push:", e);
    return json({ error: String(e) }, 500);
  }
});

/** Tells the other members of [householdId] that [userId] joined. */
async function sendMemberJoined(householdId: string, userId: string) {
  // The service role reads past RLS: it runs only here, on the server.
  const db = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } },
  );

  const [household, joiner, others] = await Promise.all([
    db.from("households").select("name").eq("id", householdId).single(),
    db.from("profiles").select("full_name, email").eq("id", userId).single(),
    db.from("household_members").select("user_id")
      .eq("household_id", householdId).neq("user_id", userId),
  ]);
  if (household.error) throw household.error;
  if (others.error) throw others.error;

  const recipients = (others.data ?? []).map((m) => m.user_id);
  if (recipients.length === 0) return { sent: 0, removed: 0 };

  const tokens = await db.from("device_tokens").select("token, language")
    .in("user_id", recipients);
  if (tokens.error) throw tokens.error;
  if (!tokens.data?.length) return { sent: 0, removed: 0 };

  const name = joiner.data?.full_name?.trim() || joiner.data?.email ||
    "Someone";
  const account: ServiceAccount = JSON.parse(
    Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "{}",
  );
  const accessToken = await googleAccessToken(account);
  const url =
    `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`;

  let sent = 0;
  const dead: string[] = [];
  await Promise.all(tokens.data.map(async (t) => {
    const res = await fetch(url, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(memberJoinedMessage({
        token: t.token,
        language: languageOf(t.language),
        name,
        household: household.data.name,
        householdId,
      })),
    });
    if (res.ok) {
      sent++;
      return;
    }
    const error = await res.text();
    // The app was uninstalled or the token replaced: forget it.
    if (res.status === 404 || error.includes("UNREGISTERED")) {
      dead.push(t.token);
    } else {
      console.error(`send-push: FCM ${res.status}: ${error}`);
    }
  }));

  if (dead.length) {
    await db.from("device_tokens").delete().in("token", dead);
  }
  return { sent, removed: dead.length };
}

/**
 * A short-lived Google OAuth token for FCM, made from the service account:
 * a JWT signed with its private key (RS256), exchanged at Google.
 */
async function googleAccessToken(account: ServiceAccount): Promise<string> {
  if (!account.client_email || !account.private_key) {
    throw new Error("FCM_SERVICE_ACCOUNT is missing or incomplete");
  }
  const now = Math.floor(Date.now() / 1000);
  const header = base64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = base64Url(JSON.stringify({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(`${header}.${claims}`),
  );
  const jwt = `${header}.${claims}.${base64Url(new Uint8Array(signature))}`;

  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });
  if (!res.ok) {
    throw new Error(`Google token: ${res.status} ${await res.text()}`);
  }
  return (await res.json()).access_token;
}

function base64Url(input: string | Uint8Array): string {
  const bytes = typeof input === "string"
    ? new TextEncoder().encode(input)
    : input;
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(
    /=+$/,
    "",
  );
}

function pemToDer(pem: string): ArrayBuffer {
  const base64 = pem.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "");
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes.buffer;
}
