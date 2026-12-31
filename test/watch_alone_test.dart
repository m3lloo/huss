// Every film can be watched alone, except Jump Then Fall. The other one can
// still sit down and join, and it stops when whoever began it is gone.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _wide = Size(851, 393);
const _day = '2026-12-31';

WorldLife _lifeOf(Huss h) => WorldLife.decode(h.space.live['life']?.data);

/// In a seat of the cinema, with tickets for [film]. Bobby is not in the world,
/// unless he comes later.
Future<(Huss, WorldScreenState)> _seated(
  WidgetTester tester,
  String film, {
  bool shown = true,
  Size size = _wide,
  double text = 1,
}) async {
  addTearDown(() => SharedClock.skew = Duration.zero);
  final h = await openApp(
    tester,
    '/together/u2/home',
    size,
    text: text,
    online: true,
    before: (h) async {
      h.space.space = const Space(coins: 200);
      await h.space.setLive(
        '',
        'life',
        WorldLife(ticket: Ticket(film)).encode(),
      );
    },
  );
  if (!shown) h.settings.setShowOnline(false);
  final s = screenOf(tester);
  await s.travelTo(tester, 'cinema');
  _sit(s);
  await wait(tester, 1.5);
  return (h, s);
}

void _sit(WorldScreenState s) => s.useForTest(
  s.scene.uses.firstWhere((u) => u.$1.id == 'cineseat').$1,
  usesOf['cineseat']!,
);

/// The film goes by the real clock, which hardly moves in a test.
Future<void> _pass(WidgetTester tester, int seconds) async {
  SharedClock.skew += Duration(seconds: seconds);
  await wait(tester, .3);
}

