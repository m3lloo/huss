import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import 'level.dart';

double _ease(double a, double b, double t) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// One firework, the same in the films and at the fair: up from the ground,
/// open at [born] seconds, gone after three. [heart] makes a heart of it, and
/// [big] is how far away it is meant to be seen from.
Body burst(
  double t,
  double born,
  double x,
  double y,
  double z,
  int c, {
  double wide = 4.2,
  bool heart = false,
  double big = 1,
}) {
  final s = t - born;
  if (s < -1.1 || s > 3) return Body(const []);
  final polys = <Poly>[];
  void spark(double x, double y, double z, double r, int c) => addBox(
    polys,
    V3(x - r, y - r, z - r),
    V3(x + r, y + r, z + r),
    Color(0xFF000000 | c),
    finish: Finish.glow,
  );
  if (s < 0) {
    final k = 1 + s / 1.1;
    for (var i = 0; i < 3; i++) {
      spark(
        x + .1 * big * math.sin(k * 20 + i),
        y * (1 - (1 - k) * (1 - k)) - i * .5 * big,
        z,
        (.2 - i * .05) * big,
        0xFFE9B0,
      );
    }
    return Body(polys);
  }
  final open = 1 - math.exp(-s * 3.2), fade = 1 - _ease(1.6, 3, s);
  final drop = .32 * big * s * s;
  final n = heart ? 34 : 30;
  for (var i = 0; i < n; i++) {
    final double dx, dy, dz;
    if (heart) {
      final a = i / n * 2 * math.pi;
      dx = math.pow(math.sin(a), 3).toDouble();
      dy =
          (13 * math.cos(a) -
              5 * math.cos(2 * a) -
              2 * math.cos(3 * a) -
              math.cos(4 * a)) /
          15;
      dz = 0;
    } else {
      // Spread evenly over a ball.
      final v = 1 - 2 * (i + .5) / n, a = i * 2.399963;
      final r = math.sqrt(1 - v * v);
      (dx, dy, dz) = (r * math.cos(a), v, r * math.sin(a));
    }
    final glint = .75 + .25 * math.sin(t * 22 + i * 1.9);
    spark(
      x + dx * wide * open,
      y + dy * wide * open - drop * (heart ? .4 : 1),
      z + dz * wide * open,
      .27 * big * fade * glint * (heart ? 1.2 : 1),
      i % 5 == 0 ? 0xFFF6DC : c,
    );
  }
  return Body(polys);
}
