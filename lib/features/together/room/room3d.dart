import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/blocky_character.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/space.dart';
import 'furniture_extra.dart';

/// A point or direction in the room. x is right, y is up, z is toward the
/// default camera. The floor is 8 by 8 units, centred on the origin.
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

const roomHalf = 4.0;
const wallHeight = 4.0;

/// Where a 0..1 fraction of the floor lands in the room, and back.
double fractionToWorld(double f) => (f - 0.5) * 2 * (roomHalf - 0.45);
double worldToFraction(double w) =>
    (w / (2 * (roomHalf - 0.45)) + 0.5).clamp(0.0, 1.0);

/// A block, in an item's own coordinates (feet at y = 0, front toward +z).
class Box {
  const Box(
    this.x0,
    this.x1,
    this.y0,
    this.y1,
    this.z0,
    this.z1,
    this.color, {
    this.glow = false,
  });

  final double x0, x1, y0, y1, z0, z1;
  final Color color;

  /// Drawn at full brightness whatever the light does (lamps, flames).
  final bool glow;
}

/// What one piece of furniture is made of.
class Furniture {
  const Furniture(
    this.boxes, {
    this.wall = false,
    this.flat = false,
    this.radius = 0.8,
    this.height = 1.5,
  });

  final List<Box> boxes;

  /// Hangs on a wall instead of standing on the floor.
  final bool wall;

  /// Lies on the floor (a rug), so it is always drawn under everything.
  final bool flat;

  /// How big a finger target it is, in room units.
  final double radius;
  final double height;
}

Color _c(int v) => Color(0xFF000000 | v);

Furniture furnitureFor(String id) =>
    _furniture[id] ?? extraFurniture[id] ?? _furniture['plant']!;

