import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/fit.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/rides.dart';
import 'package:huss/features/together/world/uses.dart';

/// Two people on one thing must not sit inside each other.
const _builds = [
  AvatarConfig(skin: 2, hairColor: 1),
  AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1),
  AvatarConfig(skin: 3, shirt: 4, body: 2),
];

/// Where both of them are on [id], [t] seconds in, in the thing's own space.
List<Actor> _pair(String id, AvatarConfig a, AvatarConfig b, double t) {
  final u = usesOf[id]!;
  return [
    for (final (i, c) in [a, b].indexed)
      () {
        final at = u.seats[i];
        final tuck = tuckOn(u, i, both: true);
        return actorOf(
          doingPose(
            u.doing!,
            t,
            at,
            u.face,
            seed: i.toDouble(),
            tuckLeft: tuck.left,
            tuckRight: tuck.right,
          ),
          c,
        );
      }(),
  ];
}

(double, double) _span(Actor a) {
  var lo = double.infinity, hi = -double.infinity;
  for (final q in a.faces(null)) {
    for (var i = 0; i < q.pts.length; i += 3) {
      lo = math.min(lo, q.pts[i]);
      hi = math.max(hi, q.pts[i]);
    }
  }
  return (lo, hi);
}

/// Whoever is in seat [n] of [r] at [t], as wild as it gets with [thrill].
Actor _rider(Ride r, double t, int n, AvatarConfig c, double thrill) {
  final f = r.seat(t, n);
  final u = usesOf[rides.entries.firstWhere((e) => e.value == r).key]!;
  final tuck = r.tuck(n, both: true);
  return actorOf(
    doingPose(
      Doing.ride,
      t,
      const V3(0, 0, 0),
      0,
      seed: n.toDouble(),
      tuckLeft: tuck.left,
      tuckRight: tuck.right,
      thrill: thrill,
      roomy: u.roomy,
      stretched: u.stretched,
    ),
    c,
  ).copyWith(pos: f.o, facing: 0, stage: f.put);
}

/// How far [a] and [b] are inside each other, seen along whichever of [ways]
/// keeps them apart best.
double _inside(Actor a, Actor b, List<V3> ways) {
  List<V3> points(Actor x) => [
    for (final q in x.faces(null))
      for (var i = 0; i < q.pts.length; i += 3)
        V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]),
  ];
  final p = points(a), q = points(b);
  var best = double.infinity;
  for (final w in ways) {
    final over =
        p.map((v) => v.dot(w)).reduce(math.max) -
        q.map((v) => v.dot(w)).reduce(math.min);
    best = math.min(best, over);
  }
  return best;
}

double _top(Actor a) => a
    .faces(null)
    .expand((q) => [for (var i = 1; i < q.pts.length; i += 3) q.pts[i]])
    .reduce(math.max);

final _shared = [
  for (final e in usesOf.entries)
    if (e.value.doing != null && e.value.seats.length == 2) e.key,
];

