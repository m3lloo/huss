part of 'films.dart';

// What surrounds the actors: the other walls of a room and all that stands
// along them, the street with its road and its skyline, the light on the floor.
//
// Every kind of place has one long list of things. A shot takes from it what
// fits: nothing that somebody walks through, that touches what the scene
// itself put there, or that would stand between the camera and the actors.

/// A level patch of colour on the ground: x0, z0, x1, z1.
typedef _Patch = (double, double, double, double, int);

/// A light on the ground: where, how wide, which colour and how strong.
typedef _Glow = (double x, double z, double wide, int colour, double alpha);

/// The walls of a room besides the one at the back.
class _Walls {
  const _Walls(
    this.x,
    this.z,
    this.high,
    this.wall,
    this.dado,
    this.ceiling,
    this.beam, {
    this.stripe,
    this.stripes = 1.1,
    this.beams = 2.7,
  });

  /// Half as wide as the room, where the back wall is, how high it is.
  final double x, z, high;
  final int wall, dado, ceiling, beam;

  /// Wallpaper, how far apart its stripes are, and the beams of the ceiling.
  final int? stripe;
  final double stripes, beams;
}

class _Place {
  _Place(
    this.key, {
    this.things = const [],
    this.patches = const [],
    this.glows = const [],
    this.walls,
    this.far,
    this.moves,
  });

  final String key;
  final List<On> things;
  final List<_Patch> patches;
  final List<_Glow> glows;
  final _Walls? walls;

  /// What is too far away to reach, farthest first.
  final List<Poly> Function(FilmShot s)? far;

  /// What moves a little by itself.
  final List<Body> Function(double t, FilmShot s)? moves;

  /// The things with their faces and how much room they take, made once.
  late final List<(On, List<Poly>, _Room)> stock = [
    for (final o in things)
      () {
        final faces = _stand(o);
        return (o, faces, _Room.of(faces));
      }(),
  ];
}

/// The space something takes up.
class _Room {
  const _Room(this.x0, this.x1, this.y0, this.y1, this.z0, this.z1);

  factory _Room.of(List<Poly> faces) {
    var x0 = 99.0, x1 = -99.0, y0 = 99.0, y1 = -99.0, z0 = 99.0, z1 = -99.0;
    for (final q in faces) {
      for (var i = 0; i < q.pts.length; i += 3) {
        x0 = math.min(x0, q.pts[i]);
        x1 = math.max(x1, q.pts[i]);
        y0 = math.min(y0, q.pts[i + 1]);
        y1 = math.max(y1, q.pts[i + 1]);
        z0 = math.min(z0, q.pts[i + 2]);
        z1 = math.max(z1, q.pts[i + 2]);
      }
    }
    return _Room(x0, x1, y0, y1, z0, z1);
  }

  final double x0, x1, y0, y1, z0, z1;

  bool meets(_Room o, [double gap = 0]) =>
      x0 < o.x1 + gap &&
      x1 > o.x0 - gap &&
      y0 < o.y1 &&
      y1 > o.y0 &&
      z0 < o.z1 + gap &&
      z1 > o.z0 - gap;

  /// Where it is in the picture, and how near its nearest corner is.
  (Rect, double)? seen(SolidCamera cam) {
    var l = 9e9, r = -9e9, t = 9e9, b = -9e9, near = 9e9;
    var hidden = 0;
    for (final x in [x0, x1]) {
      for (final y in [y0, y1]) {
        for (final z in [z0, z1]) {
          final p = V3(x, y, z), d = cam.depthOf(p);
          near = math.min(near, d);
          if (d < .3) {
            hidden++;
            continue;
          }
          final o = cam.project(p);
          l = math.min(l, o.dx);
          r = math.max(r, o.dx);
          t = math.min(t, o.dy);
          b = math.max(b, o.dy);
        }
      }
    }
    if (hidden == 8) return null;
    // Partly behind the camera: it may be anywhere.
    if (hidden > 0) return (const Rect.fromLTRB(-9e5, -9e5, 9e5, 9e5), near);
    return (Rect.fromLTRB(l, t, r, b), near);
  }
}

/// A shot's surroundings, chosen once.
class _Around {
  _Around(
    this.place,
    this.near,
    this.far,
    this.glows,
    this.shadows, {
    this.walls = const [],
    this.panes = const [],
  });

  static final none = _Around(null, const [], const [], const [], const []);

  /// The walls round the room, and the windows chosen for them.
  final List<Poly> walls;
  final List<On> panes;

  final _Place? place;
  final List<Poly> near, far;
  final List<_Glow> glows;

  /// Under everything that stands on the ground.
  final List<Rect> shadows;

  factory _Around.of(FilmShot s) {
    final place = _placeOf(s);
    if (place == null) return none;
    const size = Size(900, 410);
    if (s.road case final road?) {
      // It has to look the same after every round, so nothing is left out.
      final near = <Poly>[], glows = [...place.glows], shadows = <Rect>[];
      for (final o in [...road.things, ...s.set]) {
        if (o.id.endsWith('wall')) continue;
        final faces = _stand(o), r = _Room.of(faces);
        if (road.things.contains(o)) near.addAll(faces);
        if (r.y0 < .3 && r.y1 > .25) {
          shadows.add(
            Rect.fromLTRB(r.x0 - .1, r.z0 - .1, r.x1 + .1, r.z1 + .14),
          );
        }
        if (_lightOf[o.id] case final light?) {
          glows.add((
            (r.x0 + r.x1) / 2,
            math.max((r.z0 + r.z1) / 2, r.z0),
            light.$1 * o.k,
            light.$2,
            light.$3,
          ));
        }
      }
      final w = place.walls;
      return _Around(
        place,
        near,
        place.far?.call(s) ?? const [],
        glows,
        shadows,
        walls: w == null ? const [] : _wallsOf(w),
      );
    }

    // Where everybody and everything is during the shot.
    final own = [for (final o in s.set) _Room.of(_stand(o))];
    // Things hang on walls, and curtains before windows.
    final taken = <_Room>[], panes = <_Room>[];
    for (final (i, o) in s.set.indexed) {
      if (o.id.endsWith('wall')) continue;
      (_panes.contains(o.id) ? panes : taken).add(own[i]);
    }
    final views = <(SolidCamera, List<(Rect, double)>)>[];
    const n = 9;
    for (var i = 0; i < n; i++) {
      final t = s.seconds * (i + .5) / n;
      final cam = s.camera(t).at(size);
      final m = s.play(t, AvatarConfig.defaults, AvatarConfig.defaults);
      final stars = <(Rect, double)>[];
      for (final p in m.actors) {
        final x = p.pos.x, y = p.pos.y - 1.55 * .5 * p.sit, z = p.pos.z;
        taken.add(_Room(x - .75, x + .75, y, y + 2.8, z - .75, z + .75));
        final v = _Room(
          x - .6,
          x + .6,
          y + .1,
          y + 2.8,
          z - .4,
          z + .4,
        ).seen(cam);
        if (v != null) stars.add(v);
      }
      for (final b in m.bodies) {
        if (b.polys.isEmpty) continue;
        final r = _Room.of(b.polys);
        // The sea is no obstacle.
        if (r.x1 - r.x0 > 14) continue;
        taken.add(r);
        final v = r.seen(cam);
        if (v != null && r.z1 - r.z0 < 5) stars.add(v);
      }
      views.add((cam, stars));
    }

    final near = <Poly>[], glass = <On>[];
    final glows = [...place.glows], shadows = <Rect>[];
    bool blocks(_Room r) {
      for (final (cam, stars) in views) {
        final v = r.seen(cam);
        if (v == null) continue;
        final (at, d) = v;
        final frame = Offset.zero & size;
        if (d < 1.6 && at.overlaps(frame)) return true;
        // Nor may anything in front of them fill the picture.
        if (stars.isNotEmpty && at.overlaps(frame)) {
          final part = at.intersect(frame);
          final nearest = stars.map((s) => s.$2).reduce(math.min);
          if (d < nearest - .5 &&
              part.width * part.height > .07 * size.width * size.height) {
            return true;
          }
        }
        for (final (star, far) in stars) {
          if (d < far - .3 && at.overlaps(star.inflate(6))) return true;
        }
      }
      return false;
    }

    void ground(On o, _Room r) {
      if (r.y0 < .3 && r.y1 > .25) {
        shadows.add(Rect.fromLTRB(r.x0 - .1, r.z0 - .1, r.x1 + .1, r.z1 + .14));
      }
      final light = _lightOf[o.id];
      if (light != null) {
        glows.add((
          (r.x0 + r.x1) / 2,
          math.max((r.z0 + r.z1) / 2, r.z0),
          light.$1 * o.k,
          light.$2,
          light.$3,
        ));
      }
    }

    for (final (i, o) in s.set.indexed) {
      if (!o.id.endsWith('wall')) ground(o, own[i]);
    }
    for (final (o, faces, r) in place.stock) {
      final pane = _panes.contains(o.id), curtain = o.id.startsWith('curtain');
      if (taken.any((k) => r.meets(k, .06)) || blocks(r)) continue;
      double off(_Room k) =>
          (r.x0 + r.x1 - k.x0 - k.x1).abs() + (r.z0 + r.z1 - k.z0 - k.z1).abs();
      if (curtain && o.id != 'curtainl'
          ? !panes.any((k) => r.meets(k, .1) && off(k) < .9)
          : panes.any((k) => r.meets(k, .06))) {
        continue;
      }
      (pane ? panes : taken).add(r);
      if (_holes.containsKey(o.id)) glass.add(o);
      near.addAll(faces);
      ground(o, r);
    }
    final w = place.walls;
    return _Around(
      place,
      near,
      place.far?.call(s) ?? const [],
      glows,
      shadows,
      walls: w == null ? const [] : _wallsOf(w),
      panes: glass,
    );
  }
}

const _panes = {'window', 'nightwindow', 'daywindow'};

/// How far the light of something reaches over the ground.
const _lightOf = <String, (double, int, double)>{
  'lamppost': (3.6, 0xFFD890, .34),
  'lamp': (2.4, 0xFFD890, .3),
  'cornerlamp': (2.4, 0xFFE2A8, .3),
  'nightstand': (1.8, 0xFFD890, .26),
  'stonelamp': (2.0, 0xFFC97A, .34),
  'lantern': (2.2, 0xFFA070, .22),
  'pendant': (3.2, 0xFFE2A8, .22),
  'factorylamp': (3.4, 0xFFD890, .26),
  'striplight': (3.4, 0xFFFFFF, .16),
  'tikitorch': (1.8, 0xFFB060, .3),
  'bonfire': (3.0, 0xFFA050, .4),
  'fire': (3.0, 0xFF9A50, .36),
  'boiler': (3.0, 0xFF8A4C, .3),
  'console': (2.2, 0x60C8FF, .2),
  'crystals': (2.0, 0xA08CFF, .34),
  'cottage': (3.0, 0xFFD890, .2),
  'gatepost': (1.8, 0xFFE8B0, .2),
};

/// The walls to the left and right and the ceiling. They are only there from
/// inside, so the camera can look in from anywhere.
List<Poly> _wallsOf(_Walls w) {
  final out = <Poly>[];
  void quad(List<V3> at, V3 behind, int c) {
    final q = Poly.from(at, behind, Color(0xFF000000 | c));
    if (q != null) out.add(q);
  }

  const front = 9.0;
  for (final s in [-1.0, 1.0]) {
    void band(
      double y0,
      double y1,
      double inset,
      int c, [
      double? a,
      double? b,
    ]) {
      final x = s * (w.x - inset);
      quad(
        [
          V3(x, y0, a ?? w.z),
          V3(x, y1, a ?? w.z),
          V3(x, y1, b ?? front),
          V3(x, y0, b ?? front),
        ],
        V3(x + s, (y0 + y1) / 2, 0),
        c,
      );
    }

    band(0, w.high, 0, w.wall);
    if (w.stripe != null) {
      for (var z = w.z + .5; z < front; z += w.stripes) {
        band(1.1, w.high, .01, w.stripe!, z, z + .5);
      }
    }
    band(0, 1.05, .05, w.dado);
    band(1.05, 1.13, .07, w.beam);
    band(w.high - .26, w.high, .07, w.beam);
  }
  // Along the back wall, over whatever it is made of.
  void back(double y0, double y1, int c) => quad(
    [
      V3(-w.x, y0, w.z + .24),
      V3(-w.x, y1, w.z + .24),
      V3(w.x, y1, w.z + .24),
      V3(w.x, y0, w.z + .24),
    ],
    V3(0, y0, w.z - 1),
    c,
  );
  if (w.stripe != null) {
    for (var x = -w.x + .5; x < w.x - .5; x += w.stripes) {
      quad(
        [
          V3(x, 1.1, w.z + .16),
          V3(x, w.high, w.z + .16),
          V3(x + .5, w.high, w.z + .16),
          V3(x + .5, 1.1, w.z + .16),
        ],
        V3(x, 1, w.z - 1),
        w.stripe!,
      );
    }
  }
  back(1.05, 1.13, w.beam);
  back(w.high - .26, w.high, w.beam);
  quad(
    [
      V3(-w.x, w.high, w.z),
      V3(w.x, w.high, w.z),
      V3(w.x, w.high, front),
      V3(-w.x, w.high, front),
    ],
    V3(0, w.high + 1, 0),
    w.ceiling,
  );
  for (var x = -w.x + 1.6; x < w.x; x += w.beams) {
    quad(
      [
        V3(x, w.high - .1, w.z),
        V3(x + .36, w.high - .1, w.z),
        V3(x + .36, w.high - .1, front),
        V3(x, w.high - .1, front),
      ],
      V3(x, w.high + 1, 0),
      w.beam,
    );
  }
  return out;
}

