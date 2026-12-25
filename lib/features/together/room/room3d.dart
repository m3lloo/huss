import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/mood.dart';
import '../../../domain/models/avatar_config.dart';
import '../world/decor.dart' show decorModels;
import '../world/fair.dart';
import '../world/new_year_models.dart' show newYearModel;
import '../world/props.dart' show worldModels;
import 'furniture_extra.dart';

export '../../../core/graphics/solid.dart' show V3;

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

/// A block that is not one: round, bent, or cut to a shape. Its sides are the
/// room it takes.
class Shaped extends Box {
  const Shaped(
    super.x0,
    super.x1,
    super.y0,
    super.y1,
    super.z0,
    super.z1,
    super.color,
    this.faces, {
    this.halves,
  });

  final List<Poly> Function(V3 Function(V3) put) faces;

  /// The same, cut in two.
  final (Box, Box) Function()? halves;
}

/// The faces of [b], every corner passed through [place].
void addBlock(
  List<Poly> out,
  Box b, {
  V3 Function(V3)? place,
  bool bottom = true,
}) {
  if (b is Shaped) {
    out.addAll(b.faces(place ?? (p) => p));
    return;
  }
  addBox(
    out,
    V3(b.x0, b.y0, b.z0),
    V3(b.x1, b.y1, b.z1),
    b.color,
    finish: b.glow ? Finish.glow : Finish.lit,
    place: place,
    bottom: bottom,
  );
}

/// Block letters on the front of something, [size] tall, centred on [x].
class Sign {
  const Sign(this.text, this.x, this.y, this.z, this.size, this.color);
  final String text;
  final double x, y, z, size;
  final Color color;
}

/// What one piece of furniture is made of.
class Furniture {
  const Furniture(
    this.boxes, {
    this.signs = const [],
    this.wall = false,
    this.flat = false,
    this.radius = 0.8,
    this.height = 1.5,
    this.shape,
    this.loose = false,
  });

  /// Other things move between its parts.
  final bool loose;

  /// More of it than boxes can show, moved by `place`. Nobody bumps into that.
  final List<Poly> Function(V3 Function(V3) place)? shape;

  final List<Box> boxes;
  final List<Sign> signs;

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
    _furniture[id] ??
    extraFurniture[id] ??
    fairModels[id] ??
    worldModels[id] ??
    decorModels[id] ??
    newYearModel(id) ??
    _furniture['plant']!;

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
      Box(-1.45, 1.45, .12, .45, -.6, .6, _c(0xE0608F)),
      Box(-1.45, 1.45, .45, 1.35, -.6, -.3, _c(0xE0608F)),
      Box(-1.45, -1.26, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(1.26, 1.45, .45, .95, -.3, .6, _c(0xC94B7B)),
      Box(-1.26, -.02, .45, .72, -.3, .6, _c(0xFF86AE)),
      Box(.02, 1.26, .45, .72, -.3, .6, _c(0xFF86AE)),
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
  // Room for two with their arms at their sides, and for the tallest hat.
  'bed': Furniture(
    [
      Box(-2.15, 2.15, 0, .45, -1.78, 1.66, _c(0x8B5E3C)),
      Box(-2.1, 2.1, .45, .75, -1.74, 1.62, _c(0xFFFFFF)),
      Box(-2.1, 2.1, .75, .85, .2, 1.62, _c(0x5CE8C0)),
      Box(-2.1, 2.1, .85, .9, .2, .34, _c(0xBFF7E5)),
      Box(-1.85, -.2, .75, .95, -1.6, -.62, _c(0xFFF3F6)),
      Box(.2, 1.85, .75, .95, -1.6, -.62, _c(0xFFF3F6)),
      Box(-2.15, 2.15, .45, 1.6, -1.88, -1.78, _c(0x6B4529)),
      Box(-2.15, 2.15, .45, .8, 1.66, 1.76, _c(0x6B4529)),
    ],
    radius: 2.2,
    height: 1.6,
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

// --- people -----------------------------------------------------------------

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
    this.tuckLeft = 0,
    this.tuckRight = 0,
    this.holdLeft = 0,
    this.holdRight = 0,
    this.handLeft,
    this.handRight,
    this.grip = 0,
    this.spread = 0,
    this.sit = 0,
    this.knee = 0,
    this.foot = 0,
    this.roll = 0,
    this.nod = 0,
    this.turn = 0,
    this.blink = 0,
    this.look = 0,
    this.asleep = false,
    this.mood,
    this.clock = 0,
    this.busy = 0,
    this.stage,
    this.size = 1,
  });

  /// 1 for a grown-up; a child is smaller.
  final double size;

  /// What they are on moves them: from upright at the origin to where they
  /// really are, even upside down.
  final V3 Function(V3)? stage;

  /// What the face shows instead of the one it was given, and the time that
  /// moves its tears.
  final Mood? mood;
  final double clock;

