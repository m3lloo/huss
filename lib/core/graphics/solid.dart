import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui'
    show BlendMode, Canvas, Color, Offset, Paint, Size, VertexMode, Vertices;

/// A point or direction in 3D. y is up.
class V3 {
  const V3(this.x, this.y, this.z);
  final double x, y, z;
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V3 get unit {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }
}

/// How a face takes the light.
enum Finish {
  /// Shaded by its direction and darker near the ground.
  lit,

  /// Full brightness (lamps, flames, screens).
  glow,

  /// Exactly its own colour (eyes, mouths).
  flat,
}

/// One flat convex face of a solid.
class Poly {
  Poly._(this.pts, this.n, this.d, this.argb, this.finish, this.cut);

  /// Null when the corners do not span an area. The normal points away from
  /// [inside], a point within the solid.
  static Poly? from(
    List<V3> corners,
    V3 inside,
    Color color, [
    Finish finish = Finish.lit,
  ]) {
    var n = (corners[1] - corners[0]).cross(corners[2] - corners[1]);
    if (n.length < 1e-9) return null;
    n = n.unit;
    if (n.dot(corners[0] - inside) < 0) n = n * -1;
    final pts = Float64List(corners.length * 3);
    for (var i = 0; i < corners.length; i++) {
      pts[i * 3] = corners[i].x;
      pts[i * 3 + 1] = corners[i].y;
      pts[i * 3 + 2] = corners[i].z;
    }
    return Poly._(pts, n, n.dot(corners[0]), color.toARGB32(), finish, false);
  }

  final Float64List pts;
  final V3 n;
  final double d;
  final int argb;
  final Finish finish;

  /// A piece of a larger face.
  final bool cut;

  /// The thing it is part of, for things that can fade out of the way.
  Object? of;

  /// The colour at each corner under the light it was last drawn in. Kept for
  /// things that stand still, which look the same from everywhere.
  Int32List? _lit;
  int _litBy = 0;

  bool facing(V3 eye) => n.dot(eye) > d;
}

const _eps = 1e-5;

/// Sorts [q] against the plane ([n], [d]), splitting it when it crosses.
void _split(
  Poly q,
  V3 n,
  double d,
  List<Poly> same,
  List<Poly> front,
  List<Poly> back,
) {
  final p = q.pts;
  final count = p.length ~/ 3;
  var pos = false, neg = false;
  for (var i = 0; i < p.length; i += 3) {
    final s = n.x * p[i] + n.y * p[i + 1] + n.z * p[i + 2] - d;
    if (s > _eps) {
      pos = true;
    } else if (s < -_eps) {
      neg = true;
    }
  }
  if (!pos && !neg) {
    same.add(q);
  } else if (!neg) {
    front.add(q);
  } else if (!pos) {
    back.add(q);
  } else {
    final f = <double>[], b = <double>[];
    for (var i = 0; i < count; i++) {
      final a = i * 3, c = ((i + 1) % count) * 3;
      final sa = n.x * p[a] + n.y * p[a + 1] + n.z * p[a + 2] - d;
      final sc = n.x * p[c] + n.y * p[c + 1] + n.z * p[c + 2] - d;
      if (sa >= -_eps) f.addAll([p[a], p[a + 1], p[a + 2]]);
      if (sa <= _eps) b.addAll([p[a], p[a + 1], p[a + 2]]);
      if ((sa > _eps && sc < -_eps) || (sa < -_eps && sc > _eps)) {
        final t = sa / (sa - sc);
        final x = p[a] + (p[c] - p[a]) * t;
        final y = p[a + 1] + (p[c + 1] - p[a + 1]) * t;
        final z = p[a + 2] + (p[c + 2] - p[a + 2]) * t;
        f.addAll([x, y, z]);
        b.addAll([x, y, z]);
      }
    }
    Poly piece(List<double> v) =>
        Poly._(Float64List.fromList(v), q.n, q.d, q.argb, q.finish, true)
          ..of = q.of;
    if (f.length >= 9) front.add(piece(f));
    if (b.length >= 9) back.add(piece(b));
  }
}

/// [polys] cut at the upright plane z = [at] ([alongX]) or x = [at]: what lies
/// below it, and above.
(List<Poly>, List<Poly>) splitAt(List<Poly> polys, bool alongX, double at) {
  final n = alongX ? const V3(0, 0, 1) : const V3(1, 0, 0);
  final lo = <Poly>[], hi = <Poly>[];
  for (final q in polys) {
    _split(q, n, at, lo, hi, lo);
  }
  return (lo, hi);
}