// --- far away -------------------------------------------------------------------------

double _rnd(int i, double k) {
  final v = math.sin((i + 1) * k) * 43758.5453;
  return v - v.floor();
}

int _blend(int a, int b, double k) =>
    Color.lerp(Color(0xFF000000 | a), Color(0xFF000000 | b), k)!.toARGB32() &
    0xFFFFFF;

/// Rows of houses against the sky, at the back and at both sides.
List<Poly> _town(
  FilmShot s, {
  double at = 17,
  double tall = 9,
  double low = 0,
  List<int> paint = const [0x7F9FB4, 0xB8705F, 0xD9C0A8, 0x9A86B0, 0x86A890],
  bool behind = false,
  double haze = .3,
  double lit = .45,
}) {
  final out = <Poly>[];
  final night = s.dark;
  for (final row in [1, 0]) {
    final dist = at + row * 8;
    final fog = haze + row * .22;
    // Left, right, back (and behind the camera), side after side.
    for (final side in [0, 1, if (behind) 3, 2]) {
      final count = side < 2 ? 5 : 11;
      for (var i = 0; i < count; i++) {
        final id = row * 60 + side * 20 + i;
        final w = 4.2 + 2.6 * _rnd(id, 12.99);
        final h = tall * (.5 + .5 * _rnd(id, 78.23)) * (1 + row * .35);
        final along = (i - (count - 1) / 2) * 6.6 + 1.6 * _rnd(id, 4.14);
        final (x, z) = switch (side) {
          0 => (-dist - 6, -8.0 + along * .8 + 6),
          1 => (dist + 6, -8.0 + along * .8 + 6),
          3 => (along, dist + 8),
          _ => (along, -dist),
        };
        final c = _blend(paint[id % paint.length], s.low, fog);
        addBox(
          out,
          V3(x - w / 2, low - 1, z - 2),
          V3(x + w / 2, low + h, z + 2),
          Color(0xFF000000 | c),
          bottom: false,
        );
        addBox(
          out,
          V3(x - w / 2 - .2, low + h, z - 2.2),
          V3(x + w / 2 + .2, low + h + .35, z + 2.2),
          Color(0xFF000000 | _blend(c, 0x2A2433, .3)),
          bottom: false,
        );
        // Windows on the side that looks at us.
        final floors = (h / 2.1).floor();
        for (var f = 0; f < floors; f++) {
          for (var n = 0; n < 3; n++) {
            final on = night && _rnd(id * 31 + f * 7 + n, 9.7) < lit;
            final glass = Color(
              0xFF000000 |
                  (on
                      ? _blend(0xFFD98A, s.low, fog * .4)
                      : _blend(night ? 0x20243C : 0xCDEBFA, c, fog * .6)),
            );
            final y = low + .7 + f * 2.05, u = (n - 1) * w * .3;
            final List<V3> q;
            final V3 inside;
            if (side < 2) {
              final e = side == 0 ? x + w / 2 + .02 : x - w / 2 - .02;
              q = [
                V3(e, y, z + (n - 1) * 1.2 - .36),
                V3(e, y + 1.05, z + (n - 1) * 1.2 - .36),
                V3(e, y + 1.05, z + (n - 1) * 1.2 + .36),
                V3(e, y, z + (n - 1) * 1.2 + .36),
              ];
              inside = V3(x, y, z);
            } else {
              final e = side == 3 ? z - 2.02 : z + 2.02;
              q = [
                V3(x + u - w * .1, y, e),
                V3(x + u - w * .1, y + 1.05, e),
                V3(x + u + w * .1, y + 1.05, e),
                V3(x + u + w * .1, y, e),
              ];
              inside = V3(x + u, y, z);
            }
            final p = Poly.from(
              q,
              inside,
              glass,
              on ? Finish.glow : Finish.flat,
            );
            if (p != null) out.add(p);
          }
        }
      }
    }
  }
  return out;
}

/// Hills in the haze, one behind the other.
List<Poly> _hills(FilmShot s, int c, {double at = 26, double high = 5}) {
  final out = <Poly>[];
  for (final row in [2, 1, 0]) {
    final dist = at + row * 9;
    for (var i = 0; i < 11; i++) {
      final a = (i - 5) / 5 * 1.75 + row * .13;
      final id = row * 20 + i;
      final x = math.sin(a) * dist * 1.15, z = -math.cos(a) * dist;
      final h = high * (.55 + .6 * _rnd(id, 5.7)) * (1 + row * .4);
      final w = 9 + 5 * _rnd(id, 8.1);
      for (var k = 0; k < 3; k++) {
        final f = 1 - k * .28;
        addBox(
          out,
          V3(x - w * f, k == 0 ? -1 : h * k * .33, z - 2.4 * f),
          V3(x + w * f, h * (k + 1) * .33, z + 2.4 * f),
          Color(
            0xFF000000 |
                _blend(_blend(c, 0xFFFFFF, k * .05), s.low, .28 + row * .2),
          ),
          bottom: false,
        );
      }
    }
  }
  return out;
}

/// A line of trees all round.
List<Poly> _wood(
  FilmShot s,
  List<int> crowns, {
  double at = 13.5,
  int count = 26,
  bool pointed = false,
  double haze = .18,
}) {
  final out = <Poly>[];
  for (var i = 0; i < count; i++) {
    final a = (i / (count - 1) - .5) * 4.0;
    final d = at + 4.5 * _rnd(i, 3.3);
    // The ones farther to the side stand farther away.
    final x = math.sin(a) * d * 1.35, z = -math.cos(a) * d - 1.5;
    final k = .9 + .7 * _rnd(i, 7.7);
    final c = _blend(crowns[i % crowns.length], s.low, haze);
    void box(double w, double y0, double y1, int c) => addBox(
      out,
      V3(x - w * k, y0 * k, z - w * k),
      V3(x + w * k, y1 * k, z + w * k),
      Color(0xFF000000 | c),
      bottom: false,
    );
    box(.18, 0, 1.5, _blend(0x6B4A33, s.low, haze));
    if (pointed) {
      box(1.1, 1.0, 2.2, c);
      box(.8, 2.2, 3.2, _blend(c, 0xFFFFFF, .05));
      box(.45, 3.2, 4.3, _blend(c, 0xFFFFFF, .1));
    } else {
      box(1.2, 1.4, 2.9, c);
      box(.8, 2.9, 3.9, _blend(c, 0xFFFFFF, .08));
    }
  }
  return out;
}

/// Low green islands across the water.
List<Poly> _islands(
  FilmShot s,
  List<(double, double, double)> at,
  double haze,
) {
  final out = <Poly>[];
  for (final (i, (x, w, h)) in at.indexed) {
    const z = -32.0;
    void box(double dx, double w, double y0, double y1, double d, int c) =>
        addBox(
          out,
          V3(x + dx - w, y0, z - d),
          V3(x + dx + w, y1, z + d),
          Color(0xFF000000 | _blend(c, s.low, haze)),
          bottom: false,
        );
    box(0, w, -.4, .35, 3, 0xD9C79C);
    box(.2, w * .9, .35, .35 + h * .4, 2.6, 0x7FA277);
    box(-w * .12, w * .62, .35 + h * .4, .35 + h * .75, 2, 0x8AAF80);
    box(-w * .2, w * .3, .35 + h * .75, .35 + h, 1.4, 0x97BA8A);
    for (var k = 0; k < 5; k++) {
      final tx = (_rnd(i * 9 + k, 3.7) - .5) * 1.5 * w;
      box(tx, .5, .3 + h * .4, 1.5 + h * .4, 2.7, 0x5E8A63);
    }
  }
  return out;
}

List<Poly> _afar(List<On> all, FilmShot s, [double haze = .3]) => [
  for (final o in all)
    for (final q in _stand(o))
      Poly.from(
            [
              for (var i = 0; i < q.pts.length; i += 3)
                V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]),
            ],
            V3(q.pts[0] - q.n.x, q.pts[1] - q.n.y, q.pts[2] - q.n.z),
            Color(0xFF000000 | _blend(q.argb & 0xFFFFFF, s.low, haze)),
            q.finish,
          ) ??
          q,
];

// --- what moves by itself -------------------------------------------------------------

/// Birds crossing the sky.
List<Body> _birds(double t, {int n = 4, int c = 0x4A5568, double high = 8}) => [
  for (var i = 0; i < n; i++)
    () {
      final polys = <Poly>[];
      final x = (t * (1.1 + .2 * i) + i * 9.7) % 44 - 22;
      final y = high + 1.6 * _rnd(i, 3.1) + .5 * math.sin(t * .6 + i);
      final z = -12.0 - 5 * _rnd(i, 6.3);
      final flap = .5 * math.sin(t * 6.5 + i * 2);
      for (final s in [-1.0, 1.0]) {
        for (final up in [1.0, -1.0]) {
          final q = Poly.from(
            [
              V3(x, y, z - .16),
              V3(x + .06, y, z + .16),
              V3(x - .1, y + flap, z + s * .9),
            ],
            V3(x, y - up, z),
            Color(0xFF000000 | c),
            Finish.flat,
          );
          if (q != null) polys.add(q);
        }
      }
      return Body(polys);
    }(),
];

/// Clouds sailing slowly, light or [c].
List<Body> _clouds(
  double t, {
  int n = 5,
  int c = 0xFFFFFF,
  double high = 9,
  double seed = 0,
}) => [
  for (var i = 0; i < n; i++)
    () {
      final polys = <Poly>[];
      final far = -24.0 - 10 * _rnd(i, 2.9 + seed);
      final x = (t * (.16 + .06 * _rnd(i, 5.5)) + i * 58 / n) % 58 - 29;
      final y = high + 4 * _rnd(i, 9.1 + seed), k = 1 + .8 * _rnd(i, 4.7);
      void box(double dx, double w, double y0, double y1) => addBox(
        polys,
        V3(x + (dx - w) * k, y + y0 * k, far - 1),
        V3(x + (dx + w) * k, y + y1 * k, far + 1),
        Color(0xFF000000 | c),
        finish: Finish.flat,
      );
      box(0, 2.6, 0, .8);
      box(-.4, 1.5, .8, 1.4);
      box(1.0, .8, .8, 1.15);
      return Body(polys);
    }(),
];

/// Little lights that drift about, each fading in and out.
List<Body> _fireflies(
  double t, {
  int n = 12,
  int c = 0xFFF3A0,
  double wide = 9,
  double by = 0,
}) => [
  for (var i = 0; i < n; i++)
    if (math.sin(t * (.8 + _rnd(i, 2.2)) + i * 2.1) > -.2)
      () {
        final polys = <Poly>[];
        final x =
            (_rnd(i, 12.9) - .5) * 2 * wide + 1.1 * math.sin(t * .4 + i * 1.7);
        final y = .7 + 2.4 * _rnd(i, 4.4) + .4 * math.sin(t * .7 + i);
        final z = by - 5.5 + 4.4 * _rnd(i, 7.1) + .6 * math.cos(t * .5 + i);
        final k =
            .045 * _ease(-.2, .6, math.sin(t * (.8 + _rnd(i, 2.2)) + i * 2.1));
        addBox(
          polys,
          V3(x - k, y - k, z - k),
          V3(x + k, y + k, z + k),
          Color(0xFF000000 | c),
          finish: Finish.glow,
        );
        return Body(polys);
      }(),
];

