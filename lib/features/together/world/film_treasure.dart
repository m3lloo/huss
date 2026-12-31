part of 'films.dart';

// --- The Treasure That Was Never Lost ----------------------------------------------
//
// An adventure with soup. The clues are planted early: the old man in the hat
// eats at this restaurant every evening, and he says every riddle under his
// breath before anybody reads it.

/// Who drew the map: a hat, a moustache and a scarf.
const _treasureMarrow = AvatarConfig(
  skin: 3,
  hair: 17,
  hairColor: 5,
  shirt: 16,
  pants: 2,
  top: 2,
  extras: (1 << 30) | (1 << 18) | (1 << 19),
);

const _treCap = 'Captain Marrow';

// --- the light ------------------------------------------------------------------------

const _treRestLight = _Light(
  0x8A4B3A,
  0xC9906A,
  0x8E6242,
  0x84593B,
  wall: 'treasure_restwall',
);

/// The same place long ago, by candlelight.
const _treOnceLight = _Light(
  0x5A3A30,
  0x8A6248,
  0x6E4C34,
  0x65462F,
  wall: 'treasure_restwall',
  dark: true,
);
const _treJungleLight = _Light(0x6FBBD6, 0xCFEBC4, 0x4C8A48, 0x457F42);
const _treRiverLight = _Light(0x78C4EA, 0xD9F1DA, 0x6E9A4A, 0x659043);
const _treGorgeLight = _Light(0x5FA8E0, 0xF6DCB4, 0x86944E, 0x86944E);
const _treRuinLight = _Light(0xE89B6A, 0xF8D9A0, 0x6F8A48, 0x678042);
const _treHallLight = _Light(
  0x1C222A,
  0x3A4048,
  0x6C685C,
  0x625F54,
  wall: 'treasure_templewall',
  dark: true,
);
const _treGoldLight = _Light(
  0x3A2A14,
  0x8A6424,
  0x7A6A48,
  0x6F6042,
  wall: 'treasure_goldwall',
  dark: true,
);
const _treDeepLight = _Light(
  0x121A30,
  0x2C3A5A,
  0x5C6068,
  0x54585F,
  wall: 'treasure_deepwall',
  dark: true,
);

// --- things that move or are held ----------------------------------------------------

/// The back of the menu with the map on it, its middle of the lower edge at
/// ([x], [y], [z]). Flat on a table when [flat], else upright and turned by
/// [face]. [stain] is the tea, [shown] how much of the drawing is out.
Body _treSheet(
  double x,
  double y,
  double z, {
  bool flat = false,
  double face = 0,
  double stain = 1,
  double shown = 1,
  bool lines = false,
  double k = 1,
}) {
  final polys = <Poly>[];
  final c = math.cos(face) * k, s = math.sin(face) * k;
  V3 put(V3 p) {
    // Lying down, up the sheet is away from us.
    final q = flat ? V3(p.x, p.z, .42 - p.y) : p;
    return V3(x + q.x * c + q.z * s, y + q.y * k, z - q.x * s + q.z * c);
  }

  void box(double x0, double y0, double w, double h, int col, [int up = 0]) =>
      addBox(
        polys,
        V3(x0, y0, up * .012),
        V3(x0 + w, y0 + h, up * .012 + .014),
        Color(0xFF000000 | col),
        finish: Finish.flat,
        place: put,
      );
  box(-.7, 0, 1.4, .88, 0xF4E6C2);
  // The tea.
  if (stain > 0) {
    box(-.55 * stain, .12, 1.0 * stain, .62 * stain, 0xD9B578, 1);
  }
  // Its front, with what there is to eat.
  if (lines) {
    for (var i = 0; i < 5; i++) {
      box(-.55, .1 + i * .15, i == 4 ? .5 : .7, .05, 0x8A4B3A, 1);
      if (i < 4) box(.35, .1 + i * .15, .18, .05, 0xC9A23E, 1);
    }
  }
  final marks = <(double, double, double, double, int)>[
    (-.6, .62, .22, .08, 0x3F8A4C),
    (-.55, .7, .1, .1, 0x3F8A4C),
    (-.15, .03, .12, .3, 0x3E8FD0),
    (-.09, .3, .12, .28, 0x3E8FD0),
    (-.15, .55, .12, .3, 0x3E8FD0),
    (-.56, .14, .12, .07, 0xB3262E),
    (-.38, .24, .12, .07, 0xB3262E),
    (-.2, .36, .22, .07, 0x6B4A33),
    (.1, .42, .12, .07, 0xB3262E),
    (.24, .52, .12, .07, 0xB3262E),
    (.36, .66, .26, .07, 0xB3262E),
    (.455, .565, .07, .26, 0xB3262E),
    (.3, .12, .3, .1, 0x8D7A6A),
    (.36, .22, .18, .1, 0x8D7A6A),
  ];
  final n = (shown * marks.length).round();
  for (final (mx, my, w, h, col) in marks.take(n)) {
    box(mx, my, w, h, col, 2);
  }
  return Body(polys);
}

/// [p] holding the map up.
(Actor, Body) _treMapHeld(Actor p, {double take = 1, double up = .05}) =>
    _holdsUp(
      p,
      (at, face) => _treSheet(at.x, at.y - .2, at.z, face: face),
      up: up,
      take: take,
    );

/// A stone slab in a doorway at [x], [open] from 0 (shut) to 1.
Body _treSlab(double x, double open) {
  final polys = <Poly>[];
  final y = 2.7 * open;
  void box(double x0, double x1, double y0, double y1, double out, int c) {
    if (y + y0 >= 3.0) return;
    addBox(
      polys,
      V3(x + x0, y + y0, -3.34),
      V3(x + x1, math.min(3.0, y + y1), -3.24 + out),
      Color(0xFF000000 | c),
    );
  }

  box(-.95, .95, 0, 2.9, 0, 0x8C877A);
  for (final h in [.5, 1.4, 2.3]) {
    box(-.8, .8, h, h + .12, .04, 0x6F6B60);
  }
  box(-.18, .18, 1.6, 2.0, .06, 0xC9A23E);
  return Body(polys);
}

/// The lid of the chest, [open] from 0 to 1, hinged at its back.
Body _treLid(double open) {
  final polys = <Poly>[];
  final a = 1.9 * open, c = math.cos(a), s = math.sin(a);
  V3 put(V3 p) => V3(p.x, .72 + p.y * c + p.z * s, -2.05 + p.z * c - p.y * s);
  void box(double x0, double x1, double y0, double y1, int col) => addBox(
    polys,
    V3(x0, y0, 0),
    V3(x1, y1, .9),
    Color(0xFF000000 | col),
    place: put,
  );
  box(-.95, .95, 0, .22, 0x7A4A28);
  box(-.85, .85, .22, .34, 0x8A5630);
  for (final x in [-.7, .0, .7]) {
    box(x - .08, x + .08, .02, .37, 0xC9A23E);
  }
  return Body(polys);
}

/// The spoon or the little shovel, its middle at [at], upright or [lay]ing down
/// to one side.
Body _treTool(V3 at, double lay, {bool spoon = false}) {
  final polys = <Poly>[];
  final c = math.cos(lay * 1.5), s = math.sin(lay * 1.5);
  void box(double w, double y0, double y1, int col) => addBox(
    polys,
    V3(-w, y0, -.05),
    V3(w, y1, .05),
    Color(0xFF000000 | col),
    // Lying down it shows us its flat side.
    place: (p) {
      final z = p.z * c.abs() + p.x * s.abs();
      final x = p.x * c.abs() - p.z * s.abs();
      return V3(
        at.x + x * c + p.y * s,
        at.y + p.y * c + (x * s).abs(),
        at.z + z,
      );
    },
  );
  if (spoon) {
    box(.07, -.5, .16, 0xD7DCE4);
    box(.17, .12, .22, 0xD7DCE4);
    box(.25, .22, .46, 0xE6EAF0);
    box(.15, .46, .56, 0xD7DCE4);
  } else {
    box(.2, -.62, -.52, 0x7A4F2E);
    box(.06, -.54, .16, 0x9A6A43);
    box(.26, .12, .46, 0x8C97A8);
    box(.12, .46, .54, 0x8C97A8);
  }
  return Body(polys);
}

/// A small shovel standing on [y], or held.
Body _treShovel(double x, double y, double z) {
  final polys = <Poly>[];
  void box(double w, double y0, double y1, int c) => addBox(
    polys,
    V3(x - w, y + y0, z - .05),
    V3(x + w, y + y1, z + .05),
    Color(0xFF000000 | c),
  );
  box(.28, 0, .36, 0x8C97A8);
  box(.12, -.08, 0, 0x8C97A8);
  box(.05, .32, 1.05, 0x9A6A43);
  box(.16, 1.05, 1.13, 0x7A4F2E);
  return Body(polys);
}

/// A folded sheet of writing.
Body _treLetter(double x, double y, double z) {
  final polys = <Poly>[];
  void box(double x0, double y0, double w, double h, double d, int c) => addBox(
    polys,
    V3(x + x0, y + y0, z),
    V3(x + x0 + w, y + y0 + h, z + d),
    Color(0xFF000000 | c),
    finish: Finish.flat,
  );
  box(-.5, 0, 1.0, .7, .02, 0xFFF4DA);
  for (var i = 0; i < 5; i++) {
    box(-.38, .1 + i * .11, i == 0 ? .4 : .76, .035, .03, 0x5A4634);
  }
  box(.2, .06, .14, .14, .035, 0xB3262E);
  return Body(polys);
}

/// A golden thing with a face, or a cup, held in the hands.
Body _treGoldThing(V3 at, {bool cup = false, double k = 1}) {
  final polys = <Poly>[];
  void box(double w, double y0, double y1, int c) => addBox(
    polys,
    V3(at.x - w * k, at.y + y0 * k, at.z - w * .8 * k),
    V3(at.x + w * k, at.y + y1 * k, at.z + w * .8 * k),
    Color(0xFF000000 | c),
  );
  if (cup) {
    box(.14, -.24, -.18, 0xE8B93A);
    box(.05, -.18, .0, 0xF4CC52);
    box(.2, .0, .26, 0xFFD75A);
  } else {
    box(.22, -.28, -.12, 0xD9A62E);
    box(.18, -.12, .18, 0xF4CC52);
    box(.24, .18, .46, 0xFFD75A);
    for (final s in [-1.0, 1.0]) {
      addBox(
        polys,
        V3(at.x + (s * .1 - .04) * k, at.y + .3 * k, at.z + .18 * k),
        V3(at.x + (s * .1 + .04) * k, at.y + .38 * k, at.z + .22 * k),
        const Color(0xFF3A2A14),
      );
    }
  }
  return Body(polys);
}

/// A full tea cup, [tip] over to the side.
Body _treCup(V3 at, double tip) {
  final polys = <Poly>[];
  final c = math.cos(tip), s = math.sin(tip);
  V3 put(V3 p) =>
      V3(at.x + p.x * c - p.y * s, at.y + p.x * s + p.y * c, at.z + p.z);
  void box(double w, double y0, double y1, int col) => addBox(
    polys,
    V3(-w, y0, -w),
    V3(w, y1, w),
    Color(0xFF000000 | col),
    place: put,
  );
  box(.15, -.14, .14, 0xF4F1EA);
  box(.12, .14, .15, 0xA8672E);
  box(.16, .02, .07, 0x3E8FD0);
  return Body(polys);
}

/// Tea running over the table, [k] from 0 to 1.
Body _trePuddle(double k) {
  final polys = <Poly>[];
  void box(double x0, double x1, double z0, double z1) => addBox(
    polys,
    V3(x0, .915, z0),
    V3(x1, .925, z1),
    const Color(0xFFA8672E),
    finish: Finish.flat,
  );
  box(.5, .5 + .4 * k, -.2, -.2 + .5 * k);
  box(.75, .75 + .45 * k, .05, .05 + .35 * k);
  return Body(polys);
}

/// A young tree, [k] from just planted to grown.
Body _treSapling(double x, double z, double k, {double y = 0}) {
  final polys = <Poly>[];
  void box(double w, double y0, double y1, int c) => addBox(
    polys,
    V3(x - w, y + y0, z - w),
    V3(x + w, y + y1, z + w),
    Color(0xFF000000 | c),
  );
  box(.32, 0, .12, 0x5E4430);
  box(.05, .1, .2 + .7 * k, 0x7A4F2E);
  box(.14 + .24 * k, .2 + .6 * k, .34 + .9 * k, 0x5FBF5A);
  box(.08 + .14 * k, .34 + .9 * k, .42 + 1.12 * k, 0x7DD672);
  return Body(polys);
}

// --- the props ------------------------------------------------------------------------

List<Box> _trePile() => [
  _b(0, 0, 2.2, 1.2, 0, .3, 0xD9A62E),
  _b(-.1, 0, 1.6, 1.0, .3, .3, 0xF4CC52),
  _b(.1, -.1, 1.0, .7, .6, .3, 0xE8B93A),
  _b(0, -.1, .5, .4, .9, .28, 0xFFD75A, true),
  _b(-.85, .5, .4, .3, .3, .16, 0xFFD75A),
  _b(.75, .45, .3, .3, .3, .42, 0xF4CC52),
  _b(.45, .4, .18, .18, .6, .18, 0x5CE8C0, true),
  _b(-.55, .4, .18, .18, .6, .18, 0xE5484D, true),
];

