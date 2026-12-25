import 'dart:math' as math;

import 'solid.dart';

/// One block, wherever it is turned, to see how far it goes into another.
class Solid {
  /// [at] are its eight corners: x first, then y, then z.
  Solid(this.at) {
    var m = const V3(0, 0, 0);
    for (final p in at) {
      m = m + p * .125;
    }
    mid = m;
    r = (at[0] - m).length;
    final e = [at[4] - at[0], at[2] - at[0], at[1] - at[0]];
    axes = [for (final x in e) x.unit];
    size = e.map((x) => x.length).reduce(math.min);
  }

  final List<V3> at;
  late final V3 mid;

  /// How far its corners are from the middle, and its thinnest side.
  late final double r, size;
  late final List<V3> axes;

  /// How deep this goes into [o]: the least it would have to move to be out.
  double into(Solid o) {
    if ((mid - o.mid).length > r + o.r) return 0;
    var least = 99.0;
    for (final x in [
      ...axes,
      ...o.axes,
      for (final p in axes)
        for (final q in o.axes)
          if (p.cross(q).length > .05) p.cross(q).unit,
    ]) {
      final (a0, a1) = _along(at, x);
      final (b0, b1) = _along(o.at, x);
      final over = math.min(a1, b1) - math.max(a0, b0);
      if (over <= 0) return 0;
      least = math.min(least, over);
    }
    return least;
  }

  static (double, double) _along(List<V3> at, V3 x) {
    var lo = 99.0, hi = -99.0;
    for (final p in at) {
      final d = p.dot(x);
      lo = math.min(lo, d);
      hi = math.max(hi, d);
    }
    return (lo, hi);
  }
}