/// Smoke going up from a chimney.
Body _smoke(double t, double x, double y, double z, int c) {
  final polys = <Poly>[];
  for (var i = 0; i < 4; i++) {
    final k = (t * .22 + i / 4) % 1.0;
    final w = .16 + .34 * k;
    addBox(
      polys,
      V3(x + .9 * k * k - w, y + 2.6 * k, z - w),
      V3(x + .9 * k * k + w, y + 2.6 * k + w * 1.4, z + w),
      Color(0xFF000000 | c),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

/// Small rocks turning in space.
List<Body> _drift(double t) => [
  for (var i = 0; i < 7; i++)
    _prop(
      On(
        'rocks',
        (_rnd(i, 3.9) * 40 + t * (.12 + .1 * _rnd(i, 1.7))) % 40 - 20,
        -13 - 9 * _rnd(i, 8.3),
        y: -5 + 13 * _rnd(i, 6.1),
        r: t * .12 + i * 2,
        k: .3 + .5 * _rnd(i, 4.9),
      ),
    ),
];

// --- the places -----------------------------------------------------------------------

final _known = <String, _Place>{};

_Place? _placeOf(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  double wall(String id) => s.set.firstWhere((o) => o.id == id).z;
  _Place get(String key, _Place Function() make) => _known[key] ??= make();

  if (s.road case final road?) {
    return has('nightwall')
        ? get('longhall', _longHall)
        : road.across
        ? get('longstreet', _longStreet)
        : get('stroll${s.dark}', () => _strollAround(s.dark));
  }
  if (s.title == 'The End' || s.title == 'To Be Continued') {
    return get('bow', _theBow);
  }
  for (final own in _talePlaces) {
    if (own(s) case final place?) return get(place.key, () => place);
  }
  if (has('oldwall')) {
    final z = wall('oldwall');
    return get('oldday$z', () => _oldRooms(z, night: false));
  }
  if (has('oldnightwall')) {
    final z = wall('oldnightwall');
    return get('oldnight$z', () => _oldRooms(z, night: true));
  }
  if (has('backwall')) {
    final z = wall('backwall');
    if (has('stove')) return get('kitchen$z', () => _homeKitchen(z));
    if (has('towels')) return get('bath$z', () => _washRoom(z));
    if (has('sofa')) return get('living$z', () => _livingRoom(z));
    return get('work$z', () => _workRoom(z));
  }
  if (has('nightwall')) {
    final z = wall('nightwall');
    return has('bigbed')
        ? get('bedroom$z', () => _nightBedroom(z))
        : get('night$z', () => _nightHouse(z));
  }
  if (has('brickwall')) return get('factory', () => _oldFactory(-4.4));
  if (has('stonewall')) return get('tower', () => _towerRoom(-3.6));
  if (has('shelfwall')) return get('ship', () => _greyShip(-3.4));
  if (has('hallwall')) return get('hall', () => _schoolHallway(-2.6));
  if (has('stage')) return get('caps', _capsHall);
  if (has('rosewall')) {
    final z = wall('rosewall');
    if (has('blackboard') || has('schooldesk')) {
      return get('class$z', () => _classroomAround(z));
    }
    if (has('shoji')) return get('hiro$z', () => _hiroAround(z));
    if (has('watercooler')) return get('office$z', () => _officeAround(z));
    if (has('bed')) {
      final twin = s.set.where((o) => o.id == 'bed').length > 1;
      return get(
        'rosebed$z$twin',
        () => twin ? _twinRooms(z) : _roseBedroom(z),
      );
    }
    return get('study$z', () => _officeAround(z));
  }
  if (has('cineseat')) {
    return get('cinema${has('velvetwall')}', () => _cinema(has('velvetwall')));
  }
  if (has('candystall')) return get('fair', _fairground);
  if (has('hillbench')) return get('hill', _underTheSky);
  if (has('telescope')) return get('roof', _roofTop);
  if (has('lighthouse')) {
    return get('isle${s.dark || s.rain}', () => _isleAround(s.dark || s.rain));
  }
  if ((has('umbrella') || has('cottage')) && s.far != null) {
    final grey = s.top == 0x6F7F92;
    return get('shore$grey${s.dark}', () => _shoreAround(grey, s.dark));
  }
  if (has('moonlet')) return get('moonlet', _onMoonlet);
  if (s.ground == null) {
    if (s.top == 0) return null;
    return s.stars > 0
        ? get('space', _openSpace)
        : get('sea${s.dark}', () => _openSea(s.dark));
  }
  if (has('school')) return get('campus', _campusAround);
  if (has('fountain')) return get('square', _squareAround);
  if (has('gazebo')) return get('lights', _parkAround);
  if (has('stonelamp')) return get('hirofront', _hiroStreet);
  if (has('tulips')) return get('blossoms', _blossomsAround);
  final green = ((s.ground! >> 8) & 255) > ((s.ground! >> 16) & 255) + 12;
  if (green) return get('green${s.dark}', () => _village(s.dark));
  if (s.pink > 0) {
    return has('lamppost') || has('fhouse1')
        ? get('pinkstreet${has('shed')}', () => _pinkStreet(has('shed')))
        : get('stroll${s.dark}', () => _strollAround(s.dark));
  }
  return get('street', _nightTown);
}

/// The rooms of the house that remembers: faded paper, bare boards, and very
/// little that anybody has touched.
_Place _oldRooms(double z, {required bool night}) => _Place(
  night ? 'oldnight' : 'oldday',
  walls: night
      ? _Walls(
          8.6,
          z,
          6,
          0x3F4A48,
          0x35302F,
          0x2C3233,
          0x241F1E,
          stripe: 0x45514E,
        )
      : _Walls(
          8.6,
          z,
          5.4,
          0xA9AE93,
          0x6E5844,
          0xBDB6A0,
          0x5A4634,
          stripe: 0x9DA388,
        ),
  things: [
    On('tallbooks', -7.2, z + .9, r: .2),
    On('crate', 7.0, z + 1.0, r: -.3),
    On('boxes', -7.0, z + 3.2),
  ],
  patches: [
    ..._boards(
      8.6,
      z,
      night ? 0x4A3A31 : 0x8A6648,
      night ? 0x42342C : 0x7F5D41,
      night ? 0x2A211D : 0x5E4430,
    ),
    ..._carpet(0, .4, 3.6, 1.8, 0x6A3B3E, 0x8C6A4A),
  ],
);

const _roseWalls = _Walls(
  8.8,
  -3.4,
  6,
  0xF9CBD9,
  0xFFEAF0,
  0xFFF1F5,
  0xF2A9C1,
  stripe: 0xFBD6E1,
);

_Walls _dayWalls(double z, [double x = 8.6]) =>
    _Walls(x, z, 5.4, 0xE8D3BF, 0xF7EFE4, 0xF6EBDD, 0xC9A27A, stripe: 0xEDDBC9);

_Walls _nightWalls(double z, [double x = 8.6]) =>
    _Walls(x, z, 6, 0x48506E, 0x5B6484, 0x3E4664, 0x363D58, stripe: 0x4D5675);

/// A carpet with a border.
List<_Patch> _carpet(double x, double z, double w, double d, int c, int edge) =>
    [
      (x - w, z - d, x + w, z + d, edge),
      (x - w + .18, z - d + .18, x + w - .18, z + d - .18, c),
      (x - w + .5, z - d + .5, x + w - .5, z + d - .5, _blend(c, edge, .4)),
      (x - w + .62, z - d + .62, x + w - .62, z + d - .62, c),
    ];

/// Floor boards from one side wall to the other.
List<_Patch> _boards(double x, double z, int a, int b, [int? gap]) => [
  for (var i = 0; i < 14; i++) ...[
    (-x, z + i * .95, x, z + i * .95 + .95, i.isEven ? a : b),
    if (gap != null) (-x, z + i * .95, x, z + i * .95 + .035, gap),
  ],
  if (gap != null)
    for (var i = 0; i < 14; i++)
      for (var x0 = -x + (i % 3) * 1.4; x0 < x; x0 += 4.2)
        (x0, z + i * .95, x0 + .035, z + i * .95 + .95, gap),
];

/// Square tiles.
List<_Patch> _tiles(double x, double z, double size, int a, int b) => [
  for (var i = 0; i * size < 13; i++)
    for (var j = 0; -x + j * size < x; j++)
      (
        -x + j * size,
        z + i * size,
        math.min(x, -x + (j + 1) * size),
        z + (i + 1) * size,
        (i + j).isEven ? a : b,
      ),
];

/// Sunlight through a window at ([x], [z]).
List<_Patch> _sunOn(double x, double z, int c) => [
  (x - .9, z + .5, x - .06, z + 1.35, c),
  (x + .06, z + .5, x + .9, z + 1.35, c),
  (x - .9, z + 1.47, x - .06, z + 2.3, c),
  (x + .06, z + 1.47, x + .9, z + 2.3, c),
];

_Place _livingRoom(double z) => _Place(
  'living',
  walls: _dayWalls(z),
  patches: [
    ..._boards(8.6, z, 0xD7A777, 0xD2A06E, 0xBF8D5C),
    ..._carpet(0, .7, 4.4, 1.9, 0xE88C7A, 0xFFF1DE),
    ..._sunOn(6.6, z + .3, 0xF0C896),
  ],
  things: [
    On('window', -6.9, z + .2),
    On('curtainblue', -6.9, z + .3),
    On('window', 1.0, z + .2),
    On('curtainblue', 1.0, z + .3),
    On('window', 6.8, z + .2),
    On('curtainblue', 6.8, z + .3),
    On('photos', -3.6, z + .22),
    On('frames', -1.4, z + .22),
    On('wallclock', 3.7, z + .2),
    On('painting', 4.0, z + .2),
    On('wallshelf', -1.2, z + .2),
    On('floorplant', -8.0, z + .8),
    On('tallbooks', -.4, z + .6),
    On('cornerlamp', -6.0, z + .7),
    On('flowertable', 1.6, z + .3),
    On('floorplant', 7.9, z + .8),
    On('radiator', 1.0, z + .4),
    On('radiator', -6.9, z + .4),
    On('cabinet', 6.2, z + .7),
    const On('fire', -8.0, .4, r: _pi / 2),
    const On('painting', -8.4, .4, y: 1.0, r: _pi / 2),
    const On('armchair', -6.9, 2.4, r: 2.0),
    const On('tallbooks', -8.2, -1.8, r: _pi / 2),
    const On('basket', -7.7, 1.9),
    const On('piano', 8.0, .6, r: -_pi / 2),
    const On('photos', 8.4, .6, y: .4, r: -_pi / 2),
    const On('wardrobe', 8.0, 3.0, r: -_pi / 2),
    const On('guitar', 7.7, -1.4, r: -.7),
    const On('beanbag', 5.6, 1.7, r: -.6),
    const On('cushions', -5.0, 2.6, r: .4),
    const On('bookstack', -5.4, -.6, r: .5),
    const On('teddy', 6.6, 2.7, r: -.9, k: .7),
    const On('pendant', -2.6, -.6),
    const On('pendant', 3.4, -.6),
  ],
);

_Place _workRoom(double z) => _Place(
  'work',
  walls: _dayWalls(z),
  patches: [
    ..._boards(8.6, z, 0xD7A777, 0xD2A06E, 0xBF8D5C),
    ..._carpet(0, .6, 3.0, 1.7, 0x7FA6C4, 0xF4EDE2),
    ..._sunOn(-7.2, z + .3, 0xF0C896),
  ],
  things: [
    On('pegboard', -4.2, z + .22),
    On('blueprint', -1.6, z + .2),
    On('blueprint', .5, z + .2),
    On('window', 2.4, z + .2),
    On('curtainmint', 2.4, z + .3),
    On('window', -7.2, z + .2),
    On('curtainmint', -7.2, z + .3),
    On('gears', 7.2, z + .22),
    On('wallclock', -2.6, z + .2),
    On('posterrobot', 6.6, z + .2),
    On('partsbox', -1.3, z + .8),
    On('partsbox', .5, z + .75, r: .2),
    On('boxes', 7.2, z + .9),
    On('barrel', -7.9, z + .8),
    On('crate', -6.6, z + .8),
    On('stool', -3.2, z + 1.9),
    const On('pcdesk', -8.0, .3, r: _pi / 2),
    const On('posterrobot', -8.4, .3, y: 1.0, r: _pi / 2),
    const On('chair', -6.9, .3, r: -_pi / 2),
    const On('bike', -7.8, 2.8, r: _pi / 2),
    const On('shelf', -8.4, -1.7, r: _pi / 2, y: .4),
    const On('window', 8.4, .2, r: -_pi / 2),
    const On('curtainmint', 8.3, .2, r: -_pi / 2),
    const On('dresser', 8.0, 2.8, r: -_pi / 2),
    const On('sofa', 7.7, .2, r: -_pi / 2),
    const On('floorplant', 7.8, -1.6),
    const On('trash', 5.9, -1.5),
    const On('bookstack', 5.4, 1.8, r: .4),
    const On('partsbox', -5.4, 1.9, r: .6),
    const On('gymball', 6.2, 2.6),
    const On('pendant', -2.8, -.8),
    const On('pendant', 2.8, -.8),
  ],
);

_Place _homeKitchen(double z) => _Place(
  'kitchen',
  walls: _dayWalls(z, 9.2),
  patches: [
    ..._boards(9.2, z, 0xCDA079, 0xC79A72, 0xB4855E),
    ..._carpet(0, .3, 3.1, 1.9, 0x6FA0B8, 0xF4EDE2),
  ],
  things: [
    On('curtainblue', 0, z + .3),
    On('hangpots', -6.8, z + .2, y: .4),
    On('bigfridge', -8.4, z + .9),
    On('counter', -2.0, z + .8),
    On('wallshelf', -2.6, z + .2, y: .2),
    On('anchor', 2.4, z + .2),
    On('seamap', 6.6, z + .22, y: .4),
    On('tallbooks', 6.8, z + .7),
    On('barrel', 8.5, z + .8),
    On('floorplant', 2.4, z + .8),
    On('shoerack', 4.4, z + .6),
    const On('window', -9.0, .3, r: _pi / 2),
    const On('curtainblue', -8.9, .3, r: _pi / 2),
    const On('sofa', -8.4, .3, r: _pi / 2),
    const On('basket', -8.3, 2.3),
    const On('veg', -8.4, -1.8, r: _pi / 2, k: .8),
    const On('bed', 7.8, 1.6, r: -_pi / 2),
    const On('nightstand', 8.6, -.4, r: -_pi / 2),
    const On('shipwheel', 9.0, 1.4, y: .3, r: -_pi / 2),
    const On('window', 9.0, -1.4, r: -_pi / 2),
    const On('cornerlamp', 5.8, -1.2),
    const On('ropecoil', 5.4, 1.4),
    const On('rowboat', -6.4, 3.4, k: .5, r: .4),
    const On('bookstack', 4.6, .9, r: .3),
    const On('pendant', 0, -1.2),
    const On('pendant', -5.4, -1.2),
  ],
);

_Place _washRoom(double z) => _Place(
  'bath',
  walls: _Walls(8.4, z, 5.4, 0xE8D3BF, 0xBFE0E4, 0xF6EBDD, 0x8FC4CC),
  patches: [
    ..._tiles(8.4, z, 1.0, 0xE8F1F3, 0xD6E6EA),
    ..._carpet(0, 1.6, 2.6, .8, 0xF7A8C4, 0xFFFFFF),
  ],
  things: [
    On('blueprint', -1.0, z + .2),
    On('window', 1.2, z + .2),
    On('curtainmint', 1.2, z + .3),
    On('pegboard', -4.0, z + .22),
    On('mirror', 5.2, z + .2),
    On('sinkunit', 7.0, z + .8),
    On('washer', -7.2, z + .8),
    On('partsbox', -1.6, z + .8),
    On('barrel', 1.4, z + .8),
    const On('vanity', 7.9, .2, r: -_pi / 2),
    const On('toilet', 7.6, 2.4, r: -_pi / 2),
    const On('shower', -7.6, .2, r: _pi / 2),
    const On('ducks', 5.4, 1.4),
    const On('boxes', -6.6, 2.6, r: .5),
    const On('floorplant', -7.8, -1.2),
    const On('partsbox', 5.6, -.4, r: -.4),
    const On('gears', -8.2, 2.4, r: _pi / 2),
    const On('stool', -5.2, .4),
    const On('pendant', -2.4, -.8),
    const On('pendant', 2.8, -.8),
  ],
);

_Place _nightHouse(double z) => _Place(
  'night',
  walls: _nightWalls(z),
  patches: [
    ..._boards(8.6, z, 0x8A6B58, 0x836552, 0x6E5342),
    ..._carpet(0, .4, 3.8, 1.9, 0x5E4A86, 0xB9A3D6),
  ],
  glows: const [
    (-4.0, -1.6, 2.2, 0x8FB4FF, .16),
    (4.6, -1.6, 2.2, 0x8FB4FF, .16),
  ],
  things: [
    On('curtainviolet', -4.0, z + .34),
    On('curtainviolet', -3.6, z + .34),
    On('curtainviolet', -3.0, z + .34),
    On('curtainviolet', 4.6, z + .34),
    On('nightwindow', -4.4, z + .2),
    On('curtainviolet', -4.4, z + .34),
    On('nightwindow', 5.6, z + .2),
    On('curtainviolet', 5.6, z + .34),
    On('frames', -7.2, z + .24),
    On('wallclock', 2.0, z + .24),
    On('painting', -1.8, z + .24),
    On('photos', 2.6, z + .24),
    On('frames', 7.4, z + .24),
    On('tallbooks', 7.3, z + .7),
    On('floorplant', -7.8, z + .8),
    On('tallbooks', -6.4, z + .7),
    On('shoerack', 1.9, z + .6),
    On('flowertable', -1.8, z + .3),
    On('cornerlamp', 6.4, z + .8),
    const On('fire', -8.0, .3, r: _pi / 2),
    const On('painting', -8.4, .3, y: 1.1, r: _pi / 2),
    const On('armchair', -6.7, 2.3, r: 2.0),
    const On('cabinet', -8.1, -1.9, r: _pi / 2),
    const On('dresser', 8.1, .3, r: -_pi / 2),
    const On('nightwindow', 8.4, 2.6, r: -_pi / 2),
    const On('photos', 8.4, -1.7, r: -_pi / 2),
    const On('floorplant', 7.8, 2.2),
    const On('bookstack', -5.4, .8, r: .5),
    const On('beanbag', 5.8, 1.8, r: -.7),
    const On('guitar', 7.8, -1.5, r: -.6),
    const On('basket', -7.7, 1.6),
  ],
);

_Place _nightBedroom(double z) => _Place(
  'bedroom',
  walls: _nightWalls(z, 7.8),
  patches: [
    ..._boards(7.8, z, 0x8A6B58, 0x836552, 0x6E5342),
    ..._carpet(0, .6, 3.6, 2.2, 0x6C5AA8, 0xC9B8E8),
  ],
  glows: const [(4.6, -1.4, 2.4, 0x8FB4FF, .2)],
  things: [
    On('curtainviolet', 4.6, z + .34),
    On('nightstand', 2.6, z + 1.0),
    On('frames', 0, z + .24, y: .7),
    On('posterstar', -3.2, z + .24, y: .5),
    On('wallclock', 2.4, z + .24, y: .3),
    On('floorplant', 6.8, z + .8),
    On('radiator', 4.6, z + .4),
    On('teddy', 3.6, z + 1.2, r: -.4, k: .8),
    const On('pcdesk', -7.1, .4, r: _pi / 2),
    const On('posterrobot', -7.6, .4, y: 1.4, r: _pi / 2),
    const On('chair', -5.9, .4, r: -_pi / 2),
    const On('tallbooks', 7.4, .3, r: -_pi / 2),
    const On('dresser', 7.3, 2.8, r: -_pi / 2),
    const On('painting', 7.6, -1.7, r: -_pi / 2),
    const On('guitar', 6.8, -1.2, r: -.7),
    const On('slippers', 2.5, .3, r: .3),
    const On('bookstack', -2.6, .2, r: .4),
    const On('beanbag', 5.0, 1.6, r: -.6),
    const On('gymball', -5.2, 2.2),
    const On('shelf', -7.6, -1.6, r: _pi / 2, y: .3),
  ],
);

_Place _oldFactory(double z) => _Place(
  'factory',
  walls: _Walls(
    10.6,
    z,
    8,
    0x5A4A4A,
    0x4A3C3C,
    0x2C2526,
    0x3A2F2F,
    stripe: 0x614F4E,
  ),
  patches: [
    ..._tiles(10.6, z, 2.0, 0x5E5650, 0x574F4A),
    for (var i = 0; i < 13; i++)
      (
        -10.0 + i * 1.6,
        2.4,
        -9.2 + i * 1.6,
        2.62,
        i.isEven ? 0xC9A23A : 0x2C2526,
      ),
    (-4.6, 3.0, -2.8, 4.0, 0x4E4742),
    (5.0, 1.2, 6.6, 2.2, 0x4E4742),
  ],
  glows: const [
    (-4.0, -1.0, 3.0, 0x8FB4FF, .13),
    (3.6, -1.0, 3.0, 0x8FB4FF, .13),
  ],
  things: [
    On('factorywindow', -7.2, z + .2),
    On('factorywindow', -3.6, z + .2),
    On('factorywindow', 0, z + .2),
    On('factorywindow', 3.6, z + .2),
    On('factorywindow', 7.2, z + .2),
    On('pipes', 4.6, z + .34),
    On('boiler', 9.2, z + 1.4),
    On('barrel', -9.6, z + 1.0),
    On('barrel', -8.6, z + .9),
    On('barrel', 7.9, z + 1.2),
    On('crate', -9.7, z + 2.1),
    On('crate', -9.6, z + 2.1, y: 1.0, r: .3, k: .8),
    const On('conveyor', -10.0, 1.0, r: _pi / 2),
    const On('toyposter', -10.4, -2.0, r: _pi / 2),
    const On('gears', -10.4, 1.0, y: 1.6, r: _pi / 2, k: 1.3),
    const On('conveyor', 9.8, 1.6, r: -_pi / 2),
    const On('toyposter', 10.4, -.8, r: -_pi / 2),
    const On('gears', 10.4, 1.8, y: 1.4, r: -_pi / 2, k: 1.4),
    const On('partsbox', 7.4, -.6, r: -.5),
    const On('partsbox', -7.6, 1.9, r: .5),
    const On('boxes', 7.0, 2.6, r: -.4),
    const On('partsbox', 4.6, -2.0, r: .2),
    const On('crate', 6.4, -1.9, r: .4),
    const On('barrel', -6.9, -1.8),
    const On('wheels', -5.0, 2.8, r: .7),
    const On('factorylamp', -6.0, -.4),
    const On('factorylamp', -2.0, -1.4),
    const On('factorylamp', 2.4, -1.4),
    const On('factorylamp', 6.2, -.4),
  ],
  moves: (t, s) => [
    // Dust in the light of the windows.
    ..._fireflies(t * .5, n: 14, c: 0x8C8590, wide: 8),
  ],
);

_Place _towerRoom(double z) => _Place(
  'tower',
  walls: _Walls(
    8.2,
    z,
    6,
    0x9A9FA6,
    0x868B93,
    0x6B5442,
    0x54402F,
    stripe: 0x949AA2,
  ),
  patches: [
    ..._boards(8.2, z, 0x8A8078, 0x817870, 0x6A625B),
    ..._carpet(0, 1.3, 3.2, 1.3, 0x3F6A88, 0xE9D9B4),
  ],
  glows: const [(0, -1.4, 5.4, 0xFFE8A0, .3)],
  things: [
    On('curtainblue', -4.4, z + .34),
    On('curtainblue', 4.4, z + .34),
    On('seamap', -1.9, z + .24, y: .6),
    On('shipwheel', 1.9, z + .24, y: .7),
    On('anchor', 7.2, z + .24),
    On('tallbooks', -7.0, z + .7),
    On('barrel', 7.4, z + .9),
    On('barrel', 6.6, z + 1.7),
    On('crate', 5.8, z + .9, y: 1.0, k: .7, r: .3),
    On('ropecoil', -2.6, z + .9),
    On('floorplant', 3.0, z + .7, k: .8),
    const On('bed', -7.0, 1.0, r: _pi / 2),
    const On('nightstand', -7.7, -.9, r: _pi / 2),
    const On('photos', -8.0, 1.0, y: .5, r: _pi / 2),
    const On('desk', 7.6, 1.2, r: -_pi / 2),
    const On('chair', 6.5, 1.2, r: _pi / 2),
    const On('wallshelf', 8.0, 1.2, y: .9, r: -_pi / 2),
    const On('nightwindow', 8.0, -1.2, r: -_pi / 2),
    const On('telescope', 5.6, -1.4, r: -.6, k: .9),
    const On('stool', -4.6, -.9),
    const On('bookstack', -5.0, 1.4, r: .4),
    const On('basket', 5.2, 2.6),
    const On('lantern', -3.4, -1.4, k: 1.6),
  ],
);

_Place _greyShip(double z) => _Place(
  'ship',
  walls: _Walls(
    9.6,
    z,
    7,
    0x232734,
    0x2C3142,
    0x1A1D28,
    0x343A4E,
    stripe: 0x272C3A,
  ),
  patches: [
    ..._tiles(9.6, z, 1.6, 0x4A4F5C, 0x444956),
    (-9.6, .9, 9.6, 1.0, 0x6F8CFF),
    (-9.6, 3.2, 9.6, 3.3, 0x6F8CFF),
  ],
  glows: const [
    (-5, -1.6, 3.4, 0xFFE27A, .2),
    (0, -1.6, 3.4, 0xFFE27A, .22),
    (5, -1.6, 3.4, 0xFFE27A, .2),
  ],
  things: [
    On('lightstrip', -8.2, z + .5),
    On('lightstrip', 8.2, z + .5),
    const On('console', -9.0, .4, r: _pi / 2),
    const On('porthole', -9.4, -1.6, y: .8, r: _pi / 2),
    const On('porthole', -9.4, 2.4, y: .8, r: _pi / 2),
    const On('porthole', 9.4, -1.0, y: .8, r: -_pi / 2),
    const On('porthole', 9.4, 1.4, y: .8, r: -_pi / 2),
    const On('console', 9.0, 2.4, r: -_pi / 2),
    const On('readchair', 7.6, -1.6, r: -.9),
    const On('photos', 9.4, 3.6, r: -_pi / 2),
    const On('barrel', -8.8, -2.0),
    const On('crate', 8.6, -.2),
    const On('boxes', -7.4, 2.8, r: .5),
    const On('telescope', 6.4, 1.8, r: -.8),
    const On('striplight', -4, -.6, y: 1.4),
    const On('striplight', 4, -.6, y: 1.4),
  ],
);

_Place _schoolHallway(double z) => _Place(
  'hall',
  walls: _Walls(14.6, z, 5.4, 0xFCE3EA, 0xF7B5CB, 0xFFF3F6, 0xF2A9C1),
  patches: [
    ..._tiles(14.6, z, 1.3, 0xF4D9DE, 0xECCBD3),
    (-14.6, 1.0, 14.6, 1.24, 0xE58AAE),
    (-14.6, -1.0, 14.6, -.86, 0xFFF4F7),
  ],
  things: [
    On('wallclock', -.6, z + .24, y: 1.0),
    On('noticeboard', -4.6, z + .24, y: .1),
    On('noticeboard', 3.2, z + .24, y: .1),
    On('bunting', -7.6, z + .26, y: .7),
    On('bunting', 7.9, z + .26, y: .9),
    On('classdoor', 4.8, z + .24, k: 1),
    On('classdoor', -11.0, z + .24),
    On('classdoor', 12.0, z + .24),
    On('bench', 6.5, z + .8),
    On('floorplant', 8.0, z + .8),
    On('watercooler', -12.6, z + .8),
    On('floorplant', -13.4, z + .8),
    On('trash', 11.0, z + .7),
    On('planter', 9.6, z + .7),
    On('posterstar', 13.4, z + .24),
    const On('floorplant', -13.6, 1.4),
    const On('classdoor', 14.4, .6, r: -_pi / 2),
    const On('classdoor', -14.4, .6, r: _pi / 2),
    const On('striplight', -8, .2),
    const On('striplight', -4, .2),
    const On('striplight', 0, .2),
    const On('striplight', 4, .2),
    const On('striplight', 8, .2),
  ],
);

_Place _capsHall() => _Place(
  'caps',
  walls: const _Walls(13, -5, 9, 0xF9CBD9, 0xE58AAE, 0xFFF1F5, 0xE58AAE),
  patches: [
    ..._boards(13, 1.2, 0xE9C3C6, 0xE3B9BE, 0xD9A8B2),
    (-1.3, 1.0, 1.3, 12, 0xD9527F),
    (-1.15, 1.0, 1.15, 12, 0xE86A93),
  ],
  glows: const [(0, .2, 4.4, 0xFFF3C4, .3)],
  things: [
    for (final s in [-1.0, 1.0]) ...[
      On('spotlight', s * 8.2, 1.2, r: -s * .7),
      On('banner', s * 8.6, -1.6, y: 1.2),
      On('banner', s * 11.0, -1.6, y: 1.2),
      On('flowertub', s * 6.8, 1.8),
      On('pottree', s * 9.4, 1.4),
      On('balloons', s * 7.4, 2.0),
      On('giftstack', s * 10.6, 1.4, r: -s * .4),
    ],
  ],
);

_Place _classroomAround(double z) => _Place(
  'class',
  walls: _roseWalls,
  patches: [
    ..._boards(8.8, z, 0xE9C3C6, 0xE3B9BE, 0xD6A6AE),
    ..._sunOn(-6.6, -1.0, 0xFFE3DC),
  ],
  things: [
    On('alphabet', 0, z + .24),
    On('wallclock', 3.9, z + .24, y: .9),
    On('posterstar', -3.9, z + .24, y: .9),
    On('noticeboard', 7.0, z + .24),
    On('bookstack', 2.2, z + .9),
    On('easel', -7.4, z + 1.2, r: .5),
    On('floorplant', 8.0, z + .8),
    On('cabinet', 6.7, z + .7),
    On('teddy', 5.4, z + .8, k: .7),
    const On('daywindow', -8.6, -.6, r: _pi / 2),
    const On('curtainrose', -8.5, -.6, y: .3, r: _pi / 2),
    const On('daywindow', -8.6, 2.6, r: _pi / 2),
    const On('daywindow', 8.6, -.6, r: -_pi / 2),
    const On('curtainrose', 8.5, -.6, y: .3, r: -_pi / 2),
    const On('daywindow', 8.6, 2.6, r: -_pi / 2),
    const On('shelf', -8.5, 1.0, r: _pi / 2),
    const On('planter', 8.2, -.6, r: -_pi / 2),
    const On('radiator', -8.4, -.6, r: _pi / 2),
    const On('trash', -6.3, -2.4),
    const On('striplight', -3.6, -.4, y: .5),
    const On('striplight', 3.6, -.4, y: .5),
  ],
);

_Place _officeAround(double z) => _Place(
  'office',
  walls: _roseWalls,
  patches: [
    ..._boards(8.8, z, 0xE9C3C6, 0xE3B9BE, 0xD6A6AE),
    ..._carpet(0, -.2, 3.0, 1.7, 0xC98FB4, 0xFFF1F5),
  ],
  things: [
    On('whiteboard', -.6, z + .24, y: .3),
    On('whiteboard', -1.8, z + .24, y: .3),
    On('frames', 1.4, z + .24),
    On('posterrobot', 6.6, z + .24),
    On('wallshelf', 1.4, z + .24, y: .4),
    On('photos', -7.2, z + .24),
    On('floorplant', -6.7, z + .8),
    On('cabinet', 2.4, z + .7),
    On('floorplant', 5.0, z + .8),
    On('floorplant', 8.0, z + .8),
    On('cornerlamp', -2.6, z + .8),
    On('partsbox', 6.4, z + .9, k: .8),
    const On('pcdesk', -8.1, .4, r: _pi / 2),
    const On('chair', -7.0, .4, r: -_pi / 2),
    const On('daywindow', -8.6, .4, y: .8, r: _pi / 2),
    const On('pcdesk', 8.1, .4, r: -_pi / 2),
    const On('chair', 7.0, .4, r: _pi / 2),
    const On('daywindow', 8.6, .4, y: .8, r: -_pi / 2),
    const On('sofa', 7.9, 3.0, r: -_pi / 2),
    const On('tallbooks', -8.4, 2.9, r: _pi / 2),
    const On('bookstack', -.62, .1, y: 1.0, k: .7),
    const On('cactus', .8, .1, y: 1.0, k: .4),
    const On('teacup', .62, .3, y: 1.0),
    const On('trash', 1.8, -.8, k: .7),
    const On('bookstack', -4.4, -1.2, r: .5),
    const On('beanbag', 4.8, 1.4, r: -.7),
    const On('striplight', -3.4, -.4, y: .5),
    const On('striplight', 3.4, -.4, y: .5),
  ],
);

_Place _roseBedroom(double z) => _Place(
  'rosebed',
  walls: _roseWalls,
  patches: [
    ..._boards(8.8, z, 0xD3A5B8, 0xCB9BB0, 0xBA8AA0),
    ..._carpet(0, .4, 2.8, 1.7, 0xF4A3C0, 0xFFF1F5),
  ],
  glows: const [
    (-3.4, -1.4, 2.4, 0xBFC8FF, .2),
    (3.4, -1.4, 2.0, 0xBFC8FF, .1),
  ],
  things: [
    On('posterstar', -.6, z + .24, y: .6),
    On('wallshelf', .6, z + .24, y: .6),
    On('wallclock', 6.4, z + .24, y: .6),
    On('hangplants', -7.0, z + .24, y: .8),
    On('frames', 6.0, z + .24, y: .3),
    On('tallbooks', -.6, z + .7),
    On('guitar', 6.2, z + 1.0, r: -.4),
    On('floorplant', 8.0, z + .8),
    On('cornerlamp', -7.9, z + .8),
    On('radiator', -3.4, z + .4),
    On('radiator', 3.4, z + .4),
    const On('pcdesk', -8.1, .4, r: _pi / 2),
    const On('chair', -7.0, .4, r: -_pi / 2),
    const On('photos', -8.6, .4, y: 1.2, r: _pi / 2),
    const On('wardrobe', 8.3, .2, r: -_pi / 2),
    const On('mirror', 8.6, 1.8, r: -_pi / 2),
    const On('dresser', 8.2, 3.0, r: -_pi / 2),
    const On('tallbooks', -8.4, 2.9, r: _pi / 2),
    const On('beanbag', -5.2, 1.4, r: .7),
    const On('teddy', 5.4, .9, r: -.6, k: .8),
    const On('bookstack', 4.6, 1.5, r: .4),
    const On('slippers', 1.4, .4, r: .5),
    const On('cushions', -4.4, 2.2, r: .4),
    const On('gymball', 6.8, 2.2),
    // Little lights along the ceiling.
    On('bunting', -1.6, z + .3, y: 1.9),
    On('bunting', 1.7, z + .3, y: 1.9),
    On('bunting', 5.0, z + .3, y: 1.9),
    On('bunting', -4.9, z + .3, y: 1.9),
  ],
);

_Place _twinRooms(double z) => _Place(
  'twin',
  walls: _roseWalls,
  patches: [
    ..._boards(8.8, z, 0xD3A5B8, 0xCB9BB0, 0xBA8AA0),
    ..._carpet(-3.4, .9, 2.4, 1.3, 0x9CB4E8, 0xF1F5FF),
    ..._carpet(3.4, .9, 2.4, 1.3, 0xF4A3C0, 0xFFF1F5),
    // Two rooms, one line between them.
    (-.05, z, .05, 9, 0xF2A9C1),
  ],
  glows: const [
    (-5.4, -1.4, 2.4, 0xBFC8FF, .18),
    (5.4, -1.4, 2.4, 0xBFC8FF, .18),
  ],
  things: [
    On('posterrobot', -7.6, z + .24, y: .3),
    On('hangplants', 7.5, z + .24, y: .6),
    On('wallclock', 0, z + .24, y: 1.0),
    On('nightstand', -.7, z + .9),
    On('nightstand', .75, z + .9),
    On('guitar', -4.6, z + 1.0, r: .4),
    On('cornerlamp', -7.9, z + .8),
    On('floorplant', 8.0, z + .8),
    const On('pcdesk', -8.1, .4, r: _pi / 2),
    const On('chair', -7.0, .4, r: -_pi / 2),
    const On('photos', -8.6, .4, y: 1.2, r: _pi / 2),
    const On('vanity', 8.1, .6, r: -_pi / 2),
    const On('easel', 6.9, 2.2, r: -.7),
    const On('bookstack', -5.0, 1.8, r: .4),
    const On('teddy', 5.2, .4, r: -.5, k: .7),
    const On('beanbag', -5.8, 2.8, r: .7),
    const On('tallbooks', 8.4, -1.8, r: -_pi / 2),
    const On('tallbooks', -8.4, 2.9, r: _pi / 2),
    On('bunting', -1.7, z + .3, y: 1.9),
    On('bunting', 1.7, z + .3, y: 1.9),
    On('bunting', 5.0, z + .3, y: 1.9),
    On('bunting', -5.0, z + .3, y: 1.9),
  ],
);

_Place _hiroAround(double z) => _Place(
  'hiro',
  walls: _Walls(8.6, z, 6, 0xF6D3D6, 0xA8644C, 0xE9C9B0, 0x8A4E3A),
  patches: [
    for (var i = 0; i < 5; i++)
      for (var j = 0; j < 6; j++) ...[
        (
          -8.6 + i * 3.44,
          z + j * 2.0,
          -8.6 + (i + 1) * 3.44,
          z + (j + 1) * 2.0,
          (i + j).isEven ? 0xE6D3A8 : 0xDDC99C,
        ),
        (
          -8.6 + i * 3.44,
          z + j * 2.0,
          -8.6 + (i + 1) * 3.44,
          z + j * 2.0 + .1,
          0x8A5A4A,
        ),
      ],
  ],
  things: [
    On('fans', -7.4, z + .24),
    On('bamboo', -6.9, z + .9),
    On('maple', 3.0, z + .8),
    On('maple', -3.0, z + .8),
    On('tallbooks', 7.4, z + .7, k: .9),
    On('lantern', -5.8, z + 1.3),
    On('lantern', 5.8, z + 1.3),
    const On('shoji', -8.4, .4, r: _pi / 2, k: 1.1),
    const On('shoji', -8.4, 3.6, r: _pi / 2, k: 1.1),
    const On('shoji', 8.4, .4, r: -_pi / 2, k: 1.1),
    const On('shoji', 8.4, 3.6, r: -_pi / 2, k: 1.1),
    const On('noren', 8.4, -1.9, r: -_pi / 2, y: .4),
    const On('bonsai', -4.4, -1.5, k: .8),
    const On('bamboo', -8.0, 2.4, r: _pi / 2),
    const On('stonelamp', 4.6, -1.2, k: .7),
  ],
);

// Outside.

_Place _nightTown() => _Place(
  'street',
  patches: [
    // The pavement, the kerb, the road and the other side.
    (-60, -5.4, 60, 2.5, 0x6A7080),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -5.4, -25.95 + i * 2, 2.5, 0x5A6070),
    (-60, -1.5, 60, -1.44, 0x5A6070),
    (-60, 2.5, 60, 2.8, 0x8C93A3),
    (-60, 2.8, 60, 10.4, 0x3A3E4B),
    for (var i = 0; i < 16; i++)
      (-32.0 + i * 4, 6.3, -30.0 + i * 4, 6.5, 0xC9CDD8),
    // Puddles.
    (-4.4, 1.5, -2.9, 2.0, 0x8A9AC0),
    (3.6, .9, 4.9, 1.3, 0x8A9AC0),
    (-9.0, .4, -7.4, .9, 0x8A9AC0),
    (6.8, 3.6, 9.0, 4.3, 0x5A6890),
    (-2.6, 4.4, .4, 5.0, 0x5A6890),
  ],
  things: const [
    On('fhouse2', -14.4, -6.2),
    On('fcafe', -.4, -7.2),
    On('fhouse1', 13.6, -6.2),
    On('fhouse1', -21.8, -6.2),
    On('fhouse2', 21.0, -6.2),
    On('lamppost', -8.4, -1.6),
    On('lamppost', 8.4, -1.6),
    On('lamppost', -16.0, -1.6),
    On('lamppost', 16.0, -1.6),
    On('hydrant', -2.6, -1.9),
    On('mailbox', 5.4, -1.8),
    On('trash', -1.7, -4.3),
    On('trash', -2.5, -4.4),
    On('bike', -4.4, -4.2, r: .1),
    On('planter', 9.8, -4.4),
    On('planter', -10.6, -4.4),
    On('flowertub', 2.2, -4.5),
    On('bush', -12.6, -4.4),
    On('bush', 11.8, -4.4),
    On('parkbench', -6.2, -4.3),
    On('pottree', 4.0, -4.4),
    On('pottree', -9.2, -4.4),
    On('car1', -11.0, 4.2),
    On('car2', 11.0, 4.2),
    On('car3', 16.6, 4.2),
    On('boxes', 1.0, -4.5, k: .8),
  ],
  far: (s) => _town(s, at: 16, tall: 11),
  moves: (t, s) => [_smoke(t, -8.6, 6.9, -7.4, 0x5A5F78)],
);

/// The same town along a street without an end.
final _townRoad = _Road(
  13,
  24,
  across: true,
  things: [
    for (var i = -3; i < 5; i++)
      for (final (id, x, z) in const [
        ('fhouse2', -6.0, -7.4),
        ('fhouse1', 6.0, -7.4),
        ('lamppost', -12.0, -3.2),
        ('lamppost', 0.0, -3.2),
        ('hedge', 0.0, -5.4),
        ('hedge', 11.6, -5.4),
      ])
        On(id, i * 24.0 + x, z),
  ],
);

_Place _longStreet() => _Place(
  'longstreet',
  patches: [
    (-130, -4.2, 130, -2.4, 0x6A7080),
    for (var i = -60; i < 60; i++)
      (i * 2.0, -4.2, i * 2.0 + .05, -2.4, 0x5A6070),
    (-130, -2.4, 130, -2.2, 0x8C93A3),
    (-130, -2.2, 130, 4.8, 0x3A3E4B),
    for (var i = -30; i < 30; i++) (i * 4.0, 1.9, i * 4.0 + 2, 2.1, 0xC9CDD8),
    (-130, 4.8, 130, 5.0, 0x8C93A3),
    (-130, 5.0, 130, 8.4, 0x6A7080),
  ],
  far: (s) => _town(s, at: 19, tall: 11),
);

/// A hall of a house at night, longer than anybody can run.
final _hallRoad = _Road(
  7,
  16,
  across: true,
  things: [
    for (var i = -4; i < 6; i++)
      for (final (id, x, z) in const [
        ('curtainviolet', 0.0, -3.26),
        ('curtainviolet', 8.0, -3.26),
        ('flowertable', 4.0, -3.2),
        ('painting', 4.0, -3.36),
        ('coats', 11.4, -3.4),
        ('nightstand', 13.0, -2.9),
        ('frames', 13.4, -3.36),
      ])
        On(id, i * 16.0 + x, z),
  ],
);

/// What belongs in the set of a scene in that hall: its wall, without an end,
/// and the windows in it.
final _hallSet = [
  for (final i in [-3, -2, -1, 1, 2, 3, 4]) On('nightwall', i * 24.0, -3.6),
  for (var i = -8; i < 12; i++) On('nightwindow', i * 8.0, -3.4),
];

_Place _longHall() => _Place(
  'longhall',
  walls: const _Walls(
    88,
    -3.6,
    6,
    0x48506E,
    0x5B6484,
    0x3E4664,
    0x363D58,
    stripe: 0x4D5675,
    stripes: 1,
    beams: 4,
  ),
  patches: [
    for (var j = 0; j < 14; j++)
      (-100, -3.6 + j * .9, 100, -2.7 + j * .9, j.isEven ? 0x8A6B58 : 0x836552),
    for (var j = 0; j < 14; j++)
      for (var i = -25; i < 25; i++)
        (
          i * 4.0 + (j * 1.3) % 4,
          -3.6 + j * .9,
          i * 4.0 + (j * 1.3) % 4 + .05,
          -2.7 + j * .9,
          0x6E5342,
        ),
    // A runner on the floor, all the way.
    (-100, -1.5, 100, 2.1, 0xB9A3D6),
    (-100, -1.36, 100, 1.96, 0x5E4A86),
  ],
  glows: [for (var i = -8; i < 12; i++) (i * 8.0, -1.6, 2.2, 0x8FB4FF, .16)],
);

/// The streets of the love story, by night.
_Place _pinkStreet(bool shed) => _Place(
  'pinkstreet',
  patches: [
    (-60, -6.0, 60, 2.6, 0xE3B4CF),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -6.0, -25.94 + i * 2, 2.6, 0xD3A0C0),
    (-60, -1.8, 60, -1.72, 0xD3A0C0),
    (-60, 2.6, 60, 2.9, 0xFFE3F0),
    (-60, 2.9, 60, 10.6, 0x8A5F86),
    for (var i = 0; i < 16; i++)
      (-32.0 + i * 4, 6.5, -30.0 + i * 4, 6.7, 0xFFE3F0),
  ],
  things: [
    const On('fhouse2', -14.6, -7.0),
    const On('fhouse1', 13.4, -7.4),
    const On('fhome', -23.4, -7.0),
    const On('fhouse2', 21.4, -7.4),
    if (shed) const On('fcafe', -.6, -9.4),
    const On('lamppost', -9.6, -1.6),
    const On('lamppost', 10.8, -1.6),
    const On('cherry', 9.2, -4.0),
    const On('cherry', -10.6, -4.0),
    const On('cherry', 14.4, -3.4),
    const On('cherry', -15.0, -3.4),
    const On('flowertub', -3.6, -4.2),
    const On('flowertub', 4.6, -4.2),
    const On('flowertub', -7.6, -3.8),
    const On('flowertub', 7.4, -3.6),
    const On('parkbench', -6.8, -2.6),
    const On('parkbench', 7.4, -2.2),
    const On('mailbox', 3.4, -2.6),
    const On('bike', -8.6, -5.2, r: .1),
    const On('trash', 8.9, -2.0),
    const On('hydrant', -4.4, -1.9),
    const On('tulips', .4, -4.6),
    const On('stringlights', -.4, -5.2, k: 1.3),
    const On('car1', -12.4, 4.4),
    const On('car3', 12.6, 4.4),
    const On('pottree', -1.8, -4.8),
    const On('pottree', 3.0, -5.6),
  ],
  far: (s) => _town(
    s,
    at: 17,
    tall: 6.5,
    haze: .34,
    paint: const [0xB87FA8, 0x8F74B0, 0xD08FA8, 0x7F7CB8, 0xC79ABF],
  ),
  moves: (t, s) => s.rain ? const [] : _fireflies(t, n: 10, c: 0xFFE9A8),
);

_Place _strollAround(bool dark) => _Place(
  'stroll',
  patches: [
    // A path that comes toward us.
    (-4.6, -60, 4.6, 60, 0xF2C8D5),
    (-2.3, -60, 2.3, 60, 0xFFE9EE),
    // Its stones go by under their feet.
    for (var i = -40; i < 60; i++) (-2.3, i * 1.0, 2.3, i + .05, 0xF7D3DE),
    (-2.5, -60, -2.3, 60, 0xF7BDD0),
    (2.3, -60, 2.5, 60, 0xF7BDD0),
    (-60, -60, -4.6, 60, 0xE6B9C9),
    (4.6, -60, 60, 60, 0xE6B9C9),
    (-9, -60, -7, 60, 0xF7C9D8),
    (7, -60, 9, 60, 0xF7C9D8),
  ],
  far: (s) => [
    ..._hills(s, 0xC583A8, at: 34, high: 4),
    if (s.dark)
      ..._town(
        s,
        at: 24,
        tall: 6,
        haze: .4,
        paint: const [0xB87FA8, 0x8F74B0, 0xD08FA8, 0x7F7CB8],
      )
    else
      ..._wood(s, const [0xF2A3C0, 0xF7BDD0, 0xE88FB2], at: 20, haze: .25),
  ],
  moves: (t, s) => s.rain
      ? const []
      : s.dark
      ? _fireflies(t, n: 12, c: 0xFFE9A8, by: s.road?.at(t).z ?? 0)
      : [..._clouds(t, c: 0xFFF3F7), ..._birds(t, c: 0xB86A8E)],
);

_Place _village(bool dark) => _Place(
  'green',
  patches: [
    (-60, 2.6, 60, 4.8, 0xE9D7B0),
    (-60, 2.5, 60, 2.6, 0xD3BE90),
    (-60, 4.8, 60, 4.9, 0xD3BE90),
    for (final (x, z) in [
      (-9.0, -3.0),
      (3.0, 1.4),
      (8.0, -2.0),
      (-3.0, -4.0),
      (-7.0, 1.0),
      (12.0, 1.6),
    ])
      (x, z, x + 2.6, z + 1.1, 0x7DB87B),
  ],
  things: const [
    On('fhouse1', -10.6, -7.4),
    On('fhome', -20.0, -7.6),
    On('fhouse1', 18.4, -7.4),
    On('fhouse2', 2.0, -9.4),
    On('fence', -6.8, -4.6),
    On('fence', -2.6, -5.8),
    On('fence', 5.4, -4.8),
    On('fence', 9.8, -4.6),
    On('fence', -11.2, -4.6),
    On('oak', -8.4, -3.6),
    On('oak', 10.6, -3.4),
    On('pine', -12.6, -2.6),
    On('pine', 13.4, -4.2),
    On('cherry', -14.6, -1.4),
    On('bush', 3.2, -3.8),
    On('bush', -5.4, -3.8),
    On('bush', 6.8, -3.6),
    On('tulips', -3.4, -3.4),
    On('tulips', 3.0, -2.8),
    On('wildflowers', -6.6, -1.4),
    On('wildflowers', 2.4, -1.6),
    On('wildflowers', 6.4, .4),
    On('wildflowers', -9.8, .8),
    On('birdbath', 6.4, -1.8),
    On('parkbench', -7.6, -2.0),
    On('mailbox', -9.2, -.4),
    On('swingset', 14.0, -1.4, r: -.4),
    On('slide', -12.6, .6, r: .6),
    On('bike', 9.0, -1.2, r: -.3),
    On('mushrooms', -4.2, -2.6),
    On('mushrooms', 8.6, .9),
    On('reeds', 1.9, -1.0),
    On('reeds', -2.2, -.9),
    On('tufts', -2.4, 1.8),
    On('tufts', 3.8, 1.9),
    On('tufts', -5.6, 1.7),
    On('tufts', 7.2, 1.8),
    On('tufts', .6, -2.2),
    On('rocks', 11.6, .8, k: .6),
  ],
  far: (s) => [
    ..._hills(s, 0x6FAE78, high: 5),
    ..._wood(s, const [0x5FA067, 0x74B06C, 0x4F8F63], at: 16),
  ],
  moves: (t, s) => [
    ..._clouds(t, c: s.dark ? 0xC98A8E : 0xFFFFFF),
    ..._birds(t),
    if (s.dark) ..._fireflies(t),
  ],
);

_Place _roofTop() => _Place(
  'roof',
  patches: [
    // Far below: the town in the dark.
    (-90, -90, 90, 60, 0x2A2C48),
    ..._boards(9, -4.4, 0x8A6A52, 0x7F604A, 0x6A4F3C),
    ..._carpet(0, .8, 3.2, 1.6, 0xB4586A, 0xF0D8B8),
  ],
  things: [
    for (var i = 0; i < 9; i++)
      On('ironfence', -8.0 + i * 4.0 - (i > 4 ? 40 : 0), -4.3),
    const On('ironfence', -9.0, -2.2, r: _pi / 2),
    const On('ironfence', -9.0, 1.8, r: _pi / 2),
    const On('ironfence', 9.0, -2.2, r: _pi / 2),
    const On('ironfence', 9.0, 1.8, r: _pi / 2),
    const On('chimney', -7.6, -3.0),
    const On('watertank', 7.4, -2.9),
    const On('antenna', -2.4, -3.8),
    const On('acunit', 3.0, -3.6),
    const On('laundry', -.2, -3.4, k: .9),
    const On('stringlights', 0, -3.9, k: 1.2),
    const On('stringlights', 6.0, -3.9),
    const On('stringlights', -6.0, -3.9),
    const On('flowertub', 4.4, -3.5),
    const On('flowertub', -3.8, -3.4),
    const On('planter', -8.4, .6, r: _pi / 2),
    const On('planter', 8.4, 2.4, r: _pi / 2),
    const On('roundtable', 3.8, .4, k: .8),
    const On('bookstack', 3.8, .4, y: 1.04, k: .5),
    const On('cushions', -2.4, -1.6, r: .4),
    const On('crate', 5.9, -1.0, r: .3),
    const On('bookstack', -1.9, 1.9, r: .4),
    const On('beanbag', -6.6, 1.2, r: .6),
  ],
  far: (s) => _town(s, at: 15, tall: 10, low: -5, lit: .5),
  moves: (t, s) => [_smoke(t, -7.9, 3.5, -3.0, 0x6A6488)],
);

_Place _shoreAround(bool grey, bool dark) => _Place(
  'shore',
  patches: [
    (-60, -2.6, 60, -1.7, grey ? 0xA9A596 : 0xDCC58E),
    (-60, 3.0, 60, 3.1, grey ? 0xBDB6A2 : 0xE6CF9A),
    for (var i = 0; i < 12; i++)
      (
        -14.0 + i * 2.5,
        .8 + 1.8 * _rnd(i, 3.1),
        -12.6 + i * 2.5,
        .92 + 1.8 * _rnd(i, 3.1),
        grey ? 0xB8B19D : 0xE4CC95,
      ),
  ],
  things: [
    const On('palm', 10.6, -.2, k: 1.1, r: 1.2),
    const On('palm', -12.0, .6, r: 2.2),
    const On('beachhut1', -9.6, .6, r: .5),
    const On('beachhut2', 13.4, 1.0, r: -.5),
    const On('beachhut3', -14.6, 1.6, r: .7),
    const On('guardtower', 7.6, -.1),
    if (!grey) ...const [
      On('sunbed', 2.0, 1.9, r: .4),
      On('sunbed', 6.0, 1.8, r: -.3),
      On('sandcastle', -3.4, 1.4, k: .8),
      On('beachball', -4.6, .4, k: .7),
      On('picnic', -8.0, 1.8, r: .4, k: .9),
      On('cooler', 4.4, 1.5),
      On('beachtowels', 9.0, 2.0, k: .8),
      On('volleynet', -9.8, -.6, k: .8),
    ],
    const On('rowboat', -3.8, -.9, r: .5),
    const On('log', 1.8, -1.2, r: .3),
    const On('searocks', -9.4, -1.3),
    const On('searocks', 10.0, -1.4, r: 1),
    const On('shells', -2.4, 1.0),
    const On('shells', 2.6, .9, r: 2),
    const On('shells', -5.2, 1.9, r: 1),
    const On('shells', 5.2, .8, r: .6),
    const On('starfish', 1.4, 1.5),
    const On('starfish', -1.8, 1.9, r: 1),
    const On('tikitorch', -7.4, -.6),
    const On('tikitorch', 6.4, -.9),
    const On('fishrod', 3.9, -1.3),
    const On('reeds', 8.7, -.9),
    const On('reeds', -7.9, -1.0),
    const On('reeds', -8.4, -.8, k: 1.2),
  ],
  far: (s) => [
    // The other side, with the old lighthouse on it.
    ..._islands(s, const [
      (-46, 9, 3.4),
      (-17, 6, 2.0),
      (15, 7, 1.6),
      (44, 10, 3.8),
    ], .3),
    ..._afar(
      const [
        On('lighthouse', 14, -28, y: 1.0, k: .62),
        On('cottage', 17.4, -28, y: 1.0, k: .5),
      ],
      s,
      .34,
    ),
  ],
  moves: (t, s) => [
    ..._clouds(t, c: grey ? 0xAEB6C0 : _blend(0xFFFFFF, s.top, .25)),
    if (!grey) ..._birds(t, c: 0xFFFFFF, n: 5, high: 6),
  ],
);

_Place _isleAround(bool storm) => _Place(
  'isle',
  patches: [
    // The path to the door.
    (3.9, .8, 4.9, 3.2, storm ? 0x8A8A80 : 0xD8CDB4),
    (-60, 2.6, 60, 3.6, storm ? 0x8A8A80 : 0xD8CDB4),
    for (final (x, z) in [(-7.0, .4), (-2.2, 1.6), (1.4, -.8), (9.0, 1.4)])
      (x, z, x + 1.9, z + .8, storm ? 0x7F8C76 : 0x98AC88),
  ],
  things: [
    const On('cottage', -9.8, -.6, r: .3),
    const On('fence', -6.6, .4, r: .2),
    const On('fence', 11.6, 1.0, r: -.2),
    const On('barrel', 1.9, -1.0),
    const On('barrel', 1.2, -1.3),
    const On('crate', 2.0, .2, k: .8, r: .3),
    const On('ropecoil', 1.0, -.1),
    const On('lamppost', -3.2, -1.5, k: .9),
    const On('rowboat', -7.0, 1.9, r: .4),
    const On('anchor', 8.6, 1.5, y: -1.3),
    const On('bush', -5.8, .9, k: .8),
    const On('bush', 10.2, -.4, k: .9),
    const On('pine', -12.8, -1.0),
    const On('pine', 12.4, -1.0),
    const On('wildflowers', -3.8, .9),
    const On('wildflowers', 7.2, 1.7),
    const On('wildflowers', 2.3, 1.7),
    const On('tufts', -2.4, .9),
    const On('tufts', 1.6, .9),
    const On('tufts', -5.0, 1.8),
    const On('tufts', 6.4, 1.3),
    const On('tufts', -.4, -1.3),
    const On('reeds', 2.7, -1.5),
    const On('reeds', -7.6, -1.4),
    const On('reeds', 9.4, -1.4),
    const On('laundry', -14.0, 1.4, r: .3, k: .8),
  ],
  far: (s) => [
    // The beach on the other side, and one small house.
    ..._islands(s, const [
      (-46, 9, 3.0),
      (-15, 8, 1.4),
      (30, 7, 2.6),
    ], storm ? .6 : .32),
    ..._afar(
      const [
        On('cottage', -14.6, -28.4, y: .35, k: .7),
        On('palm', -11.6, -28.4, y: .35, k: .8),
        On('palm', -18.0, -28.4, y: .35, k: .8),
      ],
      s,
      storm ? .6 : .36,
    ),
  ],
  moves: (t, s) => [
    ..._clouds(
      t * (storm ? 3 : 1),
      c: storm ? _blend(s.top, 0x8A93A8, .35) : _blend(0xFFFFFF, s.top, .2),
      n: storm ? 8 : 5,
      high: storm ? 7 : 9,
    ),
    if (!storm) ..._birds(t, c: 0xFFFFFF, n: 6, high: 6.5),
    _prop(On('buoy', -5.4, -7, y: .12 * math.sin(t * 1.6), r: .2)),
  ],
);

_Place _openSea(bool storm) => _Place(
  'sea',
  moves: (t, s) => [
    ..._clouds(
      t * (storm ? 4 : 1),
      c: storm ? _blend(s.top, 0x7C88A4, .4) : 0xFFFFFF,
      n: storm ? 11 : 7,
      high: storm ? 5.5 : 7,
    ),
    if (storm)
      ..._clouds(
        t * 3 + 11,
        c: _blend(s.top, 0x5C6886, .3),
        n: 9,
        high: 9,
        seed: 1.7,
      ),
    if (!storm) ..._birds(t, c: 0xFFFFFF, n: 5, high: 5),
  ],
);

_Place _openSpace() => _Place(
  'space',
  far: (s) => _afar(
    const [
      On('earth', -16, -30, y: -9, k: 1.5),
      On('planet', 19, -34, y: 9, k: .9, r: .4),
      On('planet2', 27, -30, y: -4, k: 1.1),
      On('moonlet', -26, -34, y: 12, k: .7),
      On('satellite', 9, -20, y: 7.5, r: .5, k: .8),
    ],
    s,
    .16,
  ),
  moves: (t, s) => [
    ..._drift(t),
    // One slow little light that is not a star.
    _prop(On('bulb', (t * .7) % 34 - 17, -24, y: 9.5, k: .5)),
  ],
);

_Place _onMoonlet() => _Place(
  'moonlet',
  things: const [
    On('crystals', -3.1, -1.8, k: 1.1),
    On('crystals', 3.2, 1.4, k: .8),
    On('crystals', 1.6, -3.0),
    On('crystals', -1.4, -3.2, k: .7),
    On('craters', -2.8, 1.2),
    On('craters', 2.6, .2),
    On('craters', -.2, 2.4),
    On('rocks', -3.6, .2, k: .5),
    On('rocks', 2.9, -2.4, k: .55, r: .8),
    On('rocks', -2.0, 2.8, k: .4, r: 1.4),
    On('flag', -2.9, -2.8, k: .7),
  ],
  far: (s) => _afar(
    const [
      On('earth', 17, -32, y: -6, k: 1.5),
      On('planet', -24, -34, y: -3, k: 1.0, r: .4),
      On('moonlet', 24, -36, y: 12, k: .8),
      On('satellite', -8, -20, y: 9.5, r: .5, k: .7),
    ],
    s,
    .16,
  ),
  moves: (t, s) => _drift(t),
);

_Place _campusAround() => _Place(
  'campus',
  patches: [
    (-2.6, -7.2, 2.6, 40, 0xFFF1F4),
    (-2.8, -7.2, -2.6, 40, 0xF2A9C1),
    (2.6, -7.2, 2.8, 40, 0xF2A9C1),
    (-60, 2.4, -2.8, 4.2, 0xFFF1F4),
    (2.8, 2.4, 60, 4.2, 0xFFF1F4),
    for (var i = 0; i < 9; i++)
      (-2.6, -6.0 + i * 1.6, 2.6, -5.94 + i * 1.6, 0xF6CBD8),
    (-9.0, -5.6, -3.2, -3.6, 0xE8B7C8),
    (3.2, -5.6, 9.0, -3.6, 0xE8B7C8),
  ],
  things: [
    for (final s in [-1.0, 1.0]) ...[
      On('gatepost', s * 3.8, 2.6),
      On('ironfence', s * 6.4, 2.7),
      On('ironfence', s * 10.4, 2.7),
      On('lamppost', s * 4.0, -2.6),
      On('parkbench', s * 5.6, -2.9),
      On('tulips', s * 5.0, -4.6),
      On('tulips', s * 8.4, -4.8),
      On('flowertub', s * 3.6, -4.8),
      On('bush', s * 11.2, -5.0),
      On('fhouse1', s * 17.6, -9.0),
      On('cherry', s * 12.6, -4.4),
      On('cherry', s * 13.6, 1.0),
      On('planter', s * 8.6, -7.0),
      On('trash', s * 7.4, -2.8),
      On('banner', s * 3.2, -7.2, y: .6),
    ],
    const On('flag', 5.2, -6.4, k: 1.5),
    const On('bike', -9.8, -2.8, r: .3),
    const On('bike', -10.4, -3.8, r: .3),
    const On('fountain', 10.4, -.4, k: .5),
    const On('noticeboard', -7.6, -5.6, y: -1.2),
  ],
  far: (s) => [
    ..._hills(s, 0xC98FB4, at: 30, high: 5),
    ..._wood(s, const [0xF2A3C0, 0xF7BDD0, 0xE88FB2], at: 17, haze: .22),
  ],
  moves: (t, s) => [
    ..._clouds(t, c: 0xFFF6F9),
    ..._birds(t, c: 0xB86A8E, high: 10),
  ],
);

_Place _blossomsAround() => _Place(
  'blossoms',
  patches: [
    (-60, -1.7, 60, 1.9, 0xFFEDF1),
    (-60, -1.85, 60, -1.7, 0xF2B3C8),
    (-60, 1.9, 60, 2.05, 0xF2B3C8),
    // A pond at the back.
    (-9.6, -11.5, 3.6, -8.4, 0xF2C4D4),
    (-9.3, -11.2, 3.3, -8.7, 0x9CCDE8),
    (-6.5, -10.4, -4.9, -10.3, 0xD6EEF8),
    (-1.2, -9.6, .6, -9.5, 0xD6EEF8),
    for (final (x, z) in [
      (-3.4, -4.6),
      (6.0, -4.0),
      (-8.6, -3.0),
      (3.0, -6.4),
      (9.6, -4.6),
    ])
      (x, z, x + 2.4, z + .9, 0xEDB0C6),
  ],
  things: const [
    On('bridge', -3.2, -9.9, k: 1.1),
    On('ducks', 1.4, -9.6),
    On('cherry', -11.0, -3.4),
    On('cherry', 11.4, -3.6),
    On('cherry', 3.4, -9.8),
    On('cherry', -14.4, -5.4),
    On('cherry', 14.6, -6.2),
    On('lamppost', -6.6, -2.2),
    On('lamppost', 6.8, -2.2),
    On('parkbench', -9.0, -2.4),
    On('parkbench', 9.2, -2.4),
    On('parkbench', .2, -3.2),
    On('tulips', 5.8, -2.6),
    On('tulips', -5.6, -4.6),
    On('tulips', .2, -4.6),
    On('flowertub', -3.6, -4.2),
    On('flowertub', 3.6, -4.2),
    On('bush', 1.8, -5.6),
    On('bush', -7.0, -4.8),
    On('bush', 8.8, -5.0),
    On('wildflowers', -1.8, -3.0),
    On('wildflowers', 3.8, -2.4),
    On('wildflowers', -5.0, 2.6),
    On('wildflowers', 5.4, 2.6),
    On('picnic', -11.4, .2, r: .4),
    On('birdbath', 11.0, .0),
    On('stonelamp', -.6, -7.6),
    On('reeds', 3.0, -8.4),
    On('reeds', -9.0, -8.4),
    On('mushrooms', -3.4, -2.5),
    On('gazebo', 9.6, -11.0),
  ],
  far: (s) => [
    ..._hills(s, 0xC98FB4, at: 30, high: 6),
    ..._wood(s, const [0xF2A3C0, 0xF7BDD0, 0xE88FB2], at: 16, haze: .22),
  ],
  moves: (t, s) => [..._clouds(t, c: 0xFFF6F9), ..._birds(t, c: 0xB86A8E)],
);

_Place _parkAround() => _Place(
  'lights',
  patches: [
    (-2.4, -60, 2.4, 40, 0xFFEDF1),
    (-2.55, -60, -2.4, 40, 0xF2B3C8),
    (2.4, -60, 2.55, 40, 0xF2B3C8),
    for (final (x, z) in [(-6.0, -3.2), (4.0, -4.6), (-9.0, .4), (7.4, .2)])
      (x, z, x + 2.6, z + 1.0, 0xEDB0C6),
  ],
  things: const [
    On('stringlights', -7.6, -2.6),
    On('stringlights', 7.6, -2.6),
    On('stringlights', 0, -5.2, k: 1.2),
    On('parkbench', -6.4, -1.4, r: .3),
    On('parkbench', 6.6, -1.4, r: -.3),
    On('tulips', -3.6, -3.4),
    On('tulips', 3.6, -3.4),
    On('hedge', -5.0, -5.4),
    On('hedge', 5.0, -5.4),
    On('flowertub', -3.2, -5.6),
    On('flowertub', 3.2, -5.6),
    On('cherry', -9.6, -4.6),
    On('cherry', 9.6, -4.6),
    On('cherry', -4.4, -9.0),
    On('cherry', 4.6, -9.4),
    On('lamppost', -9.0, -1.2),
    On('lamppost', 9.0, -1.2),
    On('bush', -7.8, -4.2),
    On('bush', 7.6, -4.4),
    On('wildflowers', -4.6, .8),
    On('wildflowers', 4.6, .9),
    On('fountain', 11.6, -7.6, k: .8),
    On('birdbath', -11.4, -2.4),
    On('mushrooms', -5.6, -2.6),
    On('icecart', -11.6, .0, r: .5),
    On('balloonstall', 12.0, -1.2, r: -.5),
  ],
  far: (s) => [
    ..._hills(s, 0xB87FA8, at: 32, high: 5),
    ..._wood(s, const [0xE59ABA, 0xF2B5CB, 0xD783A8], at: 15, haze: .24),
  ],
  moves: (t, s) => s.dark
      ? _fireflies(t, n: 16)
      : [..._clouds(t, c: 0xFFE9EE), ..._birds(t, c: 0xB86A8E)],
);

/// In the cinema, seen from the screen or ([wall] is behind us) toward it.
_Place _cinema(bool wall) => _Place(
  'cinema',
  walls: _Walls(
    8.4,
    wall ? -6.2 : -11,
    7,
    0x6B2A48,
    0x4E1D36,
    0x2A1020,
    0x3A162B,
    stripe: 0x74304F,
  ),
  patches: [
    ..._boards(8.4, wall ? -6.2 : -11, 0x4A1B33, 0x451930, 0x3A1428),
    (-1.3, -11, 1.3, 9, 0x8C2F52),
  ],
  glows: [
    if (!wall) (0, -8.4, 7, 0xBFD8FF, .3) else (0, 3.6, 6, 0xBFD8FF, .22),
  ],
  things: [
    for (final s in [-1.0, 1.0])
      for (final z in [-3.0, .6, 4.0])
        On('sconce', s * 8.2, z, y: 1.2, r: -s * _pi / 2),
  ],
);

/// The fair at night: stalls, strings of light and the wheel.
_Place _fairground() => _Place(
  'fair',
  patches: [
    (-60, -3.4, 60, 2.8, 0xC98FB2),
    (-60, -3.5, 60, -3.4, 0xE7B6CF),
    (-60, 2.8, 60, 2.9, 0xE7B6CF),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -3.4, -25.94 + i * 2, 2.8, 0xBC82A6),
  ],
  things: const [
    On('stringlights', -7.8, -2.8),
    On('stringlights', 7.8, -2.8),
    On('stringlights', -2.6, -7.6, k: 1.2),
    On('stringlights', 3.6, -7.6, k: 1.2),
    On('lamppost', -9.6, -1.4),
    On('lamppost', 9.6, -1.4),
    On('icecart', 10.4, -4.4, r: -.4),
    On('balloonstall', -13.4, -4.6, r: .3),
    On('candystall', 14.4, -4.8, r: -.3),
    On('hedge', -4.6, -9.6),
    On('hedge', 4.8, -9.6),
    On('cherry', -16.0, -7.6),
    On('cherry', 12.4, -8.8),
    On('cherry', -11.0, -9.6),
    On('flowertub', -3.4, -4.4),
    On('flowertub', 3.4, -4.4),
    On('trash', 3.2, -1.8),
  ],
  far: (s) => [
    ..._hills(s, 0x7A4A86, at: 34, high: 5),
    ..._wood(s, const [0x9A5F92, 0xB06E9C, 0x86548C], at: 17, haze: .3),
  ],
  moves: (t, s) => _fireflies(t, n: 8, c: 0xFFE9A8),
);