final _treasureProps = <String, List<Box>>{
  'treasure_restwall': [
    _b(0, 0, 22, .3, 0, 5.6, 0x8A4B3A),
    _b(0, .2, 22, .1, 0, 1.2, 0x5A3426),
  ],
  'treasure_templewall': [
    _b(0, 0, 22, .3, 0, 6, 0x6B6E62),
    for (var i = 0; i < 9; i++) ...[
      _b(-9.6 + i * 2.4, .16, 1.9, .05, 4.9, .5, 0x7C7F72),
      _b(-8.4 + i * 2.4, .16, 1.9, .05, 5.5, .4, 0x5E6156),
    ],
  ],
  'treasure_goldwall': [
    _b(0, 0, 22, .3, 0, 6, 0x6E5A34),
    for (var i = 0; i < 8; i++) _b(-8.4 + i * 2.4, .18, .4, .1, 0, 6, 0x8A7040),
  ],
  'treasure_deepwall': [
    _b(0, 0, 22, .3, 0, 6, 0x3C465C),
    for (var i = 0; i < 8; i++) _b(-8.4 + i * 2.4, .18, .5, .1, 0, 6, 0x4C5872),
  ],
  'treasure_table': [
    _b(0, 0, 3.2, 1.1, .78, .1, 0x7A4F2E),
    _b(0, 0, 3.0, 1.0, .88, .03, 0xA8343C),
    for (final x in [-1.45, 1.45])
      for (final z in [-.4, .4]) _b(x, z, .14, .14, 0, .78, 0x5A3426),
    _b(-1.25, .15, .1, .1, .91, .3, 0xFFF0C8),
    _b(-1.25, .15, .09, .09, 1.21, .14, 0xFFB02E, true),
  ],
  'treasure_smalltable': [
    _b(0, 0, 1.2, 1.0, .8, .1, 0x7A4F2E),
    _b(0, 0, .2, .2, 0, .8, 0x5A3426),
    _b(0, 0, .8, .7, 0, .08, 0x5A3426),
    _b(.2, .1, .4, .4, .9, .14, 0xF4F1EA),
    _b(.2, .1, .28, .28, 1.04, .02, 0xE08A3E),
  ],
  'treasure_teapot': [
    _b(0, 0, .42, .34, 0, .32, 0x3E8FD0),
    _b(0, 0, .22, .2, .32, .08, 0xF4F1EA),
    _b(.28, 0, .18, .1, .14, .08, 0x3E8FD0),
    _b(-.28, 0, .1, .08, .08, .2, 0x3E8FD0),
  ],
  'treasure_menuboard': [
    _b(0, 0, 3.0, .06, 0, 1.15, 0x2E2420),
    _b(0, 0, 3.2, .05, -.08, .08, 0xC9A23E),
    _b(0, 0, 3.2, .05, 1.15, .08, 0xC9A23E),
  ],
  'treasure_highseat': [
    _b(0, 0, .8, .7, .8, .12, 0x9A6A43),
    _b(0, -.3, .8, .12, .9, .9, 0x7A4F2E),
    _b(0, 0, .5, .4, 0, .8, 0x5A3426),
  ],
  'treasure_tree': [
    _b(0, 0, .5, .5, 0, 3.4, 0x6B4A33),
    _b(0, 0, 2.6, 1.8, 3.2, .8, 0x2F7A44),
    _b(.3, 0, 1.8, 1.3, 4.0, .7, 0x3D9152),
    _b(-.5, .1, 1.0, .9, 2.7, .5, 0x3D9152),
    _b(.9, .5, .08, .08, 1.6, 1.6, 0x55A04A),
    _b(-.8, .5, .08, .08, 2.0, 1.2, 0x55A04A),
  ],
  'treasure_fern': [
    _b(0, 0, .3, .3, 0, .55, 0x3D9152),
    _b(-.35, .05, .6, .25, .3, .14, 0x55A04A),
    _b(.35, -.05, .6, .25, .4, .14, 0x55A04A),
    _b(0, .3, .25, .5, .45, .14, 0x6FBF5A),
  ],
  // The bent tree: up, over to the side, and up again.
  'treasure_bent': [
    _b(0, 0, .6, .6, 0, 1.4, 0x7A4F2E),
    _b(.45, 0, 1.0, .55, 1.3, .5, 0x7A4F2E),
    _b(1.1, 0, .9, .5, 1.7, .5, 0x8A5A36),
    _b(1.45, 0, .45, .45, 2.1, 1.3, 0x8A5A36),
    _b(1.45, 0, 2.2, 1.5, 3.3, .7, 0x3D9152),
    _b(1.7, 0, 1.3, 1.0, 4.0, .5, 0x55A04A),
    _b(-.1, .32, .3, .06, .8, .3, 0xF4E6C2),
  ],
  'treasure_stones': [
    for (var i = 0; i < 9; i++)
      _b(-1.6 + i * .66, i.isEven ? -.05 : .1, .52, .9, 0, .08, 0xA9A79C),
  ],
  'treasure_planks': [
    for (var i = 0; i < 17; i++)
      _b(-4.4 + i * .55, 0, .45, 1.5, 0, .07, i.isEven ? 0x9A6A43 : 0x86592F),
    for (final x in [-4.7, 4.7])
      for (final z in [-.85, .85]) _b(x, z, .24, .24, 0, 1.9, 0x6B4A33),
    for (final z in [-.85, .85]) _b(0, z, 9.4, .06, 1.35, .07, 0xC9A86A),
    for (var i = 1; i < 8; i++)
      _b(-4.7 + i * 1.175, -.85, .05, .05, 0, 1.35, 0xC9A86A),
  ],
  'treasure_temple': [
    for (var i = 0; i < 3; i++)
      _b(0, -i * .3, 9.0 - i * 2.2, 2.0, i * 1.7, 1.7, 0xA29C84),
    _b(0, -.9, 1.8, 1.2, 5.1, 1.0, 0xB6B098),
    _b(0, .98, 2.0, .1, 0, 2.6, 0x23201C),
    for (final x in [-1.35, 1.35]) _b(x, 1.1, .5, .4, 0, 2.9, 0xC2BCA2),
    _b(0, 1.1, 3.4, .5, 2.9, .45, 0xC2BCA2),
    _b(-2.6, 1.05, .14, .1, .4, 3.0, 0x4E9A48),
    _b(2.9, 1.05, .14, .1, .9, 2.5, 0x4E9A48),
    _b(1.9, 1.15, .1, .08, 2.0, 1.3, 0x5FBF5A),
    _b(0, 1.15, .5, .12, 3.5, .5, 0xC9A23E, true),
  ],
  // A doorway: what shines behind it, and the frame.
  'treasure_arch': [
    _b(0, -.02, 1.9, .04, 0, 2.9, 0xFFE9A8, true),
    for (final x in [-1.18, 1.18]) _b(x, .2, .4, .5, 0, 3.1, 0x8E9082),
    _b(0, .2, 2.9, .5, 3.1, .4, 0x9A9C8E),
  ],
  'treasure_brazier': [
    _b(0, 0, .5, .5, 0, .12, 0x4A4038),
    _b(0, 0, .16, .16, .12, .9, 0x4A4038),
    _b(0, 0, .6, .6, 1.02, .18, 0x6E5A34),
    _b(0, 0, .34, .34, 1.2, .3, 0xFF9F1C, true),
    _b(0, 0, .18, .18, 1.5, .24, 0xFFE066, true),
  ],
  'treasure_gold': _trePile(),
  'treasure_chest': [
    _b(0, 0, 1.9, .9, 0, .12, 0x6A3E22),
    for (final z in [-.41, .41]) _b(0, z, 1.9, .08, .12, .6, 0x7A4A28),
    for (final x in [-.91, .91]) _b(x, 0, .08, .9, .12, .6, 0x7A4A28),
    for (final x in [-.7, .0, .7]) _b(x, .46, .16, .03, 0, .72, 0xC9A23E),
    _b(0, .49, .26, .04, .42, .24, 0xFFD75A),
  ],
  'treasure_dais': [
    _b(0, 0, 3.0, 1.9, 0, .06, 0x767E90),
    _b(0, 0, 2.4, 1.4, .06, .05, 0x8A93A6),
  ],
  // What the people who built the place left behind.
  'treasure_relics': [
    for (final y in [1.0, 2.2]) _b(0, 0, 3.0, .5, y, .1, 0x7A5A3A),
    for (final x in [-1.45, 1.45]) _b(x, 0, .1, .5, 0, 2.3, 0x6A4A2E),
    _b(-1.0, 0, .42, .36, 1.1, .5, 0xC2683E),
    _b(-1.0, 0, .24, .22, 1.6, .14, 0xC2683E),
    _b(-.3, 0, .5, .4, 1.1, .34, 0xA8343C),
    _b(-.3, 0, .54, .44, 1.44, .06, 0xF4E6C2),
    _b(.45, 0, .5, .2, 1.3, .24, 0x9A6A43),
    _b(.72, 0, .18, .18, 1.5, .24, 0x9A6A43),
    for (final x in [.28, .62]) _b(x, 0, .1, .14, 1.1, .2, 0x7A4F2E),
    _b(1.1, 0, .22, .2, 1.1, .5, 0x3E8FD0),
    _b(-.9, 0, .6, .1, 2.3, .5, 0xF4E6C2),
    _b(.0, 0, .3, .3, 2.3, .3, 0x5CA86A),
    _b(.0, 0, .2, .2, 2.6, .22, 0xE6A978),
    _b(.85, 0, .7, .3, 2.3, .16, 0xC9A23E),
  ],
  'treasure_drawtable': [
    _b(0, 0, 2.2, 1.3, .78, .1, 0x7A4F2E),
    _b(0, 0, 2.0, 1.2, .88, .03, 0x5E3A2A),
    for (final x in [-.95, .95])
      for (final z in [-.5, .5]) _b(x, z, .14, .14, 0, .78, 0x5A3426),
    _b(-.88, -.3, .14, .14, .91, .3, 0xFFF0C8),
    _b(-.88, -.3, .1, .1, 1.21, .16, 0xFFB02E, true),
    // Red, blue, green: all it takes.
    for (final (i, c) in const [0xB3262E, 0x3E8FD0, 0x3F8A4C].indexed)
      _b(.88, -.3 + i * .22, .16, .1, .91, .06, c),
  ],
  'treasure_soup': [
    for (final x in [-.95, .75, 1.35]) ...[
      _b(x, 0, .5, .46, 0, .1, 0xF4F1EA),
      _b(x, 0, .56, .52, .1, .06, 0xFFFFFF),
      _b(x, 0, .44, .4, .16, .01, 0xE08A3E),
    ],
  ],
  'treasure_tray': [
    _b(0, 0, .96, .6, 0, .05, 0xC9A23E),
    _b(-.26, 0, .3, .3, .05, .12, 0xF4F1EA),
    _b(-.26, 0, .22, .22, .17, .01, 0xE08A3E),
    _b(.22, 0, .32, .26, .05, .26, 0x3E8FD0),
    _b(.22, 0, .16, .16, .31, .06, 0xF4F1EA),
  ],
  // Its roots come up over the path, one after another.
  'treasure_roots': [
    for (final (i, x) in const [-.6, .2, 1.0, 1.7].indexed) ...[
      _b(x, 1.2, .2, 2.6, 0, .12 + (i == 2 ? .08 : 0), 0x7A4F2E),
      _b(x + .06, .2, .24, 1.0, .06, .22, 0x6B4A33),
    ],
  ],
  'treasure_waymark': [
    _b(0, 0, 1.0, .8, 0, .3, 0x8D8A7A),
    _b(0, 0, .7, .5, .3, 2.0, 0xA29C84),
    _b(0, 0, .9, .7, 2.3, .3, 0xB6B098),
    _b(-.2, .28, 1.5, .1, 1.7, .34, 0x7A4F2E),
    _b(-1.0, .28, .2, .1, 1.76, .22, 0x7A4F2E),
    _b(.2, .3, 1.5, .1, 1.2, .34, 0x9A6A43),
    _b(1.0, .3, .2, .1, 1.26, .22, 0x9A6A43),
    _b(0, .27, .16, .06, .5, .5, 0x4E9A48),
  ],
  'treasure_stump': [
    _b(0, 0, 1.7, 1.2, 0, .82, 0x7A4F2E),
    _b(0, 0, 1.6, 1.1, .82, .08, 0xD9AE7A),
    _b(-.95, .2, .5, .4, 0, .3, 0x6B4A33),
    _b(.9, -.3, .5, .4, 0, .26, 0x6B4A33),
    _b(.6, .62, .5, .1, .1, .4, 0x55A04A),
  ],
  // A stone head that has seen everybody come by.
  'treasure_idol': [
    _b(0, 0, 1.6, 1.4, 0, .5, 0x7C7A68),
    _b(0, 0, 1.2, 1.1, .5, 2.0, 0xA29C84),
    _b(0, 0, 1.4, 1.2, 2.5, .4, 0x8D8A7A),
    _b(0, 0, .9, .9, 2.9, .3, 0xB6B098),
    for (final x in [-.28, .28]) ...[
      _b(x, .56, .34, .06, 1.7, .26, 0x2E2C28),
      _b(x, .6, .12, .04, 1.76, .14, 0x5CE8C0, true),
    ],
    _b(0, .62, .2, .2, 1.2, .5, 0x8D8A7A),
    _b(0, .57, .6, .06, .84, .16, 0x2E2C28),
    _b(-.5, .5, .2, .16, 2.0, 1.0, 0x4E9A48),
  ],
  'treasure_banner': [
    _b(0, 0, 1.3, .1, 4.4, .12, 0xC9A23E),
    _b(0, .02, 1.1, .05, 1.6, 2.8, 0x8E3F4A),
    _b(0, .05, .8, .04, 1.9, 2.3, 0xA8505A),
    _b(0, .08, .4, .03, 2.7, .7, 0xE8C45A),
    _b(0, .1, .2, .03, 2.9, .3, 0x8E3F4A),
  ],
  'treasure_plinth': [
    _b(0, 0, 1.0, .8, 0, .16, 0x8A7040),
    _b(0, 0, .7, .6, .16, .66, 0x9C8450),
    _b(0, 0, .9, .7, .82, .12, 0xB89A58),
  ],
  'treasure_drum': [
    _b(0, 0, 1.0, 1.0, .2, .9, 0xA8343C),
    _b(0, 0, 1.1, 1.1, .16, .1, 0xC9A23E),
    _b(0, 0, 1.1, 1.1, 1.02, .1, 0xC9A23E),
    _b(0, 0, .96, .96, 1.12, .03, 0xF4E6C2),
    for (final x in [-.34, .34]) _b(x, .3, .12, .12, 0, .2, 0x6A4A2E),
  ],

  // The riddles, each as a picture.
  'treasure_carved1': [
    ..._treFrame(),
    // A river, from the hills down to the sea.
    for (final (x, y, w, h) in const [
      (-1.0, 3.3, .3, .5),
      (-.75, 3.1, .8, .28),
      (-.4, 2.6, .3, .7),
      (-.05, 2.5, .9, .28),
      (.35, 2.0, .3, .7),
      (.0, 1.9, .9, .28),
      (-.4, 1.4, .3, .7),
      (.1, 1.2, 1.3, .3),
      (.85, .95, .5, .4),
    ])
      _b(x, .22, w, .06, y, h, 0x4FB4E8, true),
    for (final (x, h) in const [(.75, .7), (1.05, .45), (.45, .4)])
      _b(x, .2, .34, .05, 3.0, h, 0x6E9A5A),
  ],
  'treasure_carved2': [
    ..._treFrame(),
    // Feet that have gone up and away.
    for (var i = 0; i < 6; i++) ...[
      _b(
        -1.0 + i * .4,
        .22,
        .28,
        .06,
        .95 + i * .42 + (i.isEven ? .16 : 0),
        .42,
        0xF2A24A,
        true,
      ),
      _b(
        -1.0 + i * .4,
        .22,
        .22,
        .06,
        1.41 + i * .42 + (i.isEven ? .16 : 0),
        .1,
        0xF2A24A,
        true,
      ),
    ],
  ],
  'treasure_carved3': [
    ..._treFrame(),
    // Two hand in hand under a sun, and gold that nobody looks at.
    for (final (x, c) in const [(-.55, 0xF2C46A), (.55, 0xF2C46A)]) ...[
      _b(x, .22, .4, .06, 1.5, .9, c, true),
      _b(x, .22, .34, .06, 2.46, .36, c, true),
      for (final d in [-.12, .12]) _b(x + d, .22, .16, .06, .95, .55, c, true),
    ],
    _b(0, .24, .72, .06, 1.9, .16, 0xFF8A6A, true),
    _b(0, .26, .26, .06, 1.84, .28, 0xFFB08A, true),
    _b(0, .2, .6, .05, 3.0, .6, 0xD9A62E),
    for (final x in [-1.15, 1.15]) _b(x, .2, .4, .05, .95, .3, 0x9A7A34),
  ],
};