/// What of [polys] is above [y].
List<Poly> splitLevel(List<Poly> polys, double y) {
  final above = <Poly>[];
  for (final q in polys) {
    _split(q, const V3(0, 1, 0), y, <Poly>[], above, <Poly>[]);
  }
  return above;
}

/// A binary space partition of a set of faces.
///
/// Drawing order comes from which side of each face the eye is on, and faces
/// that cross are cut where they meet. So the picture is exact from every angle
/// and in every pose, and nothing pops as a figure turns or two bodies touch.
/// The tree does not depend on the camera: a still model is built once.
class SolidTree {
  SolidTree._(this._n, this._d, this._same, this._front, this._back);

  static SolidTree? build(List<Poly> polys) {
    if (polys.isEmpty) return null;
    // Try a few faces as the cutting plane; prefer few cuts and even halves.
    var best = polys.first;
    if (polys.length > 3) {
      var bestScore = double.infinity;
      final tries = polys.length > 40 ? 7 : 4;
      final step = math.max(1, polys.length ~/ tries);
      final sample = math.max(1, polys.length ~/ 160);
      for (var c = 0; c < polys.length; c += step) {
        final q = polys[c];
        var f = 0, b = 0, cuts = 0;
        for (var i = 0; i < polys.length; i += sample) {
          final p = polys[i].pts;
          var pos = false, neg = false;
          for (var k = 0; k < p.length; k += 3) {
            final s = q.n.x * p[k] + q.n.y * p[k + 1] + q.n.z * p[k + 2] - q.d;
            if (s > _eps) {
              pos = true;
            } else if (s < -_eps) {
              neg = true;
            }
          }
          if (pos && neg) {
            cuts++;
          } else if (pos) {
            f++;
          } else if (neg) {
            b++;
          }
        }
        final score = cuts * 5.0 + (f - b).abs();
        if (score < bestScore) {
          bestScore = score;
          best = q;
        }
      }
    }
    final same = <Poly>[], front = <Poly>[], back = <Poly>[];
    for (final q in polys) {
      if (identical(q, best)) {
        same.add(q);
      } else {
        _split(q, best.n, best.d, same, front, back);
      }
    }
    return SolidTree._(best.n, best.d, same, build(front), build(back));
  }

  final V3 _n;
  final double _d;

  /// Faces lying in this plane, in the order they were added, so a later one
  /// (an eye on a head) always sits on an earlier one.
  final List<Poly> _same;
  final SolidTree? _front, _back;

  /// Visits every face that looks at [eye], far to near. [moving] faces are
  /// threaded through this (still) tree on the way.
  static void visit(
    SolidTree? node,
    V3 eye,
    void Function(Poly) draw, [
    List<Poly> moving = const [],
    void Function(Poly)? drawMoving,
  ]) {
    if (node == null) {
      if (moving.isNotEmpty) visit(build(moving), eye, drawMoving ?? draw);
      return;
    }
    var mf = const <Poly>[], mb = const <Poly>[];
    final near = node._n.dot(eye) > node._d;
    if (moving.isNotEmpty) {
      final same = <Poly>[];
      mf = [];
      mb = [];
      for (final q in moving) {
        _split(q, node._n, node._d, same, mf, mb);
      }
      (near ? mf : mb).addAll(same);
    }
    final other = drawMoving;
    visit(near ? node._back : node._front, eye, draw, near ? mb : mf, other);
    for (final q in node._same) {
      if (q.facing(eye)) draw(q);
    }
    visit(near ? node._front : node._back, eye, draw, near ? mf : mb, other);
  }
}

/// Faces that move together, and the ball they fit in. Sorted through a tree as
/// one for as long as they are all on the same side.
class Clump {
  Clump(this.faces) {
    var x0 = double.infinity, x1 = -x0, y0 = x0, y1 = -x0, z0 = x0, z1 = -x0;
    for (final q in faces) {
      final p = q.pts;
      for (var i = 0; i < p.length; i += 3) {
        if (p[i] < x0) x0 = p[i];
        if (p[i] > x1) x1 = p[i];
        if (p[i + 1] < y0) y0 = p[i + 1];
        if (p[i + 1] > y1) y1 = p[i + 1];
        if (p[i + 2] < z0) z0 = p[i + 2];
        if (p[i + 2] > z1) z1 = p[i + 2];
      }
    }
    center = V3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2);
    final x = x1 - x0, y = y1 - y0, z = z1 - z0;
    radius = math.sqrt(x * x + y * y + z * z) / 2 + 2 * _eps;
  }

  Clump._(this.faces, this.center, this.radius);

  final List<Poly> faces;
  late final V3 center;
  late final double radius;
}

