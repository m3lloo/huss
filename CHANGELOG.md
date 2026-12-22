# Changelog

Versions follow `MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml`. Bump the build number
(`+N`) on every build you install, and the version when features change.

## 1.2.0+8 - Solid characters and a new look

- New look on every main screen: solid blocks you can push down, characters standing in a scene in your theme colour, and surfaces tinted with it instead of plain black.
- Home: the person you picked fills the scene with your streak in the corner, everyone else sits in a strip below, and the HUSS button is one big key between Add a note and Our space.
- People are a grid of characters. Activity shows received HUSSes as blocks and sent ones as quiet lines. Our space is a hub of tiles. HUSS Received fills the whole screen.
- Tabs always show their names, and move to the left side on wide screens. Tabs and pages slide in the direction you go; everything stays still with reduced motion.
- Loading shows the outline of the page instead of a spinner.
- Characters are drawn as one solid, in an exact order, so parts no longer flicker through each other. They breathe, blink, bend their elbows and knees, and wave when tapped.
- Hats no longer make characters bald: hair stays under every hat.
- Our little home is a real room (planks, wallpaper, windows, fading walls) with a camera that moves in for hugs and kisses, more natural moves, and furniture shown in 3D in the shop.
- Activity: reactions are one React button that opens a floating bar. Tap to choose, or hold, slide and let go.
- Fixed a crash on Home when switching between people, especially quickly. The same animation mistakes are now blocked by tests across the whole app.
- Settings and other tab pages: the last rows no longer hide behind the tab bar on phones with navigation buttons.
- Map accuracy: when Android only gives an approximate location, the map says so and can ask for the precise one. An old saved position no longer beats a fresh one, and the camera follows as the fix gets sharper.
- Map: buttons moved to the side, a draggable people sheet, and far fewer rebuilds while your position updates.

## 1.1.0+7 - Streak restore, notes, daily question and a bigger home

- Our little home and the map now really fill the whole screen in landscape. The app was keeping them in a centred column because it read the wrong route when a screen is opened with push.
- Home: the streak is one slim line instead of a card, so the character is bigger again. The restores-left count is no longer on Home (it stays in the restore dialog and on the person screen). The streak hint replaces the idle line instead of adding one.
- Streak Restore: when a streak of 2+ days ends after one missed day, Home offers to restore it. Each pair has 3 restores in total. Home and the person screen show how many are left and say honestly when a streak has ended. Re-publish `firestore.rules` (new `streakRestores` rule).
- Home layout: the character, name, status, HUSS button, tap text and streak panel no longer crowd each other, on small phones, large text, landscape and tablets.
- Our little home: 32 new pieces (48 in all, grouped in the shop), smarter placement, and the room draws into the notch area so landscape has no black sides (Android 11+, check on a device).
- Double HUSS: the two characters now move instead of standing. Pick from 13 moves (hug, dance, high five, jump, bow...) in the room's action menu.
- About 60 new avatar options: tops, bottoms, shoes, extras, hair, faces and colours, plus an Eras tab with 8 one-tap looks inspired by tour outfits. Re-publish `firestore.rules` (higher avatar limits) or saving a new item is refused.
- HUSS notes: attach a short note (80 characters) to a HUSS. Redeploy `push_worker` to show it in the notification. Re-publish `firestore.rules`.
- Question of the day: one question each day, answers reveal when both have answered. Re-publish `firestore.rules`.
- Countdowns for anniversaries, birthdays and meetings, and a shared photo wall with a photo of the day.
- Streak badges (3 to 365 days, 10 to 1000 HUSSes) with a celebration, and quick reaction chips on the HUSS Received screen.
- Map: distance chip, saved places (on this phone) and arrival/leave banners while the map is open.
- Settings > Privacy > Export my data shares your data as JSON.
- Stricter lint rules (const constructors and declarations, context use after `await`, subscriptions) and the 23 resulting const fixes. No behaviour change.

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
