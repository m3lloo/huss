import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/space.dart';
import 'furniture_extra.dart';

export '../../../core/graphics/solid.dart' show V3;

/// The floor is 8 by 8 units, centred on the origin. x is right, z is toward
/// the default camera.
const roomHalf = 4.0;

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
      Box(-.26, .26, .0, .14, .0, .34, _c(0xFFE0B5)),
    ],
    radius: .5,
    height: 1.1,
  ),
  'sofa': Furniture(
    [
      Box(-1.35, 1.35, .12, .45, -.6, .6, _c(0xE0608F)),
      Box(-1.35, 1.35, .45, 1.35, -.6, -.3, _c(0xE0608F)),
      Box(-1.35, -1.05, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(1.05, 1.35, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(-1.05, -.02, .45, .72, -.3, .6, _c(0xFF86AE)),
      Box(.02, 1.05, .45, .72, -.3, .6, _c(0xFF86AE)),
      Box(-.95, -.35, .72, 1.25, -.3, -.12, _c(0xFF9DBF)),
      Box(.35, .95, .72, 1.25, -.3, -.12, _c(0xFF9DBF)),
      Box(-1.2, -1.0, 0, .12, -.45, -.25, _c(0x6B3A2A)),
      Box(-1.2, -1.0, 0, .12, .35, .55, _c(0x6B3A2A)),
      Box(1.0, 1.2, 0, .12, .35, .55, _c(0x6B3A2A)),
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
      Box(.5, .62, .6, .72, .74, .88, _c(0xFF6B8B)),
      Box(-.62, -.5, .7, .82, .74, .88, _c(0x6CCBFF)),
      Box(.2, .32, 1.2, 1.32, .54, .68, _c(0xFFC857)),
      Box(-.35, -.23, 1.3, 1.42, .54, .68, _c(0xFF6B8B)),
      Box(0, .12, 1.8, 1.92, .34, .48, _c(0x6CCBFF)),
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
    out.add(Box(x, x + w, y, y + h, -.1, .37, _c(colors[i])));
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
  RoomCamera({
    this.yaw = 0.5,
    this.pitch = 0.42,
    this.dist = 11.5,
    this.target = const V3(0, 1.15, 0),
  });

  double yaw;
  double pitch;
  double dist;
  V3 target;

  static const _lens = 1.35;
  static const _middle = 0.54;

  V3 get eye =>
      target +
      V3(
            math.cos(pitch) * math.sin(yaw),
            math.sin(pitch),
            math.cos(pitch) * math.cos(yaw),
          ) *
          dist;

  double focal(Size size) => size.height * _lens;

  /// The same camera, ready for drawing at [size].
  SolidCamera at(Size size) {
    final e = eye;
    final forward = (target - e).unit;
    final right = V3(-forward.z, 0, forward.x).unit;
    return SolidCamera(
      eye: e,
      right: right,
      up: right.cross(forward),
      forward: forward,
      focal: focal(size),
      center: Offset(size.width / 2, size.height * _middle),
    );
  }

  /// The screen point of [p], and how far in front of the camera it is.
  ({Offset at, double depth}) project(V3 p, Size size) {
    final c = at(size);
    return (at: c.project(p), depth: c.depthOf(p));
  }

  /// The point on the floor (y = 0) under a screen point, or null if the
  /// finger points at a wall far above it.
  V3? floorAt(Offset s, Size size) {
    final c = at(size);
    final dir =
        (c.forward +
                c.right * ((s.dx - c.center.dx) / c.focal) +
                c.up * (-(s.dy - c.center.dy) / c.focal))
            .unit;
    if (dir.y >= -0.01) return null;
    return c.eye + dir * (-c.eye.y / dir.y);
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
    this.lean = 0,
    this.bend = 0,
    this.mouth = 0,
    this.swing = 0,
    this.reach = 0,
    this.leftArm = 1,
    this.rightArm = 1,
    this.wrap = 0,
    this.sit = 0,
    this.knee = 0,
    this.foot = 0,
    this.roll = 0,
    this.nod = 0,
    this.turn = 0,
    this.blink = 0,
    this.look = 0,
    this.asleep = false,
  });

  /// Walking stride (-1..1), arms reaching forward (0..1), sitting (0..1),
  /// shins hanging down (0..1) and a raised foot (0..1).
  final double swing, reach, sit, knee, foot;

  /// How much each arm joins in, and arms closing round someone (0..1).
  final double leftArm, rightArm, wrap;

  /// The head on its neck: tipped, nodded, turned (radians).
  final double roll, nod, turn;

  /// Closed eyes (0..1) and where they look (-1..1).
  final double blink, look;

  final AvatarConfig config;
  final V3 pos;

  /// Direction faced, radians: 0 looks toward +z, pi / 2 toward +x.
  final double facing;
  final double arms;
  final double jump;

  /// The body tipped sideways and forward about the feet, and bent forward at
  /// the waist (radians).
  final double tilt, lean, bend;
  final double mouth;
  final bool asleep;

  /// Model units are half a room unit, so a person is about 2.7 tall.
  static const scale = 0.5;

  /// This person's faces in the room, already in their pose.
  List<Poly> faces(V3 eye) {
    final cf = math.cos(facing), sf = math.sin(facing);
    final ct = math.cos(tilt), st = math.sin(tilt);
    final cl = math.cos(lean), sl = math.sin(lean);
    final lift = jump * 0.55 - sit * 1.55;
    return BlockyCharacterPainter(
      config: config,
      arms: arms,
      mouth: mouth,
      swing: swing,
      armsForward: reach,
      leftArm: leftArm,
      rightArm: rightArm,
      bend: bend,
      wrap: wrap,
      sit: sit,
      knee: knee,
      footPop: foot,
      roll: roll,
      nod: nod,
      turn: turn,
      blink: asleep ? 1 : blink,
      look: look,
    ).faces(
      eye: eye,
      place: (p) {
        final x = p.x * ct - p.y * st, y0 = p.x * st + p.y * ct;
        final y = y0 * cl - p.z * sl, z = y0 * sl + p.z * cl;
        return V3(
          pos.x + (x * cf + z * sf) * scale,
          pos.y + (y + lift) * scale,
          pos.z + (-x * sf + z * cf) * scale,
        );
      },
    );
  }
}

/// A little floating symbol: a heart, a star or a note.
class Particle {
  const Particle(this.kind, this.pos, this.life);
  final String kind;
  final V3 pos;

  /// 0 (just born) to 1 (gone).
  final double life;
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
    origin.y + local.y,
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

/// One wall: which way it faces, and which way runs along it.
class _Wall {
  const _Wall(this.normal, this.along);
  final V3 normal, along;

  V3 at(double u, double y, [double out = 0]) =>
      normal * (out - roomHalf) + along * u + V3(0, y, 0);

  /// 0 when the camera is behind this wall, 1 well in front of it. In between
  /// the wall fades, so turning the room never makes one pop in or out.
  double seen(V3 eye) {
    final k = ((normal.dot(eye) + roomHalf) / 2.2).clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }
}

const _walls = [
  _Wall(V3(0, 0, 1), V3(1, 0, 0)),
  _Wall(V3(1, 0, 0), V3(0, 0, -1)),
  _Wall(V3(0, 0, -1), V3(-1, 0, 0)),
  _Wall(V3(-1, 0, 0), V3(0, 0, 1)),
];

/// The room's colours for the current theme.
class _Decor {
  _Decor(Color accent, this.dark)
    : paper = Color.lerp(
        dark ? const Color(0xFF39405C) : const Color(0xFFF3E3D3),
        accent,
        dark ? 0.05 : 0.07,
      )!,
      panel = dark ? const Color(0xFF4B5070) : const Color(0xFFFBF5EC),
      trim = dark ? const Color(0xFF666B8E) : const Color(0xFFFFFFFF),
      woods = dark
          ? const [Color(0xFF7A5238), Color(0xFF714A32), Color(0xFF835A3E)]
          : const [Color(0xFFD7A777), Color(0xFFCD9A69), Color(0xFFDFB286)];

  final bool dark;
  final Color paper, panel, trim;
  final List<Color> woods;
}

/// One piece of furniture on its own, for the shop.
class FurniturePainter extends CustomPainter {
  const FurniturePainter(this.model);

  final Furniture model;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    var low = 9.0, high = 0.0, wide = 0.0;
    for (final b in model.boxes) {
      low = math.min(low, b.y0);
      high = math.max(high, b.y1);
      wide = math.max(wide, math.max(b.x1, -b.x0));
      wide = math.max(wide, math.max(b.z1, -b.z0));
    }
    final span = math.max(high - low, wide * 2 * size.height / size.width);
    final cam = RoomCamera(
      yaw: 0.6,
      pitch: 0.38,
      dist: span * 1.75 + 1.2,
      target: V3(0, (low + high) / 2, 0),
    ).at(size);
    final batch = SolidBatch(cam, light: _light, groundShade: 0);
    final faces = <Poly>[];
    for (final b in model.boxes) {
      addBox(
        faces,
        V3(b.x0, b.y0, b.z0),
        V3(b.x1, b.y1, b.z1),
        b.color,
        finish: b.glow ? Finish.glow : Finish.lit,
      );
    }
    SolidTree.visit(SolidTree.build(faces), cam.eye, batch.add);
    batch.flush(canvas);
  }

  @override
  bool shouldRepaint(FurniturePainter old) => !identical(old.model, model);
}

/// Draws the whole room: floor, walls, furniture, characters and floating
/// hearts, all in real 3D with perspective and a light from the top left.
///
/// Furniture and people share one [SolidTree], so what is in front is always
/// drawn in front, however they turn, sit or hold each other.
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
    this.grid = false,
    this.goal,
  }) : super(repaint: clock);

  /// Draw only the characters and floating symbols, on a clear background.
  final bool bare;

  /// Show where furniture can go.
  final bool grid;

  /// The spot someone is walking to.
  final V3? goal;

  final RoomCamera camera;
  final List<SceneItem> items;
  final List<Actor> actors;
  final Color accent;
  final bool dark;
  final String? selectedId;
  final List<Particle> particles;
  final Listenable? clock;

  /// Seconds since the room opened, for flickering light and the rings.
  final double time;

  // The shell (floor and walls) and the furniture only change when the camera
  // or the layout does, so the last ones are kept between frames.
  static final _shells = <Object, ui.Picture>{};
  static final _trees = <Object, SolidTree?>{};

  static T _keep<T>(
    Map<Object, T> cache,
    int limit,
    Object key,
    T Function() make, [
    void Function(T)? drop,
  ]) {
    if (cache.containsKey(key)) {
      final hit = cache.remove(key) as T;
      cache[key] = hit;
      return hit;
    }
    final made = make();
    cache[key] = made;
    while (cache.length > limit) {
      final old = cache.remove(cache.keys.first) as T;
      drop?.call(old);
    }
    return made;
  }

  static Color _tone(Color c, double k) => Color.fromARGB(
    255,
    (c.r * 255 * k).clamp(0, 255).round(),
    (c.g * 255 * k).clamp(0, 255).round(),
    (c.b * 255 * k).clamp(0, 255).round(),
  );

  static List<Poly> _furnitureFaces(SceneItem item) {
    final place = placeOf(item.placed, item.model);
    final out = <Poly>[];
    for (final b in item.model.boxes) {
      addBox(
        out,
        V3(b.x0, b.y0, b.z0),
        V3(b.x1, b.y1, b.z1),
        b.color,
        finish: b.glow ? Finish.glow : Finish.lit,
        place: (p) => _toWorld(p, place.pos, place.angle),
        bottom: item.model.wall,
      );
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cam = camera.at(size);
    final batch = SolidBatch(
      cam,
      light: _light,
      ambient: dark ? 0.62 : 0.72,
      diffuse: dark ? 0.34 : 0.32,
      groundShade: 0.14,
      groundHeight: 1.4,
    );

    if (bare) {
      _people(batch, cam, null, const []);
      batch.flush(canvas);
      _symbols(canvas, cam);
      return;
    }

    final shellKey = (
      camera.yaw,
      camera.pitch,
      camera.dist,
      camera.target.x,
      camera.target.z,
      size,
      accent,
      dark,
      grid,
    );
    canvas.drawPicture(
      _keep(_shells, 2, shellKey, () {
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        _shell(c, size, cam);
        return rec.endRecording();
      }, (p) => p.dispose()),
    );

    // Rugs lie flat, then shadows and pools of light fall over them.
    final standing = <SceneItem>[];
    SceneItem? held;
    for (final i in items) {
      if (i.model.flat) {
        for (final q in _furnitureFaces(i)) {
          if (q.facing(cam.eye)) batch.add(q);
        }
      } else if (i.placed.id == selectedId) {
        held = i;
      } else {
        standing.add(i);
      }
    }
    for (final i in [...standing, ?held]) {
      if (!i.model.wall) _shadowOf(batch, i);
    }
    for (final a in actors) {
      final k = (1 - 0.5 * a.jump).clamp(0.3, 1.0);
      if (a.pos.y > 0.2) continue;
      batch.spot(
        V3(a.pos.x, 0.1, a.pos.z),
        0.85 * k,
        0.62 * k,
        Colors.black.withValues(alpha: (dark ? 0.42 : 0.24) * k),
      );
    }

    final chosen = held;
    if (chosen != null) {
      final p = placeOf(chosen.placed, chosen.model).pos;
      _ring(batch, p, chosen.model.radius + 0.25, 0.09, 0.95);
    }
    final to = goal;
    if (to != null) {
      final beat = (time * 1.4) % 1.0;
      _ring(batch, to, 0.16 + 0.3 * beat, 0.06, 1 - beat);
      batch.spot(V3(to.x, 0.11, to.z), 0.12, 0.12, accent, core: 0.9);
    }

    // The still furniture is one tree; whatever moves is threaded through it.
    var mask = 0;
    for (var i = 0; i < 4; i++) {
      if (_walls[i].seen(cam.eye) > 0.5) mask |= 1 << i;
    }
    bool hidden(SceneItem i) {
      if (!i.model.wall) return false;
      final p = placeOf(i.placed, i.model);
      final n = V3(math.sin(p.angle), 0, math.cos(p.angle));
      final w = _walls.indexWhere((w) => (w.normal - n).length < 0.1);
      return mask & (1 << w) == 0;
    }

    final key = [
      mask,
      for (final i in standing)
        '${i.placed.id},${i.placed.x},${i.placed.y},${i.placed.r}',
    ].join(';');
    final tree = _keep(
      _trees,
      4,
      key,
      () => SolidTree.build([
        for (final i in standing)
          if (!hidden(i)) ..._furnitureFaces(i),
      ]),
    );
    _people(batch, cam, tree, [
      if (held != null && !hidden(held)) ..._furnitureFaces(held),
    ]);
    batch.flush(canvas);

    _glow(canvas, cam);
    _asleep(canvas, cam);
    _symbols(canvas, cam);

    // Darker toward the edges, so the eye rests on the two of you.
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [
            const Color(0x00140A1E),
            Color.fromRGBO(20, 10, 30, dark ? 0.5 : 0.2),
          ],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  void _people(
    SolidBatch batch,
    SolidCamera cam,
    SolidTree? tree,
    List<Poly> held,
  ) {
    SolidTree.visit(tree, cam.eye, batch.add, [
      for (final q in held)
        if (q.facing(cam.eye)) q,
      for (final a in actors) ...a.faces(cam.eye),
    ]);
  }

  /// A soft shadow where a piece meets the floor.
  void _shadowOf(SolidBatch batch, SceneItem item) {
    var x0 = 9.0, x1 = -9.0, z0 = 9.0, z1 = -9.0;
    for (final b in item.model.boxes) {
      if (b.y0 > 0.5) continue;
      x0 = math.min(x0, b.x0);
      x1 = math.max(x1, b.x1);
      z0 = math.min(z0, b.z0);
      z1 = math.max(z1, b.z1);
    }
    if (x1 < x0) return;
    final place = placeOf(item.placed, item.model);
    final ink = Colors.black.withValues(alpha: dark ? 0.4 : 0.22).toARGB32();
    const clear = 0x00000000;
    V3 at(double x, double z) =>
        _toWorld(V3(x, 0.1, z), place.pos, place.angle);
    const s = 0.42;
    final xs = [x0 - s, x0 + .04, x1 - .04, x1 + s];
    final zs = [z0 - s, z0 + .04, z1 - .04, z1 + s];
    int c(int i, int j) =>
        (i == 1 || i == 2) && (j == 1 || j == 2) ? ink : clear;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        // Corners split along the diagonal that keeps them round.
        final pts = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)];
        final start = math.max(0, pts.indexWhere((p) => c(p.$1, p.$2) != 0));
        final o = [for (var k = 0; k < 4; k++) pts[(start + k) % 4]];
        batch.patch(
          [for (final p in o) at(xs[p.$1], zs[p.$2])],
          [for (final p in o) c(p.$1, p.$2)],
        );
      }
    }
  }

  void _ring(SolidBatch batch, V3 c, double r, double w, double alpha) {
    final col = accent.withValues(alpha: alpha.clamp(0.0, 1.0)).toARGB32();
    V3 at(int i, double k) {
      final a = i / 36 * math.pi * 2;
      return V3(c.x + math.cos(a) * k, 0.11, c.z + math.sin(a) * k);
    }

    for (var i = 0; i < 36; i++) {
      batch.patch(
        [at(i, r), at(i, r + w), at(i + 1, r + w), at(i + 1, r)],
        [col, col, col, col],
      );
    }
  }

  /// Warm light around lamps, candles and the fire, breathing a little.
  void _glow(Canvas canvas, SolidCamera cam) {
    for (final i in items) {
      Box? lamp;
      for (final b in i.model.boxes) {
        if (b.glow) lamp ??= b;
      }
      if (lamp == null) continue;
      final place = placeOf(i.placed, i.model);
      if (i.model.wall) {
        final n = V3(math.sin(place.angle), 0, math.cos(place.angle));
        if (n.dot(cam.eye - place.pos) < 1) continue;
      }
      final p = _toWorld(
        V3(
          (lamp.x0 + lamp.x1) / 2,
          (lamp.y0 + lamp.y1) / 2,
          (lamp.z0 + lamp.z1) / 2,
        ),
        place.pos,
        place.angle,
      );
      final depth = cam.depthOf(p);
      if (depth < 1) continue;
      final flicker = 1 + 0.06 * math.sin(time * 5.1 + p.x * 3);
      final r = cam.focal / depth * 1.7 * flicker;
      final at = cam.project(p);
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: [
              lamp.color.withValues(alpha: dark ? 0.26 : 0.1),
              lamp.color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: at, radius: r)),
      );
    }
  }

  // ---- floor and walls ---------------------------------------------------

  /// How far floor and walls carry on past the room on its open sides, so the
  /// home fills the screen and no edge ever shows.
  static const _far = 30.0;

  void _shell(Canvas canvas, Size size, SolidCamera cam) {
    final decor = _Decor(accent, dark);
    final batch = SolidBatch(cam, light: _light);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _tone(decor.paper, 0.6),
    );
    final seen = [for (final w in _walls) w.seen(cam.eye)];
    _floor(batch, decor, seen);

    // Fading walls go over the ones behind them.
    final order = [0, 1, 2, 3]..sort((a, b) => seen[b].compareTo(seen[a]));
    for (final i in order) {
      if (seen[i] <= 0.01) continue;
      double end(int other) =>
          seen[i] >= 0.999 && seen[other] < 0.999 ? _far : roomHalf;
      _wall(
        batch,
        decor,
        _walls[i],
        // Along the wall, its start meets the next wall round and its end the
        // one before (see [_walls]).
        -end((i + 1) % 4),
        end((i + 3) % 4),
        seen[i],
      );
    }
    batch.flush(canvas);
  }

  /// How bright the floor is at a spot: a warm pool in the middle, dimmer far
  /// away and right against the walls.
  double _floorLight(double x, double z, List<double> seen) {
    final d = math.sqrt(x * x + z * z);
    var k = 1.07 - 0.012 * d * d / 4;
    if (d > 7) k -= (d - 7) * 0.03;
    void near(double gap, double wall) {
      if (gap < 1.1) k *= 1 - 0.2 * wall * (1 - math.max(0, gap) / 1.1);
    }

    near(z + roomHalf, seen[0]);
    near(x + roomHalf, seen[1]);
    near(roomHalf - z, seen[2]);
    near(roomHalf - x, seen[3]);
    return k.clamp(0.42, 1.1);
  }

  void _floor(SolidBatch batch, _Decor decor, List<double> seen) {
    double reach(int w) => seen[w] >= 0.999 ? roomHalf : _far;
    final x0 = -reach(1), x1 = reach(3), z0 = -reach(0), z1 = reach(2);
    const board = 0.5;
    var row = 0;
    for (var z = z0; z < z1 - 1e-6; z += board, row++) {
      // Boards start at staggered places, like a real floor.
      final n = (z / board).round();
      var x = x0;
      var col = 0;
      final shift = ((n * 7) % 5) * 0.62;
      while (x < x1 - 1e-6) {
        final next = math.min(x1, col == 0 ? x0 + 1.0 + shift : x + 3.1);
        final wood =
            decor.woods[(n * 5 + col * 3 + (n ~/ 3)) % 3 == 0
                ? 0
                : (n + col * 2) % 3];
        // Split long boards so the light falls smoothly along them.
        for (var a = x; a < next - 1e-6; a += 1.05) {
          final b = math.min(next, a + 1.05);
          int c(double u, double v) =>
              _tone(wood, _floorLight(u, v, seen)).toARGB32();
          batch.patch(
            [
              V3(a, 0, z),
              V3(b, 0, z),
              V3(b, 0, z + board),
              V3(a, 0, z + board),
            ],
            [c(a, z), c(b, z), c(b, z + board), c(a, z + board)],
          );
        }
        final gap = _tone(wood, 0.72 * _floorLight(next, z, seen)).toARGB32();
        final g = [gap, gap, gap, gap];
        batch.patch([
          V3(next - .02, 0, z),
          V3(next, 0, z),
          V3(next, 0, z + board),
          V3(next - .02, 0, z + board),
        ], g);
        batch.patch([
          V3(x, 0, z),
          V3(next, 0, z),
          V3(next, 0, z + .022),
          V3(x, 0, z + .022),
        ], g);
        x = next;
        col++;
      }
    }

    // Daylight (or moonlight) from the big windows, lying across the boards.
    final sun = (dark ? const Color(0xFFA9C2FF) : const Color(0xFFFFF3C9))
        .withValues(alpha: dark ? 0.1 : 0.3)
        .toARGB32();
    final fade = Color(sun).withValues(alpha: 0).toARGB32();
    for (final o in [-2.4, -0.2]) {
      batch.patch(
        [
          V3(o, 0.004, -1.7),
          V3(o + 1.7, 0.004, -1.7),
          V3(o + 3.1, 0.004, 2.2),
          V3(o + 1.4, 0.004, 2.2),
        ],
        [sun, sun, fade, fade],
      );
    }

    if (grid) {
      final line = accent.withValues(alpha: 0.35).toARGB32();
      final l = [line, line, line, line];
      for (var i = 0; i <= 8; i++) {
        final v = -3.55 + i * 7.1 / 8;
        batch.patch([
          V3(v - .012, .008, -3.55),
          V3(v + .012, .008, -3.55),
          V3(v + .012, .008, 3.55),
          V3(v - .012, .008, 3.55),
        ], l);
        batch.patch([
          V3(-3.55, .008, v - .012),
          V3(-3.55, .008, v + .012),
          V3(3.55, .008, v + .012),
          V3(3.55, .008, v - .012),
        ], l);
      }
    }
  }

  void _wall(
    SolidBatch batch,
    _Decor decor,
    _Wall w,
    double from,
    double to,
    double alpha,
  ) {
    // Side walls catch a little less light than the one facing the window.
    final side = 0.93 + 0.1 * w.normal.dot(_light.unit);
    double light(double u, double y) {
      var k = side;
      if (from == -roomHalf) k *= 1 - 0.16 * math.max(0, 1 - (u - from) / 1.3);
      if (to == roomHalf) k *= 1 - 0.16 * math.max(0, 1 - (to - u) / 1.3);
      k *= 1 - 0.1 * math.max(0, 1 - y / 0.9);
      if (y > 4) k *= math.max(0.5, 1 - (y - 4) * 0.07);
      final far = math.max(0, u.abs() - 6);
      return k * math.max(0.6, 1 - far * 0.03);
    }

    void area(
      double u0,
      double u1,
      double y0,
      double y1,
      Color c, [
      double o = 0,
    ]) {
      int at(double u, double y) =>
          _tone(c, light(u, y)).withValues(alpha: alpha).toARGB32();
      for (var u = u0; u < u1 - 1e-6;) {
        final v = math.min(u1, u + (u.abs() < 6 ? 1.0 : 3.0));
        batch.patch(
          [w.at(u, y0, o), w.at(v, y0, o), w.at(v, y1, o), w.at(u, y1, o)],
          [at(u, y0), at(v, y0), at(v, y1), at(u, y1)],
        );
        u = v;
      }
    }

    // Wallpaper with a quiet wide stripe, plain above the picture rail.
    area(from, to, 1.2, 2.6, decor.paper);
    area(from, to, 2.6, 4.0, decor.paper);
    final stripe = Color.lerp(decor.paper, decor.trim, dark ? 0.07 : 0.3)!;
    for (var u = (from / 0.8).ceil() * 0.8; u < to - 0.4; u += 0.8) {
      area(u + 0.05, u + 0.4, 1.2, 4.0, stripe);
    }
    area(from, to, 4.12, 6.5, Color.lerp(decor.paper, decor.trim, 0.25)!);
    area(from, to, 6.5, 16, Color.lerp(decor.paper, decor.trim, 0.25)!);
    area(from, to, 4.0, 4.12, decor.trim);

    // Wainscot: framed panels, a rail and a skirting board.
    area(from, to, 0.24, 1.1, decor.panel);
    final groove = _tone(decor.panel, 0.86), lip = _tone(decor.panel, 1.05);
    for (var u = (from / 1.0).ceil() * 1.0; u < to - 0.9; u += 1.0) {
      area(u + .12, u + .88, .36, .98, groove);
      area(u + .15, u + .88, .36, .95, lip);
      area(u + .15, u + .85, .39, .95, _tone(decor.panel, 0.98));
    }
    area(from, to, 1.1, 1.2, decor.trim);
    area(from, to, 1.075, 1.1, _tone(decor.panel, 0.8));
    area(from, to, 0, 0.24, decor.trim);
    area(from, to, 0.225, 0.24, _tone(decor.trim, 0.82));

    // A tall curtained window on the stretch beyond the room.
    void window(double u0) {
      final u1 = u0 + 2.6;
      area(u0 - .12, u1 + .12, 1.2, 3.85, decor.trim);
      final top = dark ? const Color(0xFF16204A) : const Color(0xFF9ED7F7);
      final low = dark ? const Color(0xFF4A3F78) : const Color(0xFFFFF1DC);
      batch.patch(
        [w.at(u0, 1.32), w.at(u1, 1.32), w.at(u1, 3.72), w.at(u0, 3.72)],
        [
          low.withValues(alpha: alpha).toARGB32(),
          low.withValues(alpha: alpha).toARGB32(),
          top.withValues(alpha: alpha).toARGB32(),
          top.withValues(alpha: alpha).toARGB32(),
        ],
      );
      area((u0 + u1) / 2 - .05, (u0 + u1) / 2 + .05, 1.32, 3.72, decor.trim);
      area(u0, u1, 2.75, 2.84, decor.trim);
      final cloth = Color.lerp(accent, decor.panel, dark ? 0.35 : 0.6)!;
      for (final s in [u0 - .45, u1 - .3]) {
        for (var i = 0; i < 5; i++) {
          area(
            s + i * .15,
            s + i * .15 + .15,
            .3,
            3.95,
            _tone(cloth, i.isEven ? 0.92 : 0.8),
            .05,
          );
        }
      }
      area(u0 - .6, u1 + .6, 3.93, 4.0, const Color(0xFF8A5A34), .06);
    }

    if (to > 9) window(5.2);
    if (from < -9) window(-7.8);
  }

  // ---- floating things ---------------------------------------------------

  void _asleep(Canvas canvas, SolidCamera cam) {
    for (final a in actors) {
      if (!a.asleep) continue;
      for (var i = 0; i < 3; i++) {
        final life = (time * 0.35 + i / 3) % 1.0;
        final p = a.pos + V3(0.35 + life * 0.35, 2.6 + life * 0.9, 0);
        final size = cam.focal / math.max(1, cam.depthOf(p)) * 0.24;
        final tp = TextPainter(
          text: TextSpan(
            text: 'z',
            style: TextStyle(
              fontFamily: 'Bricolage',
              color: (dark ? Colors.white : const Color(0xFF4A3B63)).withValues(
                alpha: math.sin(life * math.pi) * 0.9,
              ),
              fontWeight: FontWeight.w800,
              fontSize: size * (0.8 + life * 0.6),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, cam.project(p) - Offset(tp.width / 2, tp.height));
      }
    }
  }

  void _symbols(Canvas canvas, SolidCamera cam) {
    for (final p in particles) {
      final sway = math.sin(p.life * 5 + p.pos.x * 7) * 0.12;
      final at = p.pos + V3(sway, p.life * 1.3, 0);
      final k = cam.focal / math.max(0.2, cam.depthOf(at));
      // Pops up quickly, floats, then fades.
      final grow = Curves.easeOutBack.transform((p.life * 5).clamp(0.0, 1.0));
      final alpha = (1 - math.max(0, p.life - 0.45) / 0.55).clamp(0.0, 1.0);
      final r = k * 0.17 * grow;
      if (r <= 0) continue;
      canvas.save();
      final c = cam.project(at);
      canvas.translate(c.dx, c.dy);
      canvas.rotate(sway * 1.6);
      switch (p.kind) {
        case 'star':
          final path = Path();
          for (var i = 0; i < 10; i++) {
            final rad = i.isEven ? r * 1.1 : r * 0.5;
            final a = -math.pi / 2 + i * math.pi / 5;
            final pt = Offset(math.cos(a) * rad, math.sin(a) * rad);
            i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
          }
          canvas.drawPath(
            path..close(),
            Paint()..color = const Color(0xFFFFC857).withValues(alpha: alpha),
          );
        case 'note':
          final paint = Paint()
            ..color = const Color(0xFF6CCBFF).withValues(alpha: alpha);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: r * 1.3, height: r),
            paint,
          );
          canvas.drawRect(
            Rect.fromLTWH(r * 0.45, -r * 1.8, r * 0.2, r * 1.8),
            paint,
          );
          canvas.drawRect(
            Rect.fromLTWH(r * 0.45, -r * 1.8, r * 0.7, r * 0.3),
            paint,
          );
        default:
          final path = Path()
            ..moveTo(0, r * 0.9)
            ..cubicTo(-r * 1.7, -r * 0.1, -r * 0.9, -r * 1.3, 0, -r * 0.35)
            ..cubicTo(r * 0.9, -r * 1.3, r * 1.7, -r * 0.1, 0, r * 0.9)
            ..close();
          canvas.drawPath(
            path,
            Paint()..color = const Color(0xFFFF5C84).withValues(alpha: alpha),
          );
          canvas.drawCircle(
            Offset(-r * 0.42, -r * 0.42),
            r * 0.15,
            Paint()..color = Colors.white.withValues(alpha: alpha * 0.7),
          );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(RoomPainter old) => true;
}
