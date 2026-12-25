part of 'food.dart';

// What food is made of. Nothing one eats is a plain block: things are turned
// like on a wheel, bent like a noodle or cut out of a sheet.

const _tau = math.pi * 2;

typedef _Put = V3 Function(V3);
typedef _Line = List<(double, double)>;

/// The same number for the same [i], anywhere from 0 to 1.
double _any(int i) {
  final v = math.sin(i * 12.9898 + 4.1) * 43758.5453;
  return v - v.floorToDouble();
}

double _around(int i, double by) => (_any(i) - .5) * 2 * by;

/// Moves a shape made round the middle: tipped forward, rolled to the side,
/// turned, and then to where it lies.
_Put _to(
  double x,
  double y,
  double z, {
  double turn = 0,
  double tip = 0,
  double roll = 0,
  double k = 1,
}) {
  final ct = math.cos(tip), st = math.sin(tip);
  final cr = math.cos(roll), sr = math.sin(roll);
  final cy = math.cos(turn), sy = math.sin(turn);
  return (p) {
    final a = p.y * ct - p.z * st, b = p.y * st + p.z * ct;
    final c = p.x * cr - a * sr, d = p.x * sr + a * cr;
    return V3(x + k * (c * cy + b * sy), y + k * d, z + k * (b * cy - c * sy));
  };
}

Shaped _form(
  int c,
  List<Poly> Function(_Put put) make, [
  (Box, Box) Function()? halves,
]) {
  // Worked out once; after that the corners only have to be moved.
  final base = make((p) => p);
  final corners = [
    for (final q in base)
      [
        for (var i = 0; i < q.pts.length; i += 3)
          V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]),
      ],
  ];
  var x0 = 9.0, y0 = 9.0, z0 = 9.0, x1 = -9.0, y1 = -9.0, z1 = -9.0;
  for (final v in corners) {
    for (final p in v) {
      x0 = math.min(x0, p.x);
      x1 = math.max(x1, p.x);
      y0 = math.min(y0, p.y);
      y1 = math.max(y1, p.y);
      z0 = math.min(z0, p.z);
      z1 = math.max(z1, p.z);
    }
  }
  List<Poly> faces(_Put put) => [
    for (final (i, q) in base.indexed)
      ?Poly.from(
        [for (final p in corners[i]) put(p)],
        put(corners[i][0] - q.n * .004),
        Color(q.argb),
        q.finish,
      ),
  ];
  return Shaped(
    x0,
    x1,
    y0,
    y1,
    z0,
    z1,
    Color(0xFF000000 | c),
    faces,
    halves: halves,
  );
}

/// Turned on a wheel round [x], [z]: [line] is how far out and how high, from
/// the middle below, round the outside, to the middle on top. Going out, up, in
/// and down again makes a bowl. [from] and [to] cut a slice out of it. [cs] are
/// the colours of the steps of the line, [paint] knows even better.
Shaped _lathe(
  double x,
  double z,
  _Line line,
  int c, {
  int n = 12,
  double sx = 1,
  double sz = 1,
  double from = 0,
  double to = _tau,
  List<int>? cs,
  int Function(int step, int side)? paint,
  double Function(int side)? bump,
  _Put? at,
}) {
  final span = to - from, full = span > _tau - .01;
  final m = full ? n : math.max(1, (n * span / _tau).round());
  List<Poly> make(_Put put) {
    final out = <Poly>[];
    V3 go(V3 v) => put(at == null ? v : at(v));
    V3 p(double r, double y, int i) {
      final a = from + span * i / m;
      final k = bump == null ? r : r * bump(full ? i % m : i);
      return V3(x + math.cos(a) * k * sx, y, z + math.sin(a) * k * sz);
    }

    void face(List<V3> v, V3 inside, int c) {
      final q = Poly.from(
        [for (final e in v) go(e)],
        go(inside),
        Color(0xFF000000 | c),
      );
      if (q != null) out.add(q);
    }

    for (var s = 0; s + 1 < line.length; s++) {
      final (r0, y0) = line[s];
      final (r1, y1) = line[s + 1];
      final dr = r1 - r0, dy = y1 - y0, len = math.sqrt(dr * dr + dy * dy);
      if (len < 1e-6) continue;
      final col = cs == null ? c : cs[math.min(s, cs.length - 1)];
      if (dy.abs() < 1e-6 &&
          (r0 == 0 || r1 == 0) &&
          paint == null &&
          (full || span < math.pi + .01)) {
        final v = [
          for (var i = 0; i < (full ? m : m + 1); i++)
            p(math.max(r0, r1), y0, i),
          if (!full) V3(x, y0, z),
        ];
        face(v, v[0] + V3(0, r1 == 0 ? -.01 : .01, 0), col);
        continue;
      }
      for (var i = 0; i < m; i++) {
        final a = from + span * (i + .5) / m;
        final v = [
          p(r0, y0, i),
          if (r0 != 0) p(r0, y0, i + 1),
          p(r1, y1, i + 1),
          if (r1 != 0) p(r1, y1, i),
        ];
        final mid = v.reduce((a, b) => a + b) * (1 / v.length);
        final o = V3(math.cos(a) * dy / len, -dr / len, math.sin(a) * dy / len);
        face(v, mid - o * .004, paint?.call(s, i) ?? col);
      }
    }
    if (!full) {
      // Where it was cut one sees every layer.
      final a = from + span / 2;
      for (final i in [0, m]) {
        for (var s = 0; s + 1 < line.length; s++) {
          final (r0, y0) = line[s];
          final (r1, y1) = line[s + 1];
          if (y1 - y0 < 1e-6) continue;
          final v = [
            V3(x, y0, z),
            if (r0 != 0) p(r0, y0, i),
            if (r1 != 0) p(r1, y1, i),
            V3(x, y1, z),
          ];
          if (v.length < 3) continue;
          face(
            v,
            V3(
              x + math.cos(a) * .01 * sx,
              (y0 + y1) / 2,
              z + math.sin(a) * .01 * sz,
            ),
            cs == null ? c : cs[math.min(s, cs.length - 1)],
          );
        }
      }
    }
    return out;
  }

  Shaped part(double a, double b) => _lathe(
    x,
    z,
    line,
    c,
    n: n,
    sx: sx,
    sz: sz,
    from: a,
    to: b,
    cs: cs,
    paint: paint,
    bump: bump,
    at: at,
  );
  return _form(
    c,
    make,
    () => (part(from, from + span / 2), part(from + span / 2, to)),
  );
}

