import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/core/utils/text_limit.dart';
import 'package:huss/domain/daily_questions.dart';
import 'package:huss/features/together/games/solo/solo_games.dart';
import 'package:huss/features/together/games/solo/solo_shell.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

// Found in the scan of 2026-12-29, and never again.
void main() {
  setUpAll(loadFonts);

  test('a slow connection does not put the shared clock back', () {
    final before = DateTime.utc(2027),
        after = before.add(const Duration(seconds: 2));
    // The server is an hour ahead and wrote it down half way.
    final server = before.add(const Duration(hours: 1, seconds: 1));
    expect(
      SharedClock.measured(server, before: before, after: after),
      const Duration(hours: 1),
    );
    // Asleep in between: that says nothing.
    expect(
      SharedClock.measured(
        server,
        before: before,
        after: before.add(const Duration(minutes: 5)),
      ),
      isNull,
    );
  });

  test('an emoji in a name is never cut in two', () {
    const text = 'Hi \u{1F600}!';
    for (var n = 0; n < 9; n++) {
      final at = wholeCut(text, n);
      expect(text.substring(0, at).runes.any((r) => r >> 11 == 0x1B), isFalse);
      expect(text.substring(at).runes.any((r) => r >> 11 == 0x1B), isFalse);
    }
    expect(wholeCut(text, 99), text.length);
  });

  Future<List<int>> play(
    WidgetTester tester,
    Widget Function(SoloRun run) game,
  ) async {
    final ended = <int>[];
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: game(SoloRun(ended.add)))),
    );
    await tester.pump(const Duration(seconds: 1));
    return ended;
  }

  for (final (name, make) in [
    ('Heart Catch', (SoloRun r) => HeartCatchGame(run: r) as Widget),
    ('Pop Hearts', (SoloRun r) => PopHeartsGame(run: r) as Widget),
  ]) {
    testWidgets('$name waits while you are in another app', (tester) async {
      final ended = await play(tester, make);
      await tester.pump(const Duration(minutes: 5));
      await tester.pump(const Duration(seconds: 1));
      expect(ended, isEmpty);
      // And it still ends.
      for (var i = 0; i < 1000; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(ended, hasLength(1));
    });
  }

  testWidgets('2048 takes a swipe anywhere, as it says', (tester) async {
    await play(tester, (r) => Love2048Game(run: r));
    Set<Offset> tiles() => {
      for (final e in find.byType(AnimatedPositioned).evaluate())
        Offset(
          (e.widget as AnimatedPositioned).left!,
          (e.widget as AnimatedPositioned).top!,
        ),
    };
    final was = tiles();
    for (final way in const [Offset(0, 90), Offset(90, 0)]) {
      await tester.fling(find.text('Swipe anywhere'), way, 900);
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(tiles(), isNot(was));
  });

  testWidgets('a new day has a new question, also when it stayed open', (
    tester,
  ) async {
    addTearDown(() => SharedClock.skew = Duration.zero);
    await openApp(tester, '/together/u2/daily', const Size(400, 860));
    final today = dailyQuestionFor(dailyDayKey(DateTime.now()));
    expect(find.text(today), findsOneWidget);
    SharedClock.skew = const Duration(days: 1);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await wait(tester, .5);
    expect(find.text(today), findsNothing);
    expect(
      find.text(dailyQuestionFor(dailyDayKey(SharedClock.now()))),
      findsOneWidget,
    );
  });
}
