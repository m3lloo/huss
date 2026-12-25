// Everything the two do together happens on both phones at the same moment.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/couple_games.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _wide = Size(844, 390);

void main() {
  setUpAll(loadFonts);

  Future<void> theySay(Huss h, Map<String, Object?> what, {int ago = 0}) =>
      h.space.editLive(
        '',
        'room',
        (_) => jsonEncode({...what, 'by': 'u2', 'n': SharedClock.ms - ago}),
      );

  group('the date roulette is one wheel', () {
    testWidgets('they spin it: it turns here too, to the same date', (
      tester,
    ) async {
      final h = await openApp(
        tester,
        '/together/u2/roulette',
        const Size(390, 844),
        online: true,
      );
      await theySay(h, {'k': 'spin', 'i': 3, 't': 6, 'l': ''});
      await wait(tester, .3);
      expect(find.text('Bobby is spinning the wheel...'), findsOneWidget);
      await wait(tester, 4.5);
      expect(find.text('Bobby spun:'), findsOneWidget);
      expect(find.text(dateIdeas[3]), findsOneWidget);
    });

    testWidgets('I spin it: they are told where it stops', (tester) async {
      final h = await openApp(
        tester,
        '/together/u2/roulette',
        const Size(390, 844),
        online: true,
      );
      await tester.tap(find.text('Spin'));
      await wait(tester, .2);
      final told = jsonDecode(h.space.live['room']!.data) as Map;
      expect(told['k'], 'spin');
      await wait(tester, 4.5);
      expect(find.text(dateIdeas[told['i'] as int]), findsOneWidget);
      expect(find.textContaining('Bobby spun'), findsNothing);
    });

    testWidgets('a spin that comes late shows the same date at once', (
      tester,
    ) async {
      final h = await openApp(
        tester,
        '/together/u2/roulette',
        const Size(390, 844),
        online: true,
      );
      await theySay(h, {'k': 'spin', 'i': 3, 't': 6}, ago: 9000);
      await wait(tester, .3);
      expect(find.text('Bobby spun:'), findsOneWidget);
      expect(find.text(dateIdeas[3]), findsOneWidget);
    });

    testWidgets('an old or broken spin does nothing', (tester) async {
      final h = await openApp(
        tester,
        '/together/u2/roulette',
        const Size(390, 844),
        online: true,
      );
      await theySay(h, {'k': 'spin', 'i': 3, 't': 6}, ago: 90000);
      await wait(tester, .3);
      await theySay(h, {'k': 'spin', 'i': 9999, 't': 6});
      await wait(tester, .3);
      await theySay(h, {'k': 'spin'});
      await wait(tester, .3);
      expect(find.textContaining('spinning'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('in our little world', () {
    Future<(Huss, WorldScreenState)> both(WidgetTester tester) async {
      final h = await openApp(
        tester,
        '/together/u2/home',
        _wide,
        online: true,
        before: (h) async {
          h.space.space = const Space(coins: 200);
          await h.bobbyIn('home', at: Offset.zero);
        },
      );
      return (h, screenOf(tester));
    }

    testWidgets('a hug that took a second to arrive goes on where it is', (
      tester,
    ) async {
      final (h, s) = await both(tester);
      double r(double v) => double.parse(v.toStringAsFixed(2));
      await theySay(h, {
        'k': 'hug',
        'l': 'home',
        'mx': r(s.you.pos.dx),
        'mz': r(s.you.pos.dy),
        'px': r(s.me.pos.dx),
        'pz': r(s.me.pos.dy),
      }, ago: 1000);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(s.actFor, inInclusiveRange(.9, 1.4));
    });

    testWidgets('I hear it when they win a prize or make a wish', (
      tester,
    ) async {
      final (h, _) = await both(tester);
      await theySay(h, {'k': 'game', 'g': 'claw', 'w': true, 'l': 'home'});
      await wait(tester, .2);
      expect(find.textContaining('Bobby won at'), findsOneWidget);
      await wait(tester, 3.5);
      await theySay(h, {'k': 'wish', 'l': 'home'});
      await wait(tester, .2);
      expect(find.text('Bobby made a wish'), findsOneWidget);
      // Somewhere else it is none of my business.
      await wait(tester, 3.5);
      await theySay(h, {'k': 'wish', 'l': 'fair'});
      await wait(tester, .2);
      expect(find.text('Bobby made a wish'), findsNothing);
    });
  });
}
