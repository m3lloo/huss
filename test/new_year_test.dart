import 'dart:math' as math;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/theme/app_colors.dart';
import 'package:huss/core/theme/new_year.dart';
import 'package:huss/core/theme/theme_controller.dart';
import 'package:huss/features/home/new_year_card.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/new_year_models.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/open_app.dart';

final _before = DateTime(2026, 12, 25, 15), _after = DateTime(2027, 1, 1, 9);
final _summer = DateTime(2026, 6, 15, 12);

void main() {
  setUpAll(loadFonts);
  setUp(fakePhone);
  tearDown(() => NewYear.today = _summer);

  test('when it is, and which year is meant', () {
    for (final (d, on) in [
      (DateTime(2026, 12, 19, 23, 59), false),
      (DateTime(2026, 12, 20), true),
      (DateTime(2026, 12, 31, 23, 59), true),
      (DateTime(2027, 1, 1), true),
      (DateTime(2027, 1, 10, 23), true),
      (DateTime(2027, 1, 11), false),
      (_summer, false),
    ]) {
      expect(NewYear.season(d), on, reason: '$d');
    }
    expect(NewYear.greeting(_before), 'Happy New Year! 2027');
    expect(NewYear.greeting(_after), 'Happy New Year! 2027');
    expect(NewYear.greeting(DateTime(2027, 12, 24)), 'Happy New Year! 2028');
    expect(NewYear.nights(_before), 7);
    expect(NewYear.nights(DateTime(2026, 12, 31, 23)), 1);
    expect(NewYear.nights(_after), 0);
    expect(newYearLine(_before), '7 nights to go');
    expect(newYearLine(DateTime(2026, 12, 31)), 'Tonight at midnight');
    expect(NewYear.midnight(DateTime(2026, 12, 31, 22)), isTrue);
    expect(NewYear.midnight(DateTime(2027, 1, 1, 1, 59)), isTrue);
    expect(NewYear.midnight(DateTime(2027, 1, 1, 2)), isFalse);
    expect(NewYear.midnight(DateTime(2026, 12, 30, 23)), isFalse);
  });

  group('the app dresses up', () {
    Future<ThemeController> open(DateTime day) async {
      NewYear.today = day;
      final c = await ThemeController.load();
      await Future<void>.delayed(Duration.zero);
      return c;
    }

    test('once, and puts the old colour back on after it', () async {
      SharedPreferences.setMockInitialValues({'accent': 4});
      expect((await open(_summer)).accent, 4);
      expect((await open(_before)).accent, newYearAccent);
      expect((await open(_after)).accent, newYearAccent);
      expect((await open(DateTime(2027, 1, 12))).accent, 4);
      expect((await open(_summer)).accent, 4);
      // And again a year later.
      expect((await open(DateTime(2027, 12, 22))).accent, newYearAccent);
    });

    test('but leaves a colour alone that was chosen meanwhile', () async {
      SharedPreferences.setMockInitialValues({'accent': 4});
      (await open(_before)).setAccent(2);
      await Future<void>.delayed(Duration.zero);
      expect((await open(_before)).accent, 2);
      expect((await open(_after)).accent, 2);
      expect((await open(DateTime(2027, 2))).accent, 2);
    });

    test('and whoever picks the gold by hand keeps it', () async {
      SharedPreferences.setMockInitialValues({});
      (await open(_summer)).setAccent(newYearAccent);
      await Future<void>.delayed(Duration.zero);
      expect((await open(_before)).accent, newYearAccent);
      expect((await open(DateTime(2027, 3))).accent, newYearAccent);
    });

    test('in colours that can be read', () {
      for (final dark in [true, false]) {
        final p = AppPalette.of(dark: dark, accentIndex: newYearAccent);
        double contrast(Color a, Color b) {
          final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
          return x > y ? x / y : y / x;
        }

        for (final on in [p.background, p.surface, p.surfaceHigh]) {
          expect(contrast(p.text, on), greaterThan(7));
          expect(contrast(p.textMuted, on), greaterThan(4.5));
          expect(contrast(p.accent, on), greaterThan(4.4));
        }
      }
    });
  });

  test('Auld Lang Syne is heard often, but only now', () {
    NewYear.today = _before;
    for (var seed = 0; seed < 20; seed++) {
      final q = SongQueue(math.Random(seed));
      final heard = [for (var i = 0; i < 40; i++) (q..next()).current];
      expect(heard.first, SongQueue.newYear);
      for (final (i, s) in heard.indexed) {
        expect(s == SongQueue.newYear, i % 3 == 0, reason: '$i $s');
      }
    }
    NewYear.today = _summer;
    final q = SongQueue();
    for (var i = 0; i < 100; i++) {
      q.next();
      expect(q.current, isNot(SongQueue.newYear));
    }
  });

  group('home', () {
    for (final (name, size, text) in [
      ('small phone', const Size(320, 568), 1.0),
      ('small phone, large text', const Size(320, 568), 1.6),
      ('phone', const Size(393, 851), 1.0),
      ('phone, large text', const Size(393, 851), 1.6),
      ('phone landscape', const Size(851, 393), 1.0),
      ('short landscape phone', const Size(640, 320), 1.0),
      ('tablet', const Size(1024, 768), 1.3),
      ('landscape, large text', const Size(640, 360), 1.6),
      ('landscape, larger text', const Size(740, 360), 1.3),
    ]) {
      testWidgets('wishes a happy New Year on a $name', (tester) async {
        NewYear.today = _before;
        final dark = name.contains('large') || name == 'phone';
        await openApp(
          tester,
          '/home',
          size,
          text: text,
          dark: dark,
          accent: newYearAccent,
          online: true,
          // With the card that says where my partner is, too.
          before: (h) => h.bobbyIn('home'),
        );
        await wait(tester, .5);
        expect(tester.takeException(), isNull);
        expect(find.text('Happy New Year! 2027'), findsOneWidget);
        expect(find.text('7 nights to go'), findsOneWidget);
        await shot(tester, 'ny_home_$name');
        await tester.ensureVisible(find.byType(NewYearCard));
        await wait(tester, .3);
        await tester.tap(find.byType(NewYearCard));
        await wait(tester, 1.5);
        expect(tester.takeException(), isNull);
        expect(find.text('2027'), findsOneWidget);
        await shot(tester, 'ny_night_$name');
        final button = find.widgetWithText(FilledButton, 'Happy New Year!');
        await tester.ensureVisible(button);
        await wait(tester, .3);
        await tester.tap(button);
        await wait(tester, 1);
        expect(find.text('2027'), findsNothing);
      });
    }

    testWidgets('says nothing of it in summer', (tester) async {
      await openApp(tester, '/home', const Size(393, 851));
      expect(find.byType(NewYearCard), findsNothing);
    });

    testWidgets('celebrates by itself the first time in the new year', (
      tester,
    ) async {
      NewYear.today = _after;
      final h = await openApp(tester, '/home', const Size(393, 851));
      expect(find.text('2027'), findsOneWidget);
      expect(h.settings.seenScenes, contains('newYear:2027'));
      await tester.tap(find.widgetWithText(FilledButton, 'Happy New Year!'));
      await wait(tester, 1);
      expect(find.text('2027'), findsNothing);
      expect(find.text('May it be your best one yet'), findsOneWidget);
    });

    testWidgets('and it begins right there at midnight', (tester) async {
      NewYear.today = DateTime(2026, 12, 31, 23, 59);
      await openApp(tester, '/home', const Size(393, 851));
      expect(find.text('Tonight at midnight'), findsOneWidget);
      NewYear.today = DateTime(2027);
      await wait(tester, 61);
      expect(find.text('2027'), findsOneWidget);
    });

    testWidgets('who waits under the fireworks sees it begin there, once', (
      tester,
    ) async {
      NewYear.today = DateTime(2026, 12, 31, 23, 59);
      await openApp(tester, '/home', const Size(393, 851));
      await tester.tap(find.byType(NewYearCard));
      await wait(tester, 1);
      expect(find.text('2027'), findsOneWidget);
      NewYear.today = DateTime(2027);
      await wait(tester, 62);
      expect(find.text('2027'), findsOneWidget);
      expect(find.text('Tonight at midnight'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Happy New Year!'));
      await wait(tester, 2);
      expect(find.text('2027'), findsNothing);
    });

    testWidgets('also when HUSS was opened days before', (tester) async {
      NewYear.today = DateTime(2026, 12, 29, 20);
      await openApp(tester, '/home', const Size(393, 851));
      expect(find.text('3 nights to go'), findsOneWidget);
      // In the pocket until just before midnight.
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      NewYear.today = DateTime(2026, 12, 31, 23, 59);
      for (final s in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await wait(tester, .5);
      expect(find.text('Tonight at midnight'), findsOneWidget);
      NewYear.today = DateTime(2027);
      await wait(tester, 61);
      expect(find.text('2027'), findsOneWidget);
    });

    testWidgets('never on top of our little world, but right after it', (
      tester,
    ) async {
      NewYear.today = DateTime(2026, 12, 31, 23, 59);
      final h = await openApp(tester, '/home', const Size(393, 851));
      final router = GoRouter.of(tester.element(find.byType(NewYearCard)));
      unawaited(router.push('/together/u2'));
      await wait(tester, 1);
      NewYear.today = DateTime(2027);
      await wait(tester, 61);
      expect(find.text('2027'), findsNothing);
      expect(h.settings.seenScenes, isNot(contains('newYear:2027')));
      router.pop();
      await wait(tester, 7);
      expect(find.text('2027'), findsOneWidget);
    });
  });

  test('the signs are up only then, with the right year on them', () {
    for (final MapEntry(key: where, value: puts) in newYearPuts.entries) {
      final [place, room] = where.split('/');
      List<String> signs() => [
        for (final a in WorldScene(placeById(place)).areas)
          if (a.room.id == room)
            for (final s in a.fixed)
              if (s.id.startsWith('newyear')) s.id,
      ];
      NewYear.today = _summer;
      expect(signs(), isEmpty, reason: where);
      NewYear.today = _before;
      expect(signs(), [for (final p in puts) p.id], reason: where);
    }
    expect(newYearModel('newyeararch')!.signs.last.text, '2027');
    expect(newYearModel('newyeararch', 2030)!.signs.last.text, '2030');
    for (var y = 2026; y < 2046; y++) {
      expect(newYearModel('newyearlights', y), isNotNull);
    }
  });

  testWidgets('coming home in our little world', (tester) async {
    NewYear.today = _before;
    final h = await openApp(
      tester,
      '/together/u2/home',
      const Size(851, 393),
      online: true,
    );
    final s = screenOf(tester);
    expect(s.story.playing, isTrue);
    expect(s.story.beat!.title, 'Happy New Year! 2027');
    await shot(tester, 'ny_world_home');
    while (s.story.playing) {
      s.story.finish();
      await wait(tester, .3);
    }
    expect(h.settings.seenScenes, contains('newYear:2027:old'));
    await s.travelTo(tester, 'town');
    await wait(tester, 1);
    expect(tester.takeException(), isNull);
    await shot(tester, 'ny_world_town');
    s.standForTest(const Offset(-8.5, -4.8));
    await wait(tester, 2);
    await shot(tester, 'ny_world_arch');
    await s.travelTo(tester, 'fair');
    await wait(tester, 1);
    await shot(tester, 'ny_world_fair');
  });
}
