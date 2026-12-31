// "Our little world", used the way a person would.
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/repositories/film_music_repository.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/photobooth.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const wide = Size(851, 393);
const _home = '/together/u2/home';

WorldLife lifeOf(Huss h) => WorldLife.decode(h.space.live['life']?.data);

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  Future<void> rich(Huss h) async => h.space.space = const Space(coins: 200);

  testWidgets('offline: my partner is asleep in the bedroom', (tester) async {
    final h = await openApp(tester, _home, wide);
    expect(find.text('Bobby is asleep'), findsOneWidget);
    final s = screenOf(tester);
    expect(s.scene.level.id, bedroomLevel);
    final area = s.scene.areaAt(s.you.pos);
    expect(area.room.id, bedroomRoom);
    expect(worldOf(tester).actors[1].asleep, isTrue);
    await shot(tester, 'w_home');
    await tester.tap(find.bySemanticsLabel(RegExp('^Bobby is asleep')));
    await wait(tester, 7);
    await shot(tester, 'w_bedroom');
    // A kiss and the blanket both leave a note for when they wake up.
    expect(s.story.playing, isFalse);
    for (final (what, kind) in [
      ('Kiss their forehead', 'kissed'),
      ('Tuck them in', 'tucked'),
    ]) {
      await tester.tap(find.text('Bobby'));
      await wait(tester, 4);
      await shot(tester, 'w_sleeper_$kind');
      await tester.tap(find.text(what));
      await wait(tester, 6);
      while (s.story.playing) {
        s.story.tap();
        await wait(tester, .2);
      }
      await wait(tester, 2);
      expect(
        lifeOf(h).notes.map((n) => (n.by, n.kind)),
        contains(('u1', kind)),
      );
    }
    await shot(tester, 'w_tucked');
    expect(lifeOf(h).tuckedBy('u1'), isTrue);
    // Once is enough.
    await tester.tap(find.text('Bobby'));
    await wait(tester, 4);
    expect(find.text('Kiss their forehead'), findsOneWidget);
    expect(find.text('Tuck them in'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('waking up I read that my partner tucked me in, once', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) => h.space.setLive(
        '',
        'life',
        Life.leaveNote(
          const WorldLife(),
          todayKey(),
          'u2',
          'tucked',
          1,
        ).life.encode(),
      ),
    );
    final s = screenOf(tester);
    await wait(tester, 2);
    expect(s.story.playing, isTrue);
    await shot(tester, 'w_woke');
    for (var i = 0; i < 40 && s.story.playing; i++) {
      s.story.tap();
      await wait(tester, .2);
    }
    await wait(tester, 1);
    expect(lifeOf(h).notes, isEmpty);
    expect(s.story.playing, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('music my partner sent is one tap away, or later', (
    tester,
  ) async {
    const sent = SentMusic(
      by: 'u2',
      parts: 1,
      bytes: 40551241,
      sha: 'x',
      state: MusicState.ready,
    );
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) => h.music.begin('', 'moon', sent),
    );
    expect(
      find.text('Bobby sent you music for Jump Then Fall'),
      findsOneWidget,
    );
    await shot(tester, 'w_gift');
    // This phone cannot keep it: that is said, and the music stays there.
    await tester.tap(find.text('Get it (41 MB)'));
    await wait(tester, .5);
    expect(find.textContaining('cannot keep music'), findsOneWidget);
    expect(h.music.note, sent);
    await tester.tap(find.byTooltip('Not now'));
    await wait(tester, .3);
    expect(find.text('Get it (41 MB)'), findsNothing);
    // What I sent myself is nothing to tell me.
    await h.music.begin(
      '',
      'moon',
      const SentMusic(
        by: 'u1',
        parts: 1,
        bytes: 9,
        sha: 'y',
        state: MusicState.ready,
      ),
    );
    await wait(tester, .3);
    expect(find.textContaining('sent you music'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('online but elsewhere in the app: awake at home', (tester) async {
    await openApp(tester, _home, wide, online: true);
    expect(find.text('Bobby is in the living room'), findsOneWidget);
    expect(worldOf(tester).actors[1].asleep, isFalse);
  });

  testWidgets('a hug walks up to them, plays, and tells their phone', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      online: true,
      before: (h) => h.bobbyIn('home', at: const Offset(6.4, -5)),
    );
    expect(find.text('Bobby is here'), findsOneWidget);
    final far = worldOf(tester).camera.dist;
    await tester.tap(find.bySemanticsLabel('Together'));
    await wait(tester, .6);
    await tester.tap(find.bySemanticsLabel('Hug'));
    await wait(tester, 5);
    expect(h.space.live['room']!.data, contains('hug'));
    final w = worldOf(tester);
    expect((w.actors[0].pos - w.actors[1].pos).length, lessThan(1.6));
    expect(w.camera.dist, lessThan(far - 1));
    await shot(tester, 'w_hug');
    await wait(tester, 7);
    expect(worldOf(tester).camera.dist, closeTo(far, .4));
    await h.bobbyDoes({
      'k': 'kiss',
      'l': 'home',
      'mx': 5,
      'mz': -4,
      'px': 4,
      'pz': -4,
    });
    await wait(tester, .5);
    expect(find.textContaining('Bobby'), findsWidgets);
    await wait(tester, 8);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap to walk, the stick, the menu and decorating', (
    tester,
  ) async {
    final h = await openApp(tester, _home, wide, before: rich);
    final s = screenOf(tester);
    final from = s.me.pos;
    await tester.tapAt(const Offset(330, 230));
    await wait(tester, 3);
    expect((s.me.pos - from).distance, greaterThan(.4));
    final at = s.me.pos;
    final g = await tester.startGesture(const Offset(72, 320));
    await g.moveBy(const Offset(0, -40));
    await wait(tester, 1);
    await g.up();
    expect((s.me.pos - at).distance, greaterThan(.8));
    await tester.tap(find.bySemanticsLabel('Together'));
    await wait(tester, 1);
    await shot(tester, 'w_menu');
    await tester.tap(find.bySemanticsLabel('Close'));
    await wait(tester, .5);
    await tester.tap(find.bySemanticsLabel('Decorate'));
    await wait(tester, 1.5);
    await shot(tester, 'w_decorate');
    expect(tester.takeException(), isNull);
    expect(h.space.space.coins, greaterThanOrEqualTo(200));
  });

  testWidgets('every place opens, looks right and lets me back out', (
    tester,
  ) async {
    await openApp(tester, _home, wide, before: rich);
    final s = screenOf(tester);
    for (final l in places) {
      if (l.id != s.scene.level.id) {
        await s.travelTo(tester, l.id);
      }
      expect(s.scene.level.id, l.id);
      expect(tester.takeException(), isNull, reason: l.id);
      await wait(tester, 3.2);
      await shot(tester, 'w_at_${l.id}');
      // Use everything that opens no other screen.
      for (final (thing, use) in s.scene.uses.take(60)) {
        if (use.panel != null) continue;
        s.useForTest(thing, use);
        await wait(tester, .3);
        expect(tester.takeException(), isNull, reason: '${l.id} ${thing.key}');
        s.story.finish();
        await wait(tester, .1);
      }
    }
    await wait(tester, 3);
  });

  testWidgets('every counter opens its panel and closes again', (tester) async {
    await openApp(tester, _home, wide, before: rich);
    final s = screenOf(tester);
    final seen = <Object>{};
    for (final l in places) {
      if (l.id != s.scene.level.id) await s.travelTo(tester, l.id);
      for (final (thing, use) in s.scene.uses) {
        final p = use.panel;
        if (p == null || !seen.add(p)) continue;
        s.useForTest(thing, use);
        await wait(tester, 1);
        expect(tester.takeException(), isNull, reason: p.name);
        await shot(tester, 'w_panel_${p.name}');
        while (s.story.playing) {
          s.story.finish();
          await wait(tester, .3);
        }
        if (s.open) s.backForTest();
        await wait(tester, .6);
        expect(find.byType(WorldScreen), findsOneWidget, reason: p.name);
      }
    }
    // The photo booth and the fountain included: nothing is out of reach.
    expect(seen, {
      for (final u in usesOf.values)
        if (u.panel != null) u.panel,
    });
  });

  testWidgets('no ticket, no film; with one there is, to the end', (
    tester,
  ) async {
    final h = await openApp(tester, _home, wide, online: true, before: rich);
    final s = screenOf(tester);
    await s.travelTo(tester, 'mall2');
    var coins = h.space.space.coins;
    final booth = s.scene.uses.firstWhere((u) => u.$2.panel?.name == 'tickets');
    s.useForTest(booth.$1, booth.$2);
    await wait(tester, 1);
    final star = find.bySemanticsLabel(RegExp('^Tickets for The Last'));
    await tester.dragUntilVisible(
      star,
      find.byType(ListView).last,
      const Offset(0, -80),
    );
    await wait(tester, .4);
    await tester.tap(star);
    await wait(tester, .6);
    expect(lifeOf(h).ticket?.film, 'star');
    expect(h.space.space.coins, coins - ticketPrice);
    await s.travelTo(tester, 'cinema');
    final seat = s.scene.uses.firstWhere((u) => u.$2.panel?.name == 'cinema');
    s.useForTest(seat.$1, seat.$2);
    await wait(tester, 2);
    expect(find.byType(CinemaView), findsOneWidget);
    expect(lifeOf(h).ticket!.idle, isTrue);
    await shot(tester, 'w_film');
    // Another chapter, from the list.
    await tester.tap(find.bySemanticsLabel('Chapters').first);
    await wait(tester, .5);
    // Back closes the list and not the film.
    final part2 = films.firstWhere((f) => f.id == 'star').chapters[1];
    expect(find.text(part2.name), findsOneWidget);
    await tester.binding.handlePopRoute();
    await wait(tester, .5);
    expect(find.text(part2.name), findsNothing);
    expect(find.byType(CinemaView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Chapters').first);
    await wait(tester, .5);
    await shot(tester, 'w_chapters');
    final part = films.firstWhere((f) => f.id == 'star').chapters[2];
    await tester.tap(find.text(part.name));
    await wait(tester, .5);
    expect(lifeOf(h).ticket!.held, (part.at * 1000).round());
    expect(find.textContaining(part.name), findsOneWidget);
    await shot(tester, 'w_chapter');
    tester.widget<CinemaView>(find.byType(CinemaView)).onEnd();
    await wait(tester, 1);
    expect(find.byType(CinemaView), findsNothing);
    expect(lifeOf(h).films, contains('star'));
    expect(lifeOf(h).ticket, isNull);
    expect(films.length, greaterThan(4));
  });

  testWidgets('dinner at Hiromitsu, together at one table', (tester) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      online: true,
      before: (h) async {
        await rich(h);
        await h.bobbyIn('hiromitsu', at: const Offset(0, 4));
      },
    );
    final s = screenOf(tester);
    await s.travelTo(tester, 'hiromitsu');
    final till = s.scene.uses.firstWhere(
      (u) => u.$2.panel?.name == 'hiromitsu',
    );
    s.useForTest(till.$1, till.$2);
    await wait(tester, 1);
    await tester.tap(find.text('Sushi for two'));
    await wait(tester, .5);
    if (!s.story.playing) {
      await tester.tap(find.text('14').last);
      await wait(tester, .5);
    }
    // The chef comes round with it, puts it down and is thanked.
    for (var i = 0; i < 60 && !s.story.playing; i++) {
      await wait(tester, .5);
    }
    expect(s.story.playing, isTrue);
    expect(s.me.busy, isNotNull);
    expect(s.you.busy, isNotNull);
    expect(h.space.live['room']!.data, contains('sushi'));
    await shot(tester, 'w_dinner');
    while (s.story.playing) {
      s.story.finish();
      await wait(tester, .3);
    }
    await tester.tap(find.text('Eat together'));
    await wait(tester, 2);
    expect(h.space.live['room']!.data, contains('eat'));
    expect(find.text('Eat together'), findsNothing);
    await shot(tester, 'w_eating');
    // A plate later there is something to say about it.
    for (var i = 0; i < 60 && !s.story.playing; i++) {
      await wait(tester, .5);
    }
    expect(s.story.playing, isTrue);
    while (s.story.playing) {
      s.story.finish();
      await wait(tester, .3);
    }
    // Still at the table, until I get up.
    expect(s.me.busy, isNotNull);
    await tester.tap(find.text('Get up'));
    await wait(tester, 1);
    expect(s.me.busy, isNull);
    // And the other way round: Bobby pays.
    await h.bobbyDoes({'k': 'meal', 'd': 'ramen', 'l': 'hiromitsu', 't': 'x'});
    await wait(tester, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bobby asks to match and I say yes', (tester) async {
    final look = AvatarConfig.matchLooks.first;
    final h = await openApp(
      tester,
      _home,
      wide,
      before: (h) => h.space.editLive(
        '',
        'life',
        (_) => WorldLife(ask: MatchAsk('u2', look.name, 0)).encode(),
      ),
    );
    expect(find.textContaining('Bobby wants to match'), findsOneWidget);
    await shot(tester, 'w_ask');
    await tester.tap(find.text('Wear it'));
    await wait(tester, 1);
    expect(h.profiles.byUid('u1')!.avatar, look.half(1, mello.avatar));
    expect(lifeOf(h).ask, isNull);
  });

  testWidgets('the photo booth takes coins only with enough of them', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      _home,
      wide,
      online: true,
      before: (h) async {
        h.space.space = const Space(coins: 2);
        await h.bobbyIn('mall', at: Offset.zero);
      },
    );
    final s = screenOf(tester);
    final had = h.space.space.coins;
    await s.travelTo(tester, 'mall');
    final booth = s.scene.uses.firstWhere((u) => u.$2.panel?.name == 'booth');
    s.useForTest(booth.$1, booth.$2);
    await wait(tester, 1);
    final ok = await tester
        .widget<PhotoBooth>(find.byType(PhotoBooth))
        .onPay(
          const StripCard(
            at: 1,
            poses: ['Jump'],
            curtain: 'Sky',
            paper: 'Classic',
            a: AvatarConfig.defaults,
            b: AvatarConfig.defaults,
            names: 'Us',
          ),
        );
    await wait(tester, 1);
    expect(ok != null, had >= boothPrice);
    expect(h.space.space.coins, greaterThanOrEqualTo(0));
  });

  testWidgets('the first visit tells a story that can be skipped', (
    tester,
  ) async {
    final h = await openApp(tester, _home, wide, story: true);
    final s = screenOf(tester);
    expect(s.story.playing, isTrue);
    await shot(tester, 'w_story');
    await tester.tap(find.text('Skip'));
    await wait(tester, 1);
    expect(s.story.playing, isFalse);
    expect(h.settings.seenScenes, contains('welcome'));
  });

  testWidgets('home says when Bobby is in the world, and Join goes there', (
    tester,
  ) async {
    await openApp(
      tester,
      '/home',
      const Size(393, 851),
      online: true,
      before: (h) => h.bobbyIn('beach', at: const Offset(0, 2)),
    );
    expect(
      find.textContaining('Bobby is in your little world'),
      findsOneWidget,
    );
    await shot(tester, 'w_notice');
    tester.view.physicalSize = wide;
    await tester.tap(find.textContaining('Bobby is in your little world'));
    await wait(tester, 6);
    expect(screenOf(tester).scene.level.id, 'beach');
    expect(find.text('Bobby is here'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, text) in [
    ('tiny', const Size(280, 653), 1.0),
    ('small', const Size(320, 568), 1.6),
    ('short', const Size(640, 320), 1.0),
    ('large text', const Size(740, 360), 1.3),
    ('tablet', const Size(1280, 800), 1.3),
  ]) {
    testWidgets('all panels fit: $name', (tester) async {
      await openApp(tester, _home, size, text: text, before: rich);
      final s = screenOf(tester);
      final seen = <Object>{};
      for (final l in places) {
        if (l.id != s.scene.level.id) await s.travelTo(tester, l.id);
        for (final (thing, use) in s.scene.uses) {
          final p = use.panel;
          if (p == null || !seen.add(p)) continue;
          s.useForTest(thing, use);
          await wait(tester, .6);
          expect(tester.takeException(), isNull, reason: p.name);
          s.story.finish();
          await wait(tester, .2);
          if (s.open) s.backForTest();
          await wait(tester, .4);
        }
      }
      for (final label in ['Map', RegExp('^Today')]) {
        await tester.tap(find.bySemanticsLabel(label));
        await wait(tester, .6);
        expect(tester.takeException(), isNull, reason: '$label');
        await shot(
          tester,
          'w_${name.replaceAll(' ', '_')}_${label is String ? 'map' : 'tasks'}',
        );
        if (s.open) s.backForTest();
        await wait(tester, .4);
      }
    });
  }
}
