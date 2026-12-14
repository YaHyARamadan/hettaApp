// Sends one row of public.notifications as a push, through Firebase Cloud
// Messaging (HTTP v1). The notifications_push trigger (migration 0034)
// calls it with {"id": <notification id>} only.
//
// Deploy with JWT verification off: the body is just an id, the row is
// read with the service role, and only a fresh row that was never pushed
// is sent (it is marked pushed first), so calling it again sends nothing.
//
// Secret: FCM_SERVICE_ACCOUNT, the Firebase service account JSON file's
// contents (Project settings, Service accounts, Generate new private key).

import { createClient } from "npm:@supabase/supabase-js@2";

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

type Target = { token: string } | { topic: string };

const account: ServiceAccount = JSON.parse(
  Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "{}",
);
const db = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

// The Android channel the app's own alerts use (lib/core/notifications).
const channelId = "hetta_updates";

let cached: { token: string; expires: number } | null = null;

function base64url(input: ArrayBuffer | string): string {
  const bytes = typeof input === "string"
    ? new TextEncoder().encode(input)
    : new Uint8Array(input);
  let text = "";
  for (const byte of bytes) text += String.fromCharCode(byte);
  return btoa(text).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** A Google access token for FCM, signed with the service account. */
async function accessToken(): Promise<string> {
  if (cached && cached.expires > Date.now() + 60_000) return cached.token;
  const now = Math.floor(Date.now() / 1000);
  const header = base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claims = base64url(JSON.stringify({
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const pem = account.private_key
    .replace(/-----[^-]+-----/g, "")
    .replace(/\s+/g, "");
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(`${header}.${claims}`),
  );
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${header}.${claims}.${base64url(signature)}`,
    }),
  });
  if (!response.ok) throw new Error(`google token: ${response.status}`);
  const json = await response.json();
  cached = {
    token: json.access_token,
    expires: Date.now() + json.expires_in * 1000,
  };
  return cached.token;
}

/** Sends one message; returns the HTTP status FCM answered. */
async function send(
  target: Target,
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<number> {
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${await accessToken()}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: {
          ...target,
          notification: { title, body },
          data,
          android: {
            priority: "high",
            notification: { channel_id: channelId },
          },
        },
      }),
    },
  );
  return response.status;
}

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return new Response("POST only", { status: 405 });
  }
  if (!account.project_id) {
    return new Response("FCM_SERVICE_ACCOUNT is not set", { status: 500 });
  }
  const payload = await request.json().catch(() => ({}));
  const id = Number(payload?.id);
  if (!Number.isSafeInteger(id)) {
    return new Response("bad id", { status: 400 });
  }

  // Claim the row: only the first call sends it, and only while fresh.
  const { data: row, error } = await db
    .from("notifications")
    .update({ pushed_at: new Date().toISOString() })
    .eq("id", id)
    .is("pushed_at", null)
    .gte("created_at", new Date(Date.now() - 10 * 60_000).toISOString())
    .select("id, user_id, type, order_id, title_en, title_ar, body_en, body_ar")
    .maybeSingle();
  if (error) return new Response(error.message, { status: 500 });
  if (!row) return new Response("nothing to send");

  const data: Record<string, string> = {
    id: String(row.id),
    type: String(row.type),
    order_id: row.order_id == null ? "" : String(row.order_id),
  };
  const text = (lang: string): [string, string] =>
    lang === "en"
      ? [row.title_en, row.body_en ?? ""]
      : [row.title_ar, row.body_ar ?? ""];

  // A message to everyone goes to the language topics the app joins.
  if (row.user_id == null) {
    for (const lang of ["ar", "en"]) {
      const [title, body] = text(lang);
      await send({ topic: `all-${lang}` }, title, body, data);
    }
    return new Response("sent to everyone");
  }

  const { data: devices } = await db
    .from("device_tokens")
    .select("token, lang")
    .eq("user_id", row.user_id);
  let sent = 0;
  for (const device of devices ?? []) {
    const [title, body] = text(device.lang);
    const status = await send({ token: device.token }, title, body, data);
    if (status === 200) {
      sent++;
    } else if (status === 404) {
      // The app was removed or the token expired.
      await db.from("device_tokens").delete().eq("token", device.token);
    }
  }
  return new Response(`sent ${sent}`);
});