/// A tin: straight or tapered.
_Line _can(double r0, double r1, double y, double h) => [
  (0, y),
  (r0, y),
  (r1, y + h),
  (0, y + h),
];

/// Round at the edges, like a patty.
_Line _pill(double r, double y, double h) => [
  (0, y),
  (r * .86, y),
  (r, y + h * .32),
  (r, y + h * .68),
  (r * .86, y + h),
  (0, y + h),
];

/// Flat below and round on top.
_Line _bump(double r, double y, double h) => [
  (0, y),
  (r * .94, y),
  (r, y + h * .24),
  (r * .84, y + h * .64),
  (r * .48, y + h * .92),
  (0, y + h),
];

/// Only the top of something.
Shaped _disc(double x, double z, double r, double y, int c, {int n = 12}) =>
    _lathe(x, z, [(r, y), (0, y)], c, n: n);

/// A ball that lies on [y].
Shaped _ball(
  double x,
  double z,
  double r,
  double y,
  int c, {
  int n = 9,
  int rings = 5,
  double squash = 1,
  double sx = 1,
  double sz = 1,
  double Function(int side)? bump,
  int Function(int step, int side)? paint,
  _Put? at,
}) => _lathe(
  x,
  z,
  [
    for (var k = 0; k <= rings; k++)
      (
        k == 0 || k == rings
            ? 0
            : r * math.cos(-math.pi / 2 + math.pi * k / rings),
        y + r * squash * (1 + math.sin(-math.pi / 2 + math.pi * k / rings)),
      ),
  ],
  c,
  n: n,
  sx: sx,
  sz: sz,
  bump: bump,
  paint: paint,
  at: at,
);

/// A berry, a kernel, a grain: tiny.
Shaped _bead(double x, double y, double z, double r, int c, {int n = 4}) =>
    _lathe(x, z, [(0, y), (r, y + r * .9), (0, y + r * 1.9)], c, n: n);

/// Something fried or torn, never twice the same.
Shaped _lump(
  double x,
  double z,
  double r,
  double y,
  int c, {
  int seed = 0,
  double squash = .8,
  double sx = 1,
  double sz = 1,
  int n = 7,
  _Put? at,
}) => _ball(
  x,
  z,
  r,
  y,
  c,
  n: n,
  rings: 4,
  squash: squash,
  sx: sx,
  sz: sz,
  bump: (i) => .84 + .3 * _any(seed * 17 + i),
  at: at,
);

