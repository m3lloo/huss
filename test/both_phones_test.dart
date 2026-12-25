// The two phones always end up with the same, also when a message is lost,
// comes late, or both press something at the same moment.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/cinema.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _wide = Size(844, 390);

Future<(Huss, WorldScreenState)> _both(
  WidgetTester tester,
  String level, {
  Offset? at,
  Future<void> Function(Huss h)? before,
}) async {
  final h = await openApp(
    tester,
    '/together/u2/home',
    _wide,
    online: true,
    before: (h) async {
      h.space.space = const Space(coins: 200);
      await h.bobbyIn(level, at: at ?? Offset.zero);
      await before?.call(h);
    },
  );
  final s = screenOf(tester);
  if (level != 'home') await s.travelTo(tester, level);
  if (at == null) {
    await h.bobbyIn(level, at: s.scene.level.start + const Offset(1.4, 0));
  }
  await wait(tester, 1);
  return (h, s);
}

Future<void> _say(Huss h, Map<String, Object?> what, {int ago = 0}) =>
    h.space.editLive(
      '',
      'room',
      (_) => jsonEncode({...what, 'by': 'u2', 'n': SharedClock.ms - ago}),
    );

Future<void> _choose(WidgetTester tester, String move) async {
  await tester.tap(find.bySemanticsLabel('Together'));
  await wait(tester, .5);
  await tester.ensureVisible(find.bySemanticsLabel(move));
  await wait(tester, .3);
  await tester.tap(find.bySemanticsLabel(move));
}

Footstep _mine(Huss h) => Footstep.decode(h.space.live['pos']!.data, 'u1')!;

final _free = find.bySemanticsLabel('Together');
final _getDown = find.bySemanticsLabel('Get down');
final _putDown = find.bySemanticsLabel('Put down');

