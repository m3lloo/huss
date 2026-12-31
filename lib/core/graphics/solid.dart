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

  /// The same face, [by] further on.
  Poly moved(V3 by) {
    final at = Float64List(pts.length);
    for (var i = 0; i < pts.length; i += 3) {
      at[i] = pts[i] + by.x;
      at[i + 1] = pts[i + 1] + by.y;
      at[i + 2] = pts[i + 2] + by.z;
    }
    return Poly._(at, n, d + n.dot(by), argb, finish, cut)..of = of;
  }

  /// How far its middle is from [eye], squared.
  double _off(V3 eye) {
    var x = 0.0, y = 0.0, z = 0.0;
    for (var i = 0; i < pts.length; i += 3) {
      x += pts[i];
      y += pts[i + 1];
      z += pts[i + 2];
    }
    final k = 3 / pts.length;
    x = x * k - eye.x;
    y = y * k - eye.y;
    z = z * k - eye.z;
    return x * x + y * y + z * z;
  }

  /// The longest way across it, along the axes; less for one that is no loss.
  late double wide = () {
    var most = 0.0;
    for (var a = 0; a < 3; a++) {
      var lo = pts[a], hi = lo;
      for (var i = a + 3; i < pts.length; i += 3) {
        if (pts[i] < lo) lo = pts[i];
        if (pts[i] > hi) hi = pts[i];
      }
      most = math.max(most, hi - lo);
    }
    return most;
  }();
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

/// What of [polys] is south of [z].
List<Poly> splitSouth(List<Poly> polys, double z) {
  final south = <Poly>[];
  for (final q in polys) {
    _split(q, const V3(0, 0, 1), z, <Poly>[], south, <Poly>[]);
  }
  return south;
}

/// A binary space partition of a set of faces.
///
/// Drawing order comes from which side of each face the eye is on, and faces
/// that cross are cut where they meet. So the picture is exact from every angle
/// and in every pose, and nothing pops as a figure turns or two bodies touch.
/// The tree does not depend on the camera: a still model is built once.
class SolidTree {
  SolidTree._(this._n, this._d, this._same, this._front, this._back);

  /// With [care] it looks longer for places that cut little: for what is sorted
  /// once and drawn many times.
  static SolidTree? build(List<Poly> polys, {bool care = false}) {
    if (polys.isEmpty) return null;
    if (care && polys.length > 12) {
      if (_gap(polys) case (final n, final d)) {
        final front = <Poly>[], back = <Poly>[];
        for (final q in polys) {
          _split(q, n, d, q.n.dot(n) > 0 ? back : front, front, back);
        }
        if (front.isNotEmpty && back.isNotEmpty) {
          return SolidTree._(
            n,
            d,
            const [],
            build(front, care: true),
            build(back, care: true),
          );
        }
      }
    }
    // Try a few faces as the cutting plane; prefer few cuts and even halves.
    var best = polys.first;
    if (polys.length > 3) {
      var bestScore = double.infinity;
      final tries = care ? 14 : (polys.length > 40 ? 7 : 4);
      final step = math.max(1, polys.length ~/ tries);
      final sample = math.max(1, polys.length ~/ (care ? 240 : 160));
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
        final score = cuts * (care ? 12.0 : 5.0) + (f - b).abs();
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
    return SolidTree._(
      best.n,
      best.d,
      same,
      build(front, care: care),
      build(back, care: care),
    );
  }

  /// The most even place where a flat cut goes between the faces of [polys]
  /// without touching one, if there is any.
  static (V3, double)? _gap(List<Poly> polys) {
    (V3, double)? best;
    var even = 5;
    for (final (axis, n) in const [
      (0, V3(1, 0, 0)),
      (1, V3(0, 1, 0)),
      (2, V3(0, 0, 1)),
    ]) {
      final spans = <(double, double)>[];
      for (final q in polys) {
        var lo = q.pts[axis], hi = lo;
        for (var i = axis + 3; i < q.pts.length; i += 3) {
          if (q.pts[i] < lo) lo = q.pts[i];
          if (q.pts[i] > hi) hi = q.pts[i];
        }
        spans.add((lo, hi));
      }
      spans.sort((a, b) => a.$1.compareTo(b.$1));
      var reach = spans.first.$2;
      for (var i = 1; i < spans.length; i++) {
        final small = math.min(i, spans.length - i);
        if (spans[i].$1 >= reach - _eps && small > even) {
          even = small;
          best = (n, (spans[i].$1 + reach) / 2);
        }
        reach = math.max(reach, spans[i].$2);
      }
    }
    return best;
  }

  final V3 _n;
  final double _d;

  /// Faces lying in this plane, in the order they were added, so a later one
  /// (an eye on a head) always sits on an earlier one.
  final List<Poly> _same;
  final SolidTree? _front, _back;

  /// The same tree somewhere else: [put] may turn it, move it and make it
  /// bigger or smaller, but not bend it. Only the faces to [keep] come along.
  /// Far less work than sorting them all again.
  SolidTree moved(V3 Function(V3) put, {bool Function(Poly)? keep}) {
    final o = put(const V3(0, 0, 0));
    SolidTree go(SolidTree t) {
      final n = (put(t._n) - o).unit;
      final same = <Poly>[];
      for (final q in t._same) {
        if (keep != null && !keep(q)) continue;
        final pts = Float64List(q.pts.length);
        for (var i = 0; i < pts.length; i += 3) {
          final v = put(V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]));
          pts[i] = v.x;
          pts[i + 1] = v.y;
          pts[i + 2] = v.z;
        }
        final m = q.n.dot(t._n) > 0 ? n : n * -1;
        final d = m.x * pts[0] + m.y * pts[1] + m.z * pts[2];
        same.add(Poly._(pts, m, d, q.argb, q.finish, q.cut));
      }
      final front = t._front, back = t._back;
      return SolidTree._(
        n,
        n.dot(put(t._n * t._d)),
        same,
        front == null ? null : go(front),
        back == null ? null : go(back),
      );
    }