/// A meadow above the town, with nothing before it but the sky.
_Place _underTheSky() => _Place(
  'hill',
  patches: [
    for (final (x, z) in [
      (-9.0, -3.0),
      (3.0, 1.4),
      (8.0, -2.0),
      (-3.0, -4.0),
      (-7.0, 1.0),
    ])
      (x, z, x + 2.6, z + 1.1, 0xA06A9A),
    // The river, with the lights in it.
    (-90, -17, 90, -11.4, 0x4A3C7A),
    (-90, -11.4, 90, -11.1, 0xC98FB2),
  ],
  things: const [
    On('hedge', -7.6, -6.4),
    On('hedge', -2.6, -6.6),
    On('hedge', 2.6, -6.6),
    On('hedge', 7.6, -6.4),
    On('cherry', -11.4, -5.2),
    On('cherry', 11.8, -5.0),
    On('lamppost', -9.2, -3.4),
    On('lamppost', 9.2, -3.4),
    On('wildflowers', -3.4, -2.4),
    On('wildflowers', 3.4, -2.6),
    On('tulips', 6.0, -3.4),
    On('tulips', -6.0, -3.4),
  ],
  far: (s) => _town(
    s,
    at: 24,
    tall: 4.6,
    haze: .4,
    paint: const [0xB87FA8, 0x8F74B0, 0xD08FA8, 0x7F7CB8],
  ),
  moves: (t, s) => _fireflies(t, n: 8, c: 0xFFE9A8),
);