  /// How much the hands are taken (0..1), so no feeling moves them.
  final double busy;

  /// Walking stride (-1..1), arms reaching forward (0..1), sitting (0..1),
  /// shins hanging down (0..1) and a raised foot (0..1).
  final double swing, reach, sit, knee, foot;

  /// How much each arm joins in, and arms closing round someone (0..1).
  final double leftArm, rightArm, wrap;

  /// Each arm folded in front, to make room for somebody beside it (0..1).
  final double tuckLeft, tuckRight;

  /// Each hand holding something: 1 before the chest, 2 at the mouth.
  final double holdLeft, holdRight;

  /// Where each palm goes, as seen from this person: to the side, up from the
  /// feet and forward, in room units. [grip] is how far it is on its way.
  final V3? handLeft, handRight;
  final double grip;

  /// How far the legs are apart (radians).
  final double spread;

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

  /// The same person, but for what is given.
  Actor copyWith({
    AvatarConfig? config,
    V3? pos,
    double? facing,
    double? arms,
    double? jump,
    double? tilt,
    double? lean,
    double? bend,
    double? mouth,
    double? swing,
    double? reach,
    double? leftArm,
    double? rightArm,
    double? wrap,
    double? tuckLeft,
    double? tuckRight,
    double? holdLeft,
    double? holdRight,
    V3? handLeft,
    V3? handRight,
    double? grip,
    double? spread,
    double? sit,
    double? knee,
    double? foot,
    double? roll,
    double? nod,
    double? turn,
    double? blink,
    double? look,
    bool? asleep,
    Mood? mood,
    double? clock,
    double? busy,
    V3 Function(V3)? stage,
    double? size,
  }) => Actor(
    config: config ?? this.config,
    pos: pos ?? this.pos,
    facing: facing ?? this.facing,
    arms: arms ?? this.arms,
    jump: jump ?? this.jump,
    tilt: tilt ?? this.tilt,
    lean: lean ?? this.lean,
    bend: bend ?? this.bend,
    mouth: mouth ?? this.mouth,
    swing: swing ?? this.swing,
    reach: reach ?? this.reach,
    leftArm: leftArm ?? this.leftArm,
    rightArm: rightArm ?? this.rightArm,
    wrap: wrap ?? this.wrap,
    tuckLeft: tuckLeft ?? this.tuckLeft,
    tuckRight: tuckRight ?? this.tuckRight,
    holdLeft: holdLeft ?? this.holdLeft,
    holdRight: holdRight ?? this.holdRight,
    handLeft: handLeft ?? this.handLeft,
    handRight: handRight ?? this.handRight,
    grip: grip ?? this.grip,
    spread: spread ?? this.spread,
    sit: sit ?? this.sit,
    knee: knee ?? this.knee,
    foot: foot ?? this.foot,
    roll: roll ?? this.roll,
    nod: nod ?? this.nod,
    turn: turn ?? this.turn,
    blink: blink ?? this.blink,
    look: look ?? this.look,
    asleep: asleep ?? this.asleep,
    mood: mood ?? this.mood,
    clock: clock ?? this.clock,
    busy: busy ?? this.busy,
    stage: stage ?? this.stage,
    size: size ?? this.size,
  );

  /// Where a point of the figure is in the room.
  V3 Function(V3) get place {
    final cf = math.cos(facing), sf = math.sin(facing);
    final ct = math.cos(tilt), st = math.sin(tilt);
    final cl = math.cos(lean), sl = math.sin(lean);
    final lift = jump * 0.55 - sit * 1.55;
    final on = stage, scale = Actor.scale * size;
    return (p) {
      final x = p.x * ct - p.y * st, y0 = p.x * st + p.y * ct;
      final y = y0 * cl - p.z * sl, z = y0 * sl + p.z * cl;
      if (on != null) return on(V3(x * scale, (y + lift) * scale, z * scale));
      return V3(
        pos.x + (x * cf + z * sf) * scale,
        pos.y + (y + lift) * scale,
        pos.z + (-x * sf + z * cf) * scale,
      );
    };
  }

  BlockyCharacterPainter get _figure => BlockyCharacterPainter(
    config: config,
    arms: arms,
    mouth: mouth,
    swing: swing,
    armsForward: reach,
    leftArm: leftArm,
    rightArm: rightArm,
    bend: bend,
    wrap: wrap,
    tuckLeft: tuckLeft,
    tuckRight: tuckRight,
    holdLeft: holdLeft,
    holdRight: holdRight,
    handLeft: handLeft == null ? null : handLeft! * (1 / Actor.scale),
    handRight: handRight == null ? null : handRight! * (1 / Actor.scale),
    grip: grip,
    spread: spread,
    sit: sit,
    knee: knee,
    footPop: foot,
    roll: roll,
    nod: nod,
    turn: turn,
    blink: asleep ? 1 : blink,
    look: look,
    mood: mood,
    clock: clock,
  );

