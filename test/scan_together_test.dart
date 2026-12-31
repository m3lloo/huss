// Found in the scan of 2026-12-31 in the shared space and its games, and never
// again.
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/daily_questions.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/moments.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/date_calendar_screen.dart';
import 'package:huss/features/together/date_detail_screen.dart';
import 'package:huss/features/together/games/roulette_screen.dart';
import 'package:huss/features/together/photo_strips_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fake_moments.dart';
import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

const _size = Size(400, 860);

/// What it says when the server is asked is only answered when a test wants it.
class _Slow extends FakeSpaceRepository {
  Completer<void>? answer;
  int unready = 0;
  bool datesComing = false;

  Future<void> _wait() async => answer?.future;

  @override
  Future<int> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  }) async {
    await _wait();
    return 1;
  }

  @override
  Future<void> syncUnready(
    String pairId, {
    required String myUid,
    required int round,
  }) async => unready++;

  @override
  Future<void> deleteDate(String pairId, String day) async {
    await _wait();
    return super.deleteDate(pairId, day);
  }

  @override
  Future<void> editLife(
    String pairId,
    ({String text, int coins}) Function(String? current, int coins) change,
  ) async {
    await _wait();
    return super.editLife(pairId, change);
  }

  @override
  Stream<List<DatePlan>> watchDates(String pairId) => datesComing
      ? const Stream<List<DatePlan>>.empty().asBroadcastStream()
      : super.watchDates(pairId);
}