/// A stone slab with a border, taller than anybody.
List<Box> _treFrame() => [
  _b(0, 0, 3.4, .3, .5, 3.6, 0x4E5148),
  _b(0, .1, 3.0, .16, .7, 3.2, 0x3A3D36),
  for (final y in [.5, 3.9]) _b(0, .1, 3.5, .24, y, .2, 0x8E9082),
  for (final x in [-1.65, 1.65]) _b(x, .1, .2, .24, .5, 3.6, 0x8E9082),
  for (final x in [-1.65, 1.65])
    for (final y in [.46, 3.86]) _b(x, .16, .3, .26, y, .3, 0xC9A23E),
];

// --- the sets -------------------------------------------------------------------------

/// Their table, the captain's in the corner, and the one of two others.
const _treTableSet = [
  On('treasure_table', 0, 0),
  On('chair', -.95, -1.15),
  On('chair', .95, -1.15),
  On('treasure_smalltable', 5.0, -1.0),
  On('chair', 5.0, -2.1, r: -.45),
  On('treasure_smalltable', -5.8, -1.5),
  On('chair', -5.8, -2.6),
  On('chair', -5.8, -.4, r: _pi),
  On('treasure_menuboard', -3.4, -3.38, y: 2.6),
];
const _trePotSet = [..._treTableSet, On('treasure_teapot', 1.25, .1, y: .91)];
const _treSoupSet = [
  ..._trePotSet,
  On('chair', 2.5, 0, r: -_pi / 2),
  On('treasure_soup', 0, .1, y: .91),
];

/// The same place on a quiet evening, long before.
const _treOnceSet = [
  On('treasure_table', -1.6, 0),
  On('chair', -2.55, -1.15),
  On('chair', -.65, -1.15),
  On('treasure_drawtable', 4.4, -1.0),
  On('chair', 4.4, -2.1),
  On('treasure_menuboard', -3.4, -3.38, y: 2.6),
];
const _treYearsSet = [
  On('treasure_table', 0, 0),
  On('treasure_highseat', -.95, -1.15),
  On('treasure_highseat', .95, -1.15),
  On('treasure_smalltable', 5.0, -1.0),
  On('treasure_menuboard', -3.4, -3.38, y: 2.6),
  On('treasure_teapot', 1.25, .1, y: .91),
];

const _treJungleSet = [
  On('treasure_bent', 3.0, -2.4, k: 1.25),
  On('treasure_roots', 2.6, -.6),
  On('treasure_fern', -2.0, -2.0),
  On('treasure_fern', 6.0, -.8),
];
const _treForkSet = [
  On('treasure_bent', 6.4, -4.4, k: 1.1),
  On('treasure_waymark', .7, -2.0),
  On('treasure_fern', -4.0, -2.2),
];
const _trePeekSet = [
  On('treasure_stump', -1.5, 0),
  On('treasure_tree', -5.6, -3.2),
  On('treasure_fern', 4.9, -2.0, k: 1.7),
  On('treasure_fern', 3.4, -2.8, k: 1.3),
];

const _treRiverSet = [
  On('treasure_stones', 0, .6),
  On('log', -3.6, -.7, r: -1.1),
  On('rocks', -2.8, -3.6, k: .6),
  On('rocks', 4.0, -2.8, k: .7),
];
const _treStoneSet = [
  On('treasure_stones', 0, .6),
  On('treasure_tree', 7.4, -3.2),
  On('rocks', -2.6, -2.4, k: .6),
];
const _treBankSet = [
  On('treasure_stones', 0, .6),
  On('treasure_idol', 10.6, -2.4, k: .8),
  On('treasure_tree', 5.0, -3.4),
];

const _treBridgeSet = [On('treasure_planks', 0, .4)];
const _treOverSet = [
  On('treasure_planks', 0, .4),
  On('treasure_idol', 9.4, -2.2, k: .8),
];

const _treRuinSet = [
  On('treasure_temple', 0, -5.2),
  On('treasure_idol', -4.0, -2.2),
  On('treasure_idol', 4.0, -2.2),
];

const _treDoorSet = [
  On('treasure_arch', -4.0, -3.4),
  On('treasure_arch', 0, -3.4),
  On('treasure_arch', 4.0, -3.4),
  On('treasure_brazier', -2.0, -2.8),
  On('treasure_brazier', 2.0, -2.8),
];

// Each riddle is carved beside its door, large enough for everybody.
const _treOneSet = [
  On('treasure_carved1', -2.6, -3.4),
  On('treasure_arch', 2.4, -3.4),
  On('treasure_brazier', .2, -2.8),
];
const _treTwoSet = [
  On('treasure_carved2', 2.4, -3.4),
  On('treasure_arch', -2.4, -3.4),
  On('treasure_brazier', 0, -2.8),
];
const _treThreeSet = [
  On('treasure_carved3', -3.0, -3.4),
  On('treasure_arch', 1.4, -3.4),
  On('treasure_idol', 5.0, -2.4),
];

const _treGoldSet = [
  On('treasure_arch', 0, -3.4),
  On('treasure_plinth', 0, -2.1),
  On('treasure_gold', -3.4, -2.4),
  On('treasure_gold', 3.5, -2.4),
  On('treasure_gold', -5.8, -.8, k: .8),
  On('treasure_gold', 5.8, -.9, k: .8),
  On('treasure_brazier', -1.7, -2.9),
  On('treasure_brazier', 1.7, -2.9),
];

const _treChamberSet = [
  On('treasure_dais', 0, -1.6),
  On('treasure_chest', 0, -1.6),
  On('treasure_brazier', -3.4, -2.7),
  On('treasure_brazier', 3.4, -2.7),
];
const _treReadSet = [..._treChamberSet, On('treasure_banner', 0, -3.4)];
const _treRelicSet = [
  On('treasure_dais', 0, -1.6),
  On('treasure_chest', 0, -1.6),
  On('treasure_relics', 0, -3.1, k: 1.55),
];
const _treShelfSet = [
  On('treasure_relics', 0, -3.1, k: 1.55),
  On('treasure_drum', -4.6, -2.8),
  On('treasure_brazier', 3.6, -2.7),
];

// --- the acting -----------------------------------------------------------------------

/// One of the two at their table.
Actor _treDiner(
  AvatarConfig c,
  double x,
  double t,
  bool talk, {
  double turn = 0,
  double nod = 0,
  double reach = .3,
}) => _sits(
  c,
  x,
  -1.15,
  0,
  t,
  talk: talk,
  turn: turn,
  nod: nod,
  reach: reach,
  seed: x > 0 ? 2 : 0,
);

/// The old man at his own table in the corner.
Actor _treCorner(double t, {double turn = 0}) => _sits(
  _treasureMarrow,
  5.0,
  -2.1,
  -.45,
  t,
  turn: turn,
  seed: 4,
  nod: .08,
  reach: .3 + .6 * _ease(.3, .9, math.sin(t * .8)),
  left: 0,
);

/// Two others who eat here, and have a lot to tell each other.
List<Actor> _treFolk(double t) => [
  for (final (i, (who, z, face)) in const [
    (2, -2.6, 0.0),
    (7, -.4, _pi),
  ].indexed)
    _sits(
      _passer(who),
      -5.8,
      z,
      face,
      t,
      seed: who * 1.0,
      reach: .4 + .4 * _ease(.2, .9, math.sin(t * .9 + i * 2.4)),
      left: i.isEven ? 0 : 1,
      nod: .1 * math.sin(t * .8 + i),
      mouth:
          .3 * math.sin(t * 7).abs() * _ease(0, .5, math.sin(t * .6 + i * 3)),
    ),
];

/// Whoever serves, with a tray.
(Actor, Body) _treServes(double t, List<(double, Offset)> path, double then) =>
    _inHands(
      _roams(_passer(5), path, t, then: then),
      'treasure_tray',
      drop: .06,
    );

/// The captain standing at ([x], [z]).
Actor _treMan(
  double x,
  double z,
  double face,
  double t,
  String who, {
  double nod = 0,
  double turn = 0,
}) => _stands(
  _treasureMarrow,
  x,
  z,
  face,
  t,
  talk: who == _treCap,
  nod: nod,
  turn: turn,
  seed: 4,
);

/// What lies in the chest.
List<Body> _treFinds({bool letter = true, bool spoon = true}) => [
  if (spoon) _treTool(const V3(-.42, .22, -1.72), 1, spoon: true),
  _treTool(const V3(.42, .22, -1.72), -1),
  if (letter) _treLetter(0, .16, -1.4),
];

/// The two round the chest, one on each side.
List<Actor> _treBeside(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  double nod = .16,
}) => [
  _stands(a, -1.6, -1.0, .9, t, talk: who == 'a', nod: nod),
  _stands(b, 1.6, -1.0, -.9, t, talk: who == 'b', nod: nod, seed: 2),
];

// --- the shots ------------------------------------------------------------------------

/// The sign over the other tables.
Body _treSign() {
  final polys = <Poly>[
    for (final q in _painted(
      const ['MENU'],
      3.5,
      -3.33,
      dot: .12,
      color: const Color(0xFFFFD75A),
    ).polys)
      q.moved(const V3(-3.4, 0, 0)),
  ];
  return Body(polys);
}

/// The menu flat on their table, with as much on its back as there is.
Body _treOnTable({double stain = 1, double shown = 1}) =>
    _treSheet(0, .92, .02, flat: true, stain: stain, shown: shown);

final FilmShot _treArrive = _taleShot(
  light: _treRestLight,
  seconds: 26,
  set: _treTableSet,
  title: 'The Treasure That Was Never Lost',
  kicker: 'An adventure. With soup.',
  from: const Shot(-1.8, -1, .35, .19, 10.2, y: 2),
  to: const Shot(3.8, -1.9, -.3, .05, 5.2, y: 1.95),
  lines: const [
    FilmLine(6.8, '', '{a} and {b} had dinner at a very old restaurant.'),
    FilmLine(13, '', 'An old man in a big hat sat in the corner.'),
    FilmLine(19.4, '', 'He ate there every evening.'),
  ],
  act: (t, a, b, who) {
    final (waiter, tray) = _treServes(t, const [
      (0, Offset(-7.6, 2.4)),
      (1, Offset(-7.6, 2.4)),
      (9, Offset(3.4, 1.6)),
      (15, Offset(7.8, -.2)),
    ], -1);
    return _cut(
      actors: [
        _treDiner(a, -.95, t, false, turn: .25),
        _treDiner(b, .95, t, false, turn: -.25),
        _treCorner(t),
        ..._treFolk(t),
        waiter,
      ],
      bodies: [tray, _treOnTable(stain: 0, shown: 0), _treSign()],
    );
  },
);

final FilmShot _treOrder = _taleShot(
  light: _treRestLight,
  seconds: 23,
  set: _treTableSet,
  from: const Shot(-.8, -.8, -.5, .05, 4.2, y: 1.95),
  to: const Shot(.5, -.8, .3, .14, 8, y: 1.8),
  lines: const [
    FilmLine(1.2, 'a', 'What are you having?'),
    FilmLine(6.6, 'b', 'Soup. It is the safest thing here.'),
    FilmLine(12.4, 'a', 'This menu is older than the building.'),
    FilmLine(17.8, 'b', 'Careful with it. I will pour the tea.'),
  ],
  act: (t, a, b, who) {
    // The menu, before anybody has seen its back.
    final (reads, menu) = _holdsUp(
      _treDiner(a, -.95, t, who == 'a', turn: .3 * _pulse(1, 6, t), nod: .12),
      (at, face) => _treSheet(
        at.x,
        at.y - .5,
        at.z,
        face: face,
        stain: 0,
        shown: 0,
        lines: true,
      ),
      up: -.1,
      out: .1,
    );
    final (waiter, tray) = _treServes(t, const [
      (0, Offset(8, 1.8)),
      (9, Offset(8, 1.8)),
      (14, Offset(2.6, .5)),
      (15, Offset(2.6, .5)),
    ], -1.7);
    return _cut(
      actors: [
        reads,
        _treDiner(b, .95, t, who == 'b', turn: -.3),
        _treCorner(t),
        ..._treFolk(t),
        waiter,
      ],
      bodies: [menu, tray, _treSign()],
    );
  },
);

final FilmShot _treSpill = _taleShot(
  light: _treRestLight,
  seconds: 24,
  set: _treTableSet,
  from: const Shot(.8, -.8, .45, .07, 4.4, y: 1.9),
  to: const Shot(.25, 0, -.08, .9, 2.7, y: .95),
  lines: const [
    FilmLine(2, 'b', 'Here comes the best tea in the house.'),
    FilmLine(8.6, 'b', 'Oh no. Oh no, no, no.'),
    FilmLine(13.4, 'a', 'Quick, save the menu!'),
    FilmLine(18, '', 'The tea ran right across the paper.'),
  ],
  act: (t, a, b, who) {
    final (her, cup) = _holdsUp(
      _treDiner(b, .95, t, who == 'b', nod: .18 * _ease(8, 9, t)),
      (at, face) => _treCup(at, 1.7 * _ease(7, 8.4, t)),
      up: -.1,
      out: .12,
    );
    return _cut(
      actors: [
        _treDiner(
          a,
          -.95,
          t,
          who == 'a',
          turn: .3,
          nod: .15,
          reach: .3 + .5 * _ease(12, 13, t),
        ),
        her,
        _treCorner(t, turn: -.4 * _ease(9, 10, t)),
        ..._treFolk(t),
      ],
      bodies: [
        cup,
        _treOnTable(stain: _ease(9, 17, t), shown: _ease(17, 23, t) * .6),
        if (t > 8) _trePuddle(_ease(8, 13, t)),
        _treSign(),
      ],
    );
  },
);