  /// As close as two people sit or stand side by side, from the middle of one
  /// to the middle of the other: with their shoulders against each other.
  static const beside = 2 * BlockyCharacterPainter.narrow * scale;

  /// How far [c] folds in the arm next to somebody who is [away] to that side:
  /// just as much as there is room for. [raised] is how much more an arm takes
  /// that goes up.
  static double fold(
    AvatarConfig c,
    double away, {
    double size = 1,
    double raised = 0,
  }) {
    final out = BlockyCharacterPainter.breadth(c) * scale * size + raised;
    final least = beside / 2 * size;
    return out <= least
        ? 0
        : ((out + .01 - away / 2) / (out - least)).clamp(0.0, 1.0);
  }

  /// The palm of a hand, in the room.
  V3 palm({required bool left}) => place(_figure.palm(left: left));

  /// The blocks this person is made of, where they are in the room.
  List<({String limb, double side, List<V3> at})> get blocks =>
      _figure.blocks(place: place);

  /// This person's faces in the room, already in their pose.
  List<Poly> faces(V3? eye) => _figure.faces(eye: eye, place: place);
}

/// A little floating symbol: a heart, a star or a note.
class Particle {
  const Particle(this.kind, this.pos, this.life);
  final String kind;
  final V3 pos;

  /// 0 (just born) to 1 (gone).
  final double life;
}

/// Where the light comes from, everywhere.
const sunlight = V3(-0.45, 0.8, 0.5);

/// One piece of furniture on its own, for the shop.
class FurniturePainter extends CustomPainter {
  const FurniturePainter(this.model, {this.near = false, this.tree});

  final Furniture model;

  /// From close by, so that it fills the picture: for food.
  final bool near;

  /// The order of its faces, if somebody knows it already.
  final SolidTree Function()? tree;

  /// The same for everything else, worked out once.
  static final _trees = Expando<SolidTree>();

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
      dist: near ? span * 1.3 + .34 : span * 1.75 + 1.2,
      target: V3(0, (low + high) / 2, 0),
    ).at(size);
    final batch = SolidBatch(cam, light: sunlight, groundShade: 0);
    var tree = this.tree?.call() ?? _trees[model];
    if (tree == null) {
      final faces = <Poly>[];
      for (final b in model.boxes) {
        addBlock(faces, b);
      }
      _trees[model] = tree = SolidTree.build(faces);
    }
    SolidTree.visit(tree, cam.eye, batch.add);
    batch.flush(canvas);
  }

  @override
  bool shouldRepaint(FurniturePainter old) => !identical(old.model, model);
}

/// Draws people and floating hearts on a clear background, in the same 3D as
/// the world.
class StagePainter extends CustomPainter {
  StagePainter({
    required this.camera,
    required this.actors,
    this.particles = const [],
    this.dark = false,
    super.repaint,
  });

  final RoomCamera camera;
  final List<Actor> actors;
  final List<Particle> particles;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cam = camera.at(size);
    final batch = SolidBatch(
      cam,
      light: sunlight,
      ambient: dark ? 0.62 : 0.72,
      diffuse: dark ? 0.34 : 0.32,
      groundShade: 0.14,
      groundHeight: 1.4,
    );
    SolidTree.visit(null, cam.eye, batch.add, [
      for (final a in actors) ...a.faces(cam.eye),
    ]);
    batch.flush(canvas);
    paintParticles(canvas, cam, particles);
  }

  @override
  bool shouldRepaint(StagePainter old) => true;
}

/// Little z's rising from whoever is asleep.
void paintSleep(
  Canvas canvas,
  SolidCamera cam,
  List<Actor> actors, {
  required double time,
  required bool dark,
}) {
  for (final a in actors) {
    if (!a.asleep) continue;
    for (var i = 0; i < 3; i++) {
      final life = (time * 0.35 + i / 3) % 1.0;
      final flat = a.lean < -1;
      final p =
          a.pos +
          (flat
              ? V3(
                  -math.sin(a.facing) * 2.2 + life * 0.4,
                  0.5 + life * 1.1,
                  -math.cos(a.facing) * 2.2,
                )
              : V3(0.35 + life * 0.35, 2.6 + life * 0.9, 0));
      final size = cam.focal / math.max(1, cam.depthOf(p)) * 0.34;
      final tp = TextPainter(
        text: TextSpan(
          text: i == 0 ? 'Z' : 'z',
          style: TextStyle(
            fontFamily: 'Bricolage',
            // White with an edge: it shows on any wall.
            color: Colors.white.withValues(
              alpha: math.sin(life * math.pi) * 0.95,
            ),
            shadows: [
              Shadow(
                color: const Color(0xFF4A3B63)
                    .withValues(alpha: math.sin(life * math.pi)),
                blurRadius: size * .12,
              ),
            ],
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

/// Hearts, stars and notes in the air.
void paintParticles(Canvas canvas, SolidCamera cam, List<Particle> particles) {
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
