import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/world_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

/// A walk on one phone, seen on the other: the whole app on both ends and a
/// connection that takes its time in between.
void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);
  const frame = Duration(milliseconds: 20);

  Future<(Huss, WorldScreenState)> open(WidgetTester tester, String at) async {
    final h = await openApp(
      tester,
      '/together/u2/home',
      const Size(851, 393),
      online: true,
      before: (h) => h.bobbyIn(at, at: Offset.zero),
    );
    final s = screenOf(tester);
    if (at != s.scene.level.id) await s.travelTo(tester, at);
    await wait(tester, 1);
    return (h, s);
  }

  /// Every message my phone sent and every place I was, one for each frame.
  Future<({List<String?> said, List<Offset> was})> record(
    WidgetTester tester,
    Huss h,
    WorldScreenState s,
    int frames, [
    Future<void> Function(int i)? each,
  ]) async {
    final said = <String?>[], was = <Offset>[];
    var v = h.space.live['pos']?.v;
    for (var i = 0; i < frames; i++) {
      await each?.call(i);
      await tester.pump(frame);
      final doc = h.space.live['pos'];
      said.add(doc?.v == v ? null : doc!.data);
      v = doc?.v;
      was.add(s.me.pos);
    }
    return (said: said, was: was);
  }

  /// Plays [walk] on the other phone, [late] frames after it happened.
  Future<({double usual, double worst, double still, double end})> watch(
    WidgetTester tester,
    Huss h,
    WorldScreenState s,
    ({List<String?> said, List<Offset> was}) walk,
    int late,
  ) async {
    await h.bobbyIn(s.scene.level.id, at: walk.was.first);
    await wait(tester, 2);
    final off = <double>[];
    var still = 0, longest = 0;
    for (var i = 0; i < walk.was.length + 100; i++) {
      final k = i - late;
      if (k >= 0 && k < walk.said.length) {
        final said = walk.said[k];
        // What I wrote as u1 is what the other one reads as theirs.
        if (said != null) {
          await h.space.setLive('', 'where', said.replaceFirst('"u1"', '"u2"'));
        }
      }
      final from = s.you.pos;
      await tester.pump(frame);
      // The eye allows for the delay and for catching up a little.
      final then = (k - 6).clamp(0, walk.was.length - 1);
      off.add((s.you.pos - walk.was[then]).distance);
      final going = then > 0 && walk.was[then] != walk.was[then - 1];
      still = going && (s.you.pos - from).distance < .005 ? still + 1 : 0;
      longest = math.max(longest, still);
    }
    return (
      usual: off.reduce((a, b) => a + b) / off.length,
      worst: off.reduce(math.max),
      still: longest * frame.inMilliseconds / 1000,
      end: (s.you.pos - walk.was.last).distance,
    );
  }

  for (final (name, byStick) in [
    ('the stick', true),
    ('taps', false),
    ('the stick, carried', true),
    ('taps, carried', false),
  ]) {
    testWidgets('they see me walk as I walk, with $name', (tester) async {
      final (h, s) = await open(tester, 'beach');
      final carried = name.contains('carried');
      if (carried) {
        await h.bobbyIn('beach', at: s.me.pos + const Offset(1.4, 0));
        await wait(tester, 1);
        await tester.tap(find.bySemanticsLabel('Together'));
        await wait(tester, .5);
        final lift = find.bySemanticsLabel('Bride carry');
        await tester.ensureVisible(lift);
        await wait(tester, .3);
        await tester.tap(lift);
        await wait(tester, 6);
      }
      TestGesture? thumb;
      final walk = await record(tester, h, s, carried ? 700 : 600, (i) async {
        if (byStick) {
          if (i == 0) thumb = await tester.startGesture(const Offset(72, 320));
          if (i < 500 && i % 45 == 0) {
            final a = i / 45 * 1.3;
            await thumb!.moveTo(
              Offset(72 + 40 * math.sin(a), 320 + 40 * math.cos(a)),
            );
          }
          if (i == 500) await thumb!.up();
        } else if (i % 200 == 0 && i < 600) {
          s.walkForTest(
            s.scene.walk.nearest(
              [const Offset(9, 3), const Offset(-9, 5), Offset.zero][i ~/ 200],
              from: s.me.pos,
            ),
          );
        }
      });
      final far = [for (final p in walk.was) (p - walk.was.first).distance]
          .reduce(math.max);
      expect(far, greaterThan(2), reason: 'I really walked');
      expect(
        (walk.was.last - walk.was[walk.was.length - 10]).distance,
        lessThan(.01),
        reason: 'and got there before the end',
      );
      if (name == 'taps') {
        var fastest = 0.0;
        for (var i = 1; i < walk.was.length; i++) {
          fastest = math.max(
            fastest,
            (walk.was[i] - walk.was[i - 1]).distance / .02,
          );
        }
        expect(fastest, greaterThan(4), reason: 'a long way is run');
      }
      final sent = walk.said.nonNulls.length;
      expect(sent, greaterThan(3));
      expect(sent / 12, lessThan(2.6), reason: 'messages a second');
      await tester.pumpWidget(const SizedBox());

      for (final late in [8, 25]) {
        final (h2, s2) = await open(tester, 'beach');
        final seen = await watch(tester, h2, s2, walk, late);
        debugPrint('SEEN $name, ${late * 20} ms late, $sent messages: $seen');
        expect(seen.end, lessThan(.03));
        expect(seen.usual, lessThan(.4));
        expect(seen.worst, lessThan(1.8));
        expect(seen.still, lessThan(.4), reason: 'standing while I walk');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('both of us walking at once: neither stops the other', (
    tester,
  ) async {
    final (h, s) = await open(tester, 'beach');
    final from = s.you.pos;
    final thumb = await tester.startGesture(const Offset(72, 320));
    await thumb.moveBy(const Offset(40, 0));
    final me = s.me.pos;
    var far = 0.0;
    final mine = <String>{};
    var at = Offset.zero;
    for (var i = 0; i < 40; i++) {
      // To and fro, so nothing on the beach is in my way.
      if (i % 10 == 5) {
        await thumb.moveTo(Offset(i % 20 == 5 ? 32 : 112, 320));
      }
      at = s.scene.walk.step(at, const Offset(-3.1, 0) * .1);
      if (i % 5 == 0) {
        await h.bobbyIn('beach', at: at, speed: const Offset(-3.1, 0));
      }
      await wait(tester, .1);
      mine.add(h.space.live['pos']!.data);
      far = math.max(far, (s.me.pos - me).distance);
    }
    expect((s.you.pos - from).distance, greaterThan(4));
    expect((s.you.pos - at).distance, lessThan(1));
    expect(far, greaterThan(1));
    expect(mine.length, greaterThan(4), reason: 'my steps go out as well');
    expect(Footstep.decode(mine.last, 'u2'), isNull);
    expect(h.space.live['where']!.data, isNot(contains('u1')));
    await thumb.up();
    await wait(tester, .5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sitting still for long is not leaving', (tester) async {
    final (h, s) = await open(tester, 'beach');
    final (seat, use) = s.scene.uses.firstWhere((u) => u.$2.seats.isNotEmpty);
    s.useForTest(seat, use);
    await wait(tester, 3);
    final said = h.space.live['pos']!.v;
    // A message once a minute; two and a half without one count as gone.
    await tester.pump(const Duration(seconds: 61));
    expect(h.space.live['pos']!.v, greaterThan(said));
    final told = Footstep.decode(h.space.live['pos']!.data, 'u1')!;
    expect(told.level, 'beach');
    expect(told.busy, contains(seat.key));
  });

  testWidgets('who comes in sees at once where I walked to alone', (
    tester,
  ) async {
    final (h, s) = await open(tester, 'beach');
    await h.bobbyIn('town', at: Offset.zero);
    await wait(tester, .5);
    s.walkForTest(s.scene.walk.nearest(const Offset(6, 3), from: s.me.pos));
    await wait(tester, 12);
    await h.bobbyIn('beach', at: Offset.zero);
    await wait(tester, .5);
    final told = Footstep.decode(h.space.live['pos']!.data, 'u1')!;
    expect((told.pos! - s.me.pos).distance, lessThan(.05));
  });

  testWidgets('leaving and coming back is news at once', (tester) async {
    final (h, s) = await open(tester, 'beach');
    expect(s.together, isTrue);
    await h.bobbyIn('town', at: Offset.zero);
    await wait(tester, .3);
    expect(s.together, isFalse);
    await h.bobbyIn('beach', at: const Offset(2, 1));
    await wait(tester, .3);
    expect(s.together, isTrue);
    expect((s.you.pos - const Offset(2, 1)).distance, lessThan(.6));
  });
}