final _furniture = <String, Furniture>{
  'plant': Furniture(
    [
      Box(-.3, .3, 0, .55, -.3, .3, _c(0xB5651D)),
      Box(-.34, .34, .5, .6, -.34, .34, _c(0x8E4A12)),
      Box(-.06, .06, .6, 1.3, -.06, .06, _c(0x2E7D4F)),
      Box(-.55, .55, 1.0, 1.14, -.12, .12, _c(0x43A870)),
      Box(-.12, .12, 1.18, 1.32, -.55, .55, _c(0x43A870)),
      Box(-.36, .36, 1.3, 1.95, -.36, .36, _c(0x4FBF82)),
      Box(-.2, .2, 1.95, 2.2, -.2, .2, _c(0x6ED79D)),
    ],
    radius: .5,
    height: 2.2,
  ),
  'heart': Furniture(
    [Box(-.45, .45, 0, .35, -.3, .3, _c(0xEFE6EA)), ..._pixelHeart()],
    radius: .6,
    height: 1.9,
  ),
  'lamp': Furniture(
    [
      Box(-.3, .3, 0, .1, -.3, .3, _c(0x3A3F4A)),
      Box(-.05, .05, .1, 1.6, -.05, .05, _c(0x3A3F4A)),
      Box(-.4, .4, 1.5, 2.05, -.4, .4, _c(0xFFD36B), glow: true),
      Box(-.3, .3, 2.05, 2.15, -.3, .3, _c(0xE9B84A)),
    ],
    radius: .5,
    height: 2.2,
  ),
  'rug': Furniture(
    [
      Box(-1.5, 1.5, 0, .05, -1.0, 1.0, _c(0x9B7BE8)),
      Box(-1.3, 1.3, .05, .07, -.8, .8, _c(0xC8B4FF)),
      Box(-.9, .9, .07, .09, -.45, .45, _c(0x9B7BE8)),
    ],
    flat: true,
    radius: 1.2,
    height: .1,
  ),
  'window': Furniture(
    [
      Box(-.95, .95, 1.3, 3.3, 0, .14, _c(0xF3F1EA)),
      Box(-.78, .78, 1.45, 3.15, .1, .18, _c(0x8FD3FF), glow: true),
      Box(-.04, .04, 1.45, 3.15, .14, .22, _c(0xF3F1EA)),
      Box(-.78, .78, 2.26, 2.34, .14, .22, _c(0xF3F1EA)),
      Box(-1.05, 1.05, 1.2, 1.3, 0, .3, _c(0xE2DFD5)),
    ],
    wall: true,
    radius: 1.0,
    height: 3.3,
  ),
  'books': Furniture(
    [
      Box(-.8, .8, 0, 2.2, -.3, .3, _c(0x8A5A34)),
      Box(-.72, .72, .08, .98, -.2, .32, _c(0x5E3B1F)),
      Box(-.72, .72, 1.1, 2.12, -.2, .32, _c(0x5E3B1F)),
      ..._books(.1, [
        0xFF6B8B,
        0x6CCBFF,
        0xFFC857,
        0x5CE8C0,
        0xB69CFF,
        0xFF8F7A,
      ]),
      ..._books(1.12, [0x5CE8C0, 0xFF8FC8, 0xFFC857, 0x6CCBFF, 0xFF6B8B]),
    ],
    radius: .9,
    height: 2.2,
  ),
  'cat': Furniture(
    [
      Box(-.32, .32, 0, .45, -.55, .3, _c(0xF0A04B)),
      Box(-.24, .24, .3, .78, .15, .6, _c(0xF0A04B)),
      Box(-.24, -.1, .78, .98, .2, .35, _c(0xF0A04B)),
      Box(.1, .24, .78, .98, .2, .35, _c(0xF0A04B)),
      Box(-.16, -.06, .5, .6, .6, .64, _c(0x2A2A30)),
      Box(.06, .16, .5, .6, .6, .64, _c(0x2A2A30)),
      Box(-.05, .05, .4, .46, .6, .65, _c(0xFF8FA3)),
      Box(-.06, .06, .1, .9, -.62, -.5, _c(0xE08A33)),
      Box(-.32, .32, .0, .12, .0, .3, _c(0xFFE0B5)),
    ],
    radius: .5,
    height: 1.1,
  ),
  'sofa': Furniture(
    [
      Box(-1.35, 1.35, 0, .45, -.6, .6, _c(0xE0608F)),
      Box(-1.35, 1.35, .45, 1.35, -.6, -.3, _c(0xE0608F)),
      Box(-1.35, -1.05, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(1.05, 1.35, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(-1.05, -.02, .45, .72, -.3, .6, _c(0xFF86AE)),
      Box(.02, 1.05, .45, .72, -.3, .6, _c(0xFF86AE)),
      Box(-.95, -.35, .72, 1.25, -.3, -.12, _c(0xFF9DBF)),
      Box(.35, .95, .72, 1.25, -.3, -.12, _c(0xFF9DBF)),
      Box(-1.2, -1.0, 0, .12, -.45, -.25, _c(0x6B3A2A)),
      Box(1.0, 1.2, 0, .12, -.45, -.25, _c(0x6B3A2A)),
    ],
    radius: 1.4,
    height: 1.4,
  ),
  'tv': Furniture(
    [
      Box(-1.0, 1.0, 0, .55, -.35, .35, _c(0x6B4A33)),
      Box(-.9, .9, .15, .5, .3, .38, _c(0x4A3222)),
      Box(-.12, .12, .55, .7, -.1, .1, _c(0x23262E)),
      Box(-.95, .95, .7, 1.7, -.1, .1, _c(0x1B1E25)),
      Box(-.85, .85, .8, 1.6, .1, .14, _c(0x4A7BFF), glow: true),
      Box(-.4, .1, 1.1, 1.5, .14, .17, _c(0xFF8FC8), glow: true),
    ],
    radius: 1.0,
    height: 1.7,
  ),
  'bed': Furniture(
    [
      Box(-1.0, 1.0, 0, .45, -1.3, 1.3, _c(0x8B5E3C)),
      Box(-.95, .95, .45, .75, -1.25, 1.25, _c(0xFFFFFF)),
      Box(-.95, .95, .75, .85, -.1, 1.25, _c(0x5CE8C0)),
      Box(-.95, .95, .85, .9, -.1, .0, _c(0xBFF7E5)),
      Box(-.85, -.05, .75, 1.0, -1.15, -.55, _c(0xFFF3F6)),
      Box(.05, .85, .75, 1.0, -1.15, -.55, _c(0xFFF3F6)),
      Box(-1.0, 1.0, .45, 1.5, -1.38, -1.28, _c(0x6B4529)),
      Box(-1.0, 1.0, .45, .8, 1.28, 1.36, _c(0x6B4529)),
    ],
    radius: 1.4,
    height: 1.5,
  ),
  'music': Furniture(
    [
      Box(-.55, .55, 0, .85, -.35, .35, _c(0x2D3340)),
      Box(-.45, .45, .85, .95, -.28, .28, _c(0x1B1E25)),
      Box(-.3, .3, .95, 1.0, -.2, .2, _c(0xC7FF63), glow: true),
      Box(-.4, -.05, .15, .55, .35, .4, _c(0x6CCBFF)),
      Box(.05, .4, .15, .55, .35, .4, _c(0xFF8FC8)),
      Box(-.12, .12, .28, .42, .4, .44, _c(0x1B1E25)),
    ],
    radius: .7,
    height: 1.0,
  ),
  'moon': Furniture(
    [
      Box(-.8, .8, 1.7, 3.4, 0, .08, _c(0x1D2548)),
      Box(-.35, .35, 2.1, 2.9, .08, .14, _c(0xFFE08A), glow: true),
      Box(-.1, .45, 2.2, 2.8, .14, .2, _c(0x1D2548)),
      Box(.45, .55, 3.0, 3.1, .08, .12, _c(0xFFFFFF), glow: true),
      Box(-.65, -.55, 2.0, 2.1, .08, .12, _c(0xFFFFFF), glow: true),
      Box(.3, .38, 1.9, 1.98, .08, .12, _c(0xFFFFFF), glow: true),
    ],
    wall: true,
    radius: .9,
    height: 3.4,
  ),
  'table': Furniture(
    [
      Box(-.95, .95, .78, .9, -.95, .95, _c(0x9A6A43)),
      for (final sx in [-.8, .8])
        for (final sz in [-.8, .8])
          Box(sx - .07, sx + .07, 0, .78, sz - .07, sz + .07, _c(0x7A4F2E)),
      Box(-.9, .9, .9, .92, -.9, .9, _c(0xFFF3F6)),
      Box(-.45, -.25, .92, 1.0, .25, .45, _c(0xFF8FC8)),
      Box(.25, .45, .92, 1.0, -.45, -.25, _c(0xFF8FC8)),
      Box(-.04, .04, .92, 1.25, -.04, .04, _c(0xFFF0C8)),
      Box(-.05, .05, 1.25, 1.4, -.05, .05, _c(0xFFB02E), glow: true),
    ],
    radius: 1.0,
    height: 1.4,
  ),
  'teddy': Furniture(
    [
      Box(-.36, .36, .25, 1.0, -.3, .3, _c(0xB77B4C)),
      Box(-.22, .22, .35, .85, .3, .34, _c(0xE9C59A)),
      Box(-.34, -.05, 0, .3, -.1, .35, _c(0xB77B4C)),
      Box(.05, .34, 0, .3, -.1, .35, _c(0xB77B4C)),
      Box(-.62, -.36, .5, .95, -.12, .18, _c(0xB77B4C)),
      Box(.36, .62, .5, .95, -.12, .18, _c(0xB77B4C)),
      Box(-.32, .32, 1.0, 1.6, -.28, .3, _c(0xB77B4C)),
      Box(-.4, -.18, 1.55, 1.75, -.1, .12, _c(0xB77B4C)),
      Box(.18, .4, 1.55, 1.75, -.1, .12, _c(0xB77B4C)),
      Box(-.16, .16, 1.1, 1.35, .3, .42, _c(0xE9C59A)),
      Box(-.06, .06, 1.25, 1.35, .42, .46, _c(0x2A2A30)),
      Box(-.2, -.1, 1.4, 1.5, .3, .33, _c(0x2A2A30)),
      Box(.1, .2, 1.4, 1.5, .3, .33, _c(0x2A2A30)),
      Box(-.3, .3, .96, 1.06, -.05, .36, _c(0xFF6B8B)),
    ],
    radius: .7,
    height: 1.8,
  ),
  'tree': Furniture(
    [
      Box(-.15, .15, 0, .4, -.15, .15, _c(0x6B4529)),
      Box(-.8, .8, .4, 1.0, -.8, .8, _c(0x2F8F5B)),
      Box(-.6, .6, 1.0, 1.6, -.6, .6, _c(0x3AA56B)),
      Box(-.4, .4, 1.6, 2.2, -.4, .4, _c(0x46BA7B)),
      Box(-.2, .2, 2.2, 2.6, -.2, .2, _c(0x5AD18F)),
      Box(-.12, .12, 2.6, 2.85, -.12, .12, _c(0xFFD36B), glow: true),
      Box(.5, .62, .6, .72, .62, .8, _c(0xFF6B8B)),
      Box(-.62, -.5, .7, .82, .62, .8, _c(0x6CCBFF)),
      Box(.2, .32, 1.2, 1.32, .5, .62, _c(0xFFC857)),
      Box(-.35, -.23, 1.3, 1.42, .5, .62, _c(0xFF6B8B)),
      Box(0, .12, 1.8, 1.92, .3, .42, _c(0x6CCBFF)),
    ],
    radius: .9,
    height: 2.9,
  ),
  'fire': Furniture(
    [
      Box(-1.0, 1.0, 0, 1.7, -.4, .3, _c(0x8E8B88)),
      Box(-1.1, 1.1, 1.7, 1.9, -.45, .4, _c(0x6B4529)),
      Box(-.55, .55, .12, 1.05, .1, .36, _c(0x1E1A1A)),
      Box(-.4, .4, .12, .28, .1, .4, _c(0x5A3A24)),
      Box(-.3, .3, .28, .7, .14, .4, _c(0xFF9F1C), glow: true),
      Box(-.14, .14, .5, .9, .14, .4, _c(0xFFE066), glow: true),
      Box(-.5, -.25, 1.92, 2.3, -.1, .1, _c(0xFF8FC8)),
      Box(.25, .5, 1.92, 2.2, -.1, .1, _c(0x6CCBFF)),
    ],
    radius: 1.0,
    height: 2.3,
  ),
};

List<Box> _books(double y, List<int> colors) {
  final out = <Box>[];
  var x = -.65;
  for (var i = 0; i < colors.length; i++) {
    final w = .14 + (i % 3) * .04;
    final h = .62 + (i % 2) * .22;
    out.add(Box(x, x + w, y, y + h, -.1, .28, _c(colors[i])));
    x += w + .05;
  }
  return out;
}

List<Box> _pixelHeart() {
  const rows = ['01010', '11111', '11111', '01110', '00100'];
  const cell = .24;
  final out = <Box>[];
  for (var r = 0; r < rows.length; r++) {
    for (var c = 0; c < 5; c++) {
      if (rows[r][c] != '1') continue;
      final x0 = -2.5 * cell + c * cell;
      final y0 = .35 + (rows.length - 1 - r) * cell;
      out.add(
        Box(x0, x0 + cell, y0, y0 + cell, -.12, .12, _c(0xFF5C84), glow: r < 2),
      );
    }
  }
  return out;
}

// --- camera -----------------------------------------------------------------

/// An orbiting camera looking at the middle of the room.
class RoomCamera {
  RoomCamera({this.yaw = 0.55, this.pitch = 0.6, this.dist = 14});

  double yaw;
  double pitch;
  double dist;

  static const target = V3(0, 1.0, 0);

  V3 get eye =>
      target +
      V3(
            math.cos(pitch) * math.sin(yaw),
            math.sin(pitch),
            math.cos(pitch) * math.cos(yaw),
          ) *
          dist;

  V3 get _forward => (target - eye).unit;
  V3 get _right => V3(-_forward.z, 0, _forward.x).unit;
  V3 get _up => _right.cross(_forward);

  double focal(Size size) => size.height * 1.35;

  /// The screen point of [p], and how far in front of the camera it is.
  ({Offset at, double depth}) project(V3 p, Size size) {
    final d = p - eye;
    final z = d.dot(_forward);
    final f = focal(size) / math.max(0.2, z);
    return (
      at: Offset(
        size.width / 2 + d.dot(_right) * f,
        size.height * 0.55 - d.dot(_up) * f,
      ),
      depth: z,
    );
  }

  /// The point on the floor (y = 0) under a screen point, or null if the
  /// finger points at the sky.
  V3? floorAt(Offset s, Size size) {
    final f = focal(size);
    final dir =
        (_forward +
                _right * ((s.dx - size.width / 2) / f) +
                _up * (-(s.dy - size.height * 0.55) / f))
            .unit;
    if (dir.y >= -0.01) return null;
    final t = -eye.y / dir.y;
    return eye + dir * t;
  }
}

// --- scene ------------------------------------------------------------------

/// One thing standing in the room: a piece of furniture.
class SceneItem {
  const SceneItem(this.placed, this.model);
  final PlacedItem placed;
  final Furniture model;
}

/// One of the two characters.
class Actor {
  const Actor({
    required this.config,
    required this.pos,
    this.facing = 0,
    this.arms = 0,
    this.jump = 0,
    this.tilt = 0,
    this.mouth = 0,
    this.swing = 0,
    this.reach = 0,
    this.sit = 0,
    this.foot = 0,
    this.asleep = false,
  });

  /// Walking stride (-1..1), arms reaching forward (0..1), sitting (0..1) and
  /// a raised foot (0..1).
  final double swing, reach, sit, foot;

  final AvatarConfig config;
  final V3 pos;

  /// Direction faced, radians: 0 looks toward +z, pi / 2 toward +x.
  final double facing;
  final double arms;
  final double jump;
  final double tilt;
  final double mouth;
  final bool asleep;
}

/// A little floating symbol: a heart, a star or a note.
class Particle {
  const Particle(this.kind, this.pos, this.life);
  final String kind;
  final V3 pos;

  /// 0 (just born) to 1 (gone).
  final double life;
}

/// A face of a block, ready to draw.
class _Face {
  _Face(this.path, this.fill, this.edge);
  final Path path;
  final Color fill;
  final Color edge;
}

class _Drawable {
  _Drawable(this.depth, this.faces);
  final double depth;
  final List<_Face> faces;
}

/// World position and wall of a piece of furniture.
({V3 pos, double angle}) placeOf(PlacedItem p, Furniture model) {
  final x = fractionToWorld(p.x);
  final z = fractionToWorld(p.y);
  if (!model.wall) return (pos: V3(x, 0, z), angle: p.r * math.pi / 2);
  // Hang on the nearest wall.
  final dBack = z + roomHalf;
  final dFront = roomHalf - z;
  final dLeft = x + roomHalf;
  final dRight = roomHalf - x;
  final m = [dBack, dFront, dLeft, dRight].reduce(math.min);
  if (m == dBack) return (pos: V3(x, 0, -roomHalf), angle: 0);
  if (m == dFront) return (pos: V3(x, 0, roomHalf), angle: math.pi);
  if (m == dLeft) return (pos: V3(-roomHalf, 0, z), angle: math.pi / 2);
  return (pos: V3(roomHalf, 0, z), angle: -math.pi / 2);
}

V3 _toWorld(V3 local, V3 origin, double a) {
  final c = math.cos(a), s = math.sin(a);
  return V3(
    origin.x + local.x * c + local.z * s,
    local.y,
    origin.z - local.x * s + local.z * c,
  );
}

/// A point in a piece's own space (x sideways, z forward) in the room.
V3 pointOn(
  PlacedItem p,
  Furniture model,
  double lx,
  double lz, [
  double y = 0,
]) {
  final place = placeOf(p, model);
  return _toWorld(V3(lx, y, lz), place.pos, place.angle);
}

const _light = V3(-0.45, 0.8, 0.5);

/// Draws the whole room: floor, the walls that face away from the camera,
/// furniture, characters and floating hearts, all in real 3D with perspective
/// and a light from the top left.
class RoomPainter extends CustomPainter {
  RoomPainter({
    required this.camera,
    required this.items,
    required this.actors,
    required this.accent,
    required this.dark,
    this.selectedId,
    this.particles = const [],
    this.clock,
    this.time = 0,
    this.bare = false,
  }) : super(repaint: clock);

  /// Draw only the characters and floating symbols, on a clear background.
  final bool bare;

  final RoomCamera camera;
  final List<SceneItem> items;
  final List<Actor> actors;
  final Color accent;
  final bool dark;
  final String? selectedId;
  final List<Particle> particles;
  final Listenable? clock;

  /// Seconds since the room opened, for the slow drift of clouds and stars.
  final double time;

  static const _faces = <(V3, List<int>)>[
    (V3(1, 0, 0), [1, 3, 7, 5]),
    (V3(-1, 0, 0), [0, 4, 6, 2]),
    (V3(0, 1, 0), [2, 3, 7, 6]),
    (V3(0, -1, 0), [0, 1, 5, 4]),
    (V3(0, 0, 1), [4, 5, 7, 6]),
    (V3(0, 0, -1), [0, 2, 3, 1]),
  ];

  Color _shaded(Color c, double n) {
    final k = 0.52 + 0.5 * n;
    return Color.fromARGB(
      255,
      (c.r * 255 * k).clamp(0, 255).round(),
      (c.g * 255 * k).clamp(0, 255).round(),
      (c.b * 255 * k).clamp(0, 255).round(),
    );
  }

  /// Turns one block into its visible faces.
  _Drawable? _box(
    Box b,
    V3 origin,
    double angle,
    Size size, {
    bool outline = true,
  }) {
    final eye = camera.eye;
    final verts = <V3>[];
    for (var i = 0; i < 8; i++) {
      verts.add(
        _toWorld(
          V3(
            (i & 1) != 0 ? b.x1 : b.x0,
            (i & 2) != 0 ? b.y1 : b.y0,
            (i & 4) != 0 ? b.z1 : b.z0,
          ),
          origin,
          angle,
        ),
      );
    }
    final center = _toWorld(
      V3((b.x0 + b.x1) / 2, (b.y0 + b.y1) / 2, (b.z0 + b.z1) / 2),
      origin,
      angle,
    );
    final screen = [for (final v in verts) camera.project(v, size).at];
    final faces = <_Face>[];
    for (final f in _faces) {
      final n = _toWorld(f.$1, const V3(0, 0, 0), angle);
      final fc = (verts[f.$2[0]] + verts[f.$2[2]]) * 0.5;
      if (n.dot(eye - fc) <= 0) continue;
      final path = Path()
        ..moveTo(screen[f.$2[0]].dx, screen[f.$2[0]].dy)
        ..lineTo(screen[f.$2[1]].dx, screen[f.$2[1]].dy)
        ..lineTo(screen[f.$2[2]].dx, screen[f.$2[2]].dy)
        ..lineTo(screen[f.$2[3]].dx, screen[f.$2[3]].dy)
        ..close();
      final fill = b.glow
          ? Color.lerp(
              b.color,
              Colors.white,
              0.12 + 0.12 * math.max(0, n.dot(_light.unit)),
            )!
          : _shaded(b.color, math.max(0, n.dot(_light.unit)));
      faces.add(
        _Face(
          path,
          fill,
          outline
              ? Colors.black.withValues(alpha: dark ? 0.35 : 0.22)
              : Colors.transparent,
        ),
      );
    }
    return _Drawable((center - eye).length, faces);
  }

  void _draw(Canvas canvas, _Drawable d) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeJoin = StrokeJoin.round;
    for (final f in d.faces) {
      canvas.drawPath(f.path, Paint()..color = f.fill);
      if (f.edge.a > 0) canvas.drawPath(f.path, stroke..color = f.edge);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final eye = camera.eye;
    if (bare) {
      final sorted = [...actors]
        ..sort((a, b) => (b.pos - eye).length.compareTo((a.pos - eye).length));
      for (final a in sorted) {
        _actor(canvas, size, a);
      }
      for (final p in particles) {
        _particle(canvas, size, p);
      }
      return;
    }
    final wallTint = Color.lerp(
      dark ? const Color(0xFF3A3F55) : const Color(0xFFF3E6EC),
      accent,
      dark ? 0.2 : 0.18,
    )!;
    final floorA = dark ? const Color(0xFF6B4A3A) : const Color(0xFFD9A982);
    final floorB = dark ? const Color(0xFF5C3F31) : const Color(0xFFCB9770);

    _backdrop(canvas, size);

    // Floor: an 8 x 8 board of tiles, and a slab under it for thickness.
    _draw(
      canvas,
      _box(
        const Box(
          -roomHalf - .3,
          roomHalf + .3,
          -.4,
          -.001,
          -roomHalf - .3,
          roomHalf + .3,
          Color(0xFF4A3426),
        ),
        const V3(0, 0, 0),
        0,
        size,
      )!,
    );
    for (var i = 0; i < 8; i++) {
      for (var j = 0; j < 8; j++) {
        final x0 = -roomHalf + i.toDouble(), z0 = -roomHalf + j.toDouble();
        final pts = [
          camera.project(V3(x0, 0, z0), size).at,
          camera.project(V3(x0 + 1, 0, z0), size).at,
          camera.project(V3(x0 + 1, 0, z0 + 1), size).at,
          camera.project(V3(x0, 0, z0 + 1), size).at,
        ];
        canvas.drawPath(
          Path()..addPolygon(pts, true),
          Paint()..color = (i + j).isEven ? floorA : floorB,
        );
      }
    }

    // Walls whose inside faces the camera, so the room is always open to it.
    final wallDefs = <(V3 normal, Box box, double angle)>[
      (
        const V3(0, 0, 1),
        const Box(
          -roomHalf - .3,
          roomHalf + .3,
          0,
          wallHeight,
          -roomHalf - .3,
          -roomHalf,
          Colors.white,
        ),
        0,
      ),
      (
        const V3(0, 0, -1),
        const Box(
          -roomHalf - .3,
          roomHalf + .3,
          0,
          wallHeight,
          roomHalf,
          roomHalf + .3,
          Colors.white,
        ),
        0,
      ),
      (
        const V3(1, 0, 0),
        const Box(
          -roomHalf - .3,
          -roomHalf,
          0,
          wallHeight,
          -roomHalf,
          roomHalf,
          Colors.white,
        ),
        0,
      ),
      (
        const V3(-1, 0, 0),
        const Box(
          roomHalf,
          roomHalf + .3,
          0,
          wallHeight,
          -roomHalf,
          roomHalf,
          Colors.white,
        ),
        0,
      ),
    ];
    final visibleWall = <bool>[];
    for (final w in wallDefs) {
      final facing =
          w.$1.dot(eye - V3(w.$1.x * -roomHalf, 0, w.$1.z * -roomHalf)) > 0;
      visibleWall.add(facing);
    }
    // Corner posts keep the culled walls readable as an open dollhouse.
    for (var i = 0; i < wallDefs.length; i++) {
      if (!visibleWall[i]) continue;
      final w = wallDefs[i];
      final d = _box(
        Box(w.$2.x0, w.$2.x1, w.$2.y0, w.$2.y1, w.$2.z0, w.$2.z1, wallTint),
        const V3(0, 0, 0),
        0,
        size,
      );
      if (d != null) _draw(canvas, d);
      // Skirting board on the inside.
      final n = w.$1;
      final sk = Box(
        n.x != 0 ? (n.x > 0 ? -roomHalf : roomHalf - .08) : -roomHalf,
        n.x != 0 ? (n.x > 0 ? -roomHalf + .08 : roomHalf) : roomHalf,
        0,
        .3,
        n.z != 0 ? (n.z > 0 ? -roomHalf : roomHalf - .08) : -roomHalf,
        n.z != 0 ? (n.z > 0 ? -roomHalf + .08 : roomHalf) : roomHalf,
        Colors.white,
      );
      final s = _box(sk, const V3(0, 0, 0), 0, size);
      if (s != null) _draw(canvas, s);
    }

    // Rugs first, then everything else far to near.
    final flat = <_Drawable>[];
    final standing = <_Drawable>[];
    final labels = <(_Drawable, int)>[];
    for (final item in items) {
      final model = item.model;
      final place = placeOf(item.placed, model);
      if (model.wall) {
        // Skip a wall piece whose wall is turned away.
        final n = _wallNormal(place.angle);
        final wallPoint = place.pos;
        if (n.dot(eye - wallPoint) <= 0) continue;
      }
      for (final b in model.boxes) {
        final d = _box(b, place.pos, place.angle, size);
        if (d == null || d.faces.isEmpty) continue;
        (model.flat ? flat : standing).add(d);
      }
    }
    for (final d in flat) {
      _draw(canvas, d);
    }

    // Selection ring on the floor.
    if (selectedId != null) {
      for (final item in items) {
        if (item.placed.id != selectedId) continue;
        final place = placeOf(item.placed, item.model);
        final r = item.model.radius + .2;
        final pts = <Offset>[];
        for (var i = 0; i < 28; i++) {
          final a = i / 28 * math.pi * 2;
          final h = item.model.wall ? 0.0 : 0.02;
          pts.add(
            camera
                .project(
                  V3(
                    place.pos.x + math.cos(a) * r,
                    h,
                    place.pos.z + math.sin(a) * r,
                  ),
                  size,
                )
                .at,
          );
        }
        canvas.drawPath(
          Path()..addPolygon(pts, true),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = accent,
        );
      }
    }

    // Depth-sorted pass: furniture blocks and the two characters together.
    final entries = <({double depth, void Function() draw})>[];
    for (final d in standing) {
      entries.add((depth: d.depth, draw: () => _draw(canvas, d)));
    }
    for (final a in actors) {
      entries.add((
        depth: (a.pos + const V3(0, 1.1, 0) - eye).length,
        draw: () => _actor(canvas, size, a),
      ));
    }
    entries.sort((a, b) => b.depth.compareTo(a.depth));
    for (final e in entries) {
      e.draw();
    }
    labels.clear();

    for (final p in particles) {
      _particle(canvas, size, p);
    }
  }

  V3 _wallNormal(double angle) => V3(math.sin(angle), 0, math.cos(angle));

  void _actor(Canvas canvas, Size size, Actor a) {
    final foot = camera.project(a.pos, size);
    const charHeight = 2.7;
    final f = camera.focal(size) / math.max(0.2, foot.depth);
    final boxH = f * charHeight * (6.9 / 5.4);
    final bottom = foot.at.dy + boxH * (0.6 / 6.9);
    // Contact shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(foot.at.dx, foot.at.dy + 2),
        width: f * 1.2,
        height: f * 0.38,
      ),
      Paint()..color = Colors.black.withValues(alpha: dark ? 0.45 : 0.22),
    );
    canvas.save();
    canvas.translate(foot.at.dx - boxH / 2, bottom - boxH);
    BlockyCharacterPainter(
      config: a.config,
      yaw: a.facing - camera.yaw,
      pitch: (camera.pitch * 0.55).clamp(0.0, 0.7),
      arms: a.arms,
      jump: a.jump,
      tilt: a.tilt,
      mouth: a.mouth,
      swing: a.swing,
      armsForward: a.reach,
      sit: a.sit,
      footPop: a.foot,
      drop: a.sit * 1.5,
      shadow: false,
    ).paint(canvas, Size(boxH, boxH));
    canvas.restore();
    if (a.asleep) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'z z z',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w800,
            fontSize: math.max(12, f * 0.32),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(foot.at.dx - tp.width / 2, bottom - boxH - tp.height),
      );
    }
  }

  void _particle(Canvas canvas, Size size, Particle p) {
    final s = camera.project(p.pos + V3(0, p.life * 1.4, 0), size);
    final k = camera.focal(size) / math.max(0.2, s.depth);
    final alpha = (1 - p.life).clamp(0.0, 1.0);
    final r = k * (0.16 + 0.1 * math.sin(p.life * math.pi));
    final c = s.at;
    switch (p.kind) {
      case 'star':
        final path = Path();
        for (var i = 0; i < 10; i++) {
          final rad = i.isEven ? r * 1.1 : r * 0.5;
          final a = -math.pi / 2 + i * math.pi / 5;
          final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(
          path..close(),
          Paint()..color = const Color(0xFFFFC857).withValues(alpha: alpha),
        );
      case 'note':
        final paint = Paint()
          ..color = const Color(0xFF6CCBFF).withValues(alpha: alpha);
        canvas.drawCircle(c, r * 0.6, paint);
        canvas.drawRect(
          Rect.fromLTWH(c.dx + r * 0.4, c.dy - r * 1.6, r * 0.22, r * 1.6),
          paint,
        );
      default:
        final path = Path()
          ..moveTo(c.dx, c.dy + r * 0.9)
          ..cubicTo(
            c.dx - r * 1.6,
            c.dy - r * 0.1,
            c.dx - r * 0.8,
            c.dy - r * 1.2,
            c.dx,
            c.dy - r * 0.4,
          )
          ..cubicTo(
            c.dx + r * 0.8,
            c.dy - r * 1.2,
            c.dx + r * 1.6,
            c.dy - r * 0.1,
            c.dx,
            c.dy + r * 0.9,
          )
          ..close();
        canvas.drawPath(
          path,
          Paint()..color = const Color(0xFFFF5C84).withValues(alpha: alpha),
        );
    }
  }

  /// The world around the little house, painted edge to edge so a wide screen
  /// never shows empty space: sky, drifting clouds or stars, hills, trees and
  /// a lawn, with a soft shadow under the room.
  void _backdrop(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final horizon = h * 0.62;

    // Sky.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0F1330), Color(0xFF2A2650), Color(0xFF4A3B63)]
              : const [Color(0xFF9FD8F5), Color(0xFFD7EEFB), Color(0xFFFDE9F0)],
          stops: const [0, 0.6, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, horizon + 4)),
    );

    if (dark) {
      // Twinkling stars at fixed places, and a moon.
      final r = math.Random(7);
      for (var i = 0; i < 70; i++) {
        final x = r.nextDouble() * w, y = r.nextDouble() * horizon * 0.85;
        final tw = 0.5 + 0.5 * math.sin(time * (1 + r.nextDouble() * 2) + i);
        canvas.drawCircle(
          Offset(x, y),
          0.7 + r.nextDouble() * 1.2,
          Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.6 * tw),
        );
      }
      canvas.drawCircle(
        Offset(w * 0.86, h * 0.17),
        h * 0.07,
        Paint()..color = const Color(0xFFFFF4D6),
      );
      canvas.drawCircle(
        Offset(w * 0.86 + h * 0.025, h * 0.17 - h * 0.01),
        h * 0.065,
        Paint()..color = const Color(0xFF1B1F3F),
      );
    } else {
      // Sun and clouds drifting across.
      canvas.drawCircle(
        Offset(w * 0.14, h * 0.2),
        h * 0.075,
        Paint()..color = const Color(0xFFFFE9A8),
      );
      for (var i = 0; i < 5; i++) {
        final speed = 6.0 + i * 2.5;
        final x = ((i * w * 0.31 + time * speed) % (w + 240)) - 120;
        final y = h * (0.1 + (i % 3) * 0.1);
        final cloud = Paint()..color = Colors.white.withValues(alpha: 0.85);
        final u = h * 0.045;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: u * 4.2,
            height: u * 1.5,
          ),
          cloud,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x - u, y - u * 0.5),
            width: u * 2.2,
            height: u * 1.6,
          ),
          cloud,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + u * 0.9, y - u * 0.6),
            width: u * 2.4,
            height: u * 1.8,
          ),
          cloud,
        );
      }
    }

    // Two rows of hills.
    Path hills(double base, double amp, double phase) {
      final p = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w + 8; x += 8) {
        p.lineTo(
          x,
          base -
              amp * (0.5 + 0.5 * math.sin(x / w * 6.0 + phase)) -
              amp * 0.4 * math.sin(x / w * 13.0 + phase * 2),
        );
      }
      return p
        ..lineTo(w, h)
        ..close();
    }

    canvas.drawPath(
      hills(horizon - h * 0.02, h * 0.12, 1.0),
      Paint()..color = dark ? const Color(0xFF2B3A55) : const Color(0xFFB9DDB4),
    );
    canvas.drawPath(
      hills(horizon + h * 0.03, h * 0.08, 3.2),
      Paint()..color = dark ? const Color(0xFF233247) : const Color(0xFF9CD097),
    );

    // Lawn.
    canvas.drawRect(
      Rect.fromLTRB(0, horizon + h * 0.05, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF1E2E3A), Color(0xFF121B22)]
              : const [Color(0xFF8CC684), Color(0xFF6FB06B)],
        ).createShader(Rect.fromLTRB(0, horizon, w, h)),
    );

    // Trees and bushes on both sides, so the edges are never bare.
    void tree(double x, double base, double s, double sway) {
      canvas.drawRect(
        Rect.fromLTWH(x - s * 0.07, base - s * 0.5, s * 0.14, s * 0.5),
        Paint()..color = const Color(0xFF6B4A3A),
      );
      final crown = Paint()
        ..color = dark ? const Color(0xFF2F6B55) : const Color(0xFF4FA36B);
      final top = Paint()
        ..color = dark ? const Color(0xFF3A8066) : const Color(0xFF63BC80);
      final dx = math.sin(time * 0.9 + x) * s * 0.02 * sway;
      canvas.drawCircle(Offset(x + dx, base - s * 0.72), s * 0.34, crown);
      canvas.drawCircle(
        Offset(x - s * 0.18 + dx, base - s * 0.58),
        s * 0.24,
        crown,
      );
      canvas.drawCircle(
        Offset(x + s * 0.2 + dx, base - s * 0.6),
        s * 0.24,
        crown,
      );
      canvas.drawCircle(Offset(x + dx * 1.4, base - s * 0.84), s * 0.2, top);
    }

    final u = h * 0.5;
    for (final f in const [0.04, 0.13, 0.22]) {
      tree(w * f, horizon + h * 0.2 + f * h * 0.3, u * (0.9 - f), 1);
      tree(w * (1 - f), horizon + h * 0.2 + f * h * 0.3, u * (0.9 - f), 1);
    }
    for (final f in const [0.08, 0.17, 0.83, 0.92]) {
      final bx = w * f, by = h * 0.93;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bx, by),
          width: h * 0.22,
          height: h * 0.1,
        ),
        Paint()
          ..color = dark ? const Color(0xFF2A5A48) : const Color(0xFF58AE76),
      );
    }

    // A soft shadow under the room.
    final c = camera.project(const V3(0, -0.4, 0), size).at;
    final rw = camera.focal(size) / math.max(0.2, camera.dist) * roomHalf * 2.4;
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(0, rw * 0.12),
        width: rw * 1.5,
        height: rw * 0.5,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
  }

  @override
  bool shouldRepaint(RoomPainter old) => true;
}