final FilmShot _treDrawing = _taleShot(
  light: _treRestLight,
  seconds: 25,
  set: _trePotSet,
  from: const Shot(0, .02, .1, 1.02, 1.9, y: .93),
  to: const Shot(-.2, -.9, -.4, .1, 4.8, y: 1.85),
  lines: const [
    FilmLine(1.4, 'a', '{b}. Look at the back.'),
    FilmLine(7.4, 'b', 'Lines. A river. A little bridge.'),
    FilmLine(13.6, 'a', 'And a red cross. A printing mistake.'),
    FilmLine(19.4, 'b', 'The tea does not make mistakes like that.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _treDiner(
        a,
        -.95,
        t,
        who == 'a',
        nod: .26 * (1 - _ease(18, 20, t)),
        turn: .4 * _ease(18, 20, t),
        reach: .75,
      ),
      _treDiner(
        b,
        .95,
        t,
        who == 'b',
        nod: .26 * (1 - _ease(18, 20, t)),
        turn: -.4 * _ease(18, 20, t),
      ),
      _treCorner(t, turn: -.4),
      ..._treFolk(t),
    ],
    bodies: [_treOnTable(), _treSign()],
  ),
);

final FilmShot _treMatch = _taleShot(
  light: _treRestLight,
  seconds: 24,
  set: _trePotSet,
  from: const Shot(-.2, -.9, .95, .1, 4.8, y: 1.9),
  to: const Shot(1.6, -1, -.2, .15, 8, y: 1.8),
  lines: const [
    FilmLine(1.2, 'b', 'That bend in the river is just past the hills.'),
    FilmLine(7.4, 'a', 'It cannot be real.'),
    FilmLine(12.6, 'b', 'We could go and look.'),
    FilmLine(18, 'a', 'On Saturday, then.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _treDiner(a, -.95, t, who == 'a', turn: .5),
      _treDiner(
        b,
        .95,
        t,
        who == 'b',
        turn: -.5,
        reach: .3 + .5 * _pulse(1, 7, t),
      ),
      // In the corner somebody has stopped eating.
      _treCorner(t, turn: -.5),
      ..._treFolk(t),
    ],
    bodies: [_treOnTable(), _treSign()],
  ),
);

/// The captain rising from his corner and coming over.
Actor _treComes(double t, String who) {
  if (t >= 4) {
    return _roams(
      _treasureMarrow,
      const [
        (4, Offset(4.96, -2.01)),
        (6, Offset(3.5, -2.1)),
        (8.8, Offset(2.8, .1)),
        (9.6, Offset(2.8, .1)),
      ],
      t,
      then: -1.6,
      talk: who == _treCap,
    );
  }
  final up = _ease(2, 4, t);
  return _stands(
    _treasureMarrow,
    4.96,
    -2.01,
    turnToward(
      -.45,
      headingOf(const Offset(4.96, -2.01), const Offset(3.5, -2.1)),
      _ease(3, 4, t),
    ),
    t,
    y: .74 * (1 - up),
    sit: 1 - up,
    knee: 1 - up,
    seed: 4,
  );
}

final FilmShot _treCaptain = _taleShot(
  light: _treRestLight,
  seconds: 27,
  set: _trePotSet,
  from: const Shot(4.9, -2.0, .3, .03, 3.8, y: 2.2),
  to: const Shot(1.2, -.6, -.35, .12, 7.4, y: 1.85),
  lines: const [
    FilmLine(9.6, _treCap, 'Forgive me. Is that a map?'),
    FilmLine(14.4, _treCap, 'Captain Marrow. Treasure hunter.'),
    FilmLine(19, 'b', 'A real one?'),
    FilmLine(22.6, _treCap, 'Forty years of it. Mostly mud.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _treDiner(a, -.95, t, who == 'a', turn: .8 * _ease(8, 10, t)),
      _treDiner(b, .95, t, who == 'b', turn: .7 * _ease(8, 10, t)),
      _treComes(t, who),
      ..._treFolk(t),
    ],
    bodies: [_treOnTable(), _treSign()],
  ),
);

final FilmShot _treOffer = _taleShot(
  light: _treRestLight,
  seconds: 26,
  set: _treSoupSet,
  from: const Shot(.6, -.7, .45, .17, 8.4, y: 1.7),
  to: const Shot(2.0, -.1, -.6, .05, 4.0, y: 1.95),
  lines: const [
    FilmLine(1.4, _treCap, 'Let me come with you. I know that country.'),
    FilmLine(7.8, 'a', 'Did you ever give up a search?'),
    FilmLine(13.6, _treCap, 'The biggest one. Ask me another day.'),
    FilmLine(20, '', 'He smiled, and ordered more tea.'),
  ],
  act: (t, a, b, who) {
    final (waiter, tray) = _treServes(t, const [
      (0, Offset(7.8, 2.0)),
      (15, Offset(7.8, 2.0)),
      (19, Offset(4.3, -.3)),
      (20, Offset(4.3, -.3)),
    ], -1.5);
    return _cut(
      actors: [
        _treDiner(a, -.95, t, who == 'a', turn: .8, reach: .6),
        _treDiner(b, .95, t, who == 'b', turn: .7, reach: .6),
        _sits(
          _treasureMarrow,
          2.5,
          0,
          -_pi / 2,
          t,
          talk: who == _treCap,
          seed: 4,
          reach: .5,
          nod: .2 * _pulse(20, 23, t),
        ),
        ..._treFolk(t),
        waiter,
      ],
      bodies: [tray, _treSign()],
    );
  },
);

// The green.

final FilmShot _treJungle = _taleShot(
  light: _treJungleLight,
  seconds: 26,
  set: _treJungleSet,
  from: const Shot(-6.2, .5, .6, .05, 6, y: 1.8),
  to: const Shot(1.2, -1.4, -.28, .13, 12, y: 2.6),
  lines: const [
    FilmLine(1.4, '', 'On Saturday the road ended where the green began.'),
    FilmLine(8, 'b', 'Which way, Captain?'),
    FilmLine(13.6, _treCap, 'Past the bent tree. Always left of it.'),
    FilmLine(20, '', 'He had not looked at the map once.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-10, .7),
        const Offset(-2.4, .7),
        0,
        18,
        t,
        then: .8,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-8.2, .7),
        const Offset(-.6, .7),
        0,
        18,
        t,
        then: 1.0,
        talk: who == 'b',
      ),
      _walks(
        _treasureMarrow,
        const Offset(-5.8, .7),
        const Offset(1.6, .7),
        0,
        18,
        t,
        then: -.9,
        talk: who == _treCap,
      ),
    ],
  ),
);

final FilmShot _treTreeBent = _taleShot(
  light: _treJungleLight,
  seconds: 24,
  set: _treJungleSet,
  from: const Shot(3.4, -2, .35, 0, 9, y: 3),
  to: const Shot(-1.3, .6, -.45, .04, 4.4, y: 2.1),
  lines: const [
    FilmLine(1.2, 'a', 'He did not even look at the map.'),
    FilmLine(7, 'b', 'Maybe he knows it by heart.'),
    FilmLine(12.8, _treCap, 'Mind the third root. It trips people.'),
    FilmLine(18.6, 'a', 'By heart? From one look?'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -2.4,
        .7,
        .8,
        t,
        talk: who == 'a',
        turn: .5 * _pulse(12, 18, t),
      ),
      _stands(
        b,
        -.6,
        .7,
        turnToward(1.0, -.7, _ease(6, 7, t)),
        t,
        talk: who == 'b',
        turn: .8 * _pulse(12, 18, t),
        seed: 2,
      ),
      // Over the roots he goes, without a look at them.
      _walks(
        _treasureMarrow,
        const Offset(1.6, .7),
        const Offset(5.4, .9),
        3,
        8,
        t,
        then: -1.2,
        talk: who == _treCap,
      ),
    ],
  ),
);

final FilmShot _treGone = _taleShot(
  light: _treJungleLight,
  seconds: 25,
  set: _treForkSet,
  from: const Shot(2.2, -1, .4, .14, 11, y: 2),
  to: const Shot(-1.6, .4, -.2, .16, 4.2, y: 1.75),
  lines: const [
    FilmLine(1.2, '', 'At the next fork, Captain Marrow slipped away.'),
    FilmLine(8, 'b', 'Captain? Captain!'),
    FilmLine(13.4, 'a', 'He left us with two paths.'),
    FilmLine(19, 'b', 'Then we read the map ourselves.'),
  ],
  act: (t, a, b, who) {
    final (holder, map) = _treMapHeld(
      _stands(
        a,
        -2.4,
        .5,
        .35,
        t,
        talk: who == 'a',
        nod: .2 * _ease(15, 16, t),
      ),
      take: _ease(13, 15, t),
      up: -.35,
    );
    return _cut(
      actors: [
        holder,
        _stands(
          b,
          -.8,
          .5,
          turnToward(1.2, -.5, _ease(15, 16.4, t)),
          t,
          talk: who == 'b',
          turn: .6 * math.sin((t - 7) * 1.2) * _pulse(7, 14, t),
          arms: .6 * _pulse(8, 11, t),
          seed: 2,
        ),
        _walks(
          _treasureMarrow,
          const Offset(1.6, .3),
          const Offset(11.5, -4.2),
          1,
          9,
          t,
        ),
      ],
      bodies: [if (t > 13) map],
    );
  },
);

final FilmShot _treSolve = _taleShot(
  light: _treJungleLight,
  seconds: 24,
  set: _trePeekSet,
  from: const Shot(-1.5, 0, .1, .78, 2.6, y: 1),
  to: const Shot(1.8, -1.8, -.5, .08, 8.4, y: 1.8),
  lines: const [
    FilmLine(1.2, 'b', 'The river is drawn on the right.'),
    FilmLine(7, 'a', 'So we go where we hear water.'),
    FilmLine(12.8, 'b', 'There. Listen. I hear it.'),
    FilmLine(18, '', 'Somebody in a big hat watched them, and nodded.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -2.7,
        -.6,
        1.1,
        t,
        talk: who == 'a',
        nod: .26,
        reach: .5,
        left: 0,
      ),
      _stands(
        b,
        -.3,
        -.6,
        -1.1,
        t,
        talk: who == 'b',
        nod: .26 * (1 - _ease(12, 13, t)),
        turn: .8 * _ease(12, 13, t),
        seed: 2,
      ),
      _treMan(4.8, -3.1, -.7, t, who, nod: .24 * _pulse(18.6, 21.6, t)),
    ],
    bodies: [_treSheet(-1.5, .92, .02, flat: true)],
  ),
);

// The river.

final FilmShot _treRiver = _taleShot(
  light: _treRiverLight,
  seconds: 26,
  set: _treRiverSet,
  from: const Shot(-3.6, -.7, .55, .05, 4.6, y: 1.75),
  to: const Shot(-3.2, -1.6, -.28, .16, 11.5, y: 2.1),
  lines: const [
    FilmLine(6.6, _treCap, 'There you are. You took the right path.'),
    FilmLine(12, 'b', 'Where did you go?'),
    FilmLine(16.4, _treCap, 'Old knees. I stopped for a rest.'),
    FilmLine(21.2, 'a', 'Your knees got here first.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-11, 1.3),
        const Offset(-6.0, 1.2),
        2,
        8,
        t,
        then: 2.1,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-11, -.2),
        const Offset(-6.6, -.4),
        2,
        8,
        t,
        then: 1.5,
        talk: who == 'b',
      ),
      _sits(
        _treasureMarrow,
        -3.6,
        -.7,
        -1.1,
        t,
        y: .62,
        talk: who == _treCap,
        seed: 4,
        turn: .4 * _pulse(0, 5, t),
      ),
    ],
  ),
);

/// The stone that wobbles, [tip] to the side.
Body _treSeventh(double tip) {
  final polys = <Poly>[];
  final c = math.cos(tip), s = math.sin(tip);
  addBox(
    polys,
    const V3(-.3, 0, -.5),
    const V3(.3, .1, .5),
    const Color(0xFFC9B98C),
    place: (p) => V3(2.36 + p.x * c - p.y * s, p.x * s + p.y * c, .6 + p.z),
  );
  return Body(polys);
}

final FilmShot _treStones = _taleShot(
  light: _treRiverLight,
  seconds: 26,
  set: _treStoneSet,
  from: const Shot(-1.6, .5, -.6, .05, 6, y: 1.2),
  to: const Shot(3.0, .2, .45, .17, 9, y: 1.5),
  lines: const [
    FilmLine(1.2, _treCap, 'Across the stones. The seventh one wobbles.'),
    FilmLine(8, 'a', 'How do you know which one wobbles?'),
    FilmLine(14.2, _treCap, 'A lucky guess.'),
    FilmLine(19.4, 'b', 'It wobbled. Exactly the seventh.'),
  ],
  act: (t, a, b, who) {
    double on(double x) => _ease(1.7, 2.2, x) * (1 - _ease(2.6, 3.1, x));
    final her = _walks(
      b,
      const Offset(-4.4, .6),
      const Offset(6.0, .6),
      3,
      22,
      t,
      then: -1.0,
      talk: who == 'b',
    );
    final him = _walks(
      a,
      const Offset(-6.2, .6),
      const Offset(4.2, .6),
      3,
      22,
      t,
      then: 1.0,
      talk: who == 'a',
    );
    final (m, w) = (on(her.pos.x), on(him.pos.x));
    final sway = math.sin(t * 6);
    return _cut(
      actors: [
        him.copyWith(roll: .12 * w * sway, arms: .7 * w),
        her.copyWith(roll: .12 * m * sway, arms: .9 * m),
        _walks(
          _treasureMarrow,
          const Offset(-2.4, .6),
          const Offset(8.2, .6),
          3,
          20,
          t,
          then: -1.4,
          talk: who == _treCap,
        ),
      ],
      bodies: [_treSeventh(.16 * sway * math.max(m, w))],
    );
  },
);

final FilmShot _treFarBank = _taleShot(
  light: _treRiverLight,
  seconds: 23,
  set: _treBankSet,
  from: const Shot(7.6, .3, -.55, .04, 4.6, y: 2.1),
  to: const Shot(7.0, -1.4, .4, .14, 11.5, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', 'He knew about the seventh stone.'),
    FilmLine(6.8, 'a', 'He knows a lot for a man who is searching.'),
    FilmLine(13, _treCap, 'I am never lost. Only early.'),
    FilmLine(18, 'b', 'Early for what?'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, 4.4, .6, 1.0, t, talk: who == 'a'),
      _stands(
        b,
        6.0,
        .3,
        turnToward(1.2, -1.2, _ease(1, 2, t) * (1 - _ease(12, 13, t))),
        t,
        talk: who == 'b',
        seed: 2,
      ),
      // He says it over his shoulder, and is off again.
      _roams(
        _treasureMarrow,
        const [
          (0, Offset(8.6, .5)),
          (16, Offset(8.6, .5)),
          (23, Offset(14.0, .2)),
        ],
        t,
        talk: who == _treCap,
      ).copyWith(
        facing: t < 16 ? turnToward(-1.0, 1.6, _ease(14.6, 16, t)) : null,
      ),
    ],
  ),
);

// The bridge.

