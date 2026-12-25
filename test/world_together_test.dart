// What the two do together in the world, used like a person does: everything in
// one button, carrying, the full view with its camera, sleeping, and sitting on
// the floor at Hiromitsu.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/world/props.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const _home = '/together/u2/home';
const _wide = Size(844, 390);

Future<(Huss, WorldScreenState)> _both(
  WidgetTester tester,
  String level, {
  Offset at = Offset.zero,
}) async {
  final h = await openApp(
    tester,
    _home,
    _wide,
    online: true,
    before: (h) async {
      h.space.space = const Space(coins: 200);
      await h.bobbyIn(level, at: at);
    },
  );
  final s = screenOf(tester);
  if (level != 'home') await s.travelTo(tester, level);
  return (h, s);
}

double _wrap(double a) => math.atan2(math.sin(a), math.cos(a));

/// How far each of the two looks past the other one.
(double, double) _past(Actor a, Actor b) {
  final to = math.atan2(b.pos.x - a.pos.x, b.pos.z - a.pos.z);
  return (
    _wrap(a.facing + a.turn - to).abs(),
    _wrap(b.facing + b.turn - to - math.pi).abs(),
  );
}

Future<void> _choose(WidgetTester tester, String move) async {
  await tester.tap(find.bySemanticsLabel('Together'));
  await wait(tester, .5);
  await tester.ensureVisible(find.bySemanticsLabel(move));
  await wait(tester, .3);
  await tester.tap(find.bySemanticsLabel(move));
}