_Place _hiroStreet() => _Place(
  'hirofront',
  patches: [
    (-60, -5.0, 60, 2.6, 0xF7D3D8),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -5.0, -25.94 + i * 2, 2.6, 0xE8BCC4),
    (-60, 2.6, 60, 2.9, 0xFFF1F4),
    (-60, 2.9, 60, 11, 0xB98A9E),
    (-1.6, -2.8, 1.6, 2.6, 0xE0A08E),
    (-1.4, -2.8, 1.4, 2.6, 0xEDB5A2),
  ],
  things: const [
    On('fcafe', -13.6, -5.4),
    On('fhouse1', 13.0, -5.6),
    On('fhouse2', -21.6, -5.8),
    On('fhouse2', 20.8, -5.8),
    On('bamboo', -4.8, -2.8),
    On('bamboo', 4.8, -2.8),
    On('maple', -2.2, -2.6, k: 1.1),
    On('maple', 2.2, -2.6, k: 1.1),
    On('lamppost', -9.6, -1.4),
    On('lamppost', 9.6, -1.4),
    On('lantern', -5.4, -1.4),
    On('lantern', 5.4, -1.4),
    On('koipond', 8.4, -2.4, k: .8),
    On('bike', -8.2, -2.8, r: .2),
    On('parkbench', -10.8, -2.8),
    On('planter', 11.6, -3.0),
    On('flowertub', -7.4, -1.6),
    On('flowertub', 7.0, -1.2),
    On('pottree', 10.4, -3.6),
    On('mailbox', -12.4, -1.8),
    On('stringlights', -9.0, -4.2, k: 1.1),
    On('stringlights', 9.0, -4.4, k: 1.1),
    On('cherry', 14.6, -1.6),
    On('cherry', -15.0, -1.6),
  ],
  far: (s) => _town(
    s,
    at: 17,
    tall: 8,
    haze: .32,
    paint: const [0xD890A8, 0xB48AB8, 0xE8A898, 0xA08CC0, 0xD8A8B8],
  ),
  moves: (t, s) => [
    ..._clouds(t, c: 0xFFD9D0),
    _smoke(t, 2.2, 7.0, -6.4, 0xFFE9E4),
  ],
);

