import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/theme/new_year.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/weather.dart';
import 'package:huss/features/together/world/world_painter.dart';

import 'fakes/open_app.dart';

const _wide = Size(851, 393);

void main() {
  testWidgets('it never snows on what stands or hangs indoors', (tester) async {
    Weather.always = Weather.snowyNight;
    await openApp(tester, '/together/u2/home', const Size(844, 390));
    final s = screenOf(tester);
    for (final level in ['home', 'town']) {
      if (level != 'home') await s.travelTo(tester, level);
      final w = worldOf(tester);
      for (final a in s.scene.areas) {
        final out = a.room.ground.index >= Ground.grass.index;
        expect(w.snowOn(a), out ? greaterThan(0) : 0, reason: a.room.name);
      }
    }
    // Whatever is drawn asks for the area it is in, also on a wall.
    final code = File('lib/features/together/world/world_painter.dart')
        .readAsStringSync();
    for (final m in RegExp(r'batch\.snow = ([^;]+);').allMatches(code)) {
      expect(m[1], anyOf('was', '0', startsWith('snowOn(')));
    }
  });

  test('the same on both phones, also in two different time zones', () {
    // Around the first and the last day of the season above all.
    for (final day in [DateTime.utc(2026, 12, 19), DateTime.utc(2027, 1, 10)]) {
      for (var i = 0; i < 4 * 24 * 3; i++) {
        final here = day.add(Duration(minutes: 15 * i)).toLocal();
        if (NewYear.midnight(here) || NewYear.midnight(here.toUtc())) continue;
        expect(Weather.at('a_b', here), Weather.at('a_b', here.toUtc()));
      }
    }
  });

  setUpAll(loadFonts);
  setUp(fakePhone);
  tearDown(() => Weather.always = Weather.sunny);

  group('which one it is', () {
    setUp(() => Weather.always = null);
    final june = DateTime(2026, 6, 1, 0, 7);
    List<Weather> run(String pair, DateTime from, int n) => [
      for (var i = 0; i < n; i++) Weather.at(pair, from.add(Weather.slot * i)),
    ];

    test('is the same on both phones, and for a while', () {
      final now = DateTime.fromMillisecondsSinceEpoch(
        Weather.slot.inMilliseconds * 1980000,
      );
      final w = Weather.at('a_b', now);
      for (final s in [1, 60, 500, 899]) {
        expect(Weather.at('a_b', now.add(Duration(seconds: s))), w);
      }
      expect(run('a_b', june, 100), run('a_b', june, 100));
      expect(run('a_b', june, 100), isNot(run('a_c', june, 100)));
    });

    test('never twice in a row, and every kind within two rounds', () {
      for (final from in [june, DateTime(2026, 12, 21)]) {
        for (final pair in [
          'a_b',
          'x_y',
          for (var i = 0; i < 40; i++) 'u${i}_v',
        ]) {
          final all = run(pair, from, 700);
          for (var i = 1; i < all.length; i++) {
            expect(all[i], isNot(all[i - 1]), reason: '$pair $from $i');
          }
          for (var i = 0; i + 42 < all.length; i += 42) {
            final seen = all.sublist(i, i + 42).toSet();
            final season = NewYear.season(from);
            expect(
              seen,
              containsAll([
                for (final w in Weather.values)
                  if (season || w != Weather.fireworks) w,
              ]),
            );
          }
          if (from == june) expect(all, isNot(contains(Weather.fireworks)));
        }
      }
    });

    test('fireworks at the stroke of midnight, whatever else was planned', () {
      for (var m = 0; m < 240; m += 7) {
        final at = DateTime(2026, 12, 31, 22).add(Duration(minutes: m));
        expect(Weather.at('a_b', at), Weather.fireworks);
      }
    });
  });

  test('every kind can be drawn everywhere, calm and wild', () {
    const size = Size(640, 300);
    for (final level in places) {
      final scene = WorldScene(level), p = level.start;
      for (final w in Weather.values) {
        for (final calm in [false, true]) {
          final rec = ui.PictureRecorder();
          WorldPainter(
            scene: scene,
            camera: RoomCamera(
              yaw: calm ? 2.6 : .2,
              pitch: level.pitch,
              dist: level.distance,
              target: V3(p.dx, 1.3, p.dy),
            ),
            focus: p,
            time: 1234.5 + w.index * 3.1,
            actors: [
              Actor(config: AvatarConfig.defaults, pos: V3(p.dx, 0, p.dy)),
            ],
            weather: w,
            calm: calm,
            accent: const Color(0xFFFF8FC8),
            dark: w.sky.night || level.dim,
          ).paint(ui.Canvas(rec), size);
          rec.endRecording().dispose();
        }
      }
    }
  });

  testWidgets(
    'it changes while we are there, but not in the middle of a talk',
    (tester) async {
      await openApp(tester, '/together/u2/home', _wide, online: true);
      final s = screenOf(tester);
      await s.travelTo(tester, 'town');
      expect(worldOf(tester).weather, Weather.sunny);
      expect(worldOf(tester).dark, isFalse);
      Weather.always = Weather.snowyNight;
      await wait(tester, 4);
      expect(worldOf(tester).weather, Weather.snowyNight);
      expect(worldOf(tester).dark, isTrue);
      expect(find.textContaining('Snowy night'), findsOneWidget);
      // Somebody is talking now.
      final (area, who) = [
        for (final a in s.scene.areas)
          for (final e in a.room.people)
            if (e.id == 'ice') (a, e),
      ].first;
      s.standForTest(area.rect.center + Offset(who.x, who.z + 2));
      await wait(tester, .5);
      await tester.tap(find.textContaining('Talk to'));
      await wait(tester, .5);
      expect(s.story.playing, isTrue);
      Weather.always = Weather.rainy;
      await wait(tester, 4);
      expect(worldOf(tester).weather, Weather.snowyNight);
      while (s.story.playing) {
        s.story.finish();
        await wait(tester, .3);
      }
      await wait(tester, 5);
      expect(worldOf(tester).weather, Weather.rainy);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('in the rain there is an umbrella, and one for two', (
    tester,
  ) async {
    Weather.always = Weather.rainy;
    final h = await openApp(tester, '/together/u2/home', _wide, online: true);
    final s = screenOf(tester);
    await s.travelTo(tester, 'town');
    // Out of the rain nobody needs one.
    final at = s.me.pos;
    await h.bobbyIn('town', at: at + const Offset(6, 1.5));
    await wait(tester, 2);
    expect(s.me.umbrella, isNotNull);
    expect(s.you.umbrella, isNotNull);
    await h.bobbyIn('town', at: at + const Offset(1.2, 0));
    await wait(tester, 4);
    expect(
      [s.me.umbrella, s.you.umbrella].where((u) => u != null),
      hasLength(1),
    );
    await shot(tester, 'umbrella_two');
    // With both hands full there is no hand left for one.
    s.me.hands
      ..take('churros')
      ..take('churros');
    s.you.hands
      ..take('churros')
      ..take('churros');
    await wait(tester, 2);
    expect(s.me.umbrella ?? s.you.umbrella, isNull);
    await s.travelTo(tester, 'cafe');
    s.me.hands
      ..drop(0)
      ..drop(1);
    await wait(tester, 2);
    expect(s.me.umbrella, isNull);
    expect(tester.takeException(), isNull);
    expect(SharedClock.skew, Duration.zero);
  });
}
