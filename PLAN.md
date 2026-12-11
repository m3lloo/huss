# HUSS — Development Plan

**Tagline:** Make some noise. · *A little notification. A lot of HUSS.*

HUSS is a social notification app inspired by the "HUSS HUSS HUSS" trend and Facebook Poke. Two users connect with a personal HUSS code. Either one can press a big HUSS button, and the other person's phone plays a HUSS HUSS HUSS sound.

**Core loop:** Connect → Press HUSS → Make some noise.

> **Stack note:** The original brief specified native Android (Kotlin, Compose, Hilt). This project was created with Flutter, so the stack below is the Flutter equivalent. Android is the primary target. iOS comes later and is not required.

## Ground rules (apply to every phase)

- No placeholder screens, fake connection statuses, mocked Firebase or simulated push notifications in the final implementation. Everything uses real Firebase.
- Sensitive mutations (connections, sending a HUSS, blocking, code regeneration) are guarded by Firestore security rules, because Cloud Functions need the paid Blaze plan and this project stays on the free plan. Clients can only make the exact writes the rules allow.
- Never log or expose passwords, auth tokens, FCM tokens or private user data.
- Each phase has a **Definition of Done**. Finish and test it before starting the next phase.
- Simplicity first. Anything that does not serve the core loop comes after it.
- If `google-services.json` is missing, build the full integration and document where the developer must supply it.

## Tech stack

| Concern | Choice |
|---|---|
| Language / UI | Dart, Flutter, Material 3 |
| Architecture | Feature-first, MVVM-style: repositories + Riverpod notifiers, with Firebase kept out of UI code |
| State / DI | Riverpod |
| Navigation | go_router (bottom-nav shell, deep links) |
| Auth | firebase_auth, google_sign_in |
| Database | cloud_firestore |
| Backend logic | Firestore security rules (tested on the emulator) plus a free Cloudflare Worker for push notifications. No Cloud Functions. |
| Push | firebase_messaging + flutter_local_notifications (Android channels) |
| Local prefs | shared_preferences |
| Images | cached_network_image, image_picker, firebase_storage |
| QR | qr_flutter, mobile_scanner |
| Connectivity | connectivity_plus |
| Widget | home_widget |
| Testing | flutter_test, integration_test, Firebase Emulator Suite |

## Design system

- **Colors:** background `#090C0B`, surface `#151A17`, accent lime `#C7FF63`, accent green `#83E86A`, text `#FFFFFF`, muted text `#A1A99A`. Success is green, warning is amber, error is a muted red.
- **Look:** premium dark theme, rounded cards, subtle borders, soft shadows and controlled glow. No excessive gradients or neon.
- **Typography:** bold display font for HUSS branding, readable body font for UI.
- **Tokens:** spacing, corner radii, button styles, card styles, icon style, animation durations. Also reusable loading, empty and error states.
- **Centerpiece:** the circular HUSS button has a neon green border, dark interior, subtle glow, idle pulse and a soundwave motif.

## Characters (Roblox-style avatars)

HUSS uses blocky, Roblox-style characters as each user's avatar. They appear on the Home screen above the HUSS button, in connection cards, on the HUSS Received screen and in the Double HUSS animation.

