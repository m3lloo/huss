import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/uses.dart';

/// Two people on one thing must not sit inside each other.
const _builds = [
  AvatarConfig(skin: 2, hairColor: 1),
  AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1),
  AvatarConfig(skin: 3, shirt: 4, body: 2),
];

const _wheel = 'wheelbase';

/// Where both of them are on [id], [t] seconds in, in the thing's own space
/// (around the middle of the cabin on the wheel).
List<Actor> _pair(
  String id,
  AvatarConfig a,
  AvatarConfig b,
  double t, {
  V3 around = const V3(0, 0, 0),
}) {
  final u = usesOf[id]!;
  return [
    for (final (i, c) in [a, b].indexed)
      () {
        final at = id == _wheel
            ? GiantWheel.rider(0, i) - GiantWheel.cabin(0, 0)
            : u.seats[i];
        final tuck = tuckOn(u, i, both: true);
        return actorOf(
          doingPose(
            u.doing!,
            t,
            at + around,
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
    expect(_shared, containsAll(['sofa', 'bed', 'log', 'parkbench', _wheel]));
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

  test('two people fit in a cabin of the wheel', () {
    for (final a in _builds) {
      final [p, q] = _pair(_wheel, a, a, 2);
      expect(_span(p).$1, greaterThan(-1.2));
      expect(_span(q).$2, lessThan(1.2));
      expect(_top(p), lessThan(GiantWheel.cabinRoof));
    }
  });

  test('the cabins never touch each other', () {
    // Roof to floor, and the width of the roof.
    const high = GiantWheel.cabinRoof + .12 + .75, wide = 1.27 * 2;
    for (var t = 0.0; t < GiantWheel.lap; t += .25) {
      for (var i = 0; i < GiantWheel.cabins; i++) {
        final d =
            GiantWheel.cabin(t, i) -
            GiantWheel.cabin(t, (i + 1) % GiantWheel.cabins);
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
          final high = id == _wheel ? .6 : 1.3;
          final mid = id == _wheel ? GiantWheel.cabin(0, 0) : const V3(0, 0, 0);
          final cam = RoomCamera(
            yaw: yaw,
            pitch: usesOf[id]!.doing == Doing.lie ? .8 : .25,
            dist: id == _wheel ? 6.2 : 7,
            target: mid + V3(0, high, 0),
          ).at(size);
          final still = id == _wheel
              ? GiantWheel().at(0, 0, const []).first.polys
              : modelFaces(furnitureFor(id), (p) => p);
          final batch = SolidBatch(cam, light: sunlight, size: size);
          SolidTree.visit(SolidTree.build(still), cam.eye, batch.still, [
            for (final a in _pair(id, _builds[0], _builds[1], 2, around: mid))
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