    return go(this);
  }

  /// All that is in it, in no order.
  List<Poly> get faces {
    final out = <Poly>[];
    void go(SolidTree? t) {
      if (t == null) return;
      out.addAll(t._same);
      go(t._front);
      go(t._back);
    }

    go(this);
    return out;
  }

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

/// How the faces of something that moves are put in order in a [SolidRoom].
enum FaceOrder {
  /// Sorted into everything around it: always right.
  exact,

  /// By how far off they are: right enough for something small and far away.
  distance,

  /// The way they are given.
  given,
}

/// Faces that move together, and the ball they fit in. Sorted through a tree as
/// one for as long as they are all on the same side.
class Clump {
  Clump(this.faces, {this.order = FaceOrder.exact, this.tree}) {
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
    half = V3(x / 2, y / 2, z / 2);
    radius = math.sqrt(x * x + y * y + z * z) / 2 + 2 * _eps;
  }

  Clump._(this.faces, this.center, this.radius)
    : half = V3(radius, radius, radius),
      order = FaceOrder.exact,
      tree = null;

  final List<Poly> faces;

  /// The [faces], put in order already.
  final SolidTree? tree;
  final FaceOrder order;
  late final V3 center;
  late final double radius;

  /// From the middle to the sides of the box they fit in.
  late final V3 half;

  bool _apart(Clump o) =>
      (center.x - o.center.x).abs() >= half.x + o.half.x - _eps ||
      (center.y - o.center.y).abs() >= half.y + o.half.y - _eps ||
      (center.z - o.center.z).abs() >= half.z + o.half.z - _eps;

  /// For two that are [_apart]: 1 when this one can hide [o] from [eye], -1 when
  /// [o] can hide this one, 0 when neither can.
  int _before(Clump o, V3 eye) {
    var mine = true, theirs = true;
    void along(double a, double ha, double b, double hb, double e) {
      if ((a - b).abs() < ha + hb - _eps) return;
      final below = a < b;
      // Behind a wall between the two, seen from the eye, nothing hides what
      // is on the eye's own side of it.
      if (below ? e <= b - hb : e >= b + hb) theirs = false;
      if (below ? e >= a + ha : e <= a - ha) mine = false;
    }

    along(center.x, half.x, o.center.x, o.half.x, eye.x);
    along(center.y, half.y, o.center.y, o.half.y, eye.y);
    along(center.z, half.z, o.center.z, o.half.z, eye.z);
    return mine == theirs
        ? 0
        : mine
        ? 1
        : -1;
  }
}