final FilmShot _treBridge = _taleShot(
  light: _treGorgeLight,
  seconds: 24,
  set: _treBridgeSet,
  from: const Shot(.4, 0, -.8, .34, 14.5, y: .4),
  to: const Shot(-5.7, .4, .5, .05, 5.6, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', 'Please tell me that is not the way.'),
    FilmLine(7, _treCap, 'It held me last time.'),
    FilmLine(12, 'a', 'Last time?'),
    FilmLine(16.8, _treCap, 'Last time I saw a bridge. Any bridge.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-10.4, .6),
        const Offset(-7.6, .4),
        0,
        4,
        t,
        then: .9,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-8.4, .2),
        const Offset(-5.9, .3),
        0,
        4,
        t,
        then: .7,
        talk: who == 'b',
      ),
      _treMan(-4.3, .4, -.9, t, who, turn: .7 * _pulse(12, 17, t)),
    ],
  ),
);

final FilmShot _treCross = _taleShot(
  light: _treGorgeLight,
  seconds: 27,
  set: _treBridgeSet,
  nerves: .2,
  from: const Shot(-3.4, .3, .6, -.05, 7.6, y: 1.9),
  to: const Shot(-.3, 0, -.35, .5, 10.4, y: .4),
  lines: const [
    FilmLine(2, 'a', 'Look at me, not down.'),
    FilmLine(8.4, 'b', 'You are looking down.'),
    FilmLine(14.6, 'a', 'I am looking down for both of us.'),
    FilmLine(21, '', 'Every plank had something to say.'),
  ],
  act: (t, a, b, who) {
    final sway = .05 * math.sin(t * 1.7);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-7.6, .4),
          const Offset(-1.1, .4),
          1,
          23,
          t,
          then: .25,
          talk: who == 'a',
        ).copyWith(
          tilt: sway,
          arms: .15 * (1 - _ease(20, 22, t)),
          nod: .2 * _pulse(9, 20, t),
        ),
        _walks(
          b,
          const Offset(-5.9, .4),
          const Offset(.6, .4),
          1,
          23,
          t,
          then: -.25,
          talk: who == 'b',
        ).copyWith(tilt: sway, arms: .25 * (1 - _ease(20, 22, t))),
        _walks(
          _treasureMarrow,
          const Offset(-4.2, .4),
          const Offset(11, .4),
          0,
          16,
          t,
        ),
      ],
    );
  },
);

final FilmShot _treMiddle = _taleShot(
  light: _treGorgeLight,
  seconds: 23,
  set: _treBridgeSet,
  nerves: .3,
  from: const Shot(-.2, 0, .55, .26, 11, y: 1.2),
  to: const Shot(-.2, .3, -.2, .03, 4.0, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', 'If we fall, I am blaming the tea.'),
    FilmLine(7, 'a', 'If we do not, I am thanking it.'),
    FilmLine(12.8, 'b', 'Do not let go of the rope.'),
    FilmLine(17.6, 'a', 'I will not let go of you either.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-1.1, .4),
        const Offset(-1.0, .4),
        13,
        14,
        t,
        then: 1.5,
        talk: who == 'a',
      ).copyWith(tilt: .05 * math.sin(t * 2), turn: -.75 * _ease(11, 13, t)),
      _walks(
        b,
        const Offset(.7, .4),
        const Offset(.65, .4),
        13,
        14,
        t,
        then: -1.5,
        talk: who == 'b',
      ).copyWith(
        tilt: .05 * math.sin(t * 2 + .6),
        turn: .6 * _pulse(14, 18, t),
      ),
    ],
  ),
);

final FilmShot _treAcross = _taleShot(
  light: _treGorgeLight,
  seconds: 24,
  set: _treOverSet,
  from: const Shot(3.2, .3, -.6, .04, 6, y: 1.9),
  to: const Shot(6.4, -5, .22, .07, 16.5, y: 3.6),
  lines: const [
    FilmLine(1.2, '', 'One step. Then another. Then solid ground.'),
    FilmLine(9, 'b', 'He is gone again.'),
    FilmLine(14, 'a', 'Right before the temple. Of course.'),
    FilmLine(19, '', 'This time they did not call for him.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(2.2, .4),
        const Offset(6.9, .6),
        0,
        9,
        t,
        then: 2.6,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(.3, .4),
        const Offset(5.2, .5),
        0,
        9.4,
        t,
        then: 2.4,
        talk: who == 'b',
      ),
    ],
  ),
);

// The temple.

final FilmShot _treTemple = _taleShot(
  light: _treRuinLight,
  seconds: 25,
  set: _treRuinSet,
  from: const Shot(0, -5, .4, -.05, 14, y: 5),
  to: const Shot(0, -2.2, -.3, .05, 6.8, y: 2.3),
  lines: const [
    FilmLine(2, '', 'The temple waited under the vines.'),
    FilmLine(8, 'b', 'It is real. {a}, it is real.'),
    FilmLine(14, 'a', 'And the door is open.'),
    FilmLine(19.4, 'b', 'As if somebody was expecting us.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(.9, 6),
        const Offset(.9, -1.4),
        1,
        14,
        t,
        talk: who == 'a',
      ).copyWith(turn: .7 * _ease(18.6, 19.6, t)),
      _walks(
        b,
        const Offset(-.9, 6),
        const Offset(-.9, -1.4),
        1,
        14,
        t,
        talk: who == 'b',
      ).copyWith(turn: -.8 * _ease(18.6, 19.6, t)),
    ],
  ),
);

final FilmShot _treDoors = _taleShot(
  light: _treHallLight,
  seconds: 26,
  set: _treDoorSet,
  from: const Shot(0, -2.6, .42, .04, 11, y: 2.6),
  to: const Shot(2.0, 0, -.45, .04, 5, y: 2.1),
  lines: const [
    FilmLine(2.4, '', 'Inside stood three doors of stone.'),
    FilmLine(9.4, _treCap, 'Three doors. Three riddles.'),
    FilmLine(14.6, 'b', 'Where did you come from?'),
    FilmLine(19.8, _treCap, 'Oh. Around.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7.8, .4),
        const Offset(-.6, -.6),
        0,
        8,
        t,
        then: 1.3,
        talk: who == 'a',
      ).copyWith(turn: .9 * _pulse(7.6, 11, t)),
      _walks(
        b,
        const Offset(-7.4, -1.2),
        const Offset(.8, -1.0),
        0,
        8,
        t,
        then: 1.2,
        talk: who == 'b',
      ).copyWith(turn: .9 * _pulse(7.4, 10.4, t)),
      _walks(
        _treasureMarrow,
        const Offset(8, 1.2),
        const Offset(3.4, .3),
        4,
        9.4,
        t,
        then: -1.2,
        talk: who == _treCap,
      ),
    ],
    bodies: [_treSlab(-4.0, 0), _treSlab(0, 0), _treSlab(4.0, 0)],
  ),
);

final FilmShot _treRiddleOne = _taleShot(
  light: _treHallLight,
  seconds: 25,
  set: _treOneSet,
  from: const Shot(-2.6, -3.3, .06, .02, 4.4, y: 2.2),
  to: const Shot(.6, -1.4, -.42, .1, 8.8, y: 2),
  lines: const [
    FilmLine(1.4, _treCap, '(softly) Runs all day, and has no legs...'),
    FilmLine(7.4, 'a', 'It says: what runs all day and has no legs?'),
    FilmLine(14, 'b', 'A river!'),
    FilmLine(18.6, '', 'The first door groaned and went up.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        1.0,
        -1.9,
        -1.9,
        t,
        talk: who == 'a',
        reach: .8 * _pulse(6, 13, t),
        left: 0,
        turn: 1.0 * _ease(17.6, 18.6, t),
      ),
      _stands(
        b,
        -1.0,
        -.2,
        turnToward(-2.7, 2.4, _ease(16.4, 17.6, t)),
        t,
        talk: who == 'b',
        jump: .3 * _pulse(14, 14.7, t),
        seed: 2,
      ),
      _treMan(4.6, .3, -1.6, t, who, nod: .18 * _pulse(1, 6, t)),
    ],
    bodies: [_treSlab(2.4, _ease(17, 22, t))],
  ),
);

/// Prints in the dust behind somebody who walks from [p] to [q], [k] of the
/// way.
Body _treSteps(Offset p, Offset q, double k) {
  final polys = <Poly>[];
  final d = q - p, long = d.distance, way = d / long;
  for (var s = .3; s < long * k - .2; s += .62) {
    final left = (s / .62).round().isEven ? .17 : -.17;
    final at = p + way * s + Offset(-way.dy, way.dx) * left;
    addBox(
      polys,
      V3(at.dx - .2, .005, at.dy - .1),
      V3(at.dx + .16, .02, at.dy + .1),
      const Color(0xFF2E2C28),
      finish: Finish.flat,
    );
    addBox(
      polys,
      V3(at.dx + .2, .005, at.dy - .07),
      V3(at.dx + .28, .02, at.dy + .07),
      const Color(0xFF2E2C28),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

final FilmShot _treRiddleTwo = _taleShot(
  light: _treHallLight,
  seconds: 26,
  set: _treTwoSet,
  from: const Shot(-2.6, .4, .2, .5, 5.6, y: .4),
  to: const Shot(3.0, -.6, -.4, .04, 5.4, y: 2.15),
  lines: const [
    FilmLine(1.4, _treCap, '(softly) The more you take, the more you leave.'),
    FilmLine(7.6, 'a', 'The more you take, the more you leave behind.'),
    FilmLine(14, 'b', 'Footsteps. Captain, your lips were moving.'),
    FilmLine(20.4, _treCap, 'An old habit.'),
  ],
  act: (t, a, b, who) {
    const from = Offset(-7.4, .9), to = Offset(1.2, -.9);
    const from2 = Offset(-7.8, -.8), to2 = Offset(-.4, -1.4);
    final him = _walks(a, from, to, 0, 7, t, then: 2.6, talk: who == 'a');
    final her = _walks(
      b,
      from2,
      to2,
      0,
      7,
      t,
      then: turnToward(2.0, 1.2, _ease(14.6, 15.6, t)),
      talk: who == 'b',
    );
    double gone(Actor p, Offset u, Offset v) =>
        (p.pos.x - u.dx) / (v.dx - u.dx);
    return _cut(
      actors: [
        him.copyWith(turn: -.8 * _ease(15.4, 16.6, t)),
        her.copyWith(nod: .3 * _pulse(11.6, 14.6, t)),
        _treMan(
          4.4,
          -.6,
          turnToward(_pi + .7, -1.2, _ease(15.6, 17, t)),
          t,
          who,
          nod: .18 * _pulse(1, 6, t),
        ),
      ],
      bodies: [
        _treSteps(from, to, gone(him, from, to)),
        _treSteps(from2, to2, gone(her, from2, to2)),
        _treSlab(-2.4, _ease(16, 21, t)),
      ],
    );
  },
);

final FilmShot _treRiddleThree = _taleShot(
  light: _treHallLight,
  seconds: 27,
  set: _treThreeSet,
  from: const Shot(-3.0, -3.3, -.08, .02, 4.6, y: 2.2),
  to: const Shot(.7, -2.2, .32, .06, 8.8, y: 2.2),
  lines: const [
    FilmLine(1.4, _treCap, '(softly) Take what is worth the most...'),
    FilmLine(
      7,
      'a',
      '\u201cTake what is worth the most, and you may leave with '
          'everything.\u201d',
    ),
    FilmLine(15.6, 'b', 'That sounds like a very good offer.'),
    FilmLine(21.6, '', 'The last door opened on a room of gold.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(.7, -1.8)),
          (19.4, Offset(.7, -1.8)),
          (21.4, Offset(3.0, -1.1)),
          (22.2, Offset(3.0, -1.1)),
        ],
        t,
        then: -2.55,
        talk: who == 'a',
      ).copyWith(
        facing: t < 19.4 ? turnToward(-1.9, 1.4, _ease(17.6, 19.2, t)) : null,
      ),
      _roams(
        b,
        const [
          (0, Offset(-.9, -.1)),
          (20.2, Offset(-.9, -.1)),
          (22, Offset(-.3, -1.8)),
          (22.8, Offset(-.3, -1.8)),
        ],
        t,
        then: 2.3,
        talk: who == 'b',
      ).copyWith(
        facing: t < 20.2 ? turnToward(-2.2, 2.8, _ease(18.6, 20, t)) : null,
      ),
      _treMan(4.4, .4, -1.4, t, who, nod: .18 * _pulse(1, 6, t)),
    ],
    bodies: [_treSlab(1.4, _ease(20.6, 25, t))],
  ),
);

// What is worth most.

final FilmShot _treGold = _taleShot(
  light: _treGoldLight,
  seconds: 25,
  set: _treGoldSet,
  from: const Shot(-3.4, -2.4, .4, .16, 4.4, y: 1),
  to: const Shot(.5, -1.6, -.3, .15, 9.6, y: 2),
  lines: const [
    FilmLine(2.4, 'b', 'Oh. Oh, that is a lot of gold.'),
    FilmLine(8.6, 'a', 'Worth the most. It has to be this.'),
    FilmLine(14.6, _treCap, 'Does it?'),
    FilmLine(19.4, '', 'At the far end, one more door stayed shut.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(4.4, .1),
        const Offset(-1.4, .1),
        0,
        6.4,
        t,
        then: turnToward(-2.2, 2.2, _ease(18, 20, t)),
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(7.4, .9),
        const Offset(.9, .3),
        1.6,
        8.4,
        t,
        then: turnToward(.4, -2.3, _ease(18.6, 20.6, t)),
        talk: who == 'b',
      ).copyWith(arms: .7 * _pulse(8.8, 12, t)),
      _walks(
        _treasureMarrow,
        const Offset(8, 1.8),
        const Offset(4.0, .7),
        8,
        13,
        t,
        then: -1.3,
        talk: who == _treCap,
      ),
    ],
    bodies: [_treSlab(0, 0)],
  ),
);

/// Where the cup stands on the stone before the door.
const _treOnPlinth = V3(0, 1.28, -2.1);

final FilmShot _treWeigh = _taleShot(
  light: _treGoldLight,
  seconds: 25,
  set: _treGoldSet,
  from: const Shot(-1.4, 0, .5, .05, 4.2, y: 1.8),
  to: const Shot(.1, -1.9, -.34, .1, 7.8, y: 2),
  lines: const [
    FilmLine(1.4, 'a', 'This golden face weighs more than I do.'),
    FilmLine(7.6, 'b', 'I tried the cup. The door does not care.'),
    FilmLine(14, '', 'Nothing moved. Not one stone.'),
    FilmLine(19.2, 'a', 'What is worth more than all of this?'),
  ],
  act: (t, a, b, who) {
    final (him, idol) = _holdsUp(
      _stands(
        a,
        -1.4,
        .1,
        turnToward(.3, .9, _ease(8, 9.4, t)),
        t,
        talk: who == 'a',
        nod: .1,
        bend: .14 + .05 * math.sin(t * 3),
      ),
      (at, face) => _treGoldThing(at, k: 1.5),
    );
    final (her, cup) = _holdsUp(
      _walks(
        b,
        const Offset(.9, .3),
        const Offset(1.0, -1.5),
        1,
        3.4,
        t,
        then: turnToward(-2.2, -.8, _ease(7, 8.4, t)),
        talk: who == 'b',
      ),
      (at, face) => _treGoldThing(at, cup: true, k: 1.4),
      take: 1 - _ease(4.6, 6, t),
      from: _treOnPlinth,
    );
    return _cut(
      actors: [him, her, _treMan(4.0, .7, -1.3, t, who)],
      bodies: [idol, cup, _treSlab(0, 0)],
    );
  },
);

