import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui'
    show BlendMode, Canvas, Color, Offset, Paint, VertexMode, Vertices;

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
        Poly._(Float64List.fromList(v), q.n, q.d, q.argb, q.finish, true);
    if (f.length >= 9) front.add(piece(f));
    if (b.length >= 9) back.add(piece(b));
  }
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
  ]) {
    if (node == null) {
      if (moving.isNotEmpty) visit(build(moving), eye, draw);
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
    visit(near ? node._back : node._front, eye, draw, near ? mb : mf);
    for (final q in node._same) {
      if (q.facing(eye)) draw(q);
    }
    visit(near ? node._front : node._back, eye, draw, near ? mf : mb);
  }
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
  }) : light = light.unit;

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

  void add(Poly q) {
    final p = q.pts;
    final count = p.length ~/ 3;
    if (count > 64) return;
    final cam = camera, e = cam.eye, r = cam.right, u = cam.up;
    final w = cam.forward;
    if (_crossesEye(p)) {
      final front = <Poly>[];
      _split(q, w, w.dot(e) + _near, front, front, <Poly>[]);
      for (final piece in front) {
        if (!_crossesEye(piece.pts)) add(piece);
      }
      return;
    }
    final dot = q.n.dot(light);
    final k = switch (q.finish) {
      Finish.lit => ambient + diffuse * (dot < -0.35 ? -0.35 : dot),
      Finish.glow => 1.0 + 0.06 * dot,
      Finish.flat => 1.0,
    };
    var mx = 0.0, my = 0.0;
    for (var i = 0; i < count; i++) {
      final y = p[i * 3 + 1];
      final x0 = p[i * 3] - e.x, y0 = y - e.y, z0 = p[i * 3 + 2] - e.z;
      final depth = x0 * w.x + y0 * w.y + z0 * w.z;
      final f = cam.focal / depth;
      _sx[i] = cam.center.dx + (x0 * r.x + y0 * r.y + z0 * r.z) * f;
      _sy[i] = cam.center.dy - (x0 * u.x + y0 * u.y + z0 * u.z) * f;
      mx += _sx[i];
      my += _sy[i];
      if (q.finish == Finish.lit) {
        final h = (y / groundHeight).clamp(0.0, 1.0);
        _sc[i] = _scale(q.argb, k * (1 - groundShade * (1 - h)));
      } else {
        _sc[i] = _scale(q.argb, k);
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