/// Bobby takes the last seat of the cinema, or gets up.
Future<void> _bobby(Huss h, WorldScreenState s, {required bool sits}) {
  final seat = s.scene.uses.lastWhere((u) => u.$1.id == 'cineseat').$1;
  return h.bobbyIn(
    'cinema',
    at: Offset(seat.pos.x, seat.pos.z),
    doing: sits ? '${seat.key}|0' : '',
  );
}

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  test('only Jump Then Fall takes the two of you', () {
    expect(
      [
        for (final f in films)
          if (f.forTwo) f.name,
      ],
      ['Jump Then Fall'],
    );
  });

  group('the ticket', () {
    WorldLife alone({int held = 0, String by = 'u1'}) => Life.watchAlone(
      WorldLife(
        ticket: held == 0
            ? const Ticket('star')
            : Ticket('star', start: 1, held: held),
      ),
      _day,
      'star',
      by,
      1000000,
    ).life;

    test('begins after the countdown, or goes on where it stood', () {
      final t = alone().ticket!, on = alone(held: 90000).ticket!;
      final go = 1000000 + Life.countdown.inMilliseconds;
      expect(
        (t.idle, t.alone, t.at(go), t.at(go + 5000)),
        (false, 'u1', 0, 5000),
      );
      expect((on.idle, on.at(go)), (false, 90000));
    });

    test('is remembered, and a ticket of before can still be read', () {
      expect(WorldLife.decode(alone().encode()).ticket!.alone, 'u1');
      const old = WorldLife(ticket: Ticket('star', start: 5));
      expect(old.encode(), isNot(contains('solo')));
      expect(WorldLife.decode(old.encode()).ticket!.alone, isNull);
    });

    test('stays alone when a phone with 1.5.0 saves something', () {
      // That one writes the ticket with only what it knows, and what it does not
      // know beside it as it was.
      Map<String, dynamic> older(WorldLife w) {
        final m = jsonDecode(w.encode()) as Map<String, dynamic>;
        (m['ticket'] as Map).removeWhere(
          (k, _) => !const {'f', 's', 'h', 'g', 'r', 'b'}.contains(k),
        );
        return m;
      }

      final m = older(alone());
      expect(WorldLife.decode(jsonEncode(m)).ticket!.alone, 'u1');
      // It stopped the film, or began it for two: no longer alone.
      (m['ticket'] as Map)['h'] = 7000;
      expect(WorldLife.decode(jsonEncode(m)).ticket!.alone, isNull);
      m['ticket'] = {'f': 'star', 's': 5};
      final w = WorldLife.decode(jsonEncode(m));
      expect(w.ticket!.alone, isNull);
      expect(w.encode(), isNot(contains('solo')));
    });

    test('is still mine in another chapter', () {
      final w = Life.skipTo(alone(), _day, 'star', 60000, 1100000).life;
      expect((w.ticket!.idle, w.ticket!.alone), (false, 'u1'));
    });

    test('stops when I am gone, not when the other one is', () {
      final theirs = Life.holdFilm(alone(), _day, 'star', 7000, gone: 'u2');
      expect(
        (theirs.life.ticket!.idle, theirs.life.ticket!.alone),
        (false, 'u1'),
      );
      final mine = Life.holdFilm(alone(), _day, 'star', 7000, gone: 'u1');
      expect((mine.life.ticket!.held, mine.life.ticket!.alone), (7000, null));
    });

    test('both want to at once: the first one counts', () {
      final w = Life.watchAlone(alone(), _day, 'star', 'u2', 1000500).life;
      expect(w.ticket!.alone, 'u1');
      expect(w.ticket!.go, alone().ticket!.go);
    });
  });

  testWidgets('alone from the beginning to the end, with a break', (
    tester,
  ) async {
    final (h, s) = await _seated(tester, 'star');
    Ticket ticket() => _lifeOf(h).ticket!;
    await shot(tester, 'w_alone');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    expect(find.text('Here we go!'), findsOneWidget);
    expect(find.text('Both ready!'), findsNothing);
    await _pass(tester, 5);
    expect(find.text('Here we go!'), findsNothing);
    await _pass(tester, 60);
    // Far longer than a film for two waits.
    await wait(tester, 20);
    expect((ticket().idle, ticket().alone), (false, 'u1'));
    expect(find.text('Bobby left'), findsNothing);

    s.backForTest();
    await wait(tester, 1);
    expect(find.byType(CinemaView), findsNothing);
    final stood = ticket().held!;
    expect(stood, greaterThanOrEqualTo(60000));
    await _pass(tester, 500);
    _sit(s);
    await wait(tester, 1.5);
    await tester.tap(find.text('Go on alone'));
    await wait(tester, .5);
    await _pass(tester, 5);
    expect(ticket().at(SharedClock.ms), inInclusiveRange(stood, stood + 4000));

    await _pass(tester, filmById('star').seconds.ceil());
    await wait(tester, 1);
    expect(find.byType(CinemaView), findsNothing);
    expect(_lifeOf(h).films, contains('star'));
    expect(_lifeOf(h).ticket, isNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('it stops when HUSS is put away, and does not run on', (
    tester,
  ) async {
    final (h, _) = await _seated(tester, 'star');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    await _pass(tester, 35);
    for (final x in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(x);
    }
    await tester.pump();
    SharedClock.skew += const Duration(minutes: 5);
    for (final x in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(x);
    }
    await wait(tester, 1);
    expect(_lifeOf(h).ticket!.held, inInclusiveRange(30000, 36000));
    expect(find.text('Go on alone'), findsOneWidget);
    await tester.tap(find.text('Go on alone'));
    await wait(tester, .5);
    await _pass(tester, 5);
    expect(_lifeOf(h).ticket!.idle, isFalse);
    expect(find.text('Go on alone'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a notification opens another screen: it stops', (tester) async {
    final (h, s) = await _seated(tester, 'star');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    await _pass(tester, 65);
    GoRouter.of(s.context).go('/activity');
    await wait(tester, 1);
    expect(find.byType(WorldScreen), findsNothing);
    expect(_lifeOf(h).ticket!.held, inInclusiveRange(60000, 66000));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('left without a connection: it stops where I left', (
    tester,
  ) async {
    final (h, s) = await _seated(tester, 'star');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    await _pass(tester, 65);
    h.space.offline = true;
    s.backForTest();
    await wait(tester, 1);
    expect(find.text('Paused. It waits for you'), findsOneWidget);
    expect(_lifeOf(h).ticket!.idle, isFalse, reason: 'not known yet');
    await _pass(tester, 60);
    h.space.offline = false;
    await wait(tester, 4);
    expect(_lifeOf(h).ticket!.held, inInclusiveRange(60000, 67000));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('left again before going on: it waits for me, not for two', (
    tester,
  ) async {
    final (_, s) = await _seated(tester, 'star');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    await _pass(tester, 65);
    for (var i = 0; i < 2; i++) {
      s.backForTest();
      await wait(tester, .5);
      expect(find.text('Paused. It waits for you'), findsOneWidget);
      expect(find.text('Paused. It waits for you both'), findsNothing);
      await wait(tester, 5);
      _sit(s);
      await wait(tester, 1.5);
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, text) in const [
    (Size(780, 360), 1.0),
    (Size(780, 360), 1.3),
    (Size(780, 360), 1.6),
    (Size(851, 393), 1.6),
    (Size(568, 320), 1.3),
  ]) {
    for (final shown in [true, false]) {
      testWidgets('the button is in sight: $size, text $text, shown $shown', (
        tester,
      ) async {
        final (_, s) = await _seated(
          tester,
          'star',
          size: size,
          text: text,
          shown: shown,
        );
        void inSight(String button) => expect(
          tester
              .getRect(
                find.ancestor(
                  of: find.text(button),
                  matching: find.bySubtype<FilledButton>(),
                ),
              )
              .bottom,
          lessThanOrEqualTo(size.height),
        );
        inSight('Watch alone');
        await tester.tap(find.text('Watch alone'));
        await wait(tester, .5);
        await _pass(tester, 65);
        s.backForTest();
        await wait(tester, 1);
        _sit(s);
        await wait(tester, 1.5);
        inSight('Go on alone');
        await shot(tester, 'w_alone_${size.height.round()}_${text}_$shown');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('Bobby leaves a film for two: I can go on alone', (tester) async {
    final (h, s) = await _seated(tester, 'star');
    await _bobby(h, s, sits: true);
    await wait(tester, 1);
    await h.space.setLive(
      '',
      'life',
      WorldLife(ticket: Ticket('star', start: SharedClock.ms - 60000)).encode(),
    );
    await wait(tester, 1);
    await _bobby(h, s, sits: false);
    await wait(tester, 10);
    expect(find.text('Bobby left'), findsOneWidget);
    await tester.tap(find.text('Go on alone'));
    await wait(tester, .5);
    await _pass(tester, 5);
    expect(_lifeOf(h).ticket!.alone, 'u1');
    expect(_lifeOf(h).ticket!.at(SharedClock.ms), greaterThan(59000));
    expect(find.text('Bobby left'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Bobby sits down later and leaves again: it goes on', (
    tester,
  ) async {
    final (h, s) = await _seated(tester, 'star');
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    await _pass(tester, 35);
    await _bobby(h, s, sits: true);
    await wait(tester, 2);
    await _bobby(h, s, sits: false);
    await wait(tester, 12);
    expect(_lifeOf(h).ticket!.idle, isFalse);
    expect(find.textContaining('paused'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('I sit down at what Bobby watches alone, and leave again', (
    tester,
  ) async {
    final (h, s) = await _seated(tester, 'star');
    s.backForTest();
    await wait(tester, 1);
    final w = _lifeOf(h);
    await h.space.setLive(
      '',
      'life',
      Life.watchAlone(
        w,
        todayKey(),
        'star',
        'u2',
        SharedClock.ms - 60000,
      ).life.encode(),
    );
    await wait(tester, .5);
    _sit(s);
    await wait(tester, 1.5);
    expect(find.byType(CinemaView), findsOneWidget);
    expect(find.text('Watch alone'), findsNothing, reason: 'it plays');
    await wait(tester, 10);
    s.backForTest();
    await wait(tester, 1);
    final t = _lifeOf(h).ticket!;
    expect((t.idle, t.alone), (false, 'u2'), reason: 'it is still theirs');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with Bobby beside me it is for the two of us', (tester) async {
    final (h, s) = await _seated(tester, 'star');
    expect(find.text('Watch alone'), findsOneWidget);
    await _bobby(h, s, sits: true);
    await wait(tester, 2);
    expect(find.text('Watch alone'), findsNothing);
    expect(find.text('I am ready'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Jump Then Fall waits for the two of us', (tester) async {
    await _seated(tester, 'moon');
    expect(find.byType(CinemaView), findsOneWidget);
    expect(find.text('Watch alone'), findsNothing);
    expect(find.textContaining('It begins when Bobby sits here'), findsOne);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('not shown online: alone is still possible', (tester) async {
    final (h, _) = await _seated(tester, 'star', shown: false);
    expect(find.text('I am ready'), findsNothing, reason: 'it would wait');
    expect(find.textContaining('Show when I am online'), findsOneWidget);
    await tester.tap(find.text('Watch alone'));
    await wait(tester, .5);
    expect(_lifeOf(h).ticket!.alone, 'u1');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the two buttons fit on a small phone', (tester) async {
    await _seated(tester, 'star', size: const Size(568, 320));
    await tester.tap(find.text('I am ready'));
    await wait(tester, 1);
    expect(find.text('You are ready. Tap to wait'), findsOneWidget);
    await shot(tester, 'w_alone_small');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