final FilmShot _treHands = _taleShot(
  light: _treGoldLight,
  seconds: 27,
  set: _treGoldSet,
  from: const Shot(0, .2, .1, .06, 3.6, y: 1.65),
  to: const Shot(0, -2.2, -.32, .1, 9.4, y: 2.2),
  lines: const [
    FilmLine(1.4, 'b', 'Put it down. Give me your hand.'),
    FilmLine(7, 'a', 'That is not gold.'),
    FilmLine(11.4, 'b', 'No. It is not.'),
    FilmLine(17.4, '', 'And the great door rose.'),
  ],
  act: (t, a, b, who) {
    final (him, idol) = _holdsUp(
      _walks(
        a,
        const Offset(-1.4, .1),
        const Offset(-.85, .2),
        5,
        7,
        t,
        then: 1.5,
        talk: who == 'a',
        // Down it goes, next to all the rest.
      ).copyWith(bend: .5 * _pulse(1.8, 5, t), turn: .9 * _ease(15, 16.4, t)),
      (at, face) => _treGoldThing(at, k: 1.5),
      take: 1 - _ease(2.4, 3.8, t),
      from: const V3(-2.3, .42, .1),
    );
    return _cut(
      actors: [
        him,
        _walks(
          b,
          const Offset(.95, -1.2),
          const Offset(.85, .2),
          3,
          5,
          t,
          then: -1.5,
          talk: who == 'b',
        ).copyWith(turn: -.9 * _ease(15, 16.4, t)),
        _treMan(4.0, .7, -1.4, t, who),
      ],
      bodies: [
        idol,
        _treGoldThing(_treOnPlinth, cup: true, k: 1.4),
        _treSlab(0, _ease(14, 20, t)),
      ],
      air: t > 14 ? _sparkle(t, 0, -2.4) : const [],
    );
  },
);

// The chest.

final FilmShot _treChamber = _taleShot(
  light: _treDeepLight,
  seconds: 25,
  set: _treChamberSet,
  from: const Shot(0, -1.6, -.4, .26, 4.4, y: .8),
  to: const Shot(.5, -1.4, .32, .15, 9.6, y: 1.9),
  lines: const [
    FilmLine(2, '', 'Behind it lay one quiet room, and one old chest.'),
    FilmLine(9.6, _treCap, 'There it is. Forty years.'),
    FilmLine(15.2, 'b', 'Forty years you have been looking?'),
    FilmLine(20.4, _treCap, 'Looking. Waiting. Both.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7.8, 1.4),
        const Offset(-2.0, -.4),
        2,
        9,
        t,
        then: turnToward(2.0, 1.4, _ease(14, 15, t)),
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(7.6, -.8),
        const Offset(2.0, -.9),
        3,
        9,
        t,
        then: turnToward(-2.0, 1.0, _ease(13.6, 14.8, t)),
        talk: who == 'b',
      ),
      _walks(
        _treasureMarrow,
        const Offset(7.8, 2.6),
        const Offset(4.0, .2),
        4,
        9,
        t,
        then: -1.6,
        talk: who == _treCap,
      ),
    ],
    bodies: [_treLid(0)],
  ),
);

final FilmShot _treOpen = _taleShot(
  light: _treDeepLight,
  seconds: 27,
  set: _treChamberSet,
  from: const Shot(0, -1.2, .45, .12, 8, y: 1.6),
  to: const Shot(0, -1.45, -.04, .74, 3.5, y: .9),
  lines: const [
    FilmLine(1.4, 'a', 'Ready? Lift it together.'),
    FilmLine(8, 'b', 'No gold. Not a single coin.'),
    FilmLine(14.2, 'a', 'A spoon. A little shovel.'),
    FilmLine(20.4, 'b', 'And a letter.'),
  ],
  act: (t, a, b, who) {
    final (him, spoon) = _holdsUp(
      _stands(
        a,
        -1.6,
        -1.0,
        .9,
        t,
        talk: who == 'a',
        nod: .2,
        reach: .8 * _pulse(2, 7, t),
      ),
      (at, face) => _treTool(at, 1 - _ease(14, 15.4, t), spoon: true),
      take: _ease(13.8, 15.4, t),
      from: const V3(-.42, .22, -1.72),
    );
    final (her, letter) = _holdsUp(
      _stands(
        b,
        1.6,
        -1.0,
        -.9,
        t,
        talk: who == 'b',
        nod: .2,
        reach: .8 * _pulse(2, 7, t),
        seed: 2,
      ),
      (at, face) => _treLetter(at.x, at.y - .3, at.z),
      take: _ease(20, 21.6, t),
      from: const V3(0, .46, -1.4),
    );
    return _cut(
      actors: [him, her, _treMan(4.0, .2, -1.4, t, who)],
      bodies: [
        _treLid(_ease(3, 6, t)),
        if (t > 4) ...[
          ..._treFinds(spoon: false, letter: false),
          spoon,
          letter,
        ],
      ],
      air: t > 4 && t < 12 ? _sparkle(t, 0, -1.6) : const [],
    );
  },
);

/// The letter in the hands of the first of the two, the other one beside.
Moment _treReads(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who,
  Actor man, {
  double turn = 0,
}) {
  final (holder, letter) = _holdsUp(
    _stands(
      a,
      -1.9,
      -.3,
      .3,
      t,
      talk: who == 'a',
      nod: .16 * (1 - turn),
      turn: .9 * turn,
    ),
    (at, face) => _treLetter(at.x, at.y - .5, at.z),
    up: -.05,
    out: .1,
  );
  return _cut(
    actors: [
      holder,
      _stands(
        b,
        -.4,
        -.2,
        turnToward(-.5, 1.1, turn),
        t,
        talk: who == 'b',
        nod: .14 * (1 - turn),
        seed: 2,
      ),
      man,
    ],
    bodies: [letter, _treLid(1), ..._treFinds(letter: false)],
  );
}

final FilmShot _treRead = _taleShot(
  light: _treDeepLight,
  seconds: 28,
  set: _treReadSet,
  from: const Shot(-1.7, .2, .06, .05, 2.8, y: 1.5),
  to: const Shot(.5, -1, -.4, .14, 9, y: 1.8),
  lines: const [
    FilmLine(1.4, 'a', '\u201cIf you have found this, well done.\u201d'),
    FilmLine(
      7.6,
      'a',
      '\u201cYou have come farther than most ever will.\u201d',
    ),
    FilmLine(15, 'a', '\u201cBefore you leave, one last question.\u201d'),
    FilmLine(21.6, 'b', 'Read it. What is it?'),
  ],
  act: (t, a, b, who) => _treReads(
    t,
    a,
    b,
    who,
    // He knows every word of it.
    _treMan(3.6, .3, turnToward(-1.2, .5, _ease(12, 14, t)), t, who, nod: .16),
  ),
);

final FilmShot _treQuestion = _taleShot(
  light: _treDeepLight,
  seconds: 26,
  set: _treReadSet,
  from: const Shot(-.6, -.8, .5, .12, 8.8, y: 1.8),
  to: const Shot(2.0, -.1, -.24, .03, 4.8, y: 2.1),
  lines: const [
    FilmLine(
      1.4,
      'a',
      '\u201cWhat will you do with what belongs to the whole world?\u201d',
    ),
    FilmLine(9, 'b', 'That is the whole question?'),
    FilmLine(15, _treCap, 'It was the only one I had.'),
    FilmLine(21, 'a', 'That you had?'),
  ],
  act: (t, a, b, who) => _treReads(
    t,
    a,
    b,
    who,
    _walks(
      _treasureMarrow,
      const Offset(3.6, .3),
      const Offset(2.6, .1),
      10,
      12.4,
      t,
      then: -1.1,
      talk: who == _treCap,
    ),
    turn: _ease(14, 15.6, t),
  ),
);

// Who drew the map.

final FilmShot _treTruth = _taleShot(
  light: _treDeepLight,
  seconds: 27,
  set: _treRelicSet,
  from: const Shot(2.2, 0, -.5, .03, 4.2, y: 2.15),
  to: const Shot(.3, -2.2, .3, .12, 9.4, y: 2.1),
  lines: const [
    FilmLine(1.4, 'b', 'Captain. You wrote this letter.'),
    FilmLine(7.4, _treCap, 'I found this place forty years ago.'),
    FilmLine(13.8, _treCap, 'The gold is the least of what is here.'),
    FilmLine(20.6, 'a', 'So you were never searching for it.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, -1.9, -.2, 1.4, t, talk: who == 'a'),
      _stands(b, -.4, -.1, 1.4, t, talk: who == 'b', seed: 2),
      _roams(
        _treasureMarrow,
        const [
          (0, Offset(2.6, .1)),
          (12, Offset(2.6, .1)),
          (14.4, Offset(3.0, -2.2)),
          (15.4, Offset(3.0, -2.2)),
        ],
        t,
        then: -.8,
        talk: who == _treCap,
      ).copyWith(
        facing: t < 12 ? turnToward(-1.0, 3.0, _ease(10.8, 12, t)) : null,
        reach: .9 * _pulse(15, 21, t),
        rightArm: .1,
      ),
    ],
    bodies: [_treLid(1), ..._treFinds()],
  ),
);

/// A little drum with its sticks, from the shelf.
Body _treToy(V3 at, double t) {
  final polys = <Poly>[];
  void box(double x0, double x1, double y0, double y1, double d, int c) =>
      addBox(
        polys,
        V3(at.x + x0, at.y + y0, at.z - d),
        V3(at.x + x1, at.y + y1, at.z + d),
        Color(0xFF000000 | c),
      );
  // A wooden horse on wheels.
  box(-.3, .3, -.06, .16, .1, 0x9A6A43);
  box(.2, .36, .1, .42, .08, 0x9A6A43);
  box(.32, .5, .28, .42, .07, 0x9A6A43);
  box(-.36, -.28, -.02, .14, .05, 0x3E2A22);
  box(.12, .22, .16, .44, .05, 0x3E2A22);
  box(-.12, .1, .14, .2, .11, 0xE5484D);
  for (final x in [-.22, .22]) {
    box(x - .1, x + .1, -.24, -.06, .13, 0xC9A23E);
  }
  return Body(polys);
}

final FilmShot _treStory = _taleShot(
  light: _treDeepLight,
  seconds: 27,
  set: _treShelfSet,
  from: const Shot(-.7, -3.0, .3, .05, 4.6, y: 2.6),
  to: const Shot(-.6, -1.6, -.4, .08, 7.8, y: 2),
  lines: const [
    FilmLine(1.4, _treCap, 'Cups, drums, toys. Their whole lives are here.'),
    FilmLine(8.2, _treCap, 'Hunters would break it all to get the gold.'),
    FilmLine(15, _treCap, 'So I made riddles, and a silly legend.'),
    FilmLine(21.4, 'b', 'To keep the wrong ones out.'),
  ],
  act: (t, a, b, who) {
    final (man, toy) = _holdsUp(
      _stands(
        _treasureMarrow,
        -3.1,
        -2.0,
        .9,
        t,
        talk: who == _treCap,
        seed: 4,
        nod: .16 * _pulse(8, 14, t),
      ),
      (at, face) => _treToy(at, t),
    );
    return _cut(
      actors: [
        man,
        _walks(
          a,
          const Offset(2.6, -.2),
          const Offset(.7, -1.3),
          6,
          8.6,
          t,
          then: -1.6,
          talk: who == 'a',
        ),
        _walks(
          b,
          const Offset(4.2, .8),
          const Offset(1.9, .1),
          6,
          8.6,
          t,
          then: -1.9,
          talk: who == 'b',
        ),
      ],
      bodies: [toy],
    );
  },
);

final FilmShot _treMenu = _taleShot(
  light: _treOnceLight,
  seconds: 26,
  set: _treOnceSet,
  gloom: .35,
  from: const Shot(4.4, -.95, .12, .95, 2.4, y: .95),
  to: const Shot(1.0, -1.1, -.3, .12, 9, y: 1.8),
  lines: const [
    FilmLine(1.4, _treCap, 'Then I drew a map on the back of a menu.'),
    FilmLine(8, 'b', 'Where you eat every single evening.'),
    FilmLine(14.2, _treCap, 'And I waited for someone to spill something.'),
    FilmLine(21, 'b', 'You are welcome.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _sits(
        _treasureMarrow,
        4.4,
        -2.1,
        0,
        t,
        seed: 4,
        nod: .28 - .3 * _ease(13, 15, t),
        turn: -.6 * _ease(13.6, 15, t),
        reach: .7 + .06 * math.sin(t * 5) * (1 - _ease(12, 13, t)),
      ),
      // And in they come, for the first time.
      _walks(
        a,
        const Offset(-7.4, 2.8),
        const Offset(-1.2, 1.5),
        13,
        18,
        t,
        then: 2.8,
      ),
      _walks(
        b,
        const Offset(-7.8, 1.2),
        const Offset(-3.0, 1.2),
        13.4,
        18,
        t,
        then: 2.8,
        talk: who == 'b',
      ).copyWith(turn: -.8 * _ease(19, 20.4, t)),
    ],
    bodies: [
      _treSheet(4.4, .92, -1.0, flat: true, stain: 0, shown: _ease(-3, 10, t)),
      _treSign(),
    ],
  ),
);

final FilmShot _treWhy = _taleShot(
  light: _treDeepLight,
  seconds: 26,
  set: _treChamberSet,
  from: const Shot(.4, -1.4, .5, .2, 9.8, y: 1.8),
  to: const Shot(1.7, .3, -.22, .04, 4.8, y: 2.1),
  lines: const [
    FilmLine(1.4, 'a', 'And that is why you kept leaving us.'),
    FilmLine(7.8, _treCap, 'To see if you could manage without me.'),
    FilmLine(14.4, _treCap, 'You managed. Every single time.'),
    FilmLine(20.4, 'b', 'Even without your whispering.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, -.4, .3, 1.2, t, talk: who == 'a'),
      _stands(
        b,
        1.2,
        .3,
        1.0,
        t,
        talk: who == 'b',
        seed: 2,
        reach: .9 * _pulse(20, 25, t),
        left: 0,
      ),
      _roams(
        _treasureMarrow,
        const [
          (0, Offset(5.4, -1.4)),
          (4.6, Offset(5.4, -1.4)),
          (7.4, Offset(3.1, .5)),
          (8.2, Offset(3.1, .5)),
        ],
        t,
        then: -1.1,
        talk: who == _treCap,
      ),
    ],
    bodies: [_treLid(1), ..._treFinds()],
  ),
);

