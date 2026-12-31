# HUSS push gateway (free)

Delivers the HUSS HUSS HUSS notification when the other phone's app is closed.
Runs on Cloudflare Workers' free plan (100,000 requests/day), so Firebase's paid
Blaze plan is not needed. FCM itself is free.

## One-time setup

1. Firebase console → Project settings → **Service accounts** → **Generate new
   private key**. Keep that JSON file private. Never commit it or put it in the app.
2. Free account at https://dash.cloudflare.com (no card needed).
3. In this folder:
   ```
   npm i -g wrangler
   wrangler login
   wrangler secret put SERVICE_ACCOUNT     # paste the whole JSON file content
   wrangler deploy
   ```
4. `deploy` prints `https://huss-push.<you>.workers.dev`. Put it in
   `lib/app/push_config.dart` (or `--dart-define=HUSS_PUSH_URL=...`).
5. Deploy the rules: `firebase deploy --only firestore:rules` (adds `userDevices`).

## How it stays safe

- The app sends only its Firebase sign-in token and the event id.
- The worker verifies the token, then reads the HUSS from Firestore: it must be
  from the caller, under 60 s old, and is pushed once (`hussPushes/{id}` marker).
- A connection request from the same person notifies at most once an hour.
- The service-account key lives only in Cloudflare's secret store.
- Limits: if the app is killed in the second between the HUSS being saved and the
  gateway call, no push is sent. Android Do Not Disturb, silent mode and
  force-stop are respected by the OS.
