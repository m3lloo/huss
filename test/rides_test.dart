// Going on the rides of the fair, alone and with two phones.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/rides.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/uses.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);
  tearDown(() => SharedClock.skew = Duration.zero);

  (Standing, Use) find1(WorldScreenState s, String id) =>
      s.scene.uses.firstWhere((u) => u.$1.id == id);

  Future<(Huss, WorldScreenState)> fair(
    WidgetTester tester, {
    bool together = true,
  }) async {
    final h = await openApp(
      tester,
      '/together/u2/home',
      const Size(851, 393),
      online: together,
      before: (h) async {
        h.space.space = const Space(coins: 200);
        if (together) await h.bobbyIn('fair', at: const Offset(2, 9));
      },
    );
    final s = screenOf(tester);
    await s.travelTo(tester, 'fair');
    await wait(tester, 1);
    return (h, s);
  }

  Footstep mine(Huss h) => Footstep.decode(h.space.live['pos']!.data, 'u1')!;

  /// The clock both phones share goes on by [seconds].
  Future<void> later(WidgetTester tester, double seconds) async {
    SharedClock.skew += Duration(milliseconds: (seconds * 1000).round());
    await wait(tester, .3);
  }

  Future<void> endTalk(WidgetTester tester, WorldScreenState s) async {
    while (s.story.playing) {
      s.story.finish();
      await wait(tester, .3);
    }
  }

  for (final MapEntry(key: id, value: r) in rides.entries) {
    testWidgets('on and off the $id alone', (tester) async {
      final (_, s) = await fair(tester, together: false);
      final (ride, use) = find1(s, id);
      final from = s.me.pos;
      s.useForTest(ride, use);
      await wait(tester, 1);
      expect(s.riding, isTrue);
      // The rides carry whoever is on them; on the hill one just sits.
      final show = r is Fireworks;
      expect(worldOf(tester).actors.first.stage, show ? isNull : isNotNull);
      expect(find.text(show ? 'Skip' : 'Get off'), findsOneWidget);
      if (r.trip > 0) {
        // Nobody to wait for, so it leaves by itself, and ends by itself.
        expect(s.me.began, greaterThan(0));
        await later(tester, r.trip / 2);
        expect(s.riding, isTrue);
        await shot(tester, 'ride_$id');
        await later(tester, r.trip / 2 + 2);
        await wait(tester, 1);
      } else {
        await wait(tester, 4);
        await endTalk(tester, s);
        await shot(tester, 'ride_$id');
        await tester.tap(find.text('Get off'));
        await wait(tester, 1);
      }
      await endTalk(tester, s);
      expect(s.riding, isFalse);
      expect(s.me.busy, isNull);
      expect(worldOf(tester).actors.first.stage, isNull);
      // Back on the ground, somewhere one can walk away from.
      expect(
        (s.scene.walk.nearest(s.me.pos) - s.me.pos).distance,
        lessThan(.3),
      );
      s.walkForTest(from);
      expect(s.me.way, isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('it waits for my partner, and we go at the same moment', (
    tester,
  ) async {
    final (h, s) = await fair(tester);
    final (ride, use) = find1(s, 'coaster');
    s.useForTest(ride, use);
    await wait(tester, 1);
    expect(s.riding, isTrue);
    expect(s.me.began, 0);
    expect(mine(h).ride, 0);
    expect(find.text('Start now'), findsOneWidget);
    // It would have been over by now.
    await later(tester, rides['coaster']!.trip + 5);
    expect(s.riding, isTrue);
    // They sit down beside me, and their phone waits as well.
    await h.bobbyIn(
      'fair',
      at: ride.floor,
      doing: '${ride.key}|${s.me.busy!.seat ^ 1}',
    );
    await wait(tester, .5);
    expect(s.me.began, greaterThan(0));
    expect(mine(h).ride, s.me.began);
    expect(find.text('Start now'), findsNothing);
    await later(tester, 10);
    final [me, you] = worldOf(tester).actors.take(2).toList();
    expect(me.stage, isNotNull);
    expect((me.pos - you.pos).length, inInclusiveRange(.9, 2.2));
    await later(tester, rides['coaster']!.trip);
    await wait(tester, 1);
    await endTalk(tester, s);
    expect(s.riding, isFalse);
    expect(tester.takeException(), isNull);
  });

  test('the Rainbow Slide is big, long and without a gap', () {
    final r = BigSlide.rainbow;
    expect(r.length, greaterThan(200));
    expect(r.trip, inInclusiveRange(30, 60));
    var top = 0.0, last = r.seat(0, 0).o, still = 0.0;
    for (var t = 0.0; t < r.trip; t += .05) {
      final at = r.seat(t, 0).o;
      // Never a jump: at most as fast as somebody can enjoy.
      expect((at - last).length, lessThan(.05 * 13), reason: 'at $t');
      if ((at - last).length < .01) still += .05;
      if (at.y > top) top = at.y;
      last = at;
      // We sit side by side all the way down.
      final gap = (r.seat(t, 1).o - at).length;
      expect(gap, inInclusiveRange(.9, 2.2), reason: 'at $t');
    }
    expect(top, greaterThan(14));
    expect(still, lessThan(10));
  });

  testWidgets('the fireworks: both of us in every picture, and the heart', (
    tester,
  ) async {
    final (h, s) = await fair(tester);
    final (ride, use) = find1(s, 'fireworks');
    s.useForTest(ride, use);
    await wait(tester, 1);
    // It waits for whoever is still on the way, under a dark sky already.
    expect(s.me.began, 0);
    expect(find.text('Start now'), findsOneWidget);
    expect(worldOf(tester).weather.sky.night, isTrue);
    await h.bobbyIn(
      'fair',
      at: ride.floor,
      doing: '${ride.key}|${s.me.busy!.seat ^ 1}',
    );
    await wait(tester, .5);
    expect(s.me.began, greaterThan(0));
    expect(mine(h).ride, s.me.began);
    const size = Size(851, 393);
    final r = rides['fireworks']!;
    final from = s.me.began;
    for (final at in [
      2.0,
      5.6,
      9.0,
      14.6,
      18.6,
      24.0,
      30.6,
      36.0,
      42.0,
      46.0,
    ]) {
      SharedClock.skew += Duration(
        milliseconds: (at * 1000 - (SharedClock.ms - from)).round(),
      );
      await wait(tester, .2);
      final world = worldOf(tester), cam = world.camera.at(size);
      final [me, you] = world.actors.take(2).toList();
      final up = me.sit > 0 ? 1.4 : 2.2;
      for (final a in [me, you]) {
        final p = cam.project(a.pos + V3(0, up, 0));
        expect(cam.depthOf(a.pos), greaterThan(1), reason: 'at $at');
        expect(p.dx, inInclusiveRange(60, size.width - 60), reason: 'at $at');
        expect(p.dy, inInclusiveRange(40, size.height - 40), reason: 'at $at');
      }
      expect((me.pos - you.pos).length, inInclusiveRange(.6, 1.8));
      if (at == 24) {
        // Eye to eye: both heads turned to the other one.
        expect(me.turn * you.turn, lessThan(-.5));
      }
      if (at == 42) {
        final heart = r
            .bodies(at)
            .expand((b) => b.polys)
            .where((q) => q.argb == 0xFFFF5C93);
        expect(heart, isNotEmpty);
        for (final q in heart) {
          final p = cam.project(V3(q.pts[0], q.pts[1], q.pts[2]));
          expect(p.dy, inInclusiveRange(34, size.height - 34));
          expect(p.dx, inInclusiveRange(0, size.width));
        }
        // And the kiss under it.
        expect((me.pos - you.pos).length, lessThan(1));
        expect(math.cos(me.facing - you.facing), closeTo(-1, .1));
      }
    }
    await later(tester, 8);
    await wait(tester, 1);
    await endTalk(tester, s);
    expect(s.riding, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('I can go without waiting', (tester) async {
    final (h, s) = await fair(tester);
    final (ride, use) = find1(s, 'droptower');
    s.useForTest(ride, use);
    await wait(tester, 1);
    await tester.tap(find.text('Start now'));
    await wait(tester, .3);
    expect(s.me.began, greaterThan(0));
    expect(mine(h).ride, s.me.began);
    expect(tester.takeException(), isNull);
  });

  testWidgets('straight onto the seat beside my partner, at the same place', (
    tester,
  ) async {
    final (h, s) = await fair(tester);
    final (ride, _) = find1(s, 'pirateship');
    final began = SharedClock.ms - 8000;
    await h.bobbyIn(
      'fair',
      at: ride.floor,
      doing: '${ride.key}|2',
      ride: began,
    );
    await wait(tester, .6);
    await tester.tap(find.text('Ride with Bobby'));
    await wait(tester, 1);
    expect(s.me.busy!.seat, 3);
    expect(s.me.began, began);
    expect(mine(h).ride, began);
    final [me, you] = worldOf(tester).actors.take(2).toList();
    expect((me.pos - you.pos).length, inInclusiveRange(.9, 2.2));
    // They get off before the end; I stay on.
    await h.bobbyIn('fair', at: const Offset(2, 9));
    await wait(tester, .5);
    expect(s.riding, isTrue);
    expect(s.you.busy, isNull);
    expect(s.me.began, began);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the go before mine does not throw me off', (tester) async {
    final (h, s) = await fair(tester);
    final (ride, _) = find1(s, 'pirateship');
    // Theirs is over, but they have not got off yet.
    final long = (rides['pirateship']!.trip * 1000).round() + 700;
    await h.bobbyIn(
      'fair',
      at: ride.floor,
      doing: '${ride.key}|2',
      ride: SharedClock.ms - long,
    );
    await wait(tester, .6);
    await tester.tap(find.text('Ride with Bobby'));
    await wait(tester, 3);
    expect(s.riding, isTrue);
    expect(s.me.began, greaterThan(SharedClock.ms - 5000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('it lets me off at the end, also with the map open', (
    tester,
  ) async {
    final (_, s) = await fair(tester, together: false);
    final (ride, use) = find1(s, 'pirateship');
    s.useForTest(ride, use);
    await wait(tester, 2);
    expect(s.riding, isTrue);
    await endTalk(tester, s);
    await tester.tap(find.bySemanticsLabel('Map'));
    await wait(tester, .5);
    await later(tester, rides['pirateship']!.trip + 2);
    await wait(tester, 1);
    expect(s.riding, isFalse);
    expect(tester.takeException(), isNull);
  });
}

extension on Standing {
  Offset get floor => Offset(pos.x, pos.z);
}
