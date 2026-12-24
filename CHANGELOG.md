# Changelog

Versions follow `MAJOR.MINOR.PATCH+BUILD` in `pubspec.yaml`. Bump the build number
(`+N`) on every build you install, and the version when features change.

## 1.3.0+9 - Our little world

Before anyone uses this version: publish `firestore.rules` and `firestore.indexes.json`, then redeploy `push_worker`.

- "Our little home" is now **Our little world**: a two-floor house (living room, kitchen, dining room, bedroom, bathroom, computer room, laundry and garden; upstairs a library, music, art and gym rooms, a lounge, a guest room and a terrace) and a town around it, with walls that move out of the way of the camera.
- Places: Main Street, Sunny Cafe, the Japanese restaurant Hiromitsu, the HUSS Mall on two floors with a cinema inside, Sunset Beach (a pier, a lighthouse, a boardwalk with huts and swings, boats, gulls and a sun that goes down over the water) and the Starlight Fair with a giant wheel of twelve cabins, over 20 blocks high. A map shows all ten and where you both are.
- If your partner is offline they are asleep in the bedroom. You can tuck them in, and they read about it later.
- Cinema: tickets for two cost 12 coins, at the booth or from your seat. Four animated films star your own characters, with music: a thriller (The Last Star), a drama (Something for the Sea) and a horror (Bolt, mild scares, no gore) of about 11 minutes each, every one with a twist, and a 47 minute love story told as a poem (Jump Then Fall, part one). Both phones see the same showing, so both need the same app version. The love story can also play with a sound file from your own phone (Use my own music, at the ticket booth), and you can send that file to your partner's phone with one tap. Only the two of you can open it, and it is removed from the server as soon as it arrives.
- The films are played with feeling: faces laugh, cry, blush and worry, people look at whoever speaks, hold hands on a walk, comfort each other, and a hug is a real hug, now and then with a lift and a spin.
- The places in the films are full: rooms with walls, windows, furniture and lamps, streets with roads, cars and a skyline, gardens, islands, space with planets, clouds, birds and smoke that move. The next scene is made ready while the last one plays, so cuts do not stutter.
- Lines in the films show who speaks with a colon, and Jump Then Fall only plays while both of you are in the cinema. If one drops out it waits for them. Both need "Show when I am online" for that. The other films also play for one.
- Photobooth: 6 coins, eleven poses, and a strip you can save to your phone or share.
- 14 matching outfits for two, in the boutique and under Match in the character builder. Your partner is asked to wear the other half.
- Grocery, cooking (9 recipes), menus, arcade, claw machine, balloon stall, wishing fountain, three small jobs a day, and levels.
- Scenes with dialogue: arrivals, meals together, townspeople with their own stories. All can be skipped.
- Home and Our space say when your partner is in the world, with a Join button.
- Your furniture is kept, and can now go in any room of the house.
- Music: twelve songs take turns instead of one going round, and the mute button is remembered. Places have their own: a bossa in the cafe, strings at Hiromitsu, a fairground organ at the fair, waves at the beach, rain on the window at home at night.
- HUSSes that came in while the app was closed play once and are counted in one dialog ("Mia HUSSed you 50x!"), instead of a sound and a banner for each.
- Decorations everywhere: curtains, pictures, clocks, shelves, plants and lamps in the house, flower beds, a gazebo, a heart, ducks and string lights in the park, torches on the beach, and more in every shop.
- The fairy lights and the flags hang from hooks on the wall. They used to float in front of it as a straight bar, past corners and across doorways.
- The camera turns all the way round outdoors too. Buildings and trees that stand in the way fade out, and you come out of a door walking away from it, not back in.
- Sitting or lying side by side (wheel, sofa, beds, benches, swings, bath) no longer puts your arms through each other.
- The small jobs of the day change at the same moment for both of you, at midnight UTC, as streaks do.
- Fixed: location sharing and online status no longer carry over to the next account on the same phone, notifications work again after signing out while offline, and a wrong clock on one phone no longer puts the two of you out of step.
- Fixed: many HUSSes at once used up every audio player of the phone, which stopped the sounds and the music.
- Fixed: games no longer pay twice when both play at the same moment, two people can edit a date or decorate at the same time, Sync Tap no longer starts for one person alone, and strokes drawn quickly are all kept.
- Fixed: the big button on Home could stay on the person picked before, scanning a code from the top of People did nothing, and saved map places were shown to the next account on the phone.
- Fixed: a cut-off dinner, film or prize go in the world, sofas moved from under somebody, and hugging someone who had just left.
- Fixed: distances under a kilometre on the map were ten times too small, sharing turned on just before leaving HUSS could stay visible for a while, and turning off the exact spot works at once.
- Fixed: a note belongs to the person it was written for, typing in a full text field no longer eats its last letter, a pin on the People tab shows straight away, a QR code seen while offline is read again later, and dialogs fit phones on their side.
- Fixed: a drawing or a sofa no longer jumps back for a moment after it was saved, Undo in Draw Together takes away the last line, and coins are paid when a game is closed right after winning.
- Quiet hours now also silence reactions and requests.
- Fixed: streaks count days when both of you sent a HUSS, the same on both phones. Rules are stricter about coins and scores. Crash reports help find problems.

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