**Reference only:** [town-story-engine](https://github.com/CocajolaOffical/town-story-engine) is used purely for inspiration on the look: blocky characters, bouncy spring-style animation, a mix-and-match cast and one-word expressive captions. Do not copy its code, avatars or assets into HUSS.

- **Original assets:** draw all characters and clothing for HUSS ourselves (or use assets we have a license for). Roblox avatar items belong to Roblox and their creators, and that repo says its bundled items keep their own terms. Do not use Roblox IP, logos or items. HUSS is not affiliated with Roblox.
- **Mix and match:** a character is built from layered parts (head, face, torso, arms, legs, hair, accessory) with color options. Users build their own in Profile Setup and can edit it later in Edit Profile.
- **Format:** a small avatar config (`{head, face, hair, torso, accessory, colors}`) saved on the user's profile. It is public profile data, so it is safe to show to connections.
- **Rendering:** draw in Flutter with `CustomPainter` or layered vector/PNG sprites, so there is no 3D engine or video pipeline. Keep it light on battery.
- **Animations:** idle bounce, a reaction when the user taps HUSS (jump with a soundwave burst), a startled shake when receiving a HUSS, and a celebration for Double HUSS. Use spring physics and respect reduced-motion.
- **Fallback:** a default character is assigned automatically, so the app works without a photo.

## Proposed structure

```
lib/
  main.dart
  app/                 # app widget, router, bootstrap
  core/
    theme/             # colors, typography, spacing, radii
    widgets/           # shared components, states
    notifications/     # channels, local notification helpers
    utils/
  data/
    auth/  firestore/  functions/  local/
  domain/
    models/  repositories/
  features/
    onboarding/  auth/  profile/  home/
    connections/  requests/  activity/  settings/
push_worker/           # Cloudflare Worker (push notifications)
firestore.rules
firestore.indexes.json
firebase.json
assets/sounds/
test/  integration_test/
```

---

# Phase 1 — Foundation

**Goal:** a running app shell with the design system and Firebase wired up.

- [x] Clean the starter counter app and set up the folder structure above.
- [x] Add core dependencies (`go_router`, `flutter_riverpod`, `firebase_core`, `audioplayers`) and set the app ID. minSdk and targetSdk come from Flutter's defaults, which meet Firebase's minimum. Other packages are added by the phase that needs them.
- [x] Firebase project `huss-b9e26` created and `google-services.json` is in `android/app/`. The app still starts without it and shows "Not connected yet" under Settings → Backend.
- [x] Design system: theme, colors, typography, button and card styles, input and navigation-bar themes, and loading, empty and error widgets. Spacing and radius tokens are still inline, so consolidate them when the next big screen needs them.
- [x] Character spike: an original blocky character widget rendered in Flutter with an idle bounce. Layered, swappable parts come with the character builder in Phase 2.
- [x] Splash screen with the HUSS HUSS HUSS burst, soundwave rings and the tagline, timed to the sound.
- [x] Welcome screen with **Get Started** and **Sign In**. Both are placeholders until Phase 2.
- [x] Router (`go_router`) with the four-tab bottom navigation shell (Home, Connections, Activity, Settings) as stubs with real layouts. The debug-only shortcut was removed in Phase 2 now that accounts exist.
- [x] Background piano theme that loops after the splash, with a mute toggle in Settings.
- [x] Firebase Emulator Suite config (`firebase.json`) and a deny-all `firestore.rules` baseline. The Firebase CLI is not installed yet (`npm i -g firebase-tools`).

**Definition of Done:** the app launches to splash then welcome, the theme is applied everywhere, Firebase initializes without errors, and the analyzer and tests pass.

---

# Phase 2 — Authentication and Profile

**Goal:** real accounts with a unique HUSS code.

- [x] Email and password registration (email, password, confirm password) with input validation. The username moved to profile setup so Google users go through the same step.
- [x] Google Sign-In through `FirebaseAuth.signInWithProvider`. **Needs you:** register the debug SHA-1 in the Firebase console, enable the Google provider, and re-download `google-services.json`.
- [x] Sign in, forgot password, email verification (sent on sign-up, resend in Settings) and friendly auth error handling.
- [x] Persistent session: the splash waits for the saved session, then routes to welcome, profile setup or home.
- [x] Profile setup: username (live availability check), display name, optional status, and a character builder (skin, hair style and colour, shirt, pants, accessory; saved as an avatar config and drawn on Home and Settings). Optional profile picture is deferred.
- [x] Duplicate-username protection through a reserved `usernames` document, written in a transaction.
- [x] Unique 6-digit HUSS code (random, never sequential) reserved in `userCodes/{code}` in the same transaction.
- [x] Display, copy and share the HUSS code.
- [x] Regenerate the code with a confirmation dialog. **Deviation:** done as a client transaction guarded by rules instead of a Cloud Function, so Phase 2 does not need the Blaze plan. Revisit if abuse protection is needed.
- [x] Firestore rules for `users`, `usernames` and `userCodes` (create-once reservations checked with `getAfter`, frozen identity fields, avatar validation). `userSettings` arrives with Settings in Phase 6.
- [x] Rules tests on the Firestore emulator: 13 tests in `rules_test/` (run `npm test` there with Android Studio's JDK 25 on `JAVA_HOME`/`PATH`).
- [x] Rules deployed by the developer. Re-deploy once after the Phase 5 `userDevices` rule.

**Definition of Done:** a new user can register, set up a profile, see a unique code, sign out and back in, and stay signed in after a restart. Emulator tests cover username and code uniqueness.

---

# Phase 3 — Connections

**Goal:** two users can safely connect.

- [x] Send, accept, decline, cancel and remove. **Deviation:** done with client writes guarded by Firestore rules (one `connections/{smallerUid_largerUid}` document per pair) instead of Cloud Functions, so no Blaze plan is needed yet. Asking someone who already asked you accepts their request.
- [x] Validation (rules + app): no self-connection, one document per pair so no duplicates, only the invited user can accept, requests must be created pending by the requester, nothing else can be edited.
- [x] **Add Someone**: code input, search, paste button and clear error messages (unknown code, own code, duplicate, already connected).
- [x] Profile preview (character, display name, username, status) with **Add Connection**. Email and private data are never exposed.
- [x] Requests, Sent and Connected sections in **My Connections**, with accept, decline, cancel and remove (with confirmation).
- [x] Block (from Connections or a person's profile) and Blocked Users (Settings → Privacy). Connection profile screen (streak, history, HUSS, remove, block) and search across your connections are done.
- [x] Presence: omitted on purpose. No fake "online" status.
- [x] Rules: only the two members can read a connection, and clients can only make the writes above.

**Definition of Done:** user A sends a request by code, user B accepts it, and both see the connection. Decline, cancel, remove and block all work. Emulator tests cover each edge case (self, duplicate, blocked, unknown code).

---

# Phase 4 — Core HUSS Experience

**Goal:** press the button, the backend records it, and the sender sees honest feedback.

- [x] Home: logo, greeting, recipient chips (one explicit choice, never a broadcast), the recipient's character above the button, the big HUSS button.
- [x] Button states: ready, sending spinner with press-down scale, cooldown countdown, success and error messages. Presses are ignored while a send is in flight. Not done: the expanding pulse and soundwave animation.
- [x] **Deviation:** no `sendHuss` Cloud Function (needs Blaze). The `huss/{id}` event and a `hussCooldowns/{from_to}` marker are written in one batch, and the **rules** check that the sender is the signed-in user, the pair is connected (accepted), the server timestamp is used, and at least 10 seconds passed since the last HUSS to that person. Events cannot be edited or deleted.
- [x] Idempotency: each press uses a unique event id, so a retry cannot create a second event.
- [x] Success shows only after the server confirms. Offline shows "You are offline" instead of a false success.
- [x] Activity: timeline (newest first) with All, Received, Sent and Requests filters, paged 30 at a time with Load older (cursor-style limit, needs the indexes in `firestore.indexes.json`; falls back to loading everything until they are deployed). Tap-through to profiles is available from Connections.
- [x] Per-user daily cap of 300 HUSSes (UTC day), enforced by the rules with a counter that must rise by exactly one per HUSS, plus an explicit offline banner. A "notification indicator" on Home was dropped on purpose: the HUSS Received screen and Activity cover it.
- [x] **Foreground receive (a slice of Phase 5, no server needed):** while the app is open, a HUSS that arrives plays HUSS HUSS HUSS, vibrates, and shows a banner. History is not replayed on launch.
- Push delivery uses the free Cloudflare Worker in Phase 5, so the Blaze plan is not needed.

**Definition of Done:** a HUSS event is created in Firestore only through the rules-guarded write. Cooldown and blocks are enforced by the rules, the Activity list pages, and offline behavior is correct.

---

# Phase 5 — Notifications and Audio

**Goal:** the recipient's phone goes HUSS HUSS HUSS.

- [x] HUSS HUSS HUSS sound (`assets/sounds/huss_huss_huss.mp3`).
- [x] Android raw resource `res/raw/huss_notification.mp3`, plus the preview in `assets/sounds/`.
- [x] Channel **HUSS ALERTS** (`huss_alerts_v1`, high importance, custom sound) created natively in `MainActivity.kt`. Bump the suffix when the sound changes.
- [x] Permission requested on Android 13+; denial is handled (HUSS still arrives while the app is open).
- [x] FCM token registration into `userDevices/{uid}/tokens/{token}` with refresh and unregister on sign-out (`PushService`). Rules are write-only for the owner, and tested.
- [x] **Deviation (free):** no Cloud Function. `push_worker/` is a Cloudflare Worker on the free plan. The app calls it after the HUSS is saved; it verifies the sign-in token and the event, sends one high-priority FCM message per token, marks `hussPushes/{id}` and removes stale tokens. **Needs you:** deploy it (see `push_worker/README.md`) and set `hussPushUrl`.
- [x] Foreground: in-app banner, vibration and sound. Preferences and the badge animation come with sound settings.
- [x] Background and terminated: delivered through the notification channel. Needs real-device testing once the worker is deployed.
- [x] Notification shows the sender's display name and the HUSS message; tapping opens HUSS Received for that sender (connection notifications open Connections).
- [x] **HUSS Received** screen, with the sender's character doing a startled shake (still when reduced motion is on) and a HUSS BACK button.
- [x] Connection notifications: request received and request accepted (separate "Connections" channel), through the push relay.
- [x] Sound settings: sound and vibration switches, preview, quiet hours (set in the app, applied by the relay as a silent channel). Not done: sound variations and volume guidance beyond a note.
- [x] Limits are documented in the notification settings screen and the README.

**Definition of Done:** on a real device, sending a HUSS plays the custom sound in foreground, background and swiped-away states. A muted user gets a silent notification, and tapping opens the right screen.

---

# Phase 6 — Additional Features

**Goal:** make it delightful, in priority order.

- [x] **Double HUSS:** detected on the phone (mutual HUSS within 30 s), with the green flash, two expanding waves and both characters. **Deviation:** no `processDoubleHuss` function (free plan).
- [x] **Reactions:** HUSS BACK!, 😂, 👀, 🔥, BRUH, once per HUSS, shown in Activity, with a push to the person who sent the HUSS.
- [x] **Streaks:** a day counts when both people sent a HUSS (UTC days), so spam never adds days. Current, best and total shown on Home.
- [x] **QR connection:** `huss://invite/<token>`, token lives 10 minutes (enforced by the rules), no private data in the code. Generate (My QR) and scan (Scan QR).
- [x] **Home-screen widget:** shows the person selected on Home and a HUSS button. Tapping sends in the background through the same repository and rules, and the widget says Sent! only after the server confirms. Add it from your launcher's widget list.

**Definition of Done:** each feature works end to end against the real backend and has tests. Features can ship independently.

---

# Phase 7 — Security, Settings and Testing

**Goal:** harden and finish.

- [x] Firestore rules: no `if true`; events, cooldowns, blocks, reactions, invites, settings and tokens are all validated. 35 emulator tests cover them.
- [x] Hardening without Cloud Functions: the rules check sign-in, validate every field, enforce the 10 s per-pair cooldown and the 300-a-day cap, block abusers' targets, and expire QR invites. The push worker verifies sign-in tokens and sends each event once. **Not possible on the free plan:** App Check enforcement, global limits, and an abuse-report flow with automatic restrictions. Reinstalling cannot bypass the limits, since they are tied to the account.
- [x] Remaining screens: Edit Profile, Notifications & sound, Privacy, About HUSS, Terms and Privacy Policy (starter text, have it reviewed before real public use).
- [x] Account deletion with reauthentication (password or Google) and a clear explanation. Removes profile, username, code, connections, blocks, settings and device tokens; sent HUSSes stay in the other person's history without a name.
- [x] Accessibility: automated checks for 48 dp tap targets and labelled buttons on every main screen, text up to 1.6x, contrast raised where it was under 4.5:1, labels on the HUSS button, streaks, characters and reactions, screen-reader announcements for the offline banner and Double HUSS, and reduced-motion support everywhere an animation was added. Layouts are tested on small phones, large text, landscape and tablet (centred column up to 600 dp). Still worth a manual TalkBack pass on a real phone.
- [x] Performance: still characters in lists (no per-frame cost), repaint boundaries, hidden tabs are not laid out, short-lived profile cache, one pass over reactions instead of a search per row, paged Activity, providers dispose their listeners when screens leave.
- [ ] Tests:
  - Unit: validators, view-models, repositories.
  - Integration (emulator): auth, connections, sending a HUSS,
  - UI: onboarding, send flow, settings.
  - Manual on real devices: foreground, background and terminated delivery, multi-device, stale token, silent mode, DND, permission denied, Android versions.

**Definition of Done:** the security test list passes, all 22 screens have loading, empty and error states, and real-device notification testing is signed off.

---

# Phase 8 — Release

**Goal:** ship to the Play Store.

- [x] App icon (neon ring with soundwave, adaptive) and the HUSS launcher name.
- [x] Versioning scheme and `CHANGELOG.md`.
- [x] Optional release signing through `android/key.properties` (keystore outside the repo); falls back to the debug key for your own phones.
- [x] Release build config (R8 shrinking). `flutter build apk --release` verified. No AAB, since Play Store is out of scope for now.
- [x] Firestore rules deployed (by the developer). The push relay is already deployed. There are no Cloud Functions.
- Play Store listing, screenshots and data safety form: skipped on purpose (not publishing for now).
- [x] README with Firebase, relay and Android setup.

**Definition of Done:** a signed AAB passes Play Console pre-launch checks and installs cleanly on a real device.

---

# Appendix A — Screens (22)

1. Splash · 2. Welcome · 3. Sign In · 4. Registration · 5. Forgot Password · 6. Profile Setup · 7. Home · 8. Recipient Selection · 9. Add Connection · 10. Connection Requests · 11. My Connections · 12. Connection Profile · 13. HUSS Sending Confirmation · 14. HUSS Received · 15. Activity History · 16. Notification Settings · 17. Sound Settings · 18. Privacy Settings · 19. Edit Profile · 20. Blocked Users · 21. General Settings · 22. About HUSS

Each screen needs loading, empty and error states, accessibility labels, and the HUSS design system.

# Appendix B — Firestore data model

- `users/{uid}`: uid, username, displayName, photoURL, status, hussCode, createdAt, updatedAt, isActive. No email or tokens.
- `usernames/{username}`: uid. Used for uniqueness.
- `userCodes/{hussCode}`: uid, createdAt. Reserved in a transaction.
- `userSettings/{uid}`: soundEnabled, vibrationEnabled, notificationsEnabled, quietHours*, preferredSound, updatedAt.
- `connectionRequests/{id}`: senderId, receiverId, status, createdAt, updatedAt.
- `connections/{id}`: userOne, userTwo, status, createdAt, plus streak counters.
- `hussEvents/{id}`: senderId, receiverId, connectionId, eventType, status, createdAt (server timestamp), idempotencyKey.
- `userDevices/{uid}/tokens/{id}`: token, platform, deviceName, updatedAt. Protected from client reads.
- `blockedUsers/{id}`: blockerId, blockedUserId, createdAt.
- `rateLimits/{uid}`: server-only counters.

# Appendix C — Backend pieces (no Cloud Functions)

- **Firestore rules** (`firestore.rules`) guard every write: profiles, usernames and codes, connections, HUSS events with cooldown and daily cap, blocks, reactions, QR invites, notification settings and device tokens.
- **Push relay** (`push_worker/`, Cloudflare Worker): `/huss`, `/connection` and `/reaction`. It verifies the sender's sign-in token and the saved document, then sends the notification through Firebase Cloud Messaging.
- **Double HUSS, streaks and account cleanup** run on the phone.

# Final principle

Someone opens HUSS, sees their people, picks one, presses HUSS, and the other phone goes **HUSS HUSS HUSS**. Protect that loop above everything else.

**HUSS. Make some noise.**
