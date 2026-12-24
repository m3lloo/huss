# HUSS

*A little notification. A lot of HUSS.* Connect with a friend using a HUSS code (or QR),
press the big button, and their phone goes **HUSS HUSS HUSS**.

**Install:** download the latest APK from the
[Releases page](https://github.com/m3lloo/huss/releases/latest) (allow "install unknown apps"
for your browser the first time). The app tells you when a newer version is out.

What is in it: a 3D blocky character you dress up, light/dark themes with 8 accent colours,
friends with online status ("Online", "Offline for 5m"), streaks with badges and 3 restores per pair,
reactions, HUSS notes, a question of the day, countdowns, a shared photo wall, a map with saved-place
alerts, a 3D world for two (a house to decorate, a town, a mall with a cinema) with 13 Double HUSS moves, 100+ outfits including an Eras tab,
a home-screen widget, data export, offline-aware buttons, and in-app update checks.

Flutter, Android first. Firebase (Auth, Firestore, Cloud Messaging) on the free Spark plan,
plus a small free Cloudflare Worker that sends the push notifications.

## Run it

```
flutter pub get
flutter run            # a connected Android phone
flutter test           # unit and widget tests
```

`android/app/google-services.json` (from your Firebase project) must be present. It is git-ignored,
so after cloning, download it from Firebase console > Project settings > Your apps and put it there.

## Backend setup (all free)

1. **Firestore rules and indexes.** `firebase deploy --only firestore:rules,firestore:indexes`
   (after `firebase login`), or paste `firestore.rules` into the console and create the two
   indexes in `firestore.indexes.json` (Activity's "Load older" needs them). Test them locally with
   `cd rules_test && npm test` (needs the Firebase CLI and a JDK).
2. **Push relay.** See [`push_worker/README.md`](push_worker/README.md). After deploying,
   put the worker URL in `lib/app/push_config.dart`.
3. **Auth.** Enable Email/Password and Google in Firebase console → Authentication.
   For Google, add your debug SHA-1 (`cd android && ./gradlew signingReport`) and
   re-download `google-services.json`.

Never commit or share a Firebase service-account key. It belongs only in Cloudflare's secret
store (`wrangler secret put SERVICE_ACCOUNT`).

## Build an APK for your phones

```
flutter build apk --release
```

The APK is in `build/app/outputs/flutter-apk/`. It is signed with the debug key unless you
create `android/key.properties` (see the comment in `android/app/build.gradle.kts`). Keep your
keystore outside the repository.

## How it works

- **No Cloud Functions.** Sensitive writes are guarded by Firestore rules (connections, the
  10 second HUSS cooldown, blocks, reactions, QR invites). Rules have their own test suite.
- **Push** goes through the Cloudflare Worker, which checks the sender's sign-in token and the
  saved HUSS before asking Firebase Cloud Messaging to notify the other phone.
- **Limits.** Android controls notification volume; silent mode and Do Not Disturb are respected;
  a phone that is off or force-stopped may not get a HUSS.

See [`PLAN.md`](PLAN.md) for the full plan and status, and [`CHANGELOG.md`](CHANGELOG.md).


## Releases and updates (no Play Store)

Every release is a signed APK on the repository's GitHub **Releases** page. Friends install it
once (allow "install unknown apps" for their browser), and after that the app tells them when a
newer release exists (a dialog at launch, and Settings > About > Check for updates). Tapping
Update downloads the APK, and Android's installer finishes the job. The repository must be
**public** for the app to see releases.

**One-time setup**

1. The code lives at `github.com/m3lloo/huss` (it must stay **public**).
2. Add four repository secrets (Settings > Secrets and variables > Actions): `ANDROID_KEYSTORE_BASE64`,
   `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `GOOGLE_SERVICES_JSON`.
   The values are in `~/huss-keys/GITHUB_SECRETS.txt` (never commit it).
3. Back up `~/huss-keys/huss-release.jks`. **Every release must be signed with this same key**, or
   phones refuse to update over the old install. If it is lost, people have to uninstall and reinstall.
4. For Google sign-in, add the key's SHA-1 in Firebase console > Project settings > your Android app,
   then download the new `google-services.json`, put it in `android/app/`, and update the `GOOGLE_SERVICES_JSON` secret.

**Publishing a version (automatic)**

1. Add a line to `CHANGELOG.md` and bump `version:` in `pubspec.yaml` (for example `1.0.2+3`).
2. Commit and push to `main`. That is all.

When **CI** passes on `main`, the **Release** workflow reads the version from `pubspec.yaml`. If there is
no release for it yet, it builds `huss-v1.0.2.apk` (signed), creates the `v1.0.2` tag and publishes the
release with generated notes. Pushes that do not change the version just run CI. You can also push a
`v*` tag by hand or run the workflow manually from the Actions tab.

The key never enters the repository: `android/key.properties`, `*.jks`, `google-services.json` and
service-account keys are git-ignored and only reach CI through the secrets.