/// [SolidTree.visit] with the moving faces in [clumps]: the same picture, for
/// much less work when there are many of them.
void visitClumps(
  SolidTree? node,
  V3 eye,
  void Function(Poly) draw,
  List<Clump> clumps,
  void Function(Poly) drawMoving,
) {
  if (clumps.isEmpty) {
    SolidTree.visit(node, eye, draw);
    return;
  }
  if (node == null) {
    SolidTree.visit(null, eye, drawMoving, [
      for (final c in clumps) ...c.faces,
    ]);
    return;
  }
  final n = node._n, d = node._d;
  final near = n.dot(eye) > d;
  final front = <Clump>[], back = <Clump>[];
  for (final c in clumps) {
    final s = n.dot(c.center) - d;
    if (s > c.radius) {
      front.add(c);
    } else if (s < -c.radius) {
      back.add(c);
    } else {
      final f = <Poly>[], b = <Poly>[], same = near ? f : b;
      for (final q in c.faces) {
        _split(q, n, d, same, f, b);
      }
      if (f.isNotEmpty) front.add(Clump._(f, c.center, c.radius));
      if (b.isNotEmpty) back.add(Clump._(b, c.center, c.radius));
    }
  }
  visitClumps(
    near ? node._back : node._front,
    eye,
    draw,
    near ? back : front,
    drawMoving,
  );
  for (final q in node._same) {
    if (q.facing(eye)) draw(q);
  }
  visitClumps(
    near ? node._front : node._back,
    eye,
    draw,
    near ? front : back,
    drawMoving,
  );
}

/// A perspective camera.
class SolidCamera {
  const SolidCamera({
    required this.eye,
    required this.right,
    required this.up,
    required this.forward,
    required this.focal,
    required this.center,
  });

  final V3 eye, right, up, forward;
  final double focal;
  final Offset center;

  double depthOf(V3 p) => (p - eye).dot(forward);

  Offset project(V3 p) {
    final q = p - eye;
    final f = focal / math.max(0.05, q.dot(forward));
    return Offset(center.dx + q.dot(right) * f, center.dy - q.dot(up) * f);
  }
}

/// Collects projected faces and draws them in one call.
class SolidBatch {
  SolidBatch(
    this.camera, {
    required V3 light,
    this.ambient = 0.72,
    this.diffuse = 0.32,
    this.groundShade = 0.16,
    this.groundHeight = 2.6,
    this.size,
  }) : light = light.unit,
       _key = Object.hash(ambient, diffuse, groundShade, groundHeight) | 1;

  /// The picture's size, when known: what falls outside it is left out.
  final Size? size;
  final int _key;

  final SolidCamera camera;
  final V3 light;
  final double ambient, diffuse;

  /// How much darker a face gets at the floor, and how high that reaches.
  final double groundShade, groundHeight;

  Float32List _pos = Float32List(6144);
  Int32List _col = Int32List(3072);
  int _n = 0;

  static final _sx = Float64List(64), _sy = Float64List(64);
  static final _sc = Int32List(64);

  bool get isEmpty => _n == 0;

  void _room(int more) {
    if (_n + more <= _col.length) return;
    final size = math.max(_col.length * 2, _n + more);
    _col = Int32List(size)..setRange(0, _n, _col);
    _pos = Float32List(size * 2)..setRange(0, _n * 2, _pos);
  }

  static int _scale(int argb, double k) {
    final r = (((argb >> 16) & 255) * k).round();
    final g = (((argb >> 8) & 255) * k).round();
    final b = ((argb & 255) * k).round();
    return (argb & 0xFF000000) |
        ((r > 255 ? 255 : r) << 16) |
        ((g > 255 ? 255 : g) << 8) |
        (b > 255 ? 255 : b);
  }

  static const _near = 0.12;

  bool _crossesEye(Float64List p) {
    final w = camera.forward, limit = w.dot(camera.eye) + _near - 2 * _eps;
    for (var i = 0; i < p.length; i += 3) {
      if (w.x * p[i] + w.y * p[i + 1] + w.z * p[i + 2] < limit) return true;
    }
    return false;
  }

  /// Adds a face of something that never moves, so its light is worked out once.
  void still(Poly q) => add(q, true);