void main() {
  setUpAll(loadFonts);
  tearDown(() => SharedClock.skew = Duration.zero);

  group('in their arms', () {
    /// Bobby picks me up.
    Future<void> up(WidgetTester tester, Huss h, WorldScreenState s) async {
      await _say(h, {
        'k': 'bridal',
        'l': 'beach',
        'mx': s.you.pos.dx,
        'mz': s.you.pos.dy,
        'px': s.me.pos.dx,
        'pz': s.me.pos.dy,
      });
      await wait(tester, 5);
      expect(_getDown, findsOneWidget);
    }

    testWidgets('both phones say so, with every step', (tester) async {
      final (h, s) = await _both(tester, 'beach');
      await _choose(tester, 'Bride carry');
      await wait(tester, 6);
      final note = _mine(h).carry!;
      expect((note.kind, note.mine), ('bridal', true));
      await tester.tap(_putDown);
      await wait(tester, 3.5);
      expect(_mine(h).carry, isNull);
      expect(s.actFor, -1);
    });

    testWidgets('putting down got lost: the next step tells it', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      await up(tester, h, s);
      await h.bobbyIn('beach', at: s.me.pos + const Offset(1, 0));
      await wait(tester, 3.5);
      expect(_getDown, findsNothing);
      expect(_free, findsOneWidget);
      expect(worldOf(tester).actors.first.pos.y, closeTo(0, .05));
      expect(tester.takeException(), isNull);
    });

    testWidgets('it comes a minute late: down I go', (tester) async {
      final (h, s) = await _both(tester, 'beach');
      await up(tester, h, s);
      SharedClock.skew += const Duration(seconds: 75);
      await _say(h, {'k': 'down', 'l': 'beach'}, ago: 70000);
      await wait(tester, 3.5);
      expect(_getDown, findsNothing);
      // An old one from before says nothing about this time.
      await up(tester, h, s);
      await _say(h, {'k': 'down', 'l': 'beach'}, ago: 50000);
      await wait(tester, 3.5);
      expect(_getDown, findsOneWidget);
    });

    testWidgets('picking up got lost: their next step takes me along', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      final note = CarryNote('piggyback', SharedClock.ms - 5000, mine: true);
      final at = s.me.pos + const Offset(1.5, 0);
      await h.bobbyIn('beach', at: at, carry: note);
      await wait(tester, .5);
      expect(_getDown, findsOneWidget);
      expect((s.me.pos - at).distance, lessThan(.3));
      expect(_mine(h).carry?.at, note.at);
      expect(_mine(h).carry?.mine, isFalse);
      // I get down. A step they wrote before they heard does not lift me again.
      await tester.tap(_getDown);
      await wait(tester, 3.5);
      await h.bobbyIn('beach', at: at, carry: note);
      await wait(tester, .5);
      expect(_getDown, findsNothing);
      expect(_free, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final (first, ago) in [('they', 900), ('I', -300)]) {
      testWidgets('we both lift at the same moment: $first was first', (
        tester,
      ) async {
        final (h, s) = await _both(tester, 'beach');
        await _choose(tester, 'Bride carry');
        await wait(tester, .3);
        final note = CarryNote(
          'bridal',
          jsonDecode(h.space.live['room']!.data)['n'] as int,
          mine: true,
        );
        final theirs = note.at - ago;
        await h.space.editLive(
          '',
          'room',
          (_) => jsonEncode({
            'k': 'bridal',
            'l': 'beach',
            'by': 'u2',
            'n': theirs,
            'mx': s.you.pos.dx,
            'mz': s.you.pos.dy,
            'px': s.me.pos.dx,
            'pz': s.me.pos.dy,
          }),
        );
        await wait(tester, 6);
        // Exactly one of the two steers.
        expect(_putDown, first == 'I' ? findsOneWidget : findsNothing);
        expect(_getDown, first == 'I' ? findsNothing : findsOneWidget);
        expect(_mine(h).carry!.at, first == 'I' ? note.at : theirs);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('two of theirs close after each other: the last one counts', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      Future<void> they(String k, int ago) => _say(h, {
        'k': k,
        'l': 'beach',
        'mx': s.you.pos.dx,
        'mz': s.you.pos.dy,
        'px': s.me.pos.dx,
        'pz': s.me.pos.dy,
      }, ago: ago);
      await they('hug', 6000);
      await wait(tester, .3);
      expect(s.actFor, greaterThan(0));
      await they('bridal', 0);
      await wait(tester, 5);
      expect(_getDown, findsOneWidget);
    });

    testWidgets('their phone never heard of it: I put them down', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      await _choose(tester, 'Bride carry');
      await wait(tester, 5);
      // Written right after I began: they could not know yet.
      await h.bobbyIn('beach', at: s.me.pos + const Offset(1, 0));
      await wait(tester, .5);
      expect(_putDown, findsOneWidget);
      await h.bobbyIn(
        'beach',
        at: s.me.pos + const Offset(1, 0),
        later: CarryNote.grace,
      );
      await wait(tester, 3.5);
      expect(_putDown, findsNothing);
      expect(_free, findsOneWidget);
    });

    testWidgets('I leave HUSS for a moment: nobody hangs in the air', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      await up(tester, h, s);
      for (final to in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(to);
      }
      expect(_mine(h).level, isEmpty);
      for (final to in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(to);
      }
      await wait(tester, 1);
      expect(_getDown, findsNothing);
      expect(_free, findsOneWidget);
      expect((_mine(h).level, _mine(h).carry), ('beach', null));
    });
  });

  group('from hand to hand', () {
    Future<(Huss, WorldScreenState)> fair(WidgetTester tester) =>
        _both(tester, 'fair');

    testWidgets('without a connection it stays mine', (tester) async {
      final (h, s) = await fair(tester);
      s.me.hands.take('icecream');
      await wait(tester, .5);
      h.space.offline = true;
      await tester.tap(find.text('Give one to Bobby'));
      await wait(tester, 4);
      expect(s.me.hands.code, 'icecream,');
      expect(s.you.hands.empty, isTrue);
      h.space.offline = false;
      // The message about it lies over the button for a moment.
      await wait(tester, 5);
      await tester.tap(find.text('Give one to Bobby'));
      await wait(tester, 4);
      expect(s.me.hands.empty, isTrue);
      expect(s.you.hands.code, 'icecream,');
      expect(tester.takeException(), isNull);
    });

    testWidgets('my hands are full: it waits until one is free', (
      tester,
    ) async {
      final (h, s) = await fair(tester);
      s.me.hands
        ..take('icecream')
        ..take('churro');
      await _say(h, {'k': 'give', 'd': 'lemonade', 'h': 0, 'l': 'fair'});
      await wait(tester, 1);
      expect(s.me.hands.code, 'icecream,churro');
      s.me.hands.drop(0);
      await wait(tester, .5);
      expect(s.me.hands.code, 'lemonade,churro');
    });

    testWidgets('I travel on while it is handed over: it is mine', (
      tester,
    ) async {
      final (h, s) = await fair(tester);
      await _say(h, {
        'k': 'give',
        'd': 'lemonade',
        'h': 0,
        'l': 'fair',
        'mx': s.me.pos.dx + 1.2,
        'mz': s.me.pos.dy,
      });
      await wait(tester, .4);
      expect(s.me.hands.empty, isTrue);
      await s.travelTo(tester, 'beach');
      expect(s.me.hands.code, 'lemonade,');
    });
  });

  group('at Hiromitsu', () {
    for (final (first, ago) in [('they', 900), ('I', -300)]) {
      testWidgets('we both order at the same moment: $first was first', (
        tester,
      ) async {
        final (h, s) = await _both(tester, 'hiromitsu', at: const Offset(0, 4));
        final bar = s.scene.uses.firstWhere((u) => u.$1.id == 'sushibar');
        s.useForTest(bar.$1, bar.$2);
        await wait(tester, 1);
        await tester.tap(find.text('Noodles'));
        await wait(tester, .5);
        await tester.tap(
          find.bySemanticsLabel(RegExp('^Order Hiromitsu ramen')),
        );
        await wait(tester, .4);
        final told = jsonDecode(h.space.live['room']!.data) as Map;
        expect(told['k'], 'meal');
        final coins = h.space.space.coins;
        await h.space.editLive(
          '',
          'room',
          (_) => jsonEncode({
            'k': 'meal',
            'd': 'sushi',
            't': told['t'],
            'l': 'hiromitsu',
            'by': 'u2',
            'n': (told['n'] as int) - ago,
          }),
        );
        await wait(tester, 1);
        expect(s.dinnerForTest, first == 'I' ? told['d'] : 'sushi');
        // What I paid for is not gone.
        expect(s.me.hands.code, first == 'I' ? '' : '${told['d']},');
        expect(h.space.space.coins, coins);
        expect(s.me.busy, isNotNull);
        expect(s.me.busy!.code, isNot(s.you.busy!.code));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  });

  testWidgets('they buy tickets while I sit there already: I can watch', (
    tester,
  ) async {
    final (h, s) = await _both(tester, 'cinema');
    final seat = s.scene.uses.firstWhere((u) => u.$1.id == 'cineseat').$1;
    s.useForTest(seat, usesOf['cineseat']!);
    await wait(tester, .6);
    s.backForTest();
    await wait(tester, .5);
    expect(s.me.busy, isNotNull);
    expect(find.text('Watch the film'), findsNothing);
    await h.space.setLive(
      '',
      'life',
      const WorldLife(ticket: Ticket('star')).encode(),
    );
    await wait(tester, .5);
    await tester.tap(find.text('Watch the film'));
    await wait(tester, 1.5);
    expect(tester.widget<CinemaView>(find.byType(CinemaView)).film.id, 'star');
    expect(tester.takeException(), isNull);
  });

  testWidgets('what they did while I slept is told once, also offline', (
    tester,
  ) async {
    final h = await openApp(
      tester,
      '/together/u2/home',
      _wide,
      before: (h) async {
        await h.space.setLive(
          '',
          'life',
          Life.leaveNote(
            const WorldLife(),
            todayKey(),
            'u2',
            'tucked',
            1,
          ).life.encode(),
        );
        h.space.offline = true;
      },
    );
    final s = screenOf(tester);
    await wait(tester, 2);
    expect(s.story.playing, isTrue);
    while (s.story.playing) {
      s.story.finish();
      await wait(tester, .3);
    }
    // Presence alone builds the world again every so often.
    await h.bobbyIn('fair', at: Offset.zero);
    await wait(tester, 20);
    expect(s.story.playing, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
}
