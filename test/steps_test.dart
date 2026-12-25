import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/steps.dart';

/// Me on my phone and me on the other one, with a connection in between.
class _Walk {
  _Walk(this.place, {this.delay = .25, this.shaky = 0, int seed = 1})
    : random = math.Random(seed) {
    me = shown = walk.nearest(WorldScene(placeById(place)).level.start);
    ghost.jump(me);
  }

  final String place;
  final double delay, shaky;
  final math.Random random;
  late final walk = WorldScene(placeById(place)).walk;
  late Offset me, shown;
  final sender = StepSender(), ghost = StepFollower();
  final under = <(double, String)>[];
  final past = <Offset>[];
  var way = <Offset>[];
  double t = 0, lastArrival = 0;
  int sent = 0;
  double worst = 0, sum = 0, still = 0, longestStill = 0, hop = 0;
  int n = 0;
  static const dt = 1 / 60;

  void run(double seconds, {Offset stick = Offset.zero}) {
    for (var i = 0; i < seconds / dt; i++) {
      t += dt;
      final before = me;
      var wish = Offset.zero;
      if (way.isNotEmpty) {
        var go = paceFor(leftOf(me, way)) * dt;
        while (go > 0 && way.isNotEmpty) {
          final d = way.first - me;
          if (d.distance > go) {
            me += d / d.distance * go;
            break;
          }
          go -= d.distance;
          me = way.removeAt(0);
        }
      } else if (stick != Offset.zero) {
        me = walk.step(me, stick * dt);
        if ((me - before).distance > stick.distance * dt * .2) wish = stick;
      }
      final moved = (me - before).distance > 1e-6;
      final goal = way.isEmpty ? null : way.last;
      if (sender.due(t, moving: moved, wish: wish, goal: goal)) {
        sent++;
        // In the order they were sent, each a little early or late.
        lastArrival = math.max(
          lastArrival,
          t + delay + shaky * random.nextDouble(),
        );
        under.add((
          lastArrival,
          Footstep(
            level: place,
            at: sent,
            pos: me,
            speed: wish,
            way: [...way],
          ).encode('a'),
        ));
      }
      while (under.isNotEmpty && under.first.$1 <= t) {
        ghost.hear(Footstep.decode(under.removeAt(0).$2, 'a')!, walk);
      }
      ghost.tick(dt, walk);
      final next = ghost.chase(shown, dt);
      final went = (next - shown).distance;
      hop = math.max(hop, went / dt);
      shown = next;
      past.add(me);
      // What the other phone shows is what I did a moment ago.
      final ago = past.length - 1 - ((delay + shaky / 2 + .11) / dt).round();
      if (ago < 0) continue;
      final off = (past[ago] - shown).distance;
      worst = math.max(worst, off);
      sum += off;
      n++;
      final walkedThen = ago > 0 && past[ago] != past[ago - 1];
      still = walkedThen && went < .3 * dt ? still + dt : 0;
      longestStill = math.max(longestStill, still);
    }
  }
}