  /// Adds a still face that is only partly there, [alpha] from 0 to 1.
  void ghost(Poly q, double alpha) {
    final from = _n;
    add(q, true);
    final a = (alpha.clamp(0.0, 1.0) * 255).round() << 24;
    for (var i = from; i < _n; i++) {
      _col[i] = a | (_col[i] & 0xFFFFFF);
    }
  }

  void add(Poly q, [bool still = false]) {
    final p = q.pts;
    final count = p.length ~/ 3;
    if (count > 64) return;
    final cam = camera, e = cam.eye, r = cam.right, u = cam.up;
    final w = cam.forward;
    var mx = 0.0, my = 0.0;
    var x0 = double.infinity, x1 = -x0, y0 = x0, y1 = -x0;
    var behind = false;
    for (var i = 0; i < count; i++) {
      final a = p[i * 3] - e.x, b = p[i * 3 + 1] - e.y, c = p[i * 3 + 2] - e.z;
      final depth = a * w.x + b * w.y + c * w.z;
      if (depth < _near - 2 * _eps) {
        behind = true;
        break;
      }
      final f = cam.focal / depth;
      final sx = cam.center.dx + (a * r.x + b * r.y + c * r.z) * f;
      final sy = cam.center.dy - (a * u.x + b * u.y + c * u.z) * f;
      _sx[i] = sx;
      _sy[i] = sy;
      mx += sx;
      my += sy;
      if (sx < x0) x0 = sx;
      if (sx > x1) x1 = sx;
      if (sy < y0) y0 = sy;
      if (sy > y1) y1 = sy;
    }
    if (behind) {
      final front = <Poly>[];
      _split(q, w, w.dot(e) + _near, front, front, <Poly>[]);
      for (final piece in front) {
        if (!_crossesEye(piece.pts)) add(piece);
      }
      return;
    }
    final s = size;
    if (s != null && (x1 < 0 || y1 < 0 || x0 > s.width || y0 > s.height)) {
      return;
    }
    final lit = q._litBy == _key ? q._lit : null;
    if (lit != null) {
      _sc.setRange(0, count, lit);
    } else {
      final dot = q.n.dot(light);
      final k = switch (q.finish) {
        Finish.lit => ambient + diffuse * (dot < -0.35 ? -0.35 : dot),
        Finish.glow => 1.0 + 0.06 * dot,
        Finish.flat => 1.0,
      };
      for (var i = 0; i < count; i++) {
        if (q.finish == Finish.lit) {
          final h = (p[i * 3 + 1] / groundHeight).clamp(0.0, 1.0);
          _sc[i] = _scale(q.argb, k * (1 - groundShade * (1 - h)));
        } else {
          _sc[i] = _scale(q.argb, k);
        }
      }
      if (still) {
        q
          .._lit = Int32List.fromList(Int32List.sublistView(_sc, 0, count))
          .._litBy = _key;
      }
    }
    // Neighbouring faces overlap by a hair, so no background shows between.
    if (q.finish != Finish.flat && (q.argb >>> 24) == 255) {
      mx /= count;
      my /= count;
      for (var i = 0; i < count; i++) {
        final dx = _sx[i] - mx, dy = _sy[i] - my;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len < 0.01) continue;
        final g = 0.3 / len;
        _sx[i] += dx * g;
        _sy[i] += dy * g;
      }
    }
    _room((count - 2) * 3);
    for (var i = 1; i < count - 1; i++) {
      _put(0);
      _put(i);
      _put(i + 1);
    }
  }

  void _put(int i) {
    _pos[_n * 2] = _sx[i];
    _pos[_n * 2 + 1] = _sy[i];
    _col[_n] = _sc[i];
    _n++;
  }

  /// Level rectangles at height [y]: [at] holds x0, z0, x1, z1 for each and
  /// [colors] one colour each. For floors, which have many.
  void tiles(Float32List at, Int32List colors, double y) {
    final cam = camera, e = cam.eye, r = cam.right, u = cam.up, w = cam.forward;
    final cx = cam.center.dx, cy = cam.center.dy;
    final right = size?.width ?? double.infinity;
    final bottom = size?.height ?? double.infinity;
    _room(colors.length * 6);
    final b = y - e.y;
    for (var t = 0; t < colors.length; t++) {
      final o = t * 4;
      var l = double.infinity, rr = -l, tp = l, bt = -l;
      var behind = false;
      for (var i = 0; i < 4; i++) {
        final a = at[o + (i == 1 || i == 2 ? 2 : 0)] - e.x;
        final c = at[o + (i >= 2 ? 3 : 1)] - e.z;
        final depth = a * w.x + b * w.y + c * w.z;
        if (depth < _near) {
          behind = true;
          break;
        }
        final f = cam.focal / depth;
        final sx = cx + (a * r.x + b * r.y + c * r.z) * f;
        final sy = cy - (a * u.x + b * u.y + c * u.z) * f;
        _sx[i] = sx;
        _sy[i] = sy;
        if (sx < l) l = sx;
        if (sx > rr) rr = sx;
        if (sy < tp) tp = sy;
        if (sy > bt) bt = sy;
      }
      final col = colors[t];
      if (behind) {
        patch(
          [
            V3(at[o], y, at[o + 1]),
            V3(at[o + 2], y, at[o + 1]),
            V3(at[o + 2], y, at[o + 3]),
            V3(at[o], y, at[o + 3]),
          ],
          [col, col, col, col],
        );
        _room((colors.length - t) * 6);
        continue;
      }
      if (rr < 0 || bt < 0 || l > right || tp > bottom) continue;
      _sc[0] = _sc[1] = _sc[2] = _sc[3] = col;
      _put(0);
      _put(1);
      _put(2);
      _put(0);
      _put(2);
      _put(3);
    }
  }

  /// A flat convex patch with its own colour at each corner, drawn as given (no
  /// light). The part behind the eye is cut away.
  void patch(List<V3> at, List<int> colors) {
    var n = 0;
    final count = at.length;
    void put(V3 p, int c) {
      final o = camera.project(p);
      _sx[n] = o.dx;
      _sy[n] = o.dy;
      _sc[n] = c;
      n++;
    }

    for (var i = 0; i < count; i++) {
      final j = (i + 1) % count;
      final a = camera.depthOf(at[i]) - _near;
      final b = camera.depthOf(at[j]) - _near;
      if (a >= 0) put(at[i], colors[i]);
      if ((a > 0 && b < 0) || (a < 0 && b > 0)) {
        final t = a / (a - b);
        put(
          at[i] + (at[j] - at[i]) * t,
          Color.lerp(Color(colors[i]), Color(colors[j]), t)!.toARGB32(),
        );
      }
    }
    if (n < 3) return;
    _room((n - 2) * 3);
    for (var i = 1; i < n - 1; i++) {
      _put(0);
      _put(i);
      _put(i + 1);
    }
  }

  /// A soft round spot lying at height [y]: [color] in the middle, fading out.
  void spot(V3 c, double rx, double rz, Color color, {double core = 0.35}) {
    final solid = color.toARGB32(),
        clear = color.withValues(alpha: 0).toARGB32();
    V3 at(int i, double k) {
      final a = i / 20 * math.pi * 2;
      return V3(c.x + math.cos(a) * rx * k, c.y, c.z + math.sin(a) * rz * k);
    }

    for (var i = 0; i < 20; i++) {
      patch([c, at(i, core), at(i + 1, core)], [solid, solid, solid]);
      patch(
        [at(i, core), at(i, 1), at(i + 1, 1), at(i + 1, core)],
        [solid, clear, clear, solid],
      );
    }
  }

  void flush(Canvas canvas) {
    if (_n == 0) return;
    final v = Vertices.raw(
      VertexMode.triangles,
      Float32List.sublistView(_pos, 0, _n * 2),
      colors: Int32List.sublistView(_col, 0, _n),
    );
    canvas.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
    _n = 0;
  }
}

/// The faces of a box from two opposite corners, each corner passed through
/// [place]. Set [bottom] to false for things only ever seen from above.
void addBox(
  List<Poly> out,
  V3 lo,
  V3 hi,
  Color color, {
  Finish finish = Finish.lit,
  V3 Function(V3)? place,
  bool bottom = true,
}) {
  final v = [
    for (var i = 0; i < 8; i++)
      () {
        final p = V3(
          (i & 1) != 0 ? hi.x : lo.x,
          (i & 2) != 0 ? hi.y : lo.y,
          (i & 4) != 0 ? hi.z : lo.z,
        );
        return place == null ? p : place(p);
      }(),
  ];
  final mid = (v[0] + v[7]) * 0.5;
  for (final f in const [
    [4, 5, 7, 6],
    [0, 2, 3, 1],
    [1, 3, 7, 5],
    [0, 4, 6, 2],
    [2, 3, 7, 6],
    [0, 1, 5, 4],
  ]) {
    if (!bottom && f[1] == 1 && f[2] == 5) continue;
    final q = Poly.from(
      [v[f[0]], v[f[1]], v[f[2]], v[f[3]]],
      mid,
      color,
      finish,
    );
    if (q != null) out.add(q);
  }
}
