# Changelog

Versions follow `MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml`. Bump the build number
(`+N`) on every build you install, and the version when features change.

## 1.0.3+4 - Characters, QR and in-app updates

- Characters are rebuilt from blocks that touch but never overlap, so parts no longer flicker or pop while turning or dragging.
- Clear glasses lenses, a cuter ribbon, and hats framed so nothing is cut off.
- Lots more to wear: 4 hair styles, 11 new extras (bunny ears, halo, horns, top hat, party hat, tiara, heart shades, moustache, scarf, backpack, wings, star clip), 4 tops, 3 bottoms, 3 shoes, 5 faces and more colours. Re-publish `firestore.rules`.
- Updates download inside the app with a progress bar, then open the Android installer. New update dialogs.
- QR codes: steadier scanning, torch button, clearer messages (expired, your own code, offline), your HUSS code shown as a fallback.

## 1.0.2+3 - Solid characters and live updates

- Characters no longer twitch: blocks are drawn in an exact, stable order, and the face outline no longer bleeds over small parts.
- Accessories no longer make hair disappear. Bow, crown, ears, flower, headband and headphones sit on the hair that is there; only caps and beanies cover it.
- New: Pigtails and Spiky hair, Cat ears, Flower and Headband, Overalls top, Cargo bottom. Re-publish `firestore.rules`.
- Friends' outfit, name and status changes now show up live.
- Online status: retries after errors, corrects for phone clock differences, and clears sooner.

## 1.0.1+2 - Redesign

- Fresh open layout (no boxed cards): big display type, hairline rows, colour fields. New fonts: Bricolage Grotesque (display) and Plus Jakarta Sans (body).
- Light, dark and automatic theme, plus 8 accent colours chosen in Settings and applied live.
- 3D blocky character (software renderer, drag to rotate). Choose Boy, Girl or Neutral at setup, then skin, hair (10 styles), face, top, bottom, shoes and accessories.
- Floating pill bottom navigation, new tab headers, organised Home with a people strip, pinned favourites (long-press), and a weekly activity summary.
- Icons everywhere, no emojis.
- Online status: a green dot on friends who have the app open, plus "Offline for 5m" style times on Home, People and the person screen. Can be hidden in Privacy. Needs the new `presence` rules.
- Offline: the HUSS button, adding and removing people, reactions, Load older, new code, QR, Google sign-in and account actions switch off with a short reason while there is no connection. Settings content no longer hides behind the bottom bar.
- New launcher icon and a sharper animated splash logo.
- Firestore rules: avatar now allows body, face, top, bottom and shoes. Re-publish `firestore.rules`.

## 1.0.0+1

- Accounts: email and Google sign-in, profile, original blocky characters, unique HUSS code.
- Connections: add by code or QR (10-minute expiring invite), accept, decline, remove, block.
- HUSS: press the button, 10 second cooldown per person, honest sent/offline feedback.
- Notifications: HUSS HUSS HUSS push through a free relay, silent mode and quiet hours,
  tap to open HUSS Received.
- Double HUSS celebration, reactions, streaks.
- Person profile screen, connection search, Load older in Activity, offline banner, daily cap of 300 HUSSes.
- Animations: page transitions, cross-fading tabs, staggered lists, HUSS button pulse and soundwave burst (all off with reduced motion).
- Accessibility and layout pass: bigger tap targets, better contrast, scroll-safe screens for small phones, large text, landscape and tablets.
- Home-screen widget with a one-tap HUSS button. Reaction notifications.
- Settings: edit profile, notification and sound, privacy, blocked users, delete account, about.