void main() {
  test('who carries whom goes along with every step', () {
    const note = CarryNote('bridal', 1234, mine: true, mirror: true);
    final data = const Footstep(level: 'fair', at: 5, carry: note).encode('a');
    final read = Footstep.decode(data, 'a')!.carry!;
    expect(
      (read.kind, read.at, read.mine, read.mirror),
      ('bridal', 1234, true, true),
    );
    expect(Footstep.decode(data.replaceAll('1234', '"x"'), 'a')!.carry, isNull);
  });

  test('two moves at the same moment: both phones choose the same one', () {
    for (final (a, b) in [(100, 200), (200, 100), (5, 5), (0, 90000)]) {
      // Phone a comes first in the alphabet.
      final onA = CarryNote.yields(a, b, first: false);
      final onB = CarryNote.yields(b, a, first: true);
      expect(onA, isNot(onB), reason: '$a $b');
    }
    // The first of two that crossed; the newest of two that did not.
    expect(CarryNote.yields(100, 200, first: true), isFalse);
    expect(CarryNote.yields(100, 90000, first: false), isTrue);
  });

  test('a step says everything the other phone needs', () {
    const s = Footstep(
      level: 'beach',
      at: 42,
      pos: Offset(1.234, -5.678),
      face: 1.5,
      busy: 'x/sofa|1',
      speed: Offset(3.1, 0),
      way: [Offset(4, 5), Offset(6, 7)],
    );
    final back = Footstep.decode(s.encode('a'), 'a')!;
    expect(back.level, 'beach');
    expect(back.at, 42);
    expect((back.pos! - s.pos!).distance, lessThan(.01));
    expect((back.face, back.busy), (1.5, 'x/sofa|1'));
    expect(back.speed, s.speed);
    expect(back.way, s.way);
    expect(Footstep.decode(s.encode('a'), 'b'), isNull);
    for (final junk in [null, '', '[]', '{"a":3}', '{"a":{"x":"y","s":[1]}}']) {
      expect(Footstep.decode(junk, 'a')?.pos, isNull, reason: '$junk');
    }
  });

  test('the two of a pair never write in the same document', () {
    for (final (a, b) in [('u1', 'u2'), ('zed', 'amy')]) {
      expect(Footstep.docOf(a, b), isNot(Footstep.docOf(b, a)));
      expect({Footstep.docOf(a, b), Footstep.docOf(b, a)}, {'pos', 'where'});
    }
  });

  for (final (name, delay, shaky) in [
    ('a good connection', .15, .05),
    ('a usual connection', .25, .15),
    ('a slow connection', .7, .3),
  ]) {
    test('the stick, over $name: I walk there as I walk here', () {
      final w = _Walk('beach', delay: delay, shaky: shaky);
      // Round in circles, turns, stops and starts.
      for (var i = 0; i < 24; i++) {
        final a = i * 1.1;
        w.run(1.0, stick: Offset(math.cos(a), math.sin(a)) * 3.1);
        if (i % 6 == 5) w.run(.8);
      }
      w.run(2);
      expect((w.shown - w.me).distance, lessThan(.02), reason: 'the end');
      expect(w.sum / w.n, lessThan(.35), reason: 'usually off by');
      expect(w.worst, lessThan(1.6), reason: 'at worst off by');
      expect(w.longestStill, lessThan(.45), reason: 'standing while I walk');
      expect(w.hop, lessThan(8.6), reason: 'no jumping about');
      expect(w.sent / w.t, lessThan(2.4), reason: 'messages a second');
    });
  }

  test('a tap: one message and they walk the whole way with me', () {
    for (final (place, goal) in [
      ('home', const Offset(-10, -5)),
      ('town', const Offset(20, -7)),
      ('mall', const Offset(8, -3)),
    ]) {
      final w = _Walk(place, shaky: .1);
      w.way = [...w.walk.path(w.me, w.walk.nearest(goal))];
      w.run(14);
      expect(w.way, isEmpty, reason: place);
      expect((w.shown - w.me).distance, lessThan(.02), reason: place);
      expect(w.worst, lessThan(.8), reason: place);
      expect(w.longestStill, lessThan(.3), reason: place);
      expect(w.sent, lessThan(14), reason: place);
    }
  });

  test('when messages stop they stop too, and never walk through a wall', () {
    final w = _Walk('home');
    w.ghost.hear(
      Footstep(level: 'home', at: 1, pos: w.me, speed: const Offset(0, -9)),
      w.walk,
    );
    for (var i = 0; i < 300; i++) {
      w.ghost.tick(1 / 60, w.walk);
      expect(w.walk.free(w.ghost.pos), isTrue);
    }
    expect(w.ghost.moving, isFalse);
  });

  test('after a very long walk fewer messages do, and it stays smooth', () {
    addTearDown(() => StepSender.today = 0);
    final w = _Walk('beach', shaky: .1);
    w.run(.1); // so the day is known
    StepSender.today = StepSender.plenty;
    final before = w.sent;
    for (var i = 0; i < 20; i++) {
      final a = i * 1.1;
      w.run(1.0, stick: Offset(math.cos(a), math.sin(a)) * 3.1);
    }
    w.run(2);
    expect((w.sent - before) / 20, lessThan(1.4));
    expect((w.shown - w.me).distance, lessThan(.02));
    expect(w.longestStill, lessThan(.6));
    expect(w.hop, lessThan(8.6));
  });

  test('standing still says nothing', () {
    final s = StepSender();
    expect(s.due(1, moving: false, wish: Offset.zero), isFalse);
    expect(s.due(2, moving: true, wish: const Offset(3, 0)), isTrue);
    expect(s.due(2.1, moving: false, wish: Offset.zero), isFalse);
    // The stop is not forgotten, only told a moment later.
    expect(s.due(2.25, moving: false, wish: Offset.zero), isTrue);
    for (var t = 3.0; t < 100; t++) {
      expect(s.due(t, moving: false, wish: Offset.zero), isFalse);
    }
  });
}