// A small tree.

final FilmShot _trePlant = _taleShot(
  light: _treRuinLight,
  seconds: 27,
  set: _treRuinSet,
  from: const Shot(-.4, .8, .35, .3, 5, y: 1.3),
  to: const Shot(.2, -2.4, -.3, .1, 12.5, y: 3),
  lines: const [
    FilmLine(1.4, _treCap, 'Here. The shovel. It was always for planting.'),
    FilmLine(8.2, 'b', 'Right here, where the sun comes in.'),
    FilmLine(14.6, 'a', 'I will hold it straight while you dig.'),
    FilmLine(21, '', 'They planted a small tree outside the temple.'),
  ],
  act: (t, a, b, who) {
    final dig = _pulse(8, 14, t) * math.sin(t * 3).abs();
    Body spade(V3 at, double face) => _treShovel(at.x, at.y - .7, at.z);
    var man = _treMan(2.3, .4, -1.3, t, who);
    var her = _stands(
      b,
      .3,
      .4,
      turnToward(1.2, -.7, _ease(6, 7.4, t)),
      t,
      talk: who == 'b',
      nod: .2 * dig,
      seed: 2,
    );
    final Body shovel;
    if (t < 4.5) {
      (man, shovel) = _holdsUp(man, spade);
    } else {
      (her, shovel) = _holdsUp(
        her,
        spade,
        up: -.25 * dig,
        take: _ease(4.5, 6, t),
        from: const V3(1.6, 1.45, .6),
      );
    }
    // The tree waits in his arms until there is a hole for it.
    final (him, tree) = _holdsUp(
      _stands(
        a,
        -1.9,
        .5,
        .8,
        t,
        talk: who == 'a',
        nod: .15,
        bend: .3 * _pulse(13, 21, t),
      ),
      (at, face) => _treSapling(at.x, at.z, .8, y: at.y - .5),
      take: 1 - _ease(14, 15.6, t),
      from: const V3(-.8, .5, 1.5),
    );
    return _cut(
      actors: [him, her, man],
      bodies: [shovel, tree, if (t > 8.6) _treHole(_ease(8.6, 14, t))],
    );
  },
);

/// Loose earth where they dig.
Body _treHole(double k) {
  final polys = <Poly>[];
  void box(double x, double z, double w, double h, int c) => addBox(
    polys,
    V3(x - w, 0, z - w * .8),
    V3(x + w, h, z + w * .8),
    Color(0xFF000000 | c),
  );
  box(-.8, 1.5, .5 * k + .1, .03, 0x4E3626);
  box(-.05, 1.8, .34 * k + .05, .26 * k, 0x6B4A33);
  return Body(polys);
}

final FilmShot _treKeep = _taleShot(
  light: _treDeepLight,
  seconds: 27,
  set: _treChamberSet,
  from: const Shot(0, -1.2, .45, .16, 9, y: 1.7),
  to: const Shot(0, -1.5, -.1, .5, 3.9, y: 1.1),
  lines: const [
    FilmLine(1.4, 'b', 'I am leaving the napkin from that dinner.'),
    FilmLine(8, 'a', 'And a new letter, for whoever comes next.'),
    FilmLine(15, '', 'They put both of them into the chest.'),
    FilmLine(21, 'b', 'And the gold stays exactly where it is.'),
  ],
  act: (t, a, b, who) {
    final [one, two] = _treBeside(a, b, t, who);
    final (him, letter) = _holdsUp(
      one,
      (at, face) => _treLetter(at.x, at.y - .3, at.z),
      take: 1 - _ease(14.6, 16.6, t),
      from: const V3(-.4, .42, -1.5),
    );
    final (her, napkin) = _holdsUp(
      two,
      (at, face) => _treSheet(
        at.x,
        at.y - .3,
        at.z,
        shown: 0,
        stain: .5,
        face: face * (1 - _ease(12.4, 14.4, t)),
        k: .8,
      ),
      take: 1 - _ease(12.4, 14.4, t),
      from: const V3(.36, .36, -1.75),
    );
    return _cut(
      actors: [him, her, _treMan(4.4, .4, -1.2, t, who)],
      bodies: [
        _treLid(1 - _ease(22.5, 25.4, t)),
        if (t < 24.6) ...[letter, napkin],
      ],
      air: t > 17 && t < 23 ? _sparkle(t, 0, -1.6) : const [],
    );
  },
);

final FilmShot _treFarewell = _taleShot(
  light: _treRuinLight,
  seconds: 28,
  set: _treRuinSet,
  from: const Shot(2.0, .4, -.5, .03, 4.4, y: 2.15),
  to: const Shot(3.2, -2.6, .32, .1, 14.5, y: 3.2),
  lines: const [
    FilmLine(1.4, _treCap, 'Well. I suppose my job is finally finished.'),
    FilmLine(8, 'b', 'Will we see you at the restaurant?'),
    FilmLine(13.8, _treCap, 'Somebody has to eat that soup.'),
    FilmLine(20.6, '', 'He tipped his hat and walked into the green.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, -1.6, .5, 1.3, t, talk: who == 'a'),
      _stands(
        b,
        .1,
        .2,
        1.3,
        t,
        talk: who == 'b',
        seed: 2,
        arms: 1.1 * _ease(20, 21, t),
        right: .2,
      ),
      _roams(
        _treasureMarrow,
        const [
          (0, Offset(2.3, .4)),
          (18.6, Offset(2.3, .4)),
          (27, Offset(10.5, -3.6)),
        ],
        t,
        talk: who == _treCap,
      ).copyWith(
        facing: t < 18.6 ? turnToward(-1.1, 1.6, _ease(17.6, 18.6, t)) : null,
        nod: .4 * _pulse(16, 17.6, t),
      ),
    ],
    bodies: [_treSapling(-.8, 1.5, .8), _treHole(1)],
  ),
);

// A new map.

final FilmShot _treNewMap = _taleShot(
  light: _treRestLight,
  seconds: 25,
  set: _trePotSet,
  from: const Shot(0, .02, -.08, 1.0, 2.0, y: .93),
  to: const Shot(1.5, -1, .28, .13, 8, y: 1.8),
  lines: const [
    FilmLine(1.4, '', 'Back at their table, they opened the old menu.'),
    FilmLine(7.8, 'a', 'There is still room on the back.'),
    FilmLine(13.4, 'b', 'Draw the river first.'),
    FilmLine(18.8, '', 'Together, they drew a new map.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _treDiner(
        a,
        -.95,
        t,
        who == 'a',
        turn: .25,
        nod: .22,
        reach: .7 + .05 * math.sin(t * 6),
      ),
      _treDiner(b, .95, t, who == 'b', turn: -.25, nod: .18, reach: .6),
      // Somebody has to eat that soup.
      _treCorner(t, turn: -.5 * _ease(12, 14, t)),
      ..._treFolk(t),
    ],
    bodies: [
      _treOnTable(stain: .7, shown: _ease(2, 16, t)),
      _treSign(),
    ],
  ),
);

final FilmShot _treYears = _taleShot(
  light: _treRestLight,
  seconds: 27,
  set: _treYearsSet,
  from: const Shot(.6, -1, -.4, .12, 8.6, y: 1.7),
  to: const Shot(0, 0, .05, .92, 2.5, y: .95),
  lines: const [
    FilmLine(1.4, '', 'Many years later. The same table.'),
    FilmLine(9, 'Little one', 'Oops. My juice!'),
    FilmLine(15.4, '', 'And there, on the back, was a map.'),
    FilmLine(21.4, 'Little one', 'Do you think it is real?'),
  ],
  shade: (t) => _ease(25.6, 26.4, t),
  act: (t, a, b, who) {
    final (waiter, tray) = _treServes(t, const [
      (0, Offset(7.8, 2.2)),
      (6, Offset(-2.4, 2.2)),
      (10, Offset(-7.8, .4)),
    ], 0);
    return _cut(
      actors: [
        for (final (i, x) in const [-.95, .95].indexed)
          _sits(
            _kid(i + 3),
            x,
            -1.15,
            0,
            t,
            y: 1.05,
            seed: i * 2.0,
            turn: x < 0 ? .3 : -.3,
            nod: .2 * _ease(12, 14, t),
            reach: .4 + (i == 0 ? .7 * _pulse(7, 10, t) : 0),
            talk: who == 'Little one' && (i == 0) == (t < 15),
          ).copyWith(size: _childSize),
        waiter,
      ],
      bodies: [
        tray,
        _treOnTable(stain: _ease(9, 13, t), shown: _ease(12, 18, t)),
        _treSign(),
      ],
    );
  },
);

// --- the film -------------------------------------------------------------------------

final _treasureFilm = Film(
  'treasure',
  'The Treasure That Was Never Lost',
  'Adventure',
  'Spilled tea, a map on the back of a menu, and an old captain in a big hat '
      'who seems to know the way a little too well.',
  const Color(0xFF2F7A5A),
  [
    _treArrive,
    _treOrder,
    _treSpill,
    _treDrawing,
    _treMatch,
    _treCaptain,
    _treOffer,
    _treJungle,
    _treTreeBent,
    _treGone,
    _treSolve,
    _treRiver,
    _treStones,
    _treFarBank,
    _treBridge,
    _treCross,
    _treMiddle,
    _treAcross,
    _treTemple,
    _treDoors,
    _treRiddleOne,
    _treRiddleTwo,
    _treRiddleThree,
    _treGold,
    _treWeigh,
    _treHands,
    _treChamber,
    _treOpen,
    _treRead,
    _treQuestion,
    _treTruth,
    _treStory,
    _treMenu,
    _treWhy,
    _trePlant,
    _treKeep,
    _treFarewell,
    _treNewMap,
    _treYears,
    _credits('The Treasure That Was Never Lost', const [
      'Captain Marrow: as himself',
      'The tea: also as itself',
    ]),
  ],
  parts: [
    (_treArrive, 'Dinner for Two'),
    (_treSpill, 'The Spilled Tea'),
    (_treCaptain, 'The Man in the Hat'),
    (_treJungle, 'The Bent Tree'),
    (_treRiver, 'The Seventh Stone'),
    (_treBridge, 'The Rope Bridge'),
    (_treTemple, 'The Temple'),
    (_treDoors, 'Three Riddles'),
    (_treGold, 'What Is Worth Most'),
    (_treChamber, 'The Old Chest'),
    (_treTruth, 'Who Drew the Map'),
    (_trePlant, 'A Small Tree'),
    (_treNewMap, 'A New Map'),
  ],
);

final double _treasurePoster = _treasureFilm.startOf(_treMiddle) + 14;

// --- the faces ------------------------------------------------------------------------

const _treasureFaces = <String>[
  'calm calm glad',
  'think/glad/calm glad/sly/calm sly/glad/calm happy/happy/calm',
  'glad/happy/calm shock/shock/think shock/scared/think worry/sad/sly',
  'shock/think/sly think/think/sly doubt/think/sly doubt/sly/sly',
  'think/think/sly doubt/hope/sly think/hope/sly glad/happy/sly',
  'think/think/hope shock/doubt/glad think/shock/glad doubt/think/happy',
  'think/glad/glad doubt/think/think think/think/sly glad/glad/happy',
  'glad/hope/brave hope/hope/calm calm/calm/sly doubt/think/sly',
  'doubt/think/calm think/hope/calm calm/worry/sly doubt/doubt/sly',
  'calm worry/worry/calm worry/worry brave/brave',
  'think/think/sly think/brave/sly glad/happy/glad brave/brave/glad',
  'calm/calm/glad doubt/shock/calm think/doubt/sly sly/laugh/laugh',
  'brave/worry/calm doubt/worry/calm think/think/sly shock/shock/sly',
  'think/think/calm sly/think/glad think/doubt/sly doubt/doubt/sly',
  'worry/scared/calm doubt/worry/glad shock/scared/sly doubt/doubt/laugh',
  'brave/scared brave/worry worry/laugh/calm brave/worry',
  'worry/scared brave/laugh worry/scared love/soft',
  'glad/glad think/shock sly/think brave/brave',
  'hope/hope shock/happy brave/hope think/doubt',
  'think/think/glad doubt/think/happy think/doubt/sly doubt/doubt/sly',
  'think/think/think think/think/calm glad/happy/glad happy/happy/glad',
  'think/think/think think/think/calm doubt/doubt/shock think/sly/sly',
  'think/think/think think/think/calm sly/glad/sly shock/happy/glad',
  'shock/shock/calm think/shock/calm think/doubt/sly doubt/think/sly',
  'strain/think/calm think/tired/calm sad/sad/calm think/think/hope',
  'think/soft/calm soft/love/hope love/love/moved happy/happy/moved',
  'hope/hope/moved shock/shock/moved think/think/moved soft/soft/soft',
  'brave/hope/hope shock/doubt/moved think/think/soft think/hope/soft',
  'soft/think/moved moved/soft/moved think/think/hope hope/hope/hope',
  'think/think/hope think/doubt/soft think/think/soft shock/shock/sly',
  'think/shock/soft shock/think/soft soft/soft/moved doubt/think/glad',
  'think/think/dream think/worry/worry think/think/sly soft/soft/glad',
  'shock/glad/glad glad/sly/glad happy/glad/sly laugh/laugh/laugh',
  'think/glad/glad glad/glad/happy happy/happy/happy laugh/sly/laugh',
  'glad/glad/soft hope/happy/soft soft/love/moved love/love/moved',
  'soft/moved soft/soft love/love happy/glad',
  'soft/soft/moved hope/hope/glad glad/happy/happy moved/moved/soft',
  'glad/glad love/glad glad/happy love/love',
  'calm/calm/happy calm/calm/shock calm/calm/think calm/calm/hope',
  'happy',
];

// --- the places -----------------------------------------------------------------------

_Walls _treStoneWalls(int wall, int dado, int ceiling, int beam) =>
    _Walls(8.6, -3.6, 6, wall, dado, ceiling, beam);

/// Trees and ferns round a clearing, none of them in the way.
const _treGreenery = [
  On('treasure_tree', -9.0, -1.4),
  On('treasure_tree', -8.0, -5.6, k: 1.2),
  On('treasure_tree', -2.6, -6.4, k: 1.1),
  On('treasure_tree', 1.8, -7.2),
  On('treasure_tree', 8.8, -4.8, k: 1.2),
  On('treasure_tree', 10.4, -1.0),
  On('treasure_tree', 13.0, -3.6),
  On('treasure_fern', -7.0, -1.2),
  On('treasure_fern', -3.8, -3.6, k: 1.3),
  On('treasure_fern', 1.0, -3.8),
  On('treasure_fern', 7.6, -2.2, k: 1.2),
  On('treasure_fern', -6.4, 2.6),
  On('treasure_fern', 6.6, 2.8),
  On('mushrooms', -1.0, -2.8),
  On('mushrooms', 4.4, 2.2),
  On('wildflowers', -4.6, 2.4),
  On('wildflowers', 8.4, .0),
  On('tufts', 1.4, 2.4),
  On('tufts', -8.4, 2.2),
];