/// [clumps], with those that touch taken together.
List<Clump> _together(List<Clump> clumps) {
  final all = [...clumps];
  for (var i = 0; i < all.length; i++) {
    for (var j = i + 1; j < all.length; j++) {
      if (all[i]._apart(all[j])) continue;
      // Bigger now, so it may touch one that was clear of it before.
      all[i] = Clump([...all[i].faces, ...all[j].faces]);
      all.removeAt(j);
      j = i;
    }
  }
  return all;
}

/// Something in a [SolidRoom] to draw in one go: things that stand still, and
/// what moves among them.
class _Item {
  _Item(this.still, this.moving, this.boxes) : faces = null, put = null;

  /// Near enough will do for these [faces]: see [SolidRoom.draw].
  _Item.rough(Clump box, List<Poly> this.faces, this.put)
    : still = const [],
      moving = const [],
      boxes = [box];

  final List<int> still;
  final List<Clump> moving, boxes;
  final List<Poly>? faces;
  final void Function(Poly)? put;
  bool get rough => faces != null;

  /// Whether a part of this can hide a part of [o], and the other way round.
  (bool, bool) against(_Item o, V3 eye) {
    if ((rough || o.rough) && !boxes.first._apart(o.boxes.first)) {
      final a = boxes.first.center - eye, b = o.boxes.first.center - eye;
      final mine = a.dot(a) < b.dot(b);
      return (mine, !mine);
    }
    var mine = false, theirs = false;
    for (final a in boxes) {
      for (final b in o.boxes) {
        final k = a._before(b, eye);
        if (k > 0) mine = true;
        if (k < 0) theirs = true;
      }
    }
    return (mine, theirs);
  }
}

/// A room full of things. Each has a box it fits in, and things whose boxes are
/// clear of each other are drawn whole, the hidden one first: exact as well, and
/// without cutting anything. Only what overlaps shares a tree.
class SolidRoom {
  /// The faces of each thing. One that is loose is taken apart where nothing is
  /// cut by it, because other things move between its parts.
  SolidRoom(Iterable<({List<Poly> faces, bool loose})> things)
    : things = [
        ..._together([
          for (final t in things)
            if (!t.loose && t.faces.isNotEmpty) Clump(t.faces),
        ]),
        for (final t in things)
          if (t.loose) ..._divide(Clump(t.faces)),
      ];

  /// In parts; with [most] faces in each at the most, cutting them if need be.
  static List<Clump> _divide(Clump c, [int most = 1 << 30]) {
    if (c.faces.length <= most && most < 1 << 30) return [c];
    // The most even place between two parts, or along the side of one.
    (int, double)? best;
    var even = 7;
    for (var axis = 0; axis < 3; axis++) {
      final spans = <(double, double)>[];
      for (final q in c.faces) {
        var lo = q.pts[axis], hi = lo;
        for (var i = axis + 3; i < q.pts.length; i += 3) {
          if (q.pts[i] < lo) lo = q.pts[i];
          if (q.pts[i] > hi) hi = q.pts[i];
        }
        spans.add((lo, hi));
      }
      spans.sort((a, b) => a.$1.compareTo(b.$1));
      var reach = spans.first.$2;
      for (var i = 1; i < spans.length; i++) {
        final small = math.min(i, spans.length - i);
        if (spans[i].$1 >= reach - _eps && small > even) {
          even = small;
          best = (axis, spans[i].$1);
        }
        reach = math.max(reach, spans[i].$2);
      }
    }
    if (best == null && most < 1 << 30) {
      final h = c.half;
      final axis = h.x >= h.z && h.x >= h.y ? 0 : (h.z >= h.y ? 2 : 1);
      final (mid, long) = [
        (c.center.x, h.x),
        (c.center.y, h.y),
        (c.center.z, h.z),
      ][axis];
      if (long > .8) best = (axis, mid);
    }
    if (best == null) return [c];
    final n = const [V3(1, 0, 0), V3(0, 1, 0), V3(0, 0, 1)][best.$1];
    final lo = <Poly>[], hi = <Poly>[], on = <Poly>[];
    for (final q in c.faces) {
      _split(q, n, best.$2, on, hi, lo);
    }
    // A face in the plane itself goes with the side it is the end of.
    for (final q in on) {
      (q.n.dot(n) > 0 ? lo : hi).add(q);
    }
    if (lo.isEmpty || hi.isEmpty) return [c];
    return [..._divide(Clump(lo), most), ..._divide(Clump(hi), most)];
  }