_Place _squareAround() => _Place(
  'square',
  patches: [
    ..._squareStones(),
    (-2.2, -16, 2.2, 14, 0xF9D9DC),
    (-2.36, -16, -2.2, 14, 0xDC9BAF),
    (2.2, -16, 2.36, 14, 0xDC9BAF),
  ],
  things: [
    for (final s in [-1.0, 1.0]) ...[
      On('fhouse2', s * 17.4, -11.0),
      On('fhouse1', s * 24.6, -9.0),
      On('fhouse1', s * 15.4, 1.0, r: -s * _pi / 2),
      On('fhome', s * 15.8, -5.0 + 14, r: -s * _pi / 2),
      On('parkbench', s * 7.8, -7.4, r: -s * .3),
      On('flowertub', s * 3.4, -8.2),
      On('flowertub', s * 3.0, -10.0),
      On('tulips', s * 5.2, -9.0),
      On('lamppost', s * 9.4, -6.6),
      On('cherry', s * 11.6, -4.0),
      On('cherry', s * 11.0, 4.4),
      On('stringlights', s * 9.8, -8.2),
      On('pottree', s * 5.8, -10.6),
      On('lamppost', s * 6.6, 8.4),
      On('flowertub', s * 3.4, 9.0),
      On('parkbench', s * 7.8, 8.8, r: _pi + s * .3),
    ],
    const On('icecart', -11.8, -6.8, r: .6),
    const On('balloonstall', 11.6, -7.4, r: -.6),
    const On('balloons', 8.4, -8.8),
    const On('foodstall', -12.6, 3.0, r: 1.2),
    const On('bike', 8.8, 6.6, r: 2.6),
    const On('fhouse2', 17.0, 15.0, r: _pi),
    const On('fhouse1', -16.4, 15.0, r: _pi),
  ],
  far: (s) => _town(
    s,
    at: 22,
    tall: 10,
    behind: true,
    haze: .36,
    paint: const [0xD890A8, 0xB48AB8, 0xE8A898, 0xA08CC0, 0xD8A8B8],
  ),
  moves: (t, s) => [
    ..._clouds(t, c: 0xFFD9D0),
    ..._birds(t, c: 0x9A5A82, n: 5, high: 9),
  ],
);

