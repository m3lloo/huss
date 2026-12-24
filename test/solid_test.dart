import 'dart:math' as math;

import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';

/// How far along the ray from [eye] the face [q] is hit, or null for a miss.
/// Hits within a whisker of an edge are skipped: either neighbour is right.
double? _hit(Poly q, V3 eye, V3 dir) {
  final down = q.n.dot(dir);
  if (down >= -1e-9) return null;
  final t = (q.d - q.n.dot(eye)) / down;
  if (t <= 0) return null;
  final at = eye + dir * t;
  final p = q.pts;
  final count = p.length ~/ 3;
  var sign = 0;
  for (var i = 0; i < count; i++) {
    final a = V3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2]);
    final j = (i + 1) % count;
    final b = V3(p[j * 3], p[j * 3 + 1], p[j * 3 + 2]);
    final side = (b - a).unit.cross(at - a).dot(q.n);
    if (side.abs() < 1e-3) return null;
    final s = side > 0 ? 1 : -1;
    if (sign == 0) sign = s;
    if (s != sign) return null;
  }
  return t;
}

/// Shoots rays at the scene and checks that what is painted last at each spot
/// is what is really nearest there.
int _wrongSpots(
  SolidTree? tree,
  V3 eye,
  math.Random r, {
  List<Poly> moving = const [],
  int rays = 60,
  List<Clump>? clumps,
  V3 centre = const V3(0, 2.8, 0),
}) {
  final drawn = <Poly>[];
  clumps == null
      ? SolidTree.visit(tree, eye, drawn.add, moving)
      : visitClumps(tree, eye, drawn.add, clumps, drawn.add);
  var wrong = 0;
  for (var i = 0; i < rays; i++) {
    final aim =
        centre +
        V3(
          (r.nextDouble() - .5) * 3.4,
          (r.nextDouble() - .5) * 6,
          (r.nextDouble() - .5) * 1.4,
        );
    final dir = (aim - eye).unit;
    double? last;
    var nearest = double.infinity;
    for (final q in drawn) {
      final t = _hit(q, eye, dir);
      if (t == null) continue;
      last = t;
      nearest = math.min(nearest, t);
    }
    if (last != null && last > nearest + 2e-3) wrong++;
  }
  return wrong;
}

V3 _eye(double yaw, double pitch, [double dist = 16]) =>
    const V3(0, 2.8, 0) +
    V3(
          math.sin(yaw) * math.cos(pitch),
          math.sin(pitch),
          math.cos(yaw) * math.cos(pitch),
        ) *
        dist;

BlockyCharacterPainter _random(math.Random r) => BlockyCharacterPainter(
  config: AvatarConfig.random(r),
  arms: r.nextDouble(),
  mouth: r.nextDouble(),
  swing: r.nextDouble() * 2 - 1,
  armsForward: r.nextDouble(),
  sit: r.nextBool() ? r.nextDouble() : 0,
  knee: r.nextDouble(),
  footPop: r.nextDouble(),
);

void main() {
  test('any outfit in any pose is solid from every side', () {
    final r = math.Random(11);
    var wrong = 0;
    for (var i = 0; i < 90; i++) {
      final eye = _eye(r.nextDouble() * 6.28, r.nextDouble() * .7);
      final tree = SolidTree.build(_random(r).faces(eye: eye));
      wrong += _wrongSpots(tree, eye, r);
    }
    expect(wrong, 0);
  });

  test('a still figure is solid all the way round from one tree', () {
    final r = math.Random(5);
    var wrong = 0;
    for (var i = 0; i < 12; i++) {
      final tree = SolidTree.build(
        BlockyCharacterPainter(config: AvatarConfig.random(r)).faces(),
      );
      for (var k = 0; k < 8; k++) {
        wrong += _wrongSpots(tree, _eye(k * .785, .15), r, rays: 40);
      }
    }
    expect(wrong, 0);
  });

  test('two hugging bodies and furniture never draw through each other', () {
    final r = math.Random(3);
    final still = <Poly>[];
    addBox(
      still,
      const V3(-1.5, 0, -1),
      const V3(1.5, 1, .6),
      const Color(0xFFFF8800),
    );
    addBox(
      still,
      const V3(-1.5, 1, -1),
      const V3(1.5, 3, -.6),
      const Color(0xFFFF8800),
    );
    final tree = SolidTree.build(still);
    var wrong = 0;
    for (var i = 0; i < 25; i++) {
      final eye = _eye(r.nextDouble() * 6.28, .3);
      final gap = r.nextDouble() * .9;
      final pair = [
        for (final s in [-1.0, 1.0])
          _random(r).faces(
            eye: eye,
            place: (p) => V3(s * gap + s * p.z, p.y, -s * p.x + .3),
          ),
      ];
      wrong += _wrongSpots(tree, eye, r, moving: [for (final p in pair) ...p]);
      // Sorted as one lump each, as the films do: just as right.
      wrong += _wrongSpots(
        tree,
        eye,
        r,
        clumps: [for (final p in pair) Clump(p), Clump(const [])],
      );
    }
    expect(wrong, 0);
  });

  test('no hat leaves a head of hair looking bald', () {
    const hats = [1, 6, 14, 15, 25, 30, 39];
    const bald = 3;
    for (var hair = 0; hair < AvatarConfig.hairStyleCount; hair++) {
      if (hair == bald) continue;
      for (final hat in hats) {
        final c = AvatarConfig(hair: hair, hairColor: 6, accessory: hat);
        for (final yaw in [0.0, 1.57, 3.14, 4.71]) {
          final eye = _eye(yaw, .05);
          final drawn = <Poly>[];
          SolidTree.visit(
            SolidTree.build(BlockyCharacterPainter(config: c).faces()),
            eye,
            drawn.add,
          );
          var seen = false;
          for (var u = -.9; u <= .9 && !seen; u += .06) {
            for (var y = 4.1; y <= 5.4 && !seen; y += .05) {
              final side = V3(math.cos(yaw), 0, -math.sin(yaw));
              final dir = (side * u + V3(0, y, 0) - eye).unit;
              Poly? top;
              for (final q in drawn) {
                if (_hit(q, eye, dir) != null) top = q;
              }
              final blue = AvatarConfig.hairColors[6];
              if (top != null) {
                final c = Color(top.argb);
                seen =
                    (c.r / c.b - blue.r / blue.b).abs() < .06 &&
                    (c.g / c.b - blue.g / blue.b).abs() < .06;
              }
            }
          }
          expect(seen, isTrue, reason: 'hair $hair, hat $hat, from $yaw');
        }
      }
    }
  });
}