  final List<Clump> things;
  final _trees = <String, SolidTree?>{};

  /// Huge things in little parts, for when they are far off.
  final _parts = <int, List<Clump>>{};
  static const huge = 1200;
  List<Clump> _partsOf(int i) => _parts[i] ??= _divide(things[i], 50);

  /// Whether [thing] is [huge] and far off: then so is what moves in it.
  static bool afar(Clump thing, double least) =>
      least >= .2 && thing.faces.length > huge;

  /// The tree of [ids], leaving out faces smaller than [least].
  SolidTree? tree(List<int> ids, double least) => _trees.putIfAbsent(
    '$least/${ids.join(',')}',
    () => SolidTree.build([
      for (final i in ids)
        for (final q in things[i].faces)
          if (least == 0 || q.wide >= least) q,
    ]),
  );

  /// Draws it all, and [moving] with it, as seen from [eye]. What is not
  /// [seen] is left out; [least] is the smallest face worth drawing.
  void draw(
    V3 eye, {
    required bool Function(Clump thing) seen,
    required double Function(Clump thing) least,
    required void Function(Poly) still,
    required List<Clump> moving,
    required void Function(Poly) live,
  }) {
    final shown = <int>[], far = <_Item>[];
    for (var i = 0; i < things.length; i++) {
      if (!seen(things[i])) continue;
      final size = least(things[i]);
      if (!afar(things[i], size)) {
        shown.add(i);
        continue;
      }
      for (final part in _partsOf(i)) {
        if (!seen(part)) continue;
        final faces = [
          for (final q in part.faces)
            if (q.wide >= size && q.facing(eye)) q,
        ];
        if (faces.isNotEmpty) far.add(_Item.rough(part, faces, still));
      }
    }
    // What comes with its own tree is one more thing in the room, for as long as
    // it is clear of all the others.
    final sorted = <Clump>[], loose = <Clump>[];
    for (final c in moving) {
      if (c.order != FaceOrder.exact) continue;
      if (c.tree == null) {
        loose.add(c);
      } else if (seen(c)) {
        final clear =
            shown.every((i) => c._apart(things[i])) && sorted.every(c._apart);
        (clear ? sorted : loose).add(c);
      }
    }
    Clump thing(int i) =>
        i < things.length ? things[i] : sorted[i - things.length];
    shown.addAll([for (var i = 0; i < sorted.length; i++) things.length + i]);
    final among = <int, List<Clump>>{}, free = <Clump>[];
    // What moves inside the box of a thing goes through its tree; what sticks
    // out of it is cut off, and clear of it.
    void place(Clump c, int from) {
      for (var k = from; k < shown.length; k++) {
        final box = thing(shown[k]);
        if (c._apart(box)) continue;
        var rest = c.faces;
        for (final (n, at, h) in [
          (const V3(1, 0, 0), box.center.x, box.half.x),
          (const V3(0, 0, 1), box.center.z, box.half.z),
          (const V3(0, 1, 0), box.center.y, box.half.y),
        ]) {
          for (final side in const [1.0, -1.0]) {
            final out = <Poly>[], inside = <Poly>[];
            for (final q in rest) {
              _split(q, n * side, side * at + h, inside, out, inside);
            }
            rest = inside;
            if (out.isNotEmpty) place(Clump(out), k + 1);
            if (rest.isEmpty) return;
          }
        }
        (among[shown[k]] ??= []).add(Clump(rest));
        return;
      }
      free.add(c);
    }

    for (final c in _together(loose)) {
      place(c, 0);
    }

    final items = [
      for (final i in shown) _Item([i], among[i] ?? const [], [thing(i)]),
      for (final c in free) _Item(const [], [c], [c]),
      ...far,
      for (final c in moving)
        if (c.order != FaceOrder.exact && seen(c))
          _Item.rough(c, c.faces, live),
    ];
    void one(_Item x) {
      if (x.faces case final faces?) {
        if (x.boxes.first.order != FaceOrder.given) {
          final off = {for (final q in faces) q: q._off(eye)};
          faces.sort((a, b) => off[b]!.compareTo(off[a]!));
        }
        faces.forEach(x.put!);
        return;
      }
      if (x.still.isEmpty) {
        SolidTree.visit(null, eye, live, [
          for (final c in x.moving) ...c.faces,
        ]);
        return;
      }
      if (x.still.first >= things.length) {
        visitClumps(thing(x.still.first).tree, eye, live, x.moving, live);
        return;
      }
      final size = x.still.map((i) => least(things[i])).reduce(math.min);
      visitClumps(tree(x.still, size), eye, still, x.moving, live);
    }

    // front[a] holds what a can hide: that has to be there before it.
    final front = <_Item, Set<_Item>>{for (final x in items) x: {}};
    void compare(_Item a, _Item b) {
      final (ab, ba) = a.against(b, eye);
      if (ab) front[a]!.add(b);
      if (ba) front[b]!.add(a);
    }

    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        compare(items[i], items[j]);
      }
    }
    while (items.isNotEmpty) {
      final far = items.indexWhere((x) => front[x]!.isEmpty);
      if (far >= 0) {
        final x = items.removeAt(far);
        one(x);
        front.remove(x);
        for (final s in front.values) {
          s.remove(x);
        }
        continue;
      }
      // Each hides a bit of the next one, all the way round: take those together.
      final round = <_Item>[items.first];
      while (true) {
        final next = front[round.last]!.first;
        final at = round.indexOf(next);
        if (at >= 0) {
          round.removeRange(0, at);
          break;
        }
        round.add(next);
      }
      if (round.any((x) => x.rough)) {
        double off(_Item x) {
          final d = x.boxes.first.center - eye;
          return d.dot(d);
        }

        front[round.reduce((a, b) => off(a) > off(b) ? a : b)]!.clear();
        continue;
      }
      items.removeWhere(round.contains);
      for (final x in round) {
        front.remove(x);
      }
      for (final s in front.values) {
        s.removeAll(round);
      }
      final all = _Item(
        [
          for (final x in round)
            for (final i in x.still)
              if (i < things.length) i,
        ]..sort(),
        [
          for (final x in round) ...[
            ...x.moving,
            for (final i in x.still)
              if (i >= things.length) thing(i),
          ],
        ],
        [for (final x in round) ...x.boxes],
      );
      front[all] = {};
      for (final x in items) {
        compare(all, x);
      }
      items.add(all);
    }
  }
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

  /// How much snow lies on what never moves, 0 to 1.
  double snow = 0;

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

  static int _mix(int argb, int to, double k) {
    int part(int shift) {
      final a = (argb >> shift) & 255;
      return (a + (((to >> shift) & 255) - a) * k).round() << shift;
    }

    return (argb & 0xFF000000) | part(16) | part(8) | part(0);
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
        if (!_crossesEye(piece.pts)) add(piece, still);
      }
      return;
    }
    final s = size;
    if (s != null && (x1 < 0 || y1 < 0 || x0 > s.width || y0 > s.height)) {
      return;
    }
    final key = snow > 0 ? _key ^ 0x2A5A : _key;
    final lit = q._litBy == key ? q._lit : null;
    if (lit != null) {
      _sc.setRange(0, count, lit);
    } else {
      final dot = q.n.dot(light);
      final k = switch (q.finish) {
        Finish.lit => ambient + diffuse * (dot < -0.35 ? -0.35 : dot),
        Finish.glow => 1.0 + 0.06 * dot,
        Finish.flat => 1.0,
      };
      var argb = q.argb;
      if (snow > 0 && still && q.finish == Finish.lit && q.n.y > .45) {
        // Less of it on what is low: that is mostly stepped on.
        argb = _mix(argb, 0xF4F8FF, snow * (p[1] < .3 ? .4 : 1) * q.n.y);
      }
      for (var i = 0; i < count; i++) {
        if (q.finish == Finish.lit) {
          final h = (p[i * 3 + 1] / groundHeight).clamp(0.0, 1.0);
          _sc[i] = _scale(argb, k * (1 - groundShade * (1 - h)));
        } else {
          _sc[i] = _scale(q.argb, k);
        }
      }
      if (still) {
        q
          .._lit = Int32List.fromList(Int32List.sublistView(_sc, 0, count))
          .._litBy = key;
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