/// Along [path], [r] thick, or as thick as [fat] says from its start (0) to its
/// end (1): noodles, sausages, straws.
Shaped _tube(
  List<V3> path,
  double r,
  int c, {
  int n = 5,
  double Function(double t)? fat,
  int Function(int step, int side)? paint,
  bool caps = true,
  bool under = true,
  _Put? at,
}) => _form(c, (put) {
  final out = <Poly>[];
  V3 go(V3 v) => put(at == null ? v : at(v));
  final rings = <List<V3>>[];
  V3? last;
  for (var i = 0; i < path.length; i++) {
    final d =
        (path[math.min(i + 1, path.length - 1)] - path[math.max(i - 1, 0)])
            .unit;
    // Every ring goes on from the one before it: one that starts anew in a
    // bend turns round, and the tube is wrung flat there.
    final up = d.y.abs() > .9 ? const V3(1, 0, 0) : const V3(0, 1, 0);
    final along = last == null ? 0.0 : last.dot(d);
    final u = last == null || along.abs() > .98
        ? d.cross(up).unit
        : (last - d * along).unit;
    final v = u.cross(d);
    last = u;
    final w = r * (fat?.call(i / (path.length - 1)) ?? 1);
    rings.add([
      for (var k = 0; k < n; k++)
        path[i] +
            u * (w * math.cos(_tau * (k + .5) / n)) +
            v * (w * math.sin(_tau * (k + .5) / n)),
    ]);
  }
  void face(List<V3> v, V3 inside, int c) {
    final q = Poly.from(
      [for (final e in v) go(e)],
      go(inside),
      Color(0xFF000000 | c),
    );
    // Nobody sees the underside of what lies in a bowl.
    if (q != null && (under || q.n.y > -.2)) out.add(q);
  }

  for (var i = 0; i + 1 < path.length; i++) {
    final mid = (path[i] + path[i + 1]) * .5;
    for (var k = 0; k < n; k++) {
      final j = (k + 1) % n;
      face(
        [rings[i][k], rings[i][j], rings[i + 1][j], rings[i + 1][k]],
        mid,
        paint?.call(i, k) ?? c,
      );
    }
  }
  if (caps) {
    face(rings.first, path[1], paint?.call(0, 0) ?? c);
    face(
      rings.last,
      path[path.length - 2],
      paint?.call(path.length - 2, 0) ?? c,
    );
  }
  return out;
});

/// Cut out of a sheet [h] thick: [shape] as seen from above, going round it.
/// The rim gets smaller by [top] on its way up.
Shaped _sheet(
  List<(double, double)> shape,
  double y,
  double h,
  int c, {
  double top = 1,
  int? side,
  _Put? at,
}) => _form(c, (put) {
  final out = <Poly>[];
  V3 go(V3 v) => put(at == null ? v : at(v));
  var mx = 0.0, mz = 0.0;
  for (final (x, z) in shape) {
    mx += x / shape.length;
    mz += z / shape.length;
  }
  final low = [for (final (x, z) in shape) V3(x, y, z)];
  final high = [
    for (final (x, z) in shape)
      V3(mx + (x - mx) * top, y + h, mz + (z - mz) * top),
  ];
  final inside = go(V3(mx, y + h / 2, mz));
  void face(List<V3> v, int c) {
    final q = Poly.from(
      [for (final e in v) go(e)],
      inside,
      Color(0xFF000000 | c),
    );
    if (q != null) out.add(q);
  }

  face(high, c);
  face(low, side ?? c);
  for (var i = 0; i < shape.length; i++) {
    final j = (i + 1) % shape.length;
    face([low[i], low[j], high[j], high[i]], side ?? c);
  }
  return out;
});

/// A rectangle with its corners cut.
List<(double, double)> _card(double w, double d, [double cut = .03]) => [
  (-w / 2 + cut, -d / 2),
  (w / 2 - cut, -d / 2),
  (w / 2, -d / 2 + cut),
  (w / 2, d / 2 - cut),
  (w / 2 - cut, d / 2),
  (-w / 2 + cut, d / 2),
  (-w / 2, d / 2 - cut),
  (-w / 2, -d / 2 + cut),
];

/// Three corners, a little blunt: [r] from the middle to each.
List<(double, double)> _three(double r, [double blunt = .16]) => [
  for (var i = 0; i < 3; i++)
    for (final s in [-1, 1])
      () {
        final a = -math.pi / 2 + i * _tau / 3 + s * blunt;
        return (math.cos(a) * r, math.sin(a) * r);
      }(),
];

/// A block put anywhere, at any angle.
Shaped _cut(double w, double h, double d, int c, _Put at, {int? side}) =>
    _sheet(
      [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)],
      0,
      h,
      c,
      side: side,
      at: at,
    );

/// A little heart lying on [y], pointing at whoever eats it.
List<Box> _heart(double x, double z, double k, double y, int c) => [
  for (final s in [-1, 1])
    _sheet(
      [
        (x, z - .35 * k),
        (x + s * .28 * k, z - .62 * k),
        (x + s * .58 * k, z - .48 * k),
        (x + s * .62 * k, z - .12 * k),
        (x, z + .62 * k),
      ],
      y,
      .008,
      c,
    ),
];