void _leave(WidgetTester tester) {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void _comeBack(WidgetTester tester) {
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
}

void main() {
  setUpAll(loadFonts);

  /// The app is asleep until the next day.
  Future<void> sleep(WidgetTester tester) async {
    addTearDown(() => SharedClock.skew = Duration.zero);
    _leave(tester);
    SharedClock.skew = const Duration(days: 1);
    _comeBack(tester);
    await wait(tester, .5);
  }

  testWidgets("yesterday's answer does not go out under today's question", (
    tester,
  ) async {
    await openApp(tester, '/together/u2/daily', _size);
    await tester.enterText(find.byType(TextField), 'About yesterday');
    // The same day: it stays.
    _leave(tester);
    _comeBack(tester);
    await wait(tester, .5);
    expect(find.text('About yesterday'), findsOneWidget);
    await sleep(tester);
    expect(
      find.text(dailyQuestionFor(dailyDayKey(SharedClock.now()))),
      findsOneWidget,
    );
    expect(find.text('About yesterday'), findsNothing);
  });

  group('a new day in what stayed open', () {
    Future<FakeMomentsRepository> soon() async {
      final now = DateTime.now();
      final repo = FakeMomentsRepository();
      await repo.saveCountdown(
        'u1_u2',
        Countdown(
          id: '',
          title: 'One year',
          day: DatePlan.dayKey(DateTime(now.year, now.month, now.day + 1)),
        ),
        myUid: 'u1',
      );
      return repo;
    }

    testWidgets('the calendar counts down to today', (tester) async {
      await openApp(tester, '/together/u2/dates', _size, moments: await soon());
      DateTime ringed() =>
          tester.widget<MonthGrid>(find.byType(MonthGrid)).today;
      final before = ringed();
      expect(find.text('Tomorrow'), findsOneWidget);
      await sleep(tester);
      expect(find.text('Tomorrow'), findsNothing);
      expect(find.text('Today!'), findsOneWidget);
      expect(ringed().difference(before).inHours, inInclusiveRange(23, 25));
    });

    testWidgets('and so does the page of you two', (tester) async {
      await openApp(
        tester,
        '/together/u2',
        const Size(400, 1600),
        moments: await soon(),
      );
      expect(find.text('One year: Tomorrow'), findsOneWidget);
      await sleep(tester);
      expect(find.text('One year: Today!'), findsOneWidget);
    });
  });

  testWidgets('who left Sync Tap is not ready when the server is slow', (
    tester,
  ) async {
    final space = _Slow()..answer = Completer();
    await openApp(tester, '/together/u2/sync', _size, space: space);
    await tester.tap(find.text("I'm ready"));
    await tester.pump();
    _leave(tester);
    space.answer!.complete();
    await wait(tester, .3);
    expect(space.unready, 1);
    _comeBack(tester);
    await wait(tester, .3);
    // And ready again when they want.
    await tester.tap(find.text("I'm ready"));
    await wait(tester, .3);
    expect(find.text('Waiting for Bobby...'), findsOneWidget);
    expect(space.unready, 1);
  });

  testWidgets('spinning the roulette does not lose what was just given', (
    tester,
  ) async {
    final h = await openApp(tester, '/together/u2/roulette', _size);
    // The last word in our little world, from before this screen was opened.
    h.space.live['room'] = LiveDoc(
      v: 1,
      data: jsonEncode({
        'k': 'give',
        'd': 'churro',
        'by': 'u2',
        'n': 20,
        'gifts': [
          ['u1', 10, 'lemonade'],
        ],
      }),
    );
    await tester.tap(find.text('Spin'));
    await wait(tester, 5);
    Map<String, dynamic> room() =>
        jsonDecode(h.space.live['room']!.data) as Map<String, dynamic>;
    final both = [
      ['u1', 10, 'lemonade'],
      ['u2', 20, 'churro'],
    ];
    expect(room()['k'], 'spin');
    expect(room()['gifts'], both);
    // Nor does the next one.
    await tester.tap(find.text('Spin again'));
    await wait(tester, 5);
    expect(room()['gifts'], both);
  });

  testWidgets('leaving a date that is being deleted goes back one page', (
    tester,
  ) async {
    final space = _Slow();
    // From the page of you two, so that there is a page further back to lose.
    await openApp(tester, '/together/u2', _size, space: space);
    await tester.scrollUntilVisible(find.text('Date calendar'), 200);
    await tester.tap(find.text('Date calendar'));
    await wait(tester, 1);
    await tester.tap(find.text('Plan a date'));
    await wait(tester, 1);
    space.answer = Completer();
    await tester.tap(find.byTooltip('Delete date'));
    await wait(tester, .5);
    await tester.tap(find.text('Delete'));
    await wait(tester, .5);
    expect(find.byType(DateDetailScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pump();
    space.answer!.complete();
    await wait(tester, 1.5);
    expect(find.byType(DateDetailScreen), findsNothing);
    expect(find.byType(DateCalendarScreen), findsOneWidget);
  });

  testWidgets('closing a strip that is being deleted keeps the page', (
    tester,
  ) async {
    const strip = StripCard(
      at: 1767225600000,
      poses: ['Peace', 'Peace', 'Peace', 'Peace'],
      curtain: 'Sky',
      paper: 'Classic',
      a: AvatarConfig.defaults,
      b: AvatarConfig.defaults,
      names: 'Mello & Bobby',
    );
    final space = _Slow();
    space.live['life'] = LiveDoc(
      v: 1,
      data: Life.photos(
        WorldLife.decode(null),
        todayKey(),
        99,
        strip,
      ).life.encode(),
    );
    await openApp(tester, '/together/u2', _size, space: space);
    await tester.scrollUntilVisible(find.text('Photo strips'), 200);
    await tester.tap(find.text('Photo strips'));
    await wait(tester, 1);
    await tester.tap(find.byKey(const ValueKey(1767225600000)));
    await wait(tester, .5);
    await tester.tap(find.text('Delete'));
    await wait(tester, .2);
    space.answer = Completer();
    await tester.tap(find.text('Yes, delete'));
    await tester.pump();
    await tester.tap(find.text('Close'));
    await tester.pump();
    space.answer!.complete();
    await wait(tester, 1);
    expect(find.text('Close'), findsNothing);
    expect(find.byType(PhotoStripsScreen), findsOneWidget);
  });

  testWidgets('the photo wall is not empty while it is still coming', (
    tester,
  ) async {
    final space = _Slow()..datesComing = true;
    await openApp(tester, '/together/u2/photos', _size, space: space);
    expect(find.text('Photo wall'), findsOneWidget);
    expect(find.text('No photos yet'), findsNothing);
  });

  testWidgets('a character that was tapped waves once', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: IdleBlockyCharacter(interactive: true)),
      ),
    );
    double arms() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<BlockyCharacterPainter>()
        .single
        .arms;
    Future<double> highest(int tenths) async {
      var most = 0.0;
      for (var i = 0; i < tenths; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (arms() > most) most = arms();
      }
      return most;
    }

    await highest(10);
    await tester.tap(find.byType(IdleBlockyCharacter));
    expect(await highest(20), greaterThan(.5));
    expect(await highest(500), 0);
    // Just before it goes round again: the wave is still a whole one.
    await highest(362);
    await tester.tap(find.byType(IdleBlockyCharacter));
    await highest(5);
    expect(await highest(5), greaterThan(.5));
  });

  test('tomorrow is the next date, also when the clocks change', () {
    for (var d = DateTime(2026, 1, 1, 0, 30); d.year < 2029; d = dayAfter(d)) {
      for (final hour in [0, 12, 23]) {
        final next = dayAfter(DateTime(d.year, d.month, d.day, hour, 30));
        expect(
          DateTime.utc(
            next.year,
            next.month,
            next.day,
          ).difference(DateTime.utc(d.year, d.month, d.day)).inDays,
          1,
        );
      }
    }
  });

  test('snow stays on what reaches past the camera', () async {
    // Looking along a roof just below, that may go on behind.
    Future<int> colour(double from) async {
      final batch = SolidBatch(
        const SolidCamera(
          eye: V3(0, 2, 0),
          right: V3(1, 0, 0),
          up: V3(0, 1, 0),
          forward: V3(0, 0, 1),
          focal: 100,
          center: Offset(50, 50),
        ),
        light: const V3(0, 1, 0),
      )..snow = 1;
      batch.still(
        Poly.from(
          [
            V3(-1, 1, from),
            V3(1, 1, from),
            const V3(1, 1, 9),
            const V3(-1, 1, 9),
          ],
          const V3(0, 0, 5),
          const Color(0xFF203040),
        )!,
      );
      final rec = ui.PictureRecorder();
      batch.flush(Canvas(rec));
      final image = await rec.endRecording().toImage(100, 100);
      final data = (await image.toByteData())!;
      return data.getUint32((75 * 100 + 50) * 4);
    }

    final ahead = await colour(1);
    expect(ahead >>> 24, greaterThan(200), reason: 'white');
    expect(await colour(-5), ahead);
  });
}