/// The gorge under the bridge: its two walls, the river far below, and then the
/// ground on both sides over them.
List<Poly> _treGorge(FilmShot s) {
  final out = <Poly>[];
  void quad(List<V3> at, V3 behind, int c) {
    final q = Poly.from(at, behind, Color(0xFF000000 | c), Finish.flat);
    if (q != null) out.add(q);
  }

  void floor(double x0, double x1, double y, int c, [double z0 = -70]) => quad(
    [V3(x0, y, 40), V3(x1, y, 40), V3(x1, y, z0), V3(x0, y, z0)],
    V3(x0, y - 1, 0),
    c,
  );
  floor(-4.6, 4.6, -11, 0x2E6E9A);
  for (var i = 0; i < 12; i++) {
    final x = -3.4 + 6.4 * _rnd(i, 3.1), z = -26.0 + i * 3.2;
    quad(
      [
        V3(x, -10.98, z),
        V3(x + .5, -10.98, z),
        V3(x + .5, -10.98, z - 2),
        V3(x, -10.98, z - 2),
      ],
      V3(x, -12, z),
      0xBFE4F2,
    );
  }
  for (final s in [-1.0, 1.0]) {
    for (final (i, c) in const [
      0xB07A52,
      0x9A6846,
      0x86583C,
      0x6E4834,
      0x563A2E,
    ].indexed) {
      final y = -i * 2.2;
      quad(
        [
          V3(s * 4.6, y, 40),
          V3(s * 4.6, y - 2.2, 40),
          V3(s * 4.6, y - 2.2, -70),
          V3(s * 4.6, y, -70),
        ],
        V3(s * 9, y, 0),
        c,
      );
    }
    floor(math.min(s * 4.6, s * 80), math.max(s * 4.6, s * 80), 0, 0x86944E);
    floor(
      math.min(s * 4.6, s * 5.0),
      math.max(s * 4.6, s * 5.0),
      .002,
      0xC9A06A,
    );
  }
  // The path to the bridge and on.
  for (final (a, b) in [(-40.0, -4.6), (4.6, 40.0)]) {
    quad(
      [V3(a, .004, 1.2), V3(b, .004, 1.2), V3(b, .004, -.4), V3(a, .004, -.4)],
      V3(a, -1, 0),
      0xC2A06C,
    );
  }
  return out;
}

_Place? _treasurePlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  if (has('treasure_restwall')) {
    final once = has('treasure_drawtable');
    return _Place(
      'treasure_rest$once',
      walls: const _Walls(
        8.6,
        -3.6,
        5.6,
        0x8A4B3A,
        0x5A3426,
        0xC9A57A,
        0x4A2C1E,
        stripe: 0x955442,
      ),
      patches: [
        ..._boards(8.6, -3.6, 0x8E6242, 0x84593B, 0x5E4430),
        ..._carpet(once ? -1.6 : 0, -.3, 3.0, 1.9, 0x7A2F3F, 0xC9A23E),
      ],
      glows: const [(0, 0, 3.6, 0xFFD890, .3), (5, -1, 2.8, 0xFFB868, .3)],
      things: const [
        On('nightwindow', 1.0, -3.4),
        On('curtainrose', 1.0, -3.28),
        On('nightwindow', 6.8, -3.4),
        On('curtainrose', 6.8, -3.28),
        On('wallclock', 3.6, -3.35),
        On('painting', -6.6, -3.3, y: .3),
        On('sconce', -1.2, -3.35),
        On('treasure_smalltable', -6.0, 2.6),
        On('floorplant', -8.0, -2.8),
        On('floorplant', 8.0, -1.0),
        On('tallbooks', 7.8, 1.6, r: -_pi / 2),
        On('pendant', -2.6, -.6),
        On('pendant', 5.0, -.8),
        On('pendant', -5.8, -1.4),
        On('cabinet', 3.2, -3.0),
      ],
    );
  }
  if (has('treasure_templewall')) {
    final kind = has('treasure_carved1')
        ? 1
        : has('treasure_carved2')
        ? 2
        : has('treasure_carved3')
        ? 3
        : 0;
    return _Place(
      'treasure_temple_hall$kind',
      walls: _treStoneWalls(0x5C5F54, 0x4A4C43, 0x3A3C35, 0x6E5A34),
      patches: [
        ..._tiles(8.6, -3.6, 1.6, 0x6C685C, 0x625F54),
        // Water that has run through here all day, for a thousand years.
        if (kind == 1) ...[
          (-4.6, -3.2, -.4, -2.3, 0x4A4C43),
          (-4.4, -3.1, -.6, -2.4, 0x3E8FC8),
          (-3.6, -2.9, -2.6, -2.8, 0x9AD4EE),
          (-1.8, -2.7, -1.0, -2.6, 0x9AD4EE),
        ],
        // Sand, for whoever walks.
        if (kind == 2) ...[
          (-8.4, -2.0, 3.0, 2.2, 0x9A8A66),
          (-8.0, -1.8, 2.6, 2.0, 0xA8976F),
        ],
        if (kind == 3) ...[
          (-.4, -3.4, 3.2, 6, 0x7A2F3F),
          (-.1, -3.4, 2.9, 6, 0x943C4C),
        ],
      ],
      glows: const [
        (-6.0, -2.0, 2.6, 0xFFA050, .36),
        (6.0, -2.0, 2.6, 0xFFA050, .36),
      ],
      things: const [
        On('treasure_brazier', -5.6, -2.7),
        On('treasure_brazier', 5.6, -2.7),
        On('treasure_brazier', -7.4, .8),
        On('treasure_brazier', 7.4, .8),
        On('treasure_banner', -6.6, -3.4),
        On('treasure_banner', 6.8, -3.4),
        On('treasure_idol', 7.0, -2.2, k: .9),
        On('treasure_idol', -7.0, -2.0, k: .9),
        On('rocks', -7.4, 2.4, k: .5),
        On('rocks', 7.6, 2.6, k: .5),
      ],
      moves: (t, s) => _fireflies(t, n: 6, c: 0xFFC070, wide: 7),
    );
  }
  if (has('treasure_goldwall')) {
    return _Place(
      'treasure_gold_room',
      walls: _treStoneWalls(0x5E4C2C, 0x46381F, 0x32281A, 0xC9A23E),
      patches: _tiles(8.6, -3.6, 1.6, 0x7A6A48, 0x6F6042),
      glows: const [
        (-3.2, -1.8, 3.0, 0xFFD75A, .34),
        (3.3, -1.8, 3.0, 0xFFD75A, .34),
      ],
      things: const [
        On('treasure_gold', -7.0, -2.6),
        On('treasure_gold', 7.0, -2.6),
        On('treasure_gold', -7.2, 1.8, k: .8),
        On('treasure_gold', 7.0, 3.2, k: .8),
        On('treasure_banner', -5.4, -3.4),
        On('treasure_banner', 5.4, -3.4),
      ],
      moves: (t, s) => _fireflies(t, n: 12, c: 0xFFE07A, wide: 7),
    );
  }
  if (has('treasure_deepwall')) {
    return _Place(
      'treasure_chamber',
      walls: _treStoneWalls(0x3C4666, 0x2E3650, 0x1E2434, 0xA8843E),
      patches: [
        ..._tiles(8.6, -3.6, 1.6, 0x5C6068, 0x54585F),
        ..._carpet(0, 1.4, 1.5, 3.4, 0x6A2F4A, 0xC9A23E),
      ],
      glows: const [
        (0, -1.4, 3.4, 0xFFE9A8, .34),
        (-3.8, -2.3, 2.8, 0xFFA050, .36),
        (3.8, -2.3, 2.8, 0xFFA050, .36),
      ],
      things: const [
        On('treasure_relics', 0, -3.2, k: 1.3),
        On('treasure_relics', -6.0, -3.1, k: 1.2),
        On('treasure_relics', 6.0, -3.1, k: 1.2),
        On('treasure_banner', -3.2, -3.4),
        On('treasure_banner', 3.2, -3.4),
        On('treasure_drum', -6.6, -1.6),
        On('treasure_idol', 7.2, -1.4, k: .8),
        On('treasure_brazier', -7.2, 1.4),
        On('treasure_brazier', 7.2, 1.4),
        On('treasure_gold', -7.0, 3.4, k: .5),
      ],
      moves: (t, s) => _fireflies(t, n: 14, c: 0xFFE9A8, wide: 6),
    );
  }
  if (has('treasure_roots') ||
      has('treasure_waymark') ||
      has('treasure_stump')) {
    final fork = has('treasure_waymark');
    return _Place(
      'treasure_jungle$fork',
      patches: [
        (-16, -.4, 16, 1.8, 0x9A7A4E),
        (-16, -.2, 16, 1.6, 0xA8875A),
        if (fork) ...[
          for (var i = 0; i < 9; i++)
            (1.4 + i * 1.2, -.6 - i * .7, 3.4 + i * 1.2, .5 - i * .7, 0xA8875A),
        ],
        for (var i = 0; i < 22; i++)
          (
            -14.0 + 28 * _rnd(i, 2.3),
            -8.0 + 14 * _rnd(i, 4.1),
            -13.0 + 28 * _rnd(i, 2.3),
            -7.6 + 14 * _rnd(i, 4.1),
            i.isEven ? 0x5C9A54 : 0x3E763C,
          ),
      ],
      things: _treGreenery,
      far: (s) => [
        ..._hills(s, 0x4C8A58, at: 30, high: 7),
        ..._wood(s, const [0x2F7A44, 0x3D9152, 0x256338], at: 13, count: 34),
      ],
      moves: (t, s) => [
        ..._birds(t, c: 0xC2432F, n: 6, high: 5),
        ..._fireflies(t, n: 8, c: 0xF7F2A0),
      ],
    );
  }
  if (has('treasure_stones')) {
    return _Place(
      'treasure_river',
      patches: [
        (-2.4, -30, 4.8, 12, 0xD9C79C),
        (-1.9, -30, 4.3, 12, 0x3E8FC8),
        for (var i = 0; i < 20; i++)
          (
            -1.7 + 4.6 * _rnd(i, 3.7),
            -16.0 + i * 1.3,
            -.9 + 4.6 * _rnd(i, 3.7),
            -15.86 + i * 1.3,
            0x9AD4EE,
          ),
        (-16, .1, -2.4, 1.3, 0xA8875A),
        (4.8, .1, 18, 1.3, 0xA8875A),
      ],
      things: [
        for (final o in _treGreenery)
          if (o.x < -3 || o.x > 5.4) o,
        const On('treasure_tree', 6.4, -6.8),
        const On('treasure_tree', -4.4, -7.0, k: 1.1),
        const On('reeds', -2.8, -1.6),
        const On('reeds', 5.2, -1.4),
        const On('reeds', -2.7, 2.6),
        const On('ducks', 1.2, -4.2),
      ],
      far: (s) => [
        ..._hills(s, 0x4C8A58, at: 30, high: 5),
        ..._wood(s, const [0x2F7A44, 0x3D9152], at: 17, count: 22),
      ],
      moves: (t, s) => [
        ..._birds(t),
        ..._clouds(t),
        // The water runs, and carries a leaf or two along.
        for (var i = 0; i < 4; i++)
          () {
            final z = (t * .8 + i * 3.7) % 15 - 9;
            return _drop(
              -1.2 + i * 1.5 + .2 * math.sin(t + i),
              z,
              i.isEven ? 0x7DD672 : 0xF2C14E,
            );
          }(),
      ],
    );
  }
  if (has('treasure_planks')) {
    final over = has('treasure_idol');
    return _Place(
      'treasure_bridge$over',
      things: const [
        On('rocks', -5.6, -2.0, k: .7),
        On('rocks', 5.8, -2.4, k: .8),
        On('rocks', -5.8, 2.8, k: .5),
        On('treasure_tree', -9.4, -4.6),
        On('treasure_tree', -7.2, -2.6),
        On('treasure_tree', 8.0, -4.8),
        On('treasure_tree', 12.0, -2.8, k: 1.2),
        On('treasure_tree', -12.4, -1.6, k: 1.2),
        On('treasure_fern', -6.6, -1.2, k: 1.3),
        On('treasure_fern', 6.8, -1.2, k: 1.2),
        On('treasure_fern', 10.0, 1.8),
      ],
      far: (s) => [
        ..._hills(s, 0x7A6A78, at: 30, high: 8),
        ..._treGorge(s),
        if (over)
          ..._afar(const [On('treasure_temple', 9, -21, k: 1.3)], s, .22),
      ],
      moves: (t, s) => [
        ..._birds(t, high: 5, n: 6),
        ..._clouds(t, c: 0xFFF1DE),
      ],
    );
  }
  if (has('treasure_temple')) {
    return _Place(
      'treasure_ruin',
      patches: [
        (-1.6, -4.0, 1.6, 12, 0x9A9478),
        (-1.2, -4.0, 1.2, 12, 0xAAA488),
        for (var i = 0; i < 9; i++)
          (-1.6, -3.6 + i * 1.5, 1.6, -3.52 + i * 1.5, 0x847E64),
      ],
      things: const [
        On('treasure_brazier', -2.2, -2.8),
        On('treasure_brazier', 2.2, -2.8),
        On('treasure_tree', -9.6, -1.0),
        On('treasure_tree', 9.8, -1.4),
        On('treasure_tree', -7.4, -4.6, k: 1.2),
        On('treasure_tree', 7.6, -4.8, k: 1.2),
        On('treasure_fern', -5.6, -2.0, k: 1.3),
        On('treasure_fern', 5.8, -2.2, k: 1.3),
        On('treasure_fern', -7.0, 1.6),
        On('treasure_fern', 7.2, -.6),
        On('wildflowers', -4.4, 1.4),
        On('wildflowers', 4.6, 1.8),
        On('rocks', -6.2, -.4, k: .5),
        On('rocks', 5.8, 2.4, k: .4),
      ],
      far: (s) => [
        ..._hills(s, 0x6A8A58, at: 32, high: 8),
        ..._wood(s, const [0x2F7A44, 0x3D9152, 0x256338], at: 15, count: 30),
      ],
      moves: (t, s) => [
        ..._birds(t, high: 7, n: 6),
        ..._clouds(t, c: 0xFFE6C4),
        ..._fireflies(t, n: 10),
      ],
    );
  }
  return null;
}

/// A leaf on the water.
Body _drop(double x, double z, int c) {
  final polys = <Poly>[];
  addBox(
    polys,
    V3(x - .12, .01, z - .08),
    V3(x + .12, .04, z + .08),
    Color(0xFF000000 | c),
    finish: Finish.flat,
  );
  return Body(polys);
}