void main() {
  test('nobody sits in anybody', () {
    expect(_shared, containsAll(['sofa', 'bed', 'log', 'parkbench']));
    for (final id in _shared) {
      // In the bath they sit one behind the other.
      if (id == 'bathtub') continue;
      for (final a in _builds) {
        for (final b in _builds) {
          for (final t in [0.0, 1.3, 2.9, 5.1, 8.2]) {
            final [p, q] = _pair(id, a, b, t);
            final over = _span(p).$2 - _span(q).$1;
            expect(
              over,
              lessThan(.03),
              reason: '$id, builds ${a.body} and ${b.body}, at $t s',
            );
          }
        }
      }
    }
  });

  test('whoever lies down fits on it, hat and all, with the face free', () {
    final beds = [
      for (final e in usesOf.entries)
        if (e.value.doing == Doing.lie) e,
    ];
    expect(beds, hasLength(4));
    final looks = [
      ..._builds,
      for (var i = 0; i < AvatarConfig.hairStyleCount; i++)
        AvatarConfig(hair: i),
      for (var i = 0; i < 31; i++) AvatarConfig(extras: 1 << i),
    ];
    for (final MapEntry(key: id, value: u) in beds) {
      final boxes = furnitureFor(id).boxes;
      final wide = boxes.map((b) => b.x1).reduce(math.max);
      // The board at the head stands up higher than the pillow.
      final board = [
        for (final b in boxes)
          if (b.y1 > 1.2) b.z1,
        boxes.map((b) => b.z0).reduce(math.min),
      ].first;
      for (final (i, look) in looks.indexed) {
        for (final (n, seat) in u.seats.indexed) {
          final tuck = tuckOn(u, n, both: true);
          expect((tuck.left, tuck.right), (0, 0));
          final faces = actorOf(
            doingPose(u.doing!, 1, seat, u.face, seed: n.toDouble()),
            look,
          ).faces(null);
          for (final q in faces) {
            for (var k = 0; k < q.pts.length; k += 3) {
              final why = '$id, look $i, seat $n';
              expect(q.pts[k + 2], greaterThan(board - .02), reason: why);
              expect(q.pts[k].abs(), lessThan(wide + .05), reason: why);
            }
          }
        }
      }
    }
  });

  test('there is a use for every ride and a ride for every use', () {
    expect({
      for (final e in usesOf.entries)
        if (e.value.doing == Doing.ride) e.key,
    }, rides.keys.toSet());
    for (final r in rides.values) {
      expect(r.seats.isEven, isTrue, reason: r.name);
      expect(r.board(3) % 2, 0, reason: r.name);
    }
  });

  test('close together at the fireworks, but not in each other', () {
    const show = Fireworks();
    final wrong = <String, double>{};
    for (var i = 0; i < _builds.length; i++) {
      final a = _builds[i], b = _builds[(i + 1) % _builds.length];
      for (var t = 0.0; t < show.trip; t += .25) {
        List<(String, Solid)> parts(int n, AvatarConfig c) => [
          for (final q in actorOf(show.plays(t, n, both: true), c).blocks)
            if (Solid(q.at) case final s when s.size > .1) (q.limb, s),
        ];
        for (final (m, u) in parts(0, a)) {
          for (final (n, v) in parts(1, b)) {
            final deep = u.into(v);
            final most = switch ((m, n)) {
              ('head', 'head') => .05,
              // One hand in the other.
              ('arm', 'arm') => .4,
              _ when m == 'arm' || n == 'arm' => .27,
              ('leg', 'leg') => .28,
              _ => .1,
            };
            if (deep > most) {
              final key = '$m/$n of $i at ${t ~/ 5 * 5} s';
              wrong[key] = (wrong[key] ?? 0) + .25;
            }
          }
        }
      }
    }
    wrong.removeWhere((_, long) => long < .5);
    expect(wrong, isEmpty);
  });

  for (final MapEntry(key: id, value: r) in rides.entries) {
    // Not in a seat but on a blanket: that is the test above.
    if (r is Fireworks) continue;
    test('nobody sits in anybody on the $id', () {
      final long = r.trip == 0 ? 40.0 : r.trip;
      for (final part in const [0.0, .23, .41, .62, .8, .97]) {
        final t = long * part;
        final frames = [for (var n = 0; n < r.seats; n++) r.seat(t, n)];
        for (var n = 0; n < r.seats; n++) {
          for (var m = n + 1; m < r.seats; m++) {
            final apart = frames[m].o - frames[n].o;
            // Together, or in the seats next to it.
            if (apart.length > 2.4) continue;
            final a = _builds[(n + m) % 3], b = _builds[(n + 1) % 3];
            for (final wild in const [0.0, 1.0]) {
              final over = _inside(
                _rider(r, t, n, a, wild),
                _rider(r, t, m, b, wild),
                [
                  apart.unit,
                  for (final f in [frames[n], frames[m]])
                    for (final w in [f.x, f.y, f.z])
                      if (w.dot(apart) >= 0) w else w * -1,
                ],
              );
              expect(
                over,
                lessThan(.05),
                reason: '$id, seats $n and $m at $t s, thrill $wild',
              );
            }
          }
        }
      }
    });
  }

  test('two people fit in a cabin of the wheel, with room', () {
    final r = rides['wheelbase']!;
    final mid = WheelRide.cabin(2, 0);
    for (final a in _builds) {
      final p = _rider(r, 2, 0, a, 0), q = _rider(r, 2, 1, a, 0);
      expect(_span(p).$1 - mid.x, greaterThan(-WheelRide.cabinSide));
      expect(_span(q).$2 - mid.x, lessThan(WheelRide.cabinSide));
      // Not squeezed: the arms hang down, and there is air between the two.
      expect(_span(q).$1 - _span(p).$2, greaterThan(.05));
      expect((p.tuckLeft, p.tuckRight), (0, 0));
      expect(p.reach, lessThan(.12));
      expect(_top(p) - mid.y, lessThan(WheelRide.cabinRoof));
    }
  });

  test('the cabins never touch each other', () {
    // Roof to floor, and the width of the roof.
    const high = WheelRide.cabinRoof + .12 + .75,
        wide = (WheelRide.cabinSide + .07) * 2;
    for (var t = 0.0; t < WheelRide.lap; t += .25) {
      for (var i = 0; i < WheelRide.cabins; i++) {
        final d =
            WheelRide.cabin(t, i) -
            WheelRide.cabin(t, (i + 1) % WheelRide.cabins);
        expect(d.x.abs() > wide || d.y.abs() > high, isTrue, reason: '$t $i');
      }
    }
  });

  testWidgets('shots', (tester) async {
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final c = Canvas(rec)..drawColor(const Color(0xFFDDEBF5), BlendMode.src);
      const s = 420.0;
      for (final (i, id) in _shared.indexed) {
        for (final (j, yaw) in [.0, .7].indexed) {
          c.save();
          c.translate((i % 4) * s * 2 + j * s, (i ~/ 4) * s);
          c.clipRect(const Rect.fromLTWH(0, 0, s, s));
          const size = Size(s, s);
          final cam = RoomCamera(
            yaw: yaw,
            pitch: usesOf[id]!.doing == Doing.lie ? .8 : .25,
            dist: 7,
            target: const V3(0, 1.3, 0),
          ).at(size);
          final still = modelFaces(furnitureFor(id), (p) => p);
          final batch = SolidBatch(cam, light: sunlight, size: size);
          SolidTree.visit(SolidTree.build(still), cam.eye, batch.still, [
            for (final a in _pair(id, _builds[0], _builds[1], 2))
              ...a.faces(cam.eye),
          ], batch.add);
          batch.flush(c);
          c.restore();
        }
      }
      final img = await rec.endRecording().toImage(
        (s * 8).round(),
        (s * (_shared.length / 4).ceil()).round(),
      );
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('${Platform.environment['SHOT_DIR']}/seats.png')
          .writeAsBytesSync(d!.buffer.asUint8List());
    });
  }, skip: Platform.environment['SHOTS'] == null);
}