void main() {
  setUpAll(loadFonts);

  testWidgets('only one button for all interactions', (tester) async {
    await _both(tester, 'home', at: const Offset(6.4, -5));
    for (final k in Interaction.values) {
      expect(find.bySemanticsLabel(k.label), findsNothing, reason: k.name);
    }
    await tester.tap(find.bySemanticsLabel('Together'));
    await wait(tester, .6);
    await shot(tester, 'w_together');
    for (final k in Interaction.values) {
      expect(find.bySemanticsLabel(k.label), findsOneWidget, reason: k.name);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('after a hug they stay and look each other in the eyes', (
    tester,
  ) async {
    await _both(tester, 'home', at: const Offset(6.4, -5));
    await _choose(tester, 'Hug');
    await wait(tester, 2);
    // Walking over and the hug itself.
    await wait(tester, 10);
    for (var i = 0; i < 20; i++) {
      await wait(tester, .1);
      final [a, b, ...] = worldOf(tester).actors;
      expect((a.pos - b.pos).length, inInclusiveRange(1.0, 2.0));
      final (x, y) = _past(a, b);
      expect((x < .2, y < .2), (true, true), reason: '$x $y after $i');
    }
    expect(tester.takeException(), isNull);
  });

  for (final label in ['Bride carry', 'Piggyback']) {
    testWidgets('$label: I walk around with them and put them down', (
      tester,
    ) async {
      final (h, s) = await _both(tester, 'beach');
      await h.bobbyIn('beach', at: s.scene.level.start + const Offset(1.4, 0));
      await wait(tester, 1);
      await _choose(tester, label);
      await wait(tester, 6);
      expect(find.bySemanticsLabel('Together'), findsNothing);
      final from = s.me.pos;
      final g = await tester.startGesture(const Offset(72, 320));
      await g.moveBy(const Offset(0, -40));
      await wait(tester, 1.5);
      await shot(tester, 'w_carry_${label.split(' ').first}');
      final [a, b, ...] = worldOf(tester).actors;
      expect((s.me.pos - from).distance, greaterThan(1));
      expect(s.you.pos, s.me.pos, reason: 'they come along');
      expect(b.pos.y, greaterThan(.2), reason: 'off the ground');
      expect((a.pos - b.pos).length, lessThan(2.6));
      await g.up();
      await wait(tester, .5);
      await tester.tap(find.bySemanticsLabel('Put down'));
      await wait(tester, .3);
      expect(h.space.live['room']!.data, contains('"down"'));
      await wait(tester, 3);
      final [c, d, ...] = worldOf(tester).actors;
      expect(d.pos.y, closeTo(0, .05));
      final (x, y) = _past(c, d);
      expect((x < .25, y < .25), (true, true), reason: '$x $y');
      expect(find.bySemanticsLabel('Together'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('in their arms I go where they go, until they leave', (
    tester,
  ) async {
    final (h, s) = await _both(tester, 'beach');
    final by = s.scene.level.start + const Offset(1.4, 0);
    await h.bobbyIn('beach', at: by);
    await wait(tester, 1);
    await h.bobbyDoes({
      'k': 'bridal',
      'l': 'beach',
      'mx': by.dx,
      'mz': by.dy,
      'px': s.me.pos.dx,
      'pz': s.me.pos.dy,
    });
    await wait(tester, 5);
    expect(find.bySemanticsLabel('Get down'), findsOneWidget);
    final at = s.me.pos;
    // With every step their phone says that it still carries me.
    final began = (jsonDecode(h.space.live['room']!.data) as Map)['n'] as int;
    await h.bobbyIn(
      'beach',
      at: at,
      way: [at + const Offset(2.5, 0)],
      carry: CarryNote('bridal', began, mine: true),
    );
    await wait(tester, 2.5);
    expect((s.me.pos - at).distance, greaterThan(1));
    expect(worldOf(tester).actors.first.pos.y, greaterThan(.2));
    await shot(tester, 'w_carried');
    await h.bobbyDoes({'k': 'down', 'l': 'beach'});
    await wait(tester, 3.2);
    expect(worldOf(tester).actors.first.pos.y, closeTo(0, .05));
    expect(find.bySemanticsLabel('Together'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the full view has no buttons in the picture', (tester) async {
    final (h, s) = await _both(tester, 'home', at: const Offset(6.4, -5));
    await tester.tap(find.bySemanticsLabel('Full view'));
    await wait(tester, .5);
    for (final gone in ['Together', 'Map', 'Back', 'Decorate']) {
      expect(find.bySemanticsLabel(gone), findsNothing, reason: gone);
    }
    await tester.tap(find.bySemanticsLabel('Take a picture'));
    for (var i = 0; i < 40 && h.snaps.kept.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(h.snaps.kept, hasLength(1));
    // Even the last two go away, for a picture with the phone itself.
    await wait(tester, 4.5);
    await shot(tester, 'w_bare');
    expect(
      tester
          .widget<AnimatedOpacity>(
            find
                .ancestor(
                  of: find.bySemanticsLabel('Leave full view'),
                  matching: find.byType(AnimatedOpacity),
                )
                .first,
          )
          .opacity,
      0,
    );
    s.backForTest();
    await wait(tester, .5);
    expect(find.bySemanticsLabel('Together'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // And it hangs in Our space, until it is thrown away.
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/together/u2/strips');
    await wait(tester, 2);
    expect(find.text('From our little world'), findsOneWidget);
    await shot(tester, 'w_gallery');
    await tester.tap(find.bySemanticsLabel(RegExp('^Picture of')));
    await wait(tester, 1);
    await shot(tester, 'w_gallery_one');
    await tester.tap(find.text('Delete'));
    await wait(tester, .3);
    expect(h.snaps.kept, hasLength(1), reason: 'it asks first');
    await tester.tap(find.text('Yes, delete'));
    await wait(tester, 1);
    expect(h.snaps.kept, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('in bed the eyes close, with zzz', (tester) async {
    final (h, s) = await _both(tester, 'home');
    final (bed, use) = s.scene.uses.firstWhere((u) => u.$1.id == 'bigbed');
    await h.bobbyIn(
      'home',
      at: Offset(bed.pos.x, bed.pos.z),
      doing: '${bed.key}|1',
    );
    s.useForTest(bed, use);
    await wait(tester, 6);
    for (var i = 0; i < 30; i++) {
      await wait(tester, .3);
      final two = worldOf(tester).actors.take(2);
      expect(two.map((a) => a.asleep), [true, true]);
    }
    await shot(tester, 'w_sleep');
    expect(tester.takeException(), isNull);
  });

  test('feet stay under the table at Hiromitsu', () {
    final table = [
      for (final b in worldModels['chabudai']!.boxes)
        if ((b.x1 - b.x0) * (b.z1 - b.z0) > 1) b,
    ];
    final top = table.map((b) => b.y1).reduce(math.max);
    final under = table.map((b) => b.y0).reduce(math.min);
    final seat = usesOf['zabuton']!.seats.single;
    for (final body in [0, 1, 2]) {
      for (var t = 0.0; t < 12; t += .5) {
        // As they stand in the room: a cushion 1.8 from the middle.
        final a = actorOf(
          doingPose(Doing.sit, t, V3(-1.8, seat.y, 0), math.pi / 2),
          AvatarConfig(body: body),
        );
        for (final b in a.blocks) {
          final beyond = b.at.where((p) => p.x > -1.2);
          if (beyond.isEmpty) continue;
          final high = beyond.map((p) => p.y).reduce(math.max);
          final low = beyond.map((p) => p.y).reduce(math.min);
          expect(
            high < under + .02 || low > top - .1,
            isTrue,
            reason: '${b.limb} from $low to $high, table $under to $top',
          );
        }
      }
    }
  });
}