List<_Patch> _squareStones() => [
  for (var i = -7; i < 7; i++)
    for (var j = -7; j < 7; j++)
      if ((i + j).isEven)
        (i * 1.8, j * 1.8, i * 1.8 + 1.7, j * 1.8 + 1.7, 0xF2C6CE),
];

/// Where the actors take their bow.
_Place _theBow() => _Place(
  'bow',
  patches: [
    ..._boards(12, -4, 0x6A4A7A, 0x614272, 0x523662),
    (-60, 3.0, 60, 3.3, 0xF2C14E),
    (-60, 3.3, 60, 40, 0x241A44),
  ],
  glows: const [
    (-3.4, .6, 2.6, 0xFFF3C4, .44),
    (3.4, .6, 2.6, 0xFFF3C4, .44),
    (0, .2, 4.0, 0xFFD8EC, .2),
  ],
  things: [
    for (final s in [-1.0, 1.0]) ...[
      for (var i = 0; i < 4; i++)
        On('curtainl', s * (6.6 + i * 1.7), -1.4 + i * .5, k: 1.35),
      On('spotlight', s * 5.6, -1.2, r: -s * .8),
      On('flowertub', s * 4.6, 1.8),
      On('flowertub', s * 1.4, -2.0),
      On('pottree', s * 5.6, .8),
    ],
    for (var i = -5; i <= 5; i++) On('footlight', i * 1.5, 2.5),
    const On('stringlights', -5.2, -2.8, k: 1.4),
    const On('stringlights', 0, -3.0, k: 1.5),
    const On('stringlights', 5.2, -2.8, k: 1.4),
    const On('flowers', 0, -1.8),
  ],
  moves: (t, s) => _fireflies(t, n: 14, c: 0xFFE9A8),
);
