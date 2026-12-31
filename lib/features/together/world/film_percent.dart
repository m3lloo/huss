part of 'films.dart';

// --- Eight Percent ------------------------------------------------------------------
//
// Two, a mountain, and one phone that is running out. The clue is shown early:
// the bent tree where the lamp is left is passed again and again.

// --- the light and the sky -------------------------------------------------------------

const _percentRide = _Light(0x6E88B0, 0xF0D9C8, null, null);
const _percentBlow = _Light(0x46536F, 0xA7B3C8, null, null);
const _percentStorm = _Light(0x47557A, 0xA9B5CC, 0xD8E2F0, 0xD5DFEE);
const _percentDusk = _Light(0x28325A, 0x6E7CA0, 0xC9D5EA, 0xC6D2E8);
const _percentNight = _Light(
  0x0C1024,
  0x2C385C,
  0xA9BEFA,
  0xA2B7F4,
  dark: true,
  stars: .25,
);

/// The cave is of ice: blue where the night comes in.
const _percentCave = _Light(
  0x0C1026,
  0x1C2450,
  0x5F71AC,
  0x5667A2,
  wall: 'percent_mouthwall',
  wallZ: -4.2,
  dark: true,
);

/// The corner where the ice grows, and glows a little by itself.
const _percentIce = _Light(
  0x0E1230,
  0x222A5E,
  0x6A78BC,
  0x606EB0,
  wall: 'percent_glowwall',
  dark: true,
);

/// Beside the little fire.
const _percentEmber = _Light(
  0x140E20,
  0x3A2440,
  0x7A6488,
  0x705A7E,
  wall: 'percent_shadewall',
  dark: true,
);

/// The same fire, from out in the snow.
const _percentOut = _Light(
  0x0C1026,
  0x2C385C,
  0x8A6478,
  0x805C70,
  wall: 'percent_deepwall',
  wallZ: -4.6,
  dark: true,
);

/// When it has burned down.
const _percentCold = _Light(
  0x0A0E20,
  0x182042,
  0x4A5A94,
  0x43528A,
  wall: 'percent_cavewall',
  dark: true,
);
const _percentBlue = _Light(0x1E2A50, 0x6676A8, 0xD2DEF2, 0xCFDBF0, stars: .2);
const _percentDawn = _Light(0x7FB6EC, 0xFFE0C4, 0xF2F6FC, 0xEEF3FB);
const _percentHome = _Light(
  0x9C7B62,
  0xE8D3BF,
  0xB98A5E,
  0xA87A50,
  wall: 'percent_homewall',
);

// --- the phone, big enough to read ------------------------------------------------------

/// Figures five dots high, row by row from the top.
const _percentDigits = {
  '0': ['111', '101', '101', '101', '111'],
  '1': ['010', '110', '010', '010', '111'],
  '2': ['111', '001', '111', '100', '111'],
  '3': ['111', '001', '111', '001', '111'],
  '4': ['101', '101', '111', '001', '001'],
  '5': ['111', '100', '111', '001', '111'],
  '6': ['111', '100', '111', '101', '111'],
  '7': ['111', '001', '010', '010', '010'],
  '8': ['111', '101', '111', '101', '111'],
  '9': ['111', '101', '111', '001', '111'],
  '%': ['11001', '11010', '00100', '01011', '10011'],
};

/// A phone as tall as a child, its middle at ([x], [z]) and its foot at [y]:
/// [pct] in figures and a battery under them. Nothing at all is a dead one.
/// [sent] shows a message that does not get through, [map] a map with the way
/// so far, [apps] how many little programs are still open. [grow] lets it pop up.
Body _percentScreen(
  double x,
  double y,
  double z,
  int pct, {
  bool dead = false,
  bool sent = false,
  double map = -1,
  double apps = 0,
  double grow = 1,
}) {
  final polys = <Poly>[];
  void box(
    double dx,
    double dy,
    double w,
    double h,
    int c, [
    double out = 0,
    Finish f = Finish.flat,
  ]) => addBox(
    polys,
    V3(x + (dx - w / 2) * grow, y + dy * grow, z + out),
    V3(x + (dx + w / 2) * grow, y + (dy + h) * grow, z + out + .03),
    Color(0xFF000000 | c),
    finish: f,
  );
  box(0, 0, 2.3, 2.6, 0x2A2E3C);
  box(0, .14, 2.1, 2.32, dead ? 0x05060A : 0x121A30, .04);
  box(0, 2.5, .5, .05, 0x565C70, .04);
  if (dead) return Body(polys);
  final full = pct > 50 ? 0x5CE08A : (pct > 3 ? 0xFFC247 : 0xFF4D5E);
  final text = '$pct%';
  const dot = .11;
  final letters = [
    for (var i = 0; i < text.length; i++) _percentDigits[text[i]]!,
  ];
  var left = -(letters.fold(-1, (n, l) => n + l.first.length + 1)) * dot / 2;
  for (final letter in letters) {
    for (final (down, line) in letter.indexed) {
      for (var n = 0; n < line.length; n++) {
        if (line[n] != '1') continue;
        box(
          left + n * dot + dot / 2,
          1.85 - down * dot,
          dot,
          dot,
          full,
          .09,
          Finish.glow,
        );
      }
    }
    left += (letter.first.length + 1) * dot;
  }
  if (map >= 0) {
    // Hills, a dotted way that stops, and a house that is far from it.
    box(0, .26, 1.9, 1.0, 0x34507A, .08);
    box(-.5, .7, .8, .46, 0x486A94, .1);
    box(-.4, .84, .4, .22, 0x6A8CB4, .12);
    box(.5, .32, .7, .4, 0x486A94, .1);
    for (var i = 0; i < 9 * map; i++) {
      box(
        .72 - i * .1,
        .98 - .05 * i + .05 * math.sin(i * 1.7),
        .06,
        .06,
        0xFFFFFF,
        .14,
      );
    }
    box(-.72, .34, .2, .16, 0xFFC247, .14, Finish.glow);
    box(-.72, .5, .28, .06, 0xFF8A5A, .14, Finish.glow);
    return Body(polys);
  }
  // The battery, and as much of it as is left.
  box(0, .62, 1.62, .56, 0xD6DCEA, .08);
  box(.87, .76, .12, .28, 0xD6DCEA, .08);
  box(0, .68, 1.5, .44, 0x121A30, .12);
  final much = math.max(.07, 1.4 * pct / 100);
  box(-.7 + much / 2, .73, much, .34, full, .16, Finish.glow);
  for (var i = 0; i < 6; i++) {
    final k = (apps - i).clamp(0.0, 1.0);
    if (k <= 0) continue;
    box(
      -.75 + i * .3,
      .34 - .11 * k,
      .22 * k,
      .22 * k,
      const [0x5CC8E0, 0xFF8FC8, 0x5CE08A, 0xFFC247, 0xB79BFF, 0xFF6A5A][i],
      .1,
      Finish.glow,
    );
  }
  if (sent) {
    // An envelope, and a cross beside it.
    box(-.28, .22, .62, .34, 0xF4F6FF, .08);
    box(-.28, .42, .4, .05, 0x8A93AC, .12);
    for (var i = -2; i <= 2; i++) {
      box(.45 + i * .06, .36 + i * .06, .08, .08, 0xFF4D5E, .12, Finish.glow);
      box(.45 + i * .06, .36 - i * .06, .08, .08, 0xFF4D5E, .12, Finish.glow);
    }
  }
  return Body(polys);
}

/// It comes up out of nothing when the number is named.
Body _percentShows(
  double t,
  double at,
  double x,
  double y,
  double z,
  int pct, {
  bool sent = false,
}) => _percentScreen(
  x,
  y,
  z,
  pct,
  sent: sent,
  grow: math.max(.01, _ease(at, at + .6, t)),
);

/// A helicopter at ([x], [y], [z]), its blades going round.
Body _percentChopper(double x, double y, double z, double t, {double k = 1}) {
  final polys = <Poly>[];
  void box(double x0, double x1, double y0, double y1, double d, int c) =>
      addBox(
        polys,
        V3(x + x0 * k, y + y0 * k, z - d * k),
        V3(x + x1 * k, y + y1 * k, z + d * k),
        Color(0xFF000000 | c),
      );
  box(-1.2, 1.1, .4, 1.6, .6, 0xE5484D);
  box(.5, 1.25, .8, 1.5, .62, 0x9FD3F0);
  box(-2.8, -1.2, 1.0, 1.3, .16, 0xE5484D);
  box(-3.0, -2.7, .9, 1.9, .1, 0xF4F1EA);
  box(-.9, .9, .4, .7, .64, 0xF4F1EA);
  box(-1.0, 1.1, 0, .1, .66, 0x2A2E3C);
  box(-.7, -.6, .1, .4, .5, 0x2A2E3C);
  box(.6, .7, .1, .4, .5, 0x2A2E3C);
  box(-.1, .1, 1.6, 1.95, .1, 0x2A2E3C);
  box(-.7, .3, .75, 1.4, .63, 0x9FD3F0);
  box(-.24, -.16, .7, 1.45, .64, 0xE5484D);
  box(-.05, .05, .5, .56, .66, 0xE5484D);
  final spin = t * 9;
  for (var i = 0; i < 2; i++) {
    final c = math.cos(spin + i * _pi / 2), s = math.sin(spin + i * _pi / 2);
    addBox(
      polys,
      const V3(-2.4, 1.96, -.09),
      const V3(2.4, 2.02, .09),
      const Color(0xFF3A3F4A),
      place: (p) => V3(
        x + (p.x * c + p.z * s) * k,
        y + p.y * k,
        z + (p.z * c - p.x * s) * k,
      ),
    );
  }
  return Body(polys);
}

/// Whoever it is that comes down for them.
const _percentRescuer = AvatarConfig(skin: 3, hair: 2, shirt: 6, pants: 2);
const _percentHelper = AvatarConfig(skin: 1, hair: 4, shirt: 6, pants: 2);

// --- the props ------------------------------------------------------------------------

/// A wall of rough ice, [wide] and [high], in three shades.
List<Box> _percentRock(double wide, double high, int c, int light, int deep) =>
    [
      _b(0, 0, wide, .3, 0, high, c),
      for (var i = 0; i < 27; i++)
        _b(
          (_rnd(i, 3.3) - .5) * (wide - 2),
          .16,
          1.0 + 1.6 * _rnd(i, 5.9),
          .1 + .16 * _rnd(i, 2.7),
          high * .9 * _rnd(i, 8.7),
          .4 + .8 * _rnd(i, 6.3),
          i.isEven ? light : deep,
        ),
    ];

final _percentProps = <String, List<Box>>{
  // Straps to hold on to, a lamp and what every such car has beside its window.
  'percent_straps': [
    _b(0, -1.3, 8.6, .1, 3.1, .1, 0xC9D2E0),
    for (var i = 0; i < 6; i++) ...[
      _b(-3.5 + i * 1.4, -1.3, .06, .06, 2.74, .36, 0x2A2E3C),
      _b(-3.5 + i * 1.4, -1.3, .24, .08, 2.6, .14, 0xFFC247),
    ],
    _b(0, -.2, 1.6, .5, 3.62, .12, 0xFFF3C4, true),
    _b(-4.5, -1.4, .1, 1.3, 1.5, 1.2, 0xF4F1EA),
    _b(-4.44, -1.4, .04, 1.1, 1.6, 1.0, 0x5C8FC4),
  ],
  // The cabin of the cable car: open windows all round, nothing under it.
  'percent_cabin': [
    _b(0, -.4, 9.6, 4.6, -.3, .28, 0x5A6274),
    _b(0, -2.6, 9.4, .14, 0, 1.1, 0xD9534F),
    _b(0, -2.55, 9.4, .08, .86, .14, 0xF4F1EA),
    for (final x in [-4.65, -1.7, 1.7, 4.65])
      _b(x, -2.6, .16, .16, 1.1, 2.3, 0x8B93A4),
    _b(0, -2.6, 9.5, .2, 3.3, .45, 0xD9534F),
    for (final x in [-4.7, 4.7]) ...[
      _b(x, -.7, .14, 3.8, 0, 1.1, 0xC8484A),
      _b(x, 1.2, .14, .14, 1.1, 2.3, 0x8B93A4),
    ],
    _b(0, -1.2, 9.8, 3.0, 3.75, .2, 0x7A8296),
    _b(0, -2.0, .4, .4, 3.95, 3.0, 0x3A3F4A),
    _b(0, -2.0, 30, .1, 6.9, .1, 0x23262E),
  ],
  'percent_box': [
    _b(0, 0, 1.2, .7, 0, .85, 0xC8484A),
    _b(0, .36, 1.2, .03, .34, .16, 0xF4F1EA),
    _b(0, 0, 1.26, .74, .85, .1, 0xA93B3E),
  ],
  'percent_radio': [
    _b(0, 0, .26, .14, 0, .44, 0x2A2E3C),
    _b(.07, 0, .05, .05, .44, .3, 0x2A2E3C),
    _b(-.04, .08, .12, .02, .24, .12, 0x6A7A5A),
  ],
  'percent_phone': [
    _b(0, 0, .26, .06, 0, .46, 0x23262E),
    _b(0, -.035, .21, .02, .04, .38, 0xBFE4FF, true),
  ],
  'percent_lamp': [
    _b(0, 0, .34, .34, 0, .08, 0x3A3F4A),
    _b(0, 0, .26, .26, .08, .32, 0xFFC95A, true),
    _b(0, 0, .34, .34, .4, .08, 0x3A3F4A),
    _b(0, 0, .06, .06, .48, .2, 0x3A3F4A),
  ],
  // A mast that holds the cable, with its ladder.
  'percent_mast': [
    for (final x in [-.7, .7]) _b(x, 0, .22, .3, -12, 19, 0x6B7486),
    for (var i = 0; i < 12; i++)
      _b(0, 0, 1.4, .12, -11 + i * 1.5, .12, 0x7F889A),
    _b(0, 0, 2.6, .4, 7, .3, 0x565E70),
  ],
  'percent_tower': [
    for (final x in [-.75, .75]) _b(x, 0, .26, .4, 0, 9, 0x6B7486),
    for (var i = 1; i < 7; i++) _b(0, -.1, 1.5, .12, i * 1.3, .14, 0x7F889A),
    for (final x in [-.36, .36]) _b(x, .42, .08, .08, 0, 8.6, 0xD8A13A),
    for (var i = 0; i < 17; i++)
      _b(0, .42, .72, .07, .3 + i * .5, .07, 0xD8A13A),
    _b(0, 0, 2.8, .6, 9, .35, 0x565E70),
    _b(0, 0, 30, .08, 9.35, .1, 0x23262E),
    _b(0, 0, 1.8, .9, 0, .18, 0xE8EEF8),
  ],
  // The car they left, up on its cable.
  'percent_gondola': [
    _b(0, 0, 2.6, 1.4, 0, 1.7, 0xD9534F),
    for (final x in [-.75, 0.0, .75])
      _b(x, .72, .55, .03, .7, .7, 0xFFE6A8, true),
    _b(0, 0, 2.8, 1.6, 1.7, .18, 0x7A8296),
    _b(0, 0, .14, .14, 1.88, .9, 0x3A3F4A),
  ],
  // The one tree that is like no other: it bends to the left.
  'percent_benttree': [
    _b(0, 0, .55, .55, 0, 1.6, 0x4A372C),
    _b(-.2, 0, .48, .46, 1.5, 1.0, 0x4A372C),
    _b(-.55, 0, .5, .4, 2.3, .8, 0x54402F),
    _b(-1.05, 0, .8, .34, 2.9, .45, 0x54402F),
    _b(-1.7, 0, .7, .24, 3.15, .28, 0x54402F),
    _b(.55, 0, .8, .18, 2.0, .16, 0x54402F),
    _b(.95, 0, .14, .14, 2.1, .6, 0x54402F),
    _b(-.3, 0, .16, .16, 3.3, .9, 0x54402F),
    _b(-1.05, 0, .84, .4, 3.35, .12, 0xF4F8FF),
    _b(.55, 0, .7, .24, 2.16, .08, 0xF4F8FF),
    _b(0, 0, 1.3, 1.1, 0, .14, 0xF4F8FF),
  ],
  'percent_drift': [
    _b(-5.4, -2.6, 2.6, 1.4, 0, .45, 0xE9F0FA),
    _b(-5.4, -2.6, 1.6, 1.0, .45, .25, 0xF4F8FF),
    _b(5.6, -3.0, 3.0, 1.4, 0, .55, 0xE9F0FA),
    _b(5.9, -3.0, 1.6, 1.0, .55, .3, 0xF4F8FF),
  ],
  'percent_deadfall': [
    _b(-2.6, -3.2, 2.6, .34, .1, .3, 0x4A372C),
    _b(-1.8, -3.2, .16, .16, .4, .7, 0x54402F),
    _b(3.4, -3.6, .7, .7, 0, .8, 0x6B7080),
    _b(3.4, -3.6, .76, .76, .8, .14, 0xF4F8FF),
  ],
  // A way into the rock, and ice that shines from inside it.
  'percent_mouth': [
    _b(0, -3.5, 3.6, .3, 0, 3.0, 0x141C44),
    _b(0, -3.34, 2.2, .04, 0, 1.9, 0x24347A, true),
    for (final (x, h) in [(-1.2, 1.1), (-.8, .6), (.9, .8), (1.3, 1.5)])
      _b(x, -3.28, .2, .08, 0, h, 0x7CD8F4, true),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 2.6, -3.0, 1.8, 1.6, 0, 2.6, 0x5E6A8E),
      _b(s * 2.2, -3.1, 1.4, 1.4, 2.6, .9, 0x6A779C),
      _b(s * 4.2, -3.2, 1.8, 1.6, 0, 1.6, 0x56627F),
      _b(s * 4.2, -3.2, 1.9, 1.7, 1.6, .2, 0xF4F8FF),
      _b(s * 2.9, -2.1, 1.3, .7, 0, .5, 0xE9F0FA),
    ],
    _b(0, -3.1, 3.6, 1.4, 3.0, 1.0, 0x5E6A8E),
    _b(-.6, -3.3, 4.4, 1.4, 4.0, .7, 0x6A779C),
    _b(-.6, -3.3, 4.6, 1.5, 4.7, .24, 0xF4F8FF),
    for (final (x, h) in [
      (-1.3, .7),
      (-.7, .4),
      (-.1, .55),
      (.6, .35),
      (1.2, .8),
    ])
      _b(x, -2.34, .14, .14, 3.05 - h, h, 0xBFF0FF, true),
  ],
  // Inside, looking back at the way in: the night and the snow behind it.
  'percent_mouthwall': [
    ..._percentRock(18, 6, 0x37437C, 0x465494, 0x2E3868),
    _b(0, .3, 4.9, .06, 0, 3.7, 0x2A3A7C, true),
    _b(0, .34, 4.7, .03, 0, 1.5, 0x3F55A0, true),
    _b(-1.3, .36, 1.6, .03, .5, 1.0, 0x6E86C8, true),
    _b(-1.3, .37, .9, .03, 1.5, .5, 0x8DA4DC, true),
    _b(1.5, .36, 1.3, .03, .5, .8, 0x6E86C8, true),
    _b(1.0, .37, .64, .03, 2.5, .64, 0xFFF6DC, true),
    for (final (x, h) in [(-.5, 1.1), (.35, .8), (2.0, 1.3)]) ...[
      _b(x, .39, .5, .03, .5, h * .5, 0x1C2A5C, true),
      _b(x, .39, .3, .03, .5 + h * .5, h * .5, 0x1C2A5C, true),
    ],
    _b(0, .41, 4.7, .03, 0, .66, 0xC4D6F6, true),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 2.8, .5, .9, .6, 0, 2.3, 0x4A589A),
      _b(s * 2.5, .5, .9, .7, 2.3, .8, 0x404D8A),
      _b(s * 2.0, .5, 1.0, .6, 3.0, .6, 0x4A589A),
      _b(s * 2.5, 1.0, .9, .7, 0, .3, 0xDCE8FC),
    ],
    _b(0, .5, 5.4, .7, 3.5, 1.0, 0x404D8A),
    for (var i = 0; i < 9; i++)
      _b(
        -1.9 + i * .47,
        .8,
        .13,
        .13,
        3.5 - .3 - .22 * (i * 5 % 3),
        .3 + .22 * (i * 5 % 3),
        0xA8E8FF,
        true,
      ),
  ],
  // Where the ice has grown.
  'percent_glowwall': [
    ..._percentRock(18, 6, 0x34407C, 0x44529A, 0x2C3670),
    for (var i = 0; i < 11; i++)
      _b(-7.5 + i * 1.5, .5, .2, .2, 4.4 - (i % 3) * .4, 1.6, 0x8FDDF8, true),
    _b(-1.6, .3, .5, .1, .3, 2.2, 0x5FB6E8),
    _b(1.7, .3, .4, .1, 1.0, 2.6, 0x6E9CF0),
  ],
  // A smooth wall with the light of the fire on it.
  'percent_shadewall': [
    ..._percentRock(18, 6, 0x3E3A6E, 0x4A4480, 0x34305C),
    _b(0, .3, 11.4, .04, .9, 4.0, 0x6A4470),
    _b(0, .33, 10.2, .04, .4, 5.0, 0x6A4470),
    _b(0, .36, 9.0, .04, .9, 4.0, 0xA45A62),
    _b(0, .39, 7.8, .04, .5, 4.7, 0xA45A62),
    _b(0, .42, 6.8, .04, 1.2, 3.4, 0xE0905C),
    _b(0, .45, 5.8, .04, .8, 4.1, 0xE0905C),
    for (final x in [-6.6, -5.9, 6.0, 6.8])
      _b(x, .5, .2, .2, 4.2, 1.8, 0x9FB8E8, true),
  ],
  'percent_deepwall': [
    ..._percentRock(18, 7, 0x6A4470, 0x7C4E70, 0x583C68),
    _b(0, .3, 7.0, .04, .3, 4.6, 0xB0605E),
    _b(0, .34, 5.0, .04, .5, 3.8, 0xE0905C),
  ],
  'percent_cavewall': [
    ..._percentRock(18, 6, 0x2C366C, 0x384482, 0x242C5A),
    for (var i = 0; i < 9; i++)
      _b(-6.8 + i * 1.7, .5, .2, .2, 4.8 - (i % 3) * .4, 1.2, 0x5C8CC8, true),
    for (final (x, h) in [(-5.4, 1.9), (-4.8, 1.1), (4.7, 1.4), (5.3, 2.4)])
      _b(x, .6, .36, .3, 0, h, 0x4E9CD8, true),
  ],
  // The mouth of the cave from outside, all round what is in it.
  'percent_arch': [
    for (final s in [-1.0, 1.0]) ...[
      _b(s * 10, 0, 13.2, 1.4, 0, 10, 0x34406E),
      _b(s * 3.7, .3, 1.4, 1.5, 0, 1.5, 0x46548A),
      _b(s * 3.5, .2, 1.2, 1.4, 3.1, 1.2, 0x3E4B7C),
      _b(s * 5.4, .5, 1.8, 1.2, 0, 2.6, 0x3E4B7C),
      _b(s * 5.4, .5, 1.9, 1.3, 2.6, .22, 0xD4E2F8),
      _b(s * 4.2, 1.1, 2.4, 1.0, 0, .5, 0xDCE8FC),
      _b(s * 7.4, .9, 2.6, 1.4, 0, 1.1, 0xCBDAF4),
      _b(s * 7.6, .6, 2.2, .6, 4.2, 1.4, 0x3E4B7C),
      _b(s * 7.6, .6, 2.3, .7, 5.6, .22, 0xD4E2F8),
    ],
    _b(0, 0, 7.2, 1.4, 4.1, 6, 0x34406E),
    _b(-.4, .3, 5.4, 1.3, 4.6, 1.0, 0x46548A),
    _b(-.4, .3, 5.6, 1.4, 5.6, .26, 0xD4E2F8),
    for (var i = 0; i < 10; i++)
      _b(
        -2.7 + i * .6,
        .5,
        .15,
        .15,
        4.1 - .35 - .3 * (i * 7 % 3),
        .4 + .3 * (i * 7 % 3),
        0x9FE4FF,
        true,
      ),
  ],
  // A block of ice, and a stone for one.
  'percent_icestone': [
    _b(-4.4, -2.0, .9, .8, 0, 1.0, 0x6CC4EC, true),
    _b(-4.9, -2.3, .6, .6, 0, 1.8, 0x8A9CF4, true),
    _b(4.5, -2.1, 1.0, .8, 0, .7, 0x6CC4EC, true),
    _b(5.1, -2.3, .6, .6, 0, 1.5, 0xA58CF4, true),
    _b(4.7, -1.5, .4, .4, 0, .5, 0xBFF0FF, true),
  ],
  'percent_stool': [
    _b(0, -.2, 1.3, .8, 0, .6, 0x5A689E),
    _b(0, -.2, 1.2, .76, .6, .14, 0x7484BC),
  ],
  // Stones round what little there is to burn.
  'percent_hearth': [
    for (var i = 0; i < 8; i++)
      _b(
        .6 * math.cos(i * _pi / 4),
        .6 * math.sin(i * _pi / 4),
        .3,
        .3,
        0,
        .2 + .06 * (i % 2),
        i.isEven ? 0x8088A8 : 0x6A7294,
      ),
    _b(0, 0, .8, .16, .04, .14, 0x4A3428),
    _b(0, 0, .16, .8, .16, .12, 0x5A4030),
  ],
  // Two brothers of the first tree would not look like this: straight firs.
  'percent_fir': [
    _b(0, 0, .3, .3, 0, .8, 0x4A372C),
    for (final (i, w) in [2.2, 1.7, 1.2, .7].indexed) ...[
      _b(0, 0, w, w, .7 + i * .9, .7, 0x2F5A56),
      _b(0, 0, w * .86, w * .86, 1.4 + i * .9, .16, 0xEAF2FC),
    ],
  ],
  // Out of the wind: a rock that leans over, and a sign nobody can read.
  'percent_shelter': [
    _b(-3.6, -2.6, 2.6, 1.8, 0, 3.4, 0x5E6A8E),
    _b(-2.2, -2.8, 1.8, 1.6, 0, 2.2, 0x6A779C),
    _b(-3.0, -2.2, 4.4, 2.4, 3.4, .8, 0x56627F),
    _b(-3.0, -2.2, 4.6, 2.5, 4.2, .24, 0xF4F8FF),
    for (final (x, h) in [
      (-4.6, .5),
      (-3.8, .8),
      (-3.1, .4),
      (-2.2, .7),
      (-1.4, .5),
    ])
      _b(x, -1.1, .14, .14, 3.4 - h, h, 0xBFF0FF, true),
    _b(.6, -2.8, .16, .16, 0, 2.6, 0x54402F),
    _b(.6, -2.7, 1.6, .1, 1.7, .7, 0x8A6A4C),
    _b(.2, -2.63, .9, .04, 1.8, .5, 0xDCECFA),
    _b(.6, -2.7, 1.7, .2, 2.4, .14, 0xF4F8FF),
  ],
  // A flat rock to sit on.
  'percent_seat': [
    _b(0, -.2, 3.4, .8, 0, .6, 0x5A689E),
    _b(0, -.2, 3.2, .76, .6, .14, 0x7484BC),
  ],
  'percent_stones': [
    _b(-6.4, -2.2, 1.4, 1.2, 0, .9, 0x4A589A),
    _b(-6.6, -2.2, .8, .8, .9, .6, 0x5A68AC),
    _b(6.4, -2.0, 1.6, 1.2, 0, .7, 0x4A589A),
    _b(6.8, -2.0, .7, .7, .7, 1.1, 0x5A68AC),
    _b(-7.2, 1.6, .8, .8, 0, 1.3, 0x4A589A),
    _b(7.3, 1.4, .7, .7, 0, 1.7, 0x4A589A),
  ],
  'percent_choc': [
    _b(0, 0, .5, .08, 0, .24, 0x6A3F28),
    _b(-.12, .05, .2, .03, .03, .18, 0x7D4C31),
    _b(.12, .05, .2, .03, .03, .18, 0x7D4C31),
  ],
  'percent_half': [
    _b(0, 0, .24, .08, 0, .24, 0x6A3F28),
    _b(0, .05, .18, .03, .03, .18, 0x7D4C31),
  ],
  'percent_log': [
    _b(0, -.25, 3.4, .56, .2, .5, 0x5A4030),
    _b(0, -.25, 3.2, .52, .7, .04, 0xE9F0FA),
    for (final x in [-1.3, 1.3]) _b(x, -.25, .3, .4, 0, .2, 0x4A372C),
  ],
  'percent_branch': [
    _b(0, 0, 1.9, .24, 0, .2, 0x3E2E24),
    _b(-.3, .3, .22, .7, 0, .16, 0x3E2E24),
    _b(.5, -.26, .2, .6, 0, .16, 0x3E2E24),
    _b(.8, 0, .5, .7, 0, .14, 0x2F4A3C),
    _b(-.8, .1, .4, .5, 0, .12, 0x2F4A3C),
  ],
  'percent_foil': [
    _b(0, 0, 1.6, 1.0, 0, .1, 0xFFF3A0, true),
    _b(.3, .15, .6, .5, .08, .05, 0xFFFFFF, true),
    _b(-.4, -.2, .5, .4, .08, .05, 0xFFD36A, true),
  ],
  // Two mugs on a little tray.
  'percent_cups': [
    _b(0, 0, 1.0, .5, 0, .06, 0x8A5A3C),
    for (final (x, c) in [(-.24, 0x5CA8E0), (.24, 0xF27FB0)]) ...[
      _b(x, 0, .3, .3, .06, .34, c),
      _b(x, 0, .24, .24, .38, .04, 0x5A3424),
      _b(x + .19, 0, .08, .08, .14, .18, c),
      _b(x, 0, .12, .12, .42, .06, 0xFFFFFF),
    ],
  ],
  'percent_homewall': [
    _b(0, 0, 22, .3, 0, 5.4, 0xE8D3BF),
    _b(0, .2, 22, .1, 0, 1.1, 0xB98A6A),
  ],
  'percent_table': [
    _b(0, 0, 2.0, 1.0, .95, .12, 0x8A5A3C),
    for (final x in [-.85, .85])
      for (final z in [-.38, .38]) _b(x, z, .12, .12, 0, .95, 0x6A4530),
    _b(.55, .1, .24, .2, 1.07, .12, 0x2A2E3C),
  ],
};

// --- the places -----------------------------------------------------------------------

/// Snowy peaks, the farthest first: from [base] up to about [high] above it.
List<Poly> _percentPeaks(FilmShot s, {double base = -18, double high = 16}) {
  final out = <Poly>[];
  const steps = 9;
  for (final row in [2, 1, 0]) {
    for (var i = 0; i < 7; i++) {
      final id = row * 20 + i;
      final x = (i - 3 + row * .4) * (12.0 + row * 3) + 5 * _rnd(id, 3.3);
      final z = -26.0 - row * 12 - 3 * _rnd(id, 7.1);
      final top = high * (.6 + .5 * _rnd(id, 5.7)) * (1 + row * .18);
      final wide = 7.0 + 4 * _rnd(id, 8.1);
      for (var k = 0; k < steps; k++) {
        final f = 1 - k / steps;
        addBox(
          out,
          V3(x - wide * f, base + top * k / steps, z - 2 * f),
          V3(x + wide * f, base + top * (k + 1) / steps, z + 2 * f),
          Color(
            0xFF000000 |
                _blend(
                  k >= steps - 4 ? 0xF6FAFF : 0x66769A,
                  s.low,
                  .14 + row * .2,
                ),
          ),
          bottom: false,
        );
      }
    }
  }
  return out;
}

/// Snow driving past, all of it behind the two.
Body _percentFlakes(double t, int many, double wind, double from) {
  final polys = <Poly>[];
  for (var i = 0; i < many; i++) {
    final x = (_rnd(i, 12.9) * 26 + t * wind * (1 + .4 * _rnd(i, 2.2))) % 26;
    final y = 8 - ((_rnd(i, 78.2) * 12 + t * (.9 + _rnd(i, 4.4))) % (8 - from));
    final z = -10.5 + 6.6 * _rnd(i, 37.7);
    final k = .035 + .03 * _rnd(i, 5.1);
    addBox(
      polys,
      V3(x - 13 - k, y - k, z - k),
      V3(x - 13 + k, y + k, z + k),
      const Color(0xFFFFFFFF),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

/// Prints in the snow from one spot to another, left and right.
List<_Patch> _percentTrail(Offset p, Offset q, [int c = 0x8395BA]) {
  final d = q - p, n = (d.distance / .55).floor();
  final side = Offset(-d.dy, d.dx) / d.distance * .16;
  return [
    for (var i = 0; i <= n; i++)
      () {
        final at = p + d * (i / math.max(1, n)) + side * (i.isEven ? 1 : -1);
        return (at.dx - .11, at.dy - .11, at.dx + .11, at.dy + .11, c);
      }(),
  ];
}

/// The great ring they walked, round (0, -1).
final _percentRing = _percentRound(0, -1, 6.0, 1);

/// Prints all the way round ([x], [z]).
List<_Patch> _percentRound(double x, double z, double r, double deep) => [
  for (var i = 0; i < (r * 14).round(); i++)
    for (final (n, off) in [-.24, .24].indexed)
      () {
        final a = (i + n * .5) / (r * 14).round() * 2 * _pi;
        final px = x + (r + off) * math.sin(a),
            pz = z + (r + off) * math.cos(a);
        return (
          px - .17,
          pz - .17,
          px + .17,
          pz + .17,
          deep > .5 ? 0x6A7FAE : 0x8395BA,
        );
      }(),
];

/// The full moon, and at the end of the night the green light over the hills.
List<Body> _percentNightSky(double t, FilmShot s, {bool aurora = false}) {
  final polys = <Poly>[];
  void box(double x, double y, double z, double w, double h, int c) => addBox(
    polys,
    V3(x - w / 2, y - h / 2, z),
    V3(x + w / 2, y + h / 2, z + .1),
    Color(0xFF000000 | c),
    finish: Finish.glow,
  );
  for (final (w, h) in [
    if (!aurora) ...[(5.6, 3.2), (4.6, 4.6), (3.2, 5.6)],
  ]) {
    box(-15, 17, -70, w, h, 0xFFF3D8);
  }
  if (aurora) {
    for (final (n, c) in [0x48E8A8, 0x5AC8E8, 0xA67CF0].indexed) {
      for (var i = 0; i < 26; i++) {
        final x = -52 + i * 4.0 + n * 3;
        final wave = math.sin(i * .5 + t * .35 + n * 2);
        final tall = 7 + 3.5 * math.sin(i * .9 + t * .6 + n);
        box(
          x,
          15 + n * 3.4 + 2.6 * wave + tall / 2,
          -64.0 - n,
          4.1,
          tall,
          _blend(c, s.top, .5 + .16 * wave),
        );
      }
    }
  }
  return [Body(polys)];
}

/// Where the lamp hangs in this shot, its light on the snow.
List<_Glow> _percentLit(FilmShot s) => [
  for (final o in s.set)
    if (o.id == 'percent_lamp') (o.x, o.z + .5, 3.6, 0xFFC95A, .55),
];

final _percentKnown = <String, _Place>{};

_Place? _percentPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  _Place get(String key, _Place Function() make) =>
      _percentKnown[key] ??= make();
  List<Poly> land(FilmShot s) => [
    ..._percentPeaks(s, base: -.5, high: 9),
    ..._wood(s, const [0x33504A, 0x2F4650], at: 15, count: 20, pointed: true),
  ];
  List<Body> snow(double t, FilmShot s, int many, double wind) => [
    if (s.dark) ..._percentNightSky(t, s, aurora: has('percent_log')),
    _percentFlakes(t, many, wind, 0),
  ];
  const firs = [
    On('percent_fir', -7.4, -6.4, k: 1.2),
    On('percent_fir', -9.8, -4.6),
    On('percent_fir', 7.8, -7.0, k: 1.3),
    On('percent_fir', 10.2, -5.0),
    On('percent_fir', -4.2, -8.6),
    On('percent_fir', 4.0, -9.0, k: 1.1),
  ];
  const cave = [On('percent_stones', 0, 0), On('percent_icestone', 0, 0)];
  _Walls ice(double z, int wall, int low) =>
      _Walls(8, z, 6, wall, low, 0x20284E, 0x1A2042);
  const slabs = [
    (-3.2, -1.2, 2.8, 1.2, 0x7486C4),
    (-6.8, 1.6, -3.4, 3.6, 0x6C7EBC),
    (3.2, .8, 6.6, 2.6, 0x7E92D0),
    (-1.0, 2.2, 2.2, 3.4, 0x7486C4),
  ];

  if (has('percent_cabin')) {
    final blow = has('percent_box');
    return get(
      blow ? 'percentcarstorm' : 'percentcar',
      () => _Place(
        blow ? 'percentcarstorm' : 'percentcar',
        far: _percentPeaks,
        moves: (t, s) => [
          ..._clouds(t, n: 6, high: 4, seed: 3, c: blow ? 0x8794AE : 0xFFFFFF),
          if (blow) _percentFlakes(t, 90, 3.2, -6),
        ],
      ),
    );
  }
  if (has('percent_mouthwall')) {
    return get(
      'percentmouthin',
      () => _Place(
        'percentmouthin',
        walls: ice(-4.2, 0x37437C, 0x2E3868),
        patches: const [
          ...slabs,
          // The snow that blew in.
          (-2.4, -4.0, 2.4, -2.6, 0xDCE8FC),
          (-1.6, -2.6, 1.8, -1.9, 0xB8CAEC),
        ],
        glows: const [(0, -2.4, 4.6, 0x9FC8FF, .5)],
        things: cave,
      ),
    );
  }
  if (has('percent_glowwall')) {
    return get(
      'percentglow',
      () => _Place(
        'percentglow',
        walls: ice(-3.6, 0x34407C, 0x2C3670),
        patches: slabs,
        glows: const [
          (-3.6, -1.8, 3.4, 0x7CE0FF, .5),
          (3.8, -1.8, 3.4, 0xB08CFF, .5),
        ],
        things: cave,
      ),
    );
  }
  if (has('percent_shadewall')) {
    final front = has('percent_seat');
    return get(
      'percentfire$front',
      () => _Place(
        'percentfire$front',
        walls: ice(-3.6, 0x3E3A6E, 0x34305C),
        patches: const [
          (-3.4, -1.4, 3.4, 2.2, 0x8A6C84),
          (-6.8, 1.6, -3.8, 3.6, 0x72628E),
          (3.8, .8, 6.6, 2.6, 0x72628E),
        ],
        glows: [(front ? -1.6 : 0, front ? 1.0 : .6, 4.8, 0xFFA04A, .6)],
        things: const [On('percent_stones', 0, 0)],
      ),
    );
  }
  if (has('percent_deepwall')) {
    return get(
      'percentarch',
      () => _Place(
        'percentarch',
        patches: const [
          (-20, 2.9, 20, 16, 0xA9BCE4),
          (-5.0, 3.6, 4.0, 5.4, 0xC2D2F2),
          (-9.0, 6.0, -2.0, 8.0, 0x9CB0DC),
          (-2.6, 2.4, 2.6, 4.6, 0xD8B8B8),
        ],
        glows: const [(0, .4, 4.6, 0xFFA04A, .6), (0, 4.2, 3.4, 0xFFB468, .4)],
      ),
    );
  }
  if (has('percent_cavewall')) {
    return get(
      'percentcold',
      () => _Place(
        'percentcold',
        walls: ice(-3.6, 0x2C366C, 0x242C5A),
        patches: const [
          (-3.2, -1.2, 2.8, 1.2, 0x5868A6),
          (3.2, .8, 6.6, 2.6, 0x5262A0),
        ],
        glows: const [
          (0, 1.7, 2.2, 0xFF7A3A, .4),
          (4.6, -1.6, 2.6, 0x5CB8F0, .4),
          (-4.8, -1.6, 2.6, 0x5CB8F0, .4),
        ],
        things: const [On('percent_stones', 0, 0)],
      ),
    );
  }
  if (has('percent_homewall')) {
    return get(
      'percenthome',
      () => _Place(
        'percenthome',
        walls: _dayWalls(-3.6),
        patches: [
          ..._boards(8.6, -3.6, 0xD7A777, 0xD2A06E, 0xBF8D5C),
          ..._carpet(0, .7, 4.2, 1.9, 0x5E7FB0, 0xFFF1DE),
        ],
        things: const [
          On('painting', 1.6, -3.4),
          On('photos', -1.6, -3.38),
          On('tallbooks', 7.0, -2.7),
          On('floorplant', -7.6, -2.6),
          On('cornerlamp', 5.0, -2.9),
          On('armchair', -6.6, .8, r: .9),
          On('window', -5.2, -3.4),
          On('radiator', -5.2, -3.1),
          On('sofa', 6.4, .6, r: -1.2),
          On('wallshelf', 3.6, -3.4),
        ],
      ),
    );
  }
  if (has('percent_mouth')) {
    return get(
      'percentmouth',
      () => _Place(
        'percentmouth',
        far: land,
        things: firs,
        glows: const [(0, -2.0, 3.6, 0x7CC8FF, .5)],
        patches: _percentTrail(const Offset(-6, 1.6), const Offset(0, .4)),
        moves: (t, s) => snow(t, s, 80, 2.0),
      ),
    );
  }
  if (has('percent_tower')) {
    return get(
      'percenttower',
      () => _Place(
        'percenttower',
        things: firs,
        far: land,
        moves: (t, s) => snow(t, s, 80, 2.6),
      ),
    );
  }
  if (has('percent_log')) {
    return get(
      'percentring',
      () => _Place(
        'percentring',
        far: land,
        patches: _percentRing,
        glows: _percentLit(s),
        things: const [
          On('percent_fir', -9.0, -7.0, k: 1.2),
          On('percent_fir', -11.4, -4.0),
          On('percent_fir', 11.0, -7.4, k: 1.3),
          On('percent_fir', 3.6, -10.6, k: 1.1),
          On('percent_fir', -4.0, -10.0),
        ],
        moves: (t, s) => snow(t, s, 25, .4),
      ),
    );
  }
  if (has('percent_benttree')) {
    final tree = s.set.firstWhere((o) => o.id == 'percent_benttree');
    final round = tree.z > 0, night = s.dark;
    final key = 'percenttree${tree.x}${s.low}';
    return get(
      key,
      () => _Place(
        key,
        far: land,
        things: firs,
        glows: _percentLit(s),
        patches: round
            // From up here it is plain that they came round a bend.
            ? _percentRound(0, -8.2, 8, 1)
            : night && tree.x < 0
            ? [
                ..._percentTrail(const Offset(-.75, -9), const Offset(-.75, 6)),
                ..._percentTrail(const Offset(.75, -9), const Offset(.75, 6)),
              ]
            : tree.x == 3
            // Nobody was here before them.
            ? _percentTrail(const Offset(-10, .4), const Offset(-6.6, .4))
            : [
                ..._percentTrail(const Offset(-8, 1.0), const Offset(8, 1.0)),
                ..._percentTrail(const Offset(-8, -.3), const Offset(8, -.3)),
              ],
        moves: (t, s) => snow(t, s, night ? 50 : 90, night ? 1.4 : 3.0),
      ),
    );
  }
  if (has('percent_shelter')) {
    return get(
      'percentshelter',
      () => _Place(
        'percentshelter',
        far: land,
        things: firs,
        patches: [
          (-5.4, -3.4, -.6, .2, 0xBCCAE0),
          ..._percentTrail(const Offset(9, 1.2), const Offset(.8, .6)),
        ],
        moves: (t, s) => snow(t, s, 100, 3.6),
      ),
    );
  }
  if (has('percent_drift')) {
    return get(
      'percentslope',
      () => _Place(
        'percentslope',
        far: land,
        things: firs,
        patches: [
          ..._percentTrail(const Offset(.8, 9), const Offset(.8, -9)),
          ..._percentTrail(const Offset(-.8, 9), const Offset(-.8, -9)),
        ],
        moves: (t, s) => snow(t, s, 100, 3.6),
      ),
    );
  }
  return null;
}

// --- the acting -------------------------------------------------------------------------

/// Sitting on something low at x, [down] of the way from standing before it.
Actor _percentSat(
  AvatarConfig c,
  double x,
  double t, {
  double down = 1,
  double face = 0,
  bool talk = false,
  double nod = 0,
  double turn = 0,
  double roll = 0,
  double wrap = 0,
  double blink = 0,
  double seed = 0,
}) => _stands(
  c,
  x,
  .5 - .5 * down,
  face,
  t,
  y: .74 * down,
  sit: down,
  knee: down,
  talk: talk,
  nod: nod,
  turn: turn,
  roll: roll,
  wrap: wrap,
  blink: blink,
  seed: seed,
);

/// Both of them on the rock or the log.
List<Actor> _percentTwo(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  double nodA = 0,
  double nodB = 0,
  double turn = .25,
  double blinkB = 0,
  double wrap = 0,
  double x = .8,
}) => [
  _percentSat(
    a,
    -x,
    t,
    face: .2,
    talk: who == 'a',
    nod: nodA,
    turn: turn,
    wrap: wrap,
  ),
  _percentSat(
    b,
    x,
    t,
    face: -.2,
    talk: who == 'b',
    nod: nodB,
    turn: -turn,
    blink: blinkB,
    seed: 2,
  ),
];

/// Notes of the song going up from the phone.
List<Particle> _percentNotes(double t) => [
  for (var i = 0; i < 5; i++)
    Particle(
      'note',
      V3(-.4 + i * .5 + .3 * math.sin(t + i), 2.1, -.3),
      (t * .3 + i / 5) % 1.0,
    ),
];

/// The little fire at ([x], [z]), [high] from embers (0) to all it can do (1).
Body _percentFire(double t, double x, double z, [double high = 1]) {
  final polys = <Poly>[];
  void box(double dx, double dz, double w, double y, double h, int c) => addBox(
    polys,
    V3(x + dx - w / 2, y, z + dz - w / 2),
    V3(x + dx + w / 2, y + h, z + dz + w / 2),
    Color(0xFF000000 | c),
    finish: Finish.glow,
  );
  for (var i = 0; i < 5; i++) {
    final glow = .5 + .5 * math.sin(t * 2 + i * 1.9);
    box(
      .24 * math.cos(i * 1.26),
      .24 * math.sin(i * 1.26),
      .16,
      .2,
      .1,
      _blend(0x8A2A20, 0xFF9A3A, glow),
    );
  }
  if (high > 0) {
    for (final (i, (w, h, c)) in const [
      (.52, .55, 0xF2602E),
      (.36, .85, 0xFF9A3A),
      (.2, .62, 0xFFE27A),
    ].indexed) {
      final lick = 1 + .22 * math.sin(t * (7 + i) + i * 2);
      box(.05 * math.sin(t * 5 + i), i * .06, w, .24, h * lick * high, c);
    }
    for (var i = 0; i < 6; i++) {
      final k = (t * .4 + i / 6) % 1.0;
      box(
        .4 * math.sin(i * 2.3 + t),
        .2 * math.cos(i * 1.7),
        .05 * (1 - k),
        .8 + 1.6 * k,
        .05,
        0xFFC25A,
      );
    }
  }
  return Body(polys);
}

/// Pictures in shadow on the bright wall, drawn with [draw].
Body _percentShades(
  double t,
  void Function(void Function(double x, double y, double w, double h, [int c]))
  draw,
) {
  final polys = <Poly>[];
  // The fire moves, and so does all it throws on the wall.
  final sway = .03 * math.sin(t * 6) + .02 * math.sin(t * 9.7);
  draw((x, y, w, h, [c = 0x4E2A48]) {
    if (h <= .01) return;
    final lo = math.max(-4.2, x - w / 2), hi = math.min(4.2, x + w / 2);
    if (hi - lo < .03) return;
    final k = sway * (y - 2);
    addBox(
      polys,
      V3(lo + k, y, c == 0x4E2A48 ? -3.08 : -3.05),
      V3(hi + k, y + h, c == 0x4E2A48 ? -3.06 : -3.03),
      Color(0xFF000000 | c),
      finish: Finish.glow,
    );
  });
  return Body(polys);
}

/// Somebody small in shadow, at [x] on the wall.
void _percentSomebody(
  void Function(double x, double y, double w, double h, [int c]) box,
  double x,
  double y,
) {
  box(x - .09, y, .13, .36);
  box(x + .09, y, .13, .36);
  box(x, y + .34, .4, .44);
  box(x, y + .8, .32, .32);
}

/// The ice that grows from the floor: with the song, [beat] 0 to 1, it changes
/// its colours, one crystal after the other.
Body _percentGems(double t, double beat) {
  final polys = <Poly>[];
  const colors = [0x6CDCFA, 0xA58CF8, 0xF48CD0, 0x7CF0C0, 0xFFD98A];
  for (final (i, (x, h, w)) in const [
    (-6.4, 2.4, .5),
    (-5.6, 1.5, .4),
    (-4.9, 3.1, .56),
    (-4.2, 1.2, .36),
    (-3.5, 2.0, .44),
    (-2.8, .8, .3),
    (2.7, .9, .3),
    (3.4, 2.2, .46),
    (4.1, 1.3, .36),
    (4.8, 3.3, .58),
    (5.6, 1.7, .4),
    (6.3, 2.6, .5),
  ].indexed) {
    final step = t * .9 + i * .8, n = step.floor();
    final now = _blend(
      colors[n % 5],
      colors[(n + 1) % 5],
      _ease(0, 1, step - n),
    );
    final base = i.isEven ? 0x5CC0EC : 0x7C8CF0;
    final light = .5 + .5 * math.sin(t * 3.5 + i * 1.3);
    final c = _blend(base, now, beat * (.55 + .45 * light));
    final up = h * (1 + .07 * beat * light);
    for (final (k, y0, y1) in [(1.0, 0.0, .7), (.62, .7, .9), (.3, .9, 1.0)]) {
      addBox(
        polys,
        V3(x - w * k, up * y0, -3.0 - w * k * .6),
        V3(x + w * k, up * y1, -3.0 + w * k * .6),
        Color(0xFF000000 | _blend(c, 0xFFFFFF, .3 * y0)),
        finish: Finish.glow,
      );
    }
  }
  return Body(polys);
}

/// Snow outside the mouth, seen from within.
Body _percentOutside(double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 46; i++) {
    final x = (_rnd(i, 12.9) * 4.4 + t * .7) % 4.4 - 2.2;
    final y = 3.3 - (_rnd(i, 7.2) * 3 + t * (.5 + .4 * _rnd(i, 4.4))) % 3.0;
    final k = .025 + .02 * _rnd(i, 5.1);
    addBox(
      polys,
      V3(x - k, y - k, -3.74),
      V3(x + k, y + k, -3.72),
      const Color(0xFFFFFFFF),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// Snow between us and the cave.
Body _percentCurtain(double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 70; i++) {
    final x = (_rnd(i, 12.9) * 16 + t * 1.2) % 16 - 8;
    final y = 6.5 - (_rnd(i, 7.2) * 6.5 + t * (.8 + .5 * _rnd(i, 4.4))) % 6.5;
    final z = 4.6 + 1.6 * _rnd(i, 3.7);
    final k = .03 + .02 * _rnd(i, 5.1);
    addBox(
      polys,
      V3(x - k, y - k, z),
      V3(x + k, y + k, z + k),
      const Color(0xFFF4F8FF),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// A golden blanket round the shoulders of the two on the log.
Body _percentWrapped() {
  final polys = <Poly>[];
  void box(V3 lo, V3 hi, int c) => addBox(polys, lo, hi, Color(0xFF000000 | c));
  box(const V3(-1.66, .76, -.5), const V3(1.66, 1.92, -.36), 0xF2C24E);
  for (var i = 0; i < 6; i++) {
    final x = -1.5 + i * .56;
    box(
      V3(x, .78, -.56),
      V3(x + .22, 1.9, -.5),
      i.isEven ? 0xFFE08A : 0xD9A23A,
    );
  }
  for (final s in [-1.0, 1.0]) {
    box(
      V3(math.min(s * 1.56, s * 1.7), .76, -.5),
      V3(math.max(s * 1.56, s * 1.7), 1.8, .1),
      0xFFD873,
    );
  }
  return Body(polys);
}

/// Tops of the trees far under the car, going by.
Body _percentBelow(double t, double speed) {
  final polys = <Poly>[];
  for (var i = 0; i < 16; i++) {
    final x = (_rnd(i, 3.1) * 60 + i * 3.7 - t * speed) % 60 - 30;
    final z = -10 - 8 * _rnd(i, 6.7), top = -2.6 - 3.0 * _rnd(i, 2.9);
    for (var k = 0; k < 5; k++) {
      final w = .5 + k * .75;
      addBox(
        polys,
        V3(x - w, top - 1.9 * (k + 1), z - w),
        V3(x + w, top - 1.9 * k, z + w),
        Color(k < 1 ? 0xFFF4F8FF : (k.isEven ? 0xFF3E6A6A : 0xFFDCE8F4)),
        bottom: false,
      );
    }
  }
  return Body(polys);
}

// --- the film -------------------------------------------------------------------------

const _percentCarSet = [On('percent_cabin', 0, 0), On('percent_straps', 0, 0)];
const _percentCarStuck = [
  On('percent_cabin', 0, 0),
  On('percent_straps', 0, 0),
  On('percent_box', 3.0, -1.9),
];

/// The mast beside the stopped car.
Body _percentMast(double x) => _prop(On('percent_mast', x, -4.6));

final FilmShot _percentUp = _taleShot(
  light: _percentRide,
  seconds: 26,
  set: _percentCarSet,
  title: 'Eight Percent',
  kicker: 'A cold film about staying warm.',
  from: const Shot(3, -1, .75, .06, 19, y: 2.6),
  to: const Shot(0, -.6, .12, .07, 8.0, y: 1.9),
  lines: const [
    FilmLine(6.5, '', '{a} and {b} took the cable car up the mountain.'),
    FilmLine(13, '', 'The last car down leaves before sunset.'),
    FilmLine(19.5, '', 'They meant to be on it.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: _pairUp(a, b, t, who, turn: -.7 * _pulse(12.5, 18, t)),
    bodies: [
      _percentBelow(t, 1.8),
      // One mast after the other stays behind.
      _percentMast(12 - t * 1.8),
      _percentMast(34 - t * 1.8),
    ],
  ),
);

/// Leaning out at the back, with all of the mountains behind it.
final FilmShot _percentView = _taleShot(
  light: _percentRide,
  seconds: 24,
  set: _percentCarSet,
  from: const Shot(-.1, -1.3, -.5, .05, 5.4, y: 1.9),
  to: const Shot(.1, -1, .12, .12, 9.4, y: 1.9),
  lines: const [
    FilmLine(1.2, 'a', 'Look at all that snow.'),
    FilmLine(6.5, 'b', 'You promised me a hot drink after this.'),
    FilmLine(12.5, 'a', 'Two cups. Before dark.'),
    FilmLine(17.8, 'b', 'I will hold you to that.'),
  ],
  act: (t, a, b, who) {
    final out = 1 - _ease(5.2, 7, t);
    final along = headingOf(const Offset(.75, .4), const Offset(.85, -1.35));
    return _cut(
      actors: [
        _roams(
          a,
          const [(0, Offset(-.75, .4)), (1.7, Offset(-.85, -1.5))],
          t,
          talk: who == 'a',
        ).copyWith(
          facing: t > 2 ? turnToward(.75, -2.7, out) : null,
          reach: t > 2 ? 1.25 * out * _ease(2, 2.6, t) : null,
          leftArm: t > 2 ? 1 - out : null,
        ),
        _roams(
          b,
          const [(1, Offset(.75, .4)), (2.6, Offset(.85, -1.35))],
          t,
          talk: who == 'b',
        ).copyWith(
          facing: t < 1
              ? turnToward(-.25, along, _ease(.2, 1, t))
              : t > 2.5
              ? turnToward(
                  along,
                  turnToward(-.75, -1.5, out),
                  _ease(2.5, 3.4, t),
                )
              : null,
          roll: .1 * _pulse(17.6, 22, t),
        ),
      ],
      bodies: [_percentBelow(t + 26, 1.8), _percentMast(9 - t * 1.8)],
    );
  },
);

final FilmShot _percentStop = _taleShot(
  light: _percentBlow,
  seconds: 25,
  set: _percentCarStuck,
  from: const Shot(1, -.8, .5, .14, 12, y: 2.2),
  to: const Shot(-1.9, -1.8, -.22, .05, 6.6, y: 2.1),
  nerves: .35,
  shade: (t) => .5 * _flicker(t, 9),
  lines: const [
    FilmLine(1.2, '', 'Then the storm came over the ridge.'),
    FilmLine(10, 'b', 'Why have we stopped?'),
    FilmLine(15, 'a', 'Halfway. Right beside a tower.'),
    FilmLine(20, 'b', 'Tell me it will start again.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      // The jolt goes through both, and one goes to see.
      _roams(
        a,
        const [
          (0, Offset(-.75, .4)),
          (10.8, Offset(-.75, .4)),
          (13.4, Offset(-1.7, -1.5)),
        ],
        t,
        then: 2.9,
        talk: who == 'a',
      ).copyWith(
        roll: .1 * _pulse(8.7, 9.7, t),
        facing: t < 10.8
            ? turnToward(
                .25,
                headingOf(const Offset(-.75, .4), const Offset(-1.7, -1.5)),
                _ease(9.8, 10.8, t),
              )
            : null,
        turn: -1.1 * _pulse(14.6, 25, t),
      ),
      _stands(
        b,
        .85,
        .4,
        -.25 - .6 * _ease(12, 13.5, t),
        t,
        talk: who == 'b',
        roll: .1 * _pulse(8.8, 9.9, t),
        turn: .6 * _pulse(9.6, 14, t),
        seed: 2,
      ),
    ],
    bodies: [
      _percentMast(-3.5 - 14 * (1 - _ease(0, 9, t))),
      _percentBelow(16 * _ease(0, 9, t), 1),
    ],
  ),
);

final FilmShot _percentEight = _taleShot(
  light: _percentBlow,
  seconds: 25,
  set: _percentCarStuck,
  from: const Shot(.4, -.8, .5, .14, 10, y: 1.9),
  to: const Shot(-1.8, -.2, -.1, .05, 5.3, y: 2.0),
  lines: const [
    FilmLine(1.2, 'a', 'No signal. Not one bar.'),
    FilmLine(6.5, 'b', 'My phone is dead. What about yours?'),
    FilmLine(12, 'a', 'Eight percent. It is all we have.'),
    FilmLine(18.5, 'b', 'Then we use it for what matters.'),
  ],
  act: (t, a, b, who) {
    final (held, phone) = _inHands(
      _walks(
        a,
        const Offset(-1.7, -1.5),
        const Offset(-.75, .4),
        .2,
        2.6,
        t,
        then: .25,
        talk: who == 'a',
      ).copyWith(nod: .15),
      'percent_phone',
      drop: .2,
    );
    return _cut(
      actors: [
        held,
        _stands(b, .75, .4, -.25, t, talk: who == 'b', seed: 2),
      ],
      bodies: [
        _percentMast(-3.5),
        phone,
        if (t > 11.5) _percentShows(t, 11.5, -3.0, .8, -.5, 8),
      ],
    );
  },
);

final FilmShot _percentRadio = _taleShot(
  light: _percentBlow,
  seconds: 23,
  set: _percentCarStuck,
  from: const Shot(2.2, -1.5, .4, .15, 5.8, y: 1.5),
  to: const Shot(.9, -.9, -.32, .1, 8.6, y: 1.8),
  lines: const [
    FilmLine(1.2, 'a', 'There is a radio in the emergency box.'),
    FilmLine(7.5, 'b', 'Hello? Can anyone hear us?'),
    FilmLine(13, '', 'The radio was cracked. It did not even hiss.'),
    FilmLine(18.5, 'b', 'Nothing.'),
  ],
  act: (t, a, b, who) {
    final (who2, radio) = _inHands(
      _walks(
        b,
        const Offset(.75, .4),
        const Offset(1.9, -.7),
        1.5,
        4.2,
        t,
        then: .1,
        talk: who == 'b',
      ),
      'percent_radio',
      drop: .62,
      k: 1.7,
      take: _ease(4.8, 6.2, t),
      from: const On('percent_radio', 3.0, -1.9, y: .95, k: 1.7),
    );
    return _cut(
      actors: [
        _stands(a, -.75, .4, .25 + .9 * _ease(2, 4, t), t, talk: who == 'a'),
        who2,
      ],
      bodies: [_percentMast(-3.5), radio],
    );
  },
);

final FilmShot _percentWarning = _taleShot(
  light: _percentBlow,
  seconds: 25,
  set: _percentCarStuck,
  from: const Shot(0, -2, -.34, -.1, 5.4, y: 3.2),
  to: const Shot(.3, -.8, .36, .14, 10, y: 1.9),
  nerves: .7,
  lines: const [
    FilmLine(1.2, 'b', '{a}, that light was not red before.'),
    FilmLine(7, 'a', 'The grip on the cable is failing.'),
    FilmLine(12.5, 'b', 'There is a ladder on the tower.'),
    FilmLine(18, 'a', 'Then we climb. Take the lamp.'),
  ],
  act: (t, a, b, who) {
    final (who2, lamp) = _inHands(
      _walks(
        b,
        const Offset(1.9, -.7),
        const Offset(.75, .4),
        20.5,
        23.5,
        t,
        then: -.25,
        talk: who == 'b',
      ),
      'percent_lamp',
      drop: .3,
      k: 1.5,
      side: 1,
      take: _ease(18.6, 20, t),
      from: const On('percent_lamp', 3.0, -1.9, y: .95, k: 1.5),
    );
    return _cut(
      actors: [
        _stands(
          a,
          -.75,
          .4,
          .4,
          t,
          talk: who == 'a',
          turn: .3 - 1.2 * _pulse(2.4, 9, t),
          nod: -.3 * _pulse(2.4, 9, t),
        ),
        who2,
      ],
      bodies: [
        _percentMast(-3.5),
        lamp,
        // The warning, on and off.
        _percentWarn(t),
      ],
    );
  },
);

/// The red light over the back window.
Body _percentWarn(double t) {
  final polys = <Poly>[];
  addBox(
    polys,
    const V3(-.42, 3.3, -2.48),
    const V3(.42, 3.8, -2.3),
    t % 1.4 < .8 ? const Color(0xFFFF3B4E) : const Color(0xFF5A2A30),
    finish: Finish.glow,
  );
  return Body(polys);
}

const _percentTowerSet = [
  On('percent_tower', 0, .1),
  On('percent_gondola', 3.6, -1.8, y: 7.4),
];

final FilmShot _percentClimb = _taleShot(
  light: _percentStorm,
  seconds: 25,
  set: _percentTowerSet,
  from: const Shot(-.6, 0, .55, .02, 16, y: 6.0),
  to: const Shot(.9, .4, -.2, .1, 7.6, y: 2.0),
  nerves: .25,
  lines: const [
    FilmLine(1.2, '', 'The ladder was iced over from top to bottom.'),
    FilmLine(7.5, 'a', 'One step at a time. I will go first.'),
    FilmLine(13.5, 'b', 'Do not look down, they said.'),
    FilmLine(19, 'a', 'Seven percent. Save it for the dark.'),
  ],
  act: (t, a, b, who) {
    final ya = 3.6 * (1 - _ease(2, 11, t));
    final yb = 6.6 - 3.4 * _ease(2, 11, t) - 3.2 * _ease(15, 21, t);
    return _cut(
      actors: [
        if (t < 13)
          _stands(
            a,
            0,
            1.05,
            turnToward(
              _pi,
              headingOf(const Offset(0, 1.05), const Offset(-1.6, 1.8)),
              _ease(11.8, 12.9, t),
            ),
            t,
            y: ya,
            reach:
                (1.9 +
                    .35 *
                        math.sin(t * 3) *
                        _ease(2, 3, t) *
                        (1 - _ease(10, 11, t))) *
                (1 - _ease(11.2, 12.2, t)),
            talk: who == 'a',
          )
        else
          _walks(
            a,
            const Offset(0, 1.05),
            const Offset(-1.6, 1.8),
            13,
            15,
            t,
            then: .5,
            talk: who == 'a',
          ),
        _stands(
          b,
          0,
          1.05,
          turnToward(_pi, -.4, _ease(21.5, 23, t)),
          t,
          y: math.max(0.0, yb),
          reach: (1.9 + .35 * math.sin(t * 3 + 2)) * (1 - _ease(21, 22, t)),
          talk: who == 'b',
          seed: 2,
        ),
      ],
      bodies: [if (t > 18.5) _percentShows(t, 18.5, 3.1, .8, .2, 7)],
    );
  },
);

final FilmShot _percentHang = _taleShot(
  light: _percentStorm,
  seconds: 27,
  set: const [On('percent_benttree', 3.0, -1.4)],
  from: const Shot(-1.6, -.6, -.52, .16, 12.6, y: 2.0),
  to: const Shot(1.0, -.8, .16, .05, 6.6, y: 2.3),
  lines: const [
    FilmLine(1.2, '', 'A few steps away stood a tree, bent to one side.'),
    FilmLine(8, 'a', 'I will hang the lamp here.'),
    FilmLine(14.5, 'b', 'Why? We might need it.'),
    FilmLine(20, 'a', 'So we know where we started.'),
  ],
  act: (t, a, b, who) {
    final (who2, lamp) = _inHands(
      _walks(
        a,
        const Offset(-4.4, 1.0),
        const Offset(1.2, -.3),
        1,
        11,
        t,
        then: 2.4,
        talk: who == 'a',
        // To the other one again, once it hangs.
      ).copyWith(
        facing: t > 14.4 ? turnToward(2.4, -.75, _ease(14.8, 16.4, t)) : null,
      ),
      'percent_lamp',
      drop: .3,
      side: -1,
      take: 1 - _ease(12.5, 14.2, t),
      from: const On('percent_lamp', 2.2, -1.4, y: 2.0),
      k: 1.6,
    );
    return _cut(
      actors: [
        who2,
        _walks(
          b,
          const Offset(-6.4, -.3),
          const Offset(-2.2, .7),
          1.5,
          11.5,
          t,
          then: 1.1,
          talk: who == 'b',
        ),
      ],
      bodies: [lamp],
    );
  },
);

/// Out of the wind for a moment, with the way on the phone.
final FilmShot _percentMap = _taleShot(
  light: _percentStorm,
  seconds: 24,
  set: const [On('percent_shelter', 0, 0)],
  from: const Shot(-1.2, -.8, -.42, .1, 10.4, y: 2.1),
  to: const Shot(1.7, 0, .16, .06, 5.6, y: 1.9),
  nerves: .2,
  lines: const [
    FilmLine(1.2, 'a', 'Six percent. Let me open the map.'),
    FilmLine(7, 'b', 'Which way is the station?'),
    FilmLine(12.5, 'a', 'Down and to the left. I think.'),
    FilmLine(18, 'b', 'Think faster. My toes are numb.'),
  ],
  act: (t, a, b, who) {
    final (held, phone) = _inHands(
      _stands(a, -.75, .4, .3, t, talk: who == 'a', nod: .18),
      'percent_phone',
      drop: .2,
    );
    return _cut(
      actors: [
        held,
        _stands(
          b,
          .75,
          .4,
          -.3,
          t,
          talk: who == 'b',
          turn: -.4,
          // Stamping the feet to feel them again.
          jump: t > 17.6 ? .12 * math.sin(t * 9).abs() : 0,
          seed: 2,
        ),
      ],
      bodies: [
        phone,
        _percentScreen(
          3.3,
          .7,
          -.3,
          6,
          map: _ease(2, 14, t),
          grow: math.max(.01, _ease(1.4, 2, t)),
        ),
      ],
    );
  },
);

/// Away from us, until there is hardly anything left of them.
final FilmShot _percentVanish = _taleShot(
  light: _percentStorm,
  seconds: 24,
  set: const [On('percent_drift', 0, 0), On('percent_deadfall', 0, 0)],
  from: const Shot(-.4, 1.2, .5, .2, 6.6, y: 1.7),
  to: const Shot(.8, -3.4, -.12, .08, 9.6, y: 2.0),
  nerves: .5,
  gloom: .35,
  flash: (t) => .5 * _ease(9, 14, t) * (1 - _ease(15.6, 18.4, t)),
  lines: const [
    FilmLine(1.2, '', 'The storm grew worse.'),
    FilmLine(6.5, 'b', 'I cannot see the tower anymore.'),
    FilmLine(12.5, '', 'Behind them everything turned white.'),
    FilmLine(18, 'a', 'Five percent. Stay close to me.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(.8, 2.4)),
          (5.6, Offset(.8, .2)),
          (10.6, Offset(.8, .2)),
          (17.4, Offset(.8, -3.6)),
        ],
        t,
        then: _pi + .7,
        talk: who == 'a',
      ).copyWith(turn: 1.0 * _pulse(18, 23, t)),
      _roams(
        b,
        const [
          (0, Offset(-.8, 2.2)),
          (5.8, Offset(-.8, 0)),
          (10.4, Offset(-.8, 0)),
          (17.2, Offset(-.8, -3.8)),
        ],
        t,
        then: _pi - .7,
        talk: who == 'b',
        // Back over the shoulder, where there was a tower.
      ).copyWith(turn: -1.25 * _pulse(6.2, 10.2, t) - .6 * _pulse(18, 23, t)),
    ],
    bodies: [if (t > 17.8) _percentShows(t, 17.8, 3.6, .8, -4.6, 5)],
  ),
);

const _percentPassSet = [
  On('percent_benttree', .4, -2.2),
  On('percent_lamp', -.4, -2.2, y: 2.0, k: 1.6),
];

final FilmShot _percentSlip = _taleShot(
  light: _percentStorm,
  seconds: 25,
  set: _percentPassSet,
  from: const Shot(-2.6, -.6, .45, .1, 11, y: 2.0),
  to: const Shot(.2, .2, -.24, .16, 5.4, y: 1.4),
  nerves: .45,
  gloom: .35,
  lines: const [
    FilmLine(1.2, 'b', 'Every bent tree out here looks the same.'),
    FilmLine(8, 'a', 'Do not stop. Keep walking.'),
    FilmLine(13.5, 'b', 'Ow! My ankle.'),
    FilmLine(18.5, 'a', 'Lean on me. I have you.'),
  ],
  act: (t, a, b, who) {
    // Up to the knees in it, and out again with a hand to hold on to.
    final down = _ease(13.3, 13.9, t) * (1 - _ease(19.6, 21.6, t));
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-5.6, 1.0),
          const Offset(1.3, 1.0),
          1,
          13,
          t,
          then: -1.2,
          talk: who == 'a',
        ).copyWith(
          bend: t < 13.4 ? 0 : .5 * _pulse(16.6, 21.8, t),
          reach: t < 13.4 ? null : 1.0 * _pulse(16.6, 21.8, t),
        ),
        _walks(
          b,
          const Offset(-6.8, -.3),
          const Offset(-.75, .4),
          1,
          13.2,
          t,
          then: .5,
          talk: who == 'b',
        ).copyWith(
          sit: t < 13.2 ? null : down,
          knee: 0,
          nod: .2 * down,
          roll: -.14 * _ease(20, 22, t),
        ),
      ],
    );
  },
);

final FilmShot _percentFound = _taleShot(
  light: _percentDusk,
  seconds: 23,
  set: const [On('percent_mouth', 0, 0)],
  from: const Shot(-1.6, -1.4, .55, .3, 15, y: 1.8),
  to: const Shot(0, -2.0, -.1, .06, 7.0, y: 1.9),
  gloom: .45,
  lines: const [
    FilmLine(1.2, '', 'Night was falling when they saw a dark gap.'),
    FilmLine(8.5, 'a', 'A cave. A small one, but dry.'),
    FilmLine(15, 'b', 'Right now it looks like a palace.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(-5.0, 1.6)),
          (9, Offset(.8, .4)),
          (15, Offset(.8, .4)),
          (21, Offset(.8, -1.8)),
        ],
        t,
        talk: who == 'a',
      ),
      _roams(
        b,
        const [
          (0, Offset(-6.2, .2)),
          (9.5, Offset(-.7, .2)),
          (15.5, Offset(-.7, .2)),
          (21.5, Offset(-.7, -1.8)),
        ],
        t,
        talk: who == 'b',
      ),
    ],
  ),
);

/// By the way in, where the moon still helps.
final FilmShot _percentAnkle = _taleShot(
  light: _percentCave,
  seconds: 25,
  set: const [On('percent_stool', 1.1, 0)],
  from: const Shot(-.2, -1.4, .45, .24, 10.4, y: 1.8),
  to: const Shot(.3, 0, -.22, .16, 5.8, y: 1.4),
  gloom: .4,
  lines: const [
    FilmLine(1.2, 'a', 'Let me see that ankle.'),
    FilmLine(6.8, 'b', 'It is swollen. I am not walking tonight.'),
    FilmLine(13.5, 'a', 'Then neither am I.'),
    FilmLine(18.5, 'b', 'You could go. You would be faster alone.'),
  ],
  act: (t, a, b, who) {
    final care = 1 - _ease(12.6, 14, t);
    return _cut(
      actors: [
        _stands(
          a,
          -.95,
          .75,
          1.15,
          t,
          sit: 1,
          knee: 0,
          bend: .32 * care,
          reach: .9 * care,
          nod: .25 * care - .16 * (1 - care),
          talk: who == 'a',
        ),
        _percentSat(
          b,
          1.1,
          t,
          face: -.45,
          talk: who == 'b',
          nod: .2 * care,
          turn: -.35 - .5 * _pulse(18, 25, t),
          seed: 2,
        ),
      ],
      bodies: [_percentOutside(t)],
    );
  },
);

/// Deeper in, where the ice grows like trees.
final FilmShot _percentWarm = _taleShot(
  light: _percentIce,
  seconds: 24,
  set: const [On('percent_icestone', 0, 0)],
  from: const Shot(1.0, -1.4, -.5, .08, 9.4, y: 2.2),
  to: const Shot(0, .2, .14, .1, 4.8, y: 1.9),
  gloom: .4,
  lines: const [
    FilmLine(1.2, 'a', 'Not a chance. Put your hands in my pockets.'),
    FilmLine(8, 'b', 'Your pockets are freezing too.'),
    FilmLine(13.5, 'a', 'Then we freeze together and thaw together.'),
    FilmLine(19.5, 'b', 'That is terrible science.'),
  ],
  act: (t, a, b, who) {
    const pa = Offset(-.8, .4), pb = Offset(.8, .4);
    final gems = _percentGems(t * .3, .15);
    if (t > 13.4) {
      final (who, air) = _hug(t - 13.4, a, b, pa, pb);
      return _cut(actors: who, bodies: [gems], air: air);
    }
    // Trembling, both of them.
    final cold = .02 * math.sin(t * 22) * (1 - _ease(9, 13, t));
    return _cut(
      actors: [
        _stands(
          a,
          pa.dx,
          pa.dy,
          _pi / 2 - .3 + .3 * _ease(12, 13.2, t),
          t,
          talk: who == 'a',
          roll: cold,
        ),
        _stands(
          b,
          pb.dx,
          pb.dy,
          -_pi / 2 + .3 - .3 * _ease(12, 13.2, t),
          t,
          talk: who == 'b',
          roll: -cold,
          seed: 2,
        ),
      ],
      bodies: [gems],
    );
  },
);

/// Everything they could find that burns, and everything there is to eat.
final FilmShot _percentShare = _taleShot(
  light: _percentEmber,
  seconds: 26,
  set: const [
    On('percent_stool', -1.7, 0, r: .3),
    On('percent_stool', 1.7, 0, r: -.3),
    On('percent_hearth', 0, .7),
  ],
  from: const Shot(.9, .1, .5, .3, 8.8, y: 1.4),
  to: const Shot(.1, 0, -.1, .12, 5.2, y: 1.6),
  gloom: .35,
  lines: const [
    FilmLine(1.2, 'b', 'I have one chocolate bar. A bit squashed.'),
    FilmLine(7.5, 'a', 'You had chocolate this whole time?'),
    FilmLine(13, 'b', 'I was saving it for an emergency.'),
    FilmLine(19, 'a', 'Half each. No cheating.'),
  ],
  act: (t, a, b, who) {
    final one = _percentSat(a, -1.7, t, face: .75, talk: who == 'a', nod: -.05);
    final two = _percentSat(b, 1.7, t, face: -.75, talk: who == 'b', seed: 2);
    final fire = _percentFire(t, 0, .7);
    if (t < 20) {
      final (held, bar) = _inHands(
        two,
        'percent_choc',
        drop: .3,
        up: .1,
        k: 2.0,
      );
      return _cut(actors: [one, held], bodies: [fire, bar]);
    }
    final (left, half) = _inHands(one, 'percent_half', drop: .25, k: 2.0);
    final (right, other) = _inHands(two, 'percent_half', drop: .25, k: 2.0);
    return _cut(actors: [left, right], bodies: [fire, half, other]);
  },
);

const _percentFireSet = [
  On('percent_seat', 0, 0),
  On('percent_hearth', -2.3, 1.2),
];

/// What is told goes over the wall behind them, made of shadow.
final FilmShot _percentRegret = _taleShot(
  light: _percentEmber,
  seconds: 26,
  set: _percentFireSet,
  from: const Shot(-.3, .2, -.34, .1, 5.8, y: 1.7),
  to: const Shot(0, -1.2, .16, .12, 8.6, y: 2.5),
  gloom: .4,
  lines: const [
    FilmLine(1.2, 'b', 'Tell me something you never talk about.'),
    FilmLine(7.5, 'a', 'I was offered a place far away, once.'),
    FilmLine(14, 'a', 'I said no and never asked myself why.'),
    FilmLine(20, 'b', 'Maybe the answer is sitting next to you.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: _percentTwo(a, b, t, who, turn: .3, nodA: .18 * _pulse(6, 20, t)),
    bodies: [
      _percentFire(t, -2.3, 1.2),
      _percentShades(t, (box) {
        // The train that would have gone there. It leaves without anybody.
        final x = -9 + 8.4 * _ease(7, 10, t) + 11 * _ease(14.4, 19, t);
        for (var i = 0; i < 3; i++) {
          final w = x + i * 2.05;
          box(w, 2.9, 1.9, .9);
          for (final d in [-.6, 0.0, .6]) {
            box(w + d, 3.3, .36, .3, 0xFFC97A);
            box(w + d, 2.76, .26, .18);
          }
        }
        box(x + 5.0, 2.9, .5, .55);
        box(x + 5.0, 3.5, .2, .5);
        box(0, 2.66, 8.4, .1);
        final come = _ease(9, 11.5, t);
        if (come > 0) {
          // On the platform, with a bag.
          _percentSomebody(box, 2.2 + 1.4 * (1 - come), 3.96);
          box(2.62 + 1.4 * (1 - come), 3.96, .26, .24);
          box(2.4, 3.86, 2.2, .1);
        }
        if (t > 19.5) {
          _percentSomebody(box, 1.6 - 1.4 * (1 - _ease(19.5, 21.5, t)), 3.96);
          box(1.2, 3.86, 2.6, .1);
        }
      }),
    ],
  ),
);

/// Four percent: the phone lets go of what it can. They only begin.
final FilmShot _percentDreams = _taleShot(
  light: _percentEmber,
  seconds: 26,
  set: _percentFireSet,
  from: const Shot(2.7, -.2, .3, .06, 4.8, y: 1.9),
  to: const Shot(-.1, -1.4, -.2, .14, 8.4, y: 2.6),
  gloom: .4,
  lines: const [
    FilmLine(1.2, '', 'Four percent. The phone began closing things.'),
    FilmLine(8, 'b', 'I always wanted a little house with a garden.'),
    FilmLine(14.5, 'b', 'And I kept saying later. Later.'),
    FilmLine(20, 'a', 'Then we stop saying later.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: _percentTwo(
      a,
      b,
      t,
      who,
      turn: .3,
      nodB: -.12 * _pulse(7.6, 14, t),
    ),
    bodies: [
      _percentFire(t, -2.3, 1.2),
      if (t < 8.6)
        _percentScreen(
          3.2,
          .7,
          -.4,
          4,
          apps: 6 - t,
          grow: math.max(.01, 1 - _ease(7.4, 8.4, t)),
        ),
      _percentShades(t, (box) {
        final up = _ease(8.2, 11, t), grow = _ease(11, 14.4, t);
        box(0, 2.6, 7.6 * _ease(7.6, 9, t), .12);
        // The house, with light in it.
        box(-.4, 2.7, 1.9, 1.0 * up);
        for (var i = 0; i < 4; i++) {
          box(-.4, 3.7 + i * .16, 2.3 - i * .5, .17 * _ease(9.8, 11, t));
        }
        box(.2, 3.9, .26, .6 * _ease(10.4, 11.4, t));
        if (up > .9) {
          box(-.8, 3.0, .4, .4, 0xFFD98A);
          box(.05, 2.7, .4, .7, 0xFFD98A);
        }
        // And the garden, one thing after the other.
        for (var i = 0; i < 6; i++) {
          final x = const [-3.0, -2.5, -2.0, 1.2, 1.7, 2.2][i];
          final k = _ease(i * .1, .5 + i * .1, grow);
          box(x, 2.7, .08, .5 * k);
          box(x, 2.7 + .46 * k, .3 * k, .26 * k);
          box(x, 2.78 + .46 * k, .12 * k, .1 * k, 0xFFB46A);
        }
        box(3.1, 2.7, .2, 1.0 * grow);
        box(3.1, 3.5, 1.2 * grow, .9 * grow);
        final both = _ease(20, 21.4, t);
        if (both > 0) {
          _percentSomebody(box, 1.0 + 1.6 * (1 - both), 2.7);
          _percentSomebody(box, 1.55 + 1.6 * (1 - both), 2.7);
        }
      }),
    ],
  ),
);

/// Out in the snow, looking in: the only warm spot on the mountain.
final FilmShot _percentBetter = _taleShot(
  light: _percentOut,
  seconds: 24,
  set: const [
    On('percent_arch', 0, 3.2),
    On('percent_seat', 0, -.6),
    On('percent_hearth', 0, 1.2),
  ],
  from: const Shot(.4, .4, .3, .1, 15.5, y: 2.6),
  to: const Shot(0, 0, -.14, .06, 10.2, y: 2.0),
  gloom: .3,
  lines: const [
    FilmLine(1.2, 'a', 'I would call home more often.'),
    FilmLine(7, 'b', 'I would be angry for less time.'),
    FilmLine(13, 'a', 'You are never angry for long.'),
    FilmLine(18, 'b', 'I would still make it shorter.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      for (final p in _percentTwo(
        a,
        b,
        t,
        who,
        turn: .2 + .4 * _ease(12, 13.5, t),
      ))
        p.copyWith(pos: V3(p.pos.x, p.pos.y, p.pos.z - .6)),
    ],
    bodies: [_percentFire(t, 0, 1.2, .8), _percentCurtain(t)],
  ),
);

/// The fire is down to embers, and so is one of them.
final FilmShot _percentSleepy = _taleShot(
  light: _percentCold,
  seconds: 25,
  set: const [
    On('percent_seat', 0, 0),
    On('percent_hearth', 0, 1.7),
    On('percent_icestone', 0, .2),
  ],
  from: const Shot(-.4, 0, .5, .2, 8.6, y: 1.5),
  to: const Shot(1.5, 0, .02, .06, 4.9, y: 1.8),
  gloom: .55,
  lines: const [
    FilmLine(1.2, 'b', 'I will just close my eyes a little.'),
    FilmLine(7, 'a', '{b}. No. Look at me.'),
    FilmLine(12.5, 'b', 'I am so tired.'),
    FilmLine(18, 'a', 'Three percent. Enough for one thing.'),
  ],
  act: (t, a, b, who) {
    final sinks = _ease(1.6, 6, t) * (1 - .8 * _pulse(8, 12.6, t));
    final two = _percentTwo(
      a,
      b,
      t,
      who,
      turn: .5 * _ease(6, 8, t),
      nodB: .32 * sinks,
      blinkB: who == 'b' ? .6 : sinks,
    );
    return _cut(
      actors: [
        two[0],
        two[1].copyWith(roll: .2 * sinks),
      ],
      bodies: [
        _percentFire(t, 0, 1.7, 0),
        if (t > 17.5) _percentShows(t, 17.5, 3.1, .7, -.4, 3),
      ],
    );
  },
);

/// One song: the ice takes up its colours, and somebody gets up to dance.
final FilmShot _percentSong = _taleShot(
  light: _percentIce,
  seconds: 28,
  set: const [On('percent_seat', 0, -.9)],
  from: const Shot(1.8, -.4, -.36, .06, 5.6, y: 1.9),
  to: const Shot(0, -.6, .2, .16, 9.6, y: 2.0),
  gloom: .25,
  lines: const [
    FilmLine(1.2, '', '{a} played their favorite song, very quietly.'),
    FilmLine(8, 'b', 'You remembered which one.'),
    FilmLine(14, 'a', 'You sing it wrong every single time.'),
    FilmLine(20.5, 'b', 'Then stay awake and correct me.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(9.6, 12, t), close = _ease(12, 13.6, t);
    final sway = _ease(5, 9, t) * math.sin(t * 1.8);
    Actor one(AvatarConfig c, double s, String me, double seed) => _stands(
      c,
      s * .84 + .14 * sway * close,
      -.8 + .7 * up + .5 * close,
      s * (-.2 - 1.2 * close),
      t,
      y: .74 * (1 - up),
      sit: 1 - up,
      knee: 1 - up,
      talk: who == me,
      turn: -s * .3 * (1 - close),
      roll: .1 * sway,
      nod: s > 0 ? .25 * (1 - _ease(2, 7, t)) : 0,
      seed: seed,
    );
    return _cut(
      actors: [one(a, -1, 'a', 0), one(b, 1, 'b', 2)],
      bodies: [
        _percentGems(t, _ease(1, 6, t)),
        _percentScreen(3.2, .7, -.7, 2),
      ],
      air: _percentNotes(t),
    );
  },
);

/// Up from the stone, and out to where the moon is.
final FilmShot _percentRise = _taleShot(
  light: _percentCave,
  seconds: 24,
  set: const [On('percent_stool', -1.9, -.3)],
  from: const Shot(-.9, 0, .4, .12, 5.6, y: 1.8),
  to: const Shot(0, -2.2, -.08, .12, 9.4, y: 2.0),
  gloom: .4,
  lines: const [
    FilmLine(1.2, '', 'The song ended. Morning was hours away.'),
    FilmLine(7.5, 'b', 'If we stay, I will fall asleep.'),
    FilmLine(13, 'a', 'Then we walk. Lean on me.'),
    FilmLine(18.5, 'b', 'Two percent. Do not waste it on me.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(13.6, 15.6, t);
    return _cut(
      actors: [
        _roams(
          a,
          const [
            (0, Offset(.3, .5)),
            (17, Offset(.3, .5)),
            (23.6, Offset(.8, -2.4)),
          ],
          t,
          talk: who == 'a',
        ).copyWith(
          facing: t < 16
              ? -1.25
              : t < 17.2
              ? turnToward(-1.25, 2.97, _ease(16, 17.2, t))
              : null,
          reach: t < 16.6 ? 1.1 * _pulse(12.8, 16.4, t) : null,
        ),
        if (t < 16.6)
          _stands(
            b,
            -1.9,
            -.1 + .8 * up,
            turnToward(
              .5,
              headingOf(const Offset(-1.9, .7), const Offset(-.9, .5)),
              _ease(15.6, 16.6, t),
            ),
            t,
            y: .74 * (1 - up),
            sit: 1 - up,
            knee: 1 - up,
            nod: .2 * (1 - _ease(6, 7.4, t)),
            talk: who == 'b',
            seed: 2,
          )
        else
          _roams(
            b,
            const [
              (0, Offset(-1.9, .7)),
              (16.6, Offset(-1.9, .7)),
              (18, Offset(-.9, .5)),
              (23.4, Offset(-.75, -2.4)),
            ],
            t,
            talk: who == 'b',
          ),
      ],
      bodies: [_percentOutside(t)],
    );
  },
);

const _percentLeaveSet = [
  On('percent_benttree', -3.0, -2.6),
  On('percent_lamp', -3.8, -2.6, y: 2.0, k: 1.6),
  On('percent_deadfall', 6.2, -1.6),
];

final FilmShot _percentAgain = _taleShot(
  light: _percentNight,
  seconds: 24,
  set: _percentLeaveSet,
  from: const Shot(-.6, -5.6, .42, .16, 11, y: 2.2),
  to: const Shot(-.2, .2, -.16, .08, 7.6, y: 1.9),
  gloom: .5,
  nerves: .25,
  lines: const [
    FilmLine(1.2, '', 'They went out again, one leaning on the other.'),
    FilmLine(8.5, 'b', 'Are we going down?'),
    FilmLine(13.5, 'a', 'I think so. It all feels like down.'),
    FilmLine(19, 'b', 'Just do not let go.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-.75, -9.4),
        const Offset(-.75, .2),
        1,
        23,
        t,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(.75, -9.4),
        const Offset(.75, .2),
        1,
        23,
        t,
        talk: who == 'b',
      ),
    ],
  ),
);

final FilmShot _percentGlow = _taleShot(
  light: _percentNight,
  seconds: 24,
  set: const [
    On('percent_benttree', 6.2, -5.4),
    On('percent_lamp', 5.3, -5.4, y: 2.0, k: 2.2),
    On('percent_drift', -3, -5.6),
  ],
  from: const Shot(-1.9, .3, -.5, .06, 5.6, y: 1.9),
  to: const Shot(2.8, -3, -.12, .1, 10.4, y: 2.2),
  gloom: .5,
  lines: const [
    FilmLine(1.2, 'b', 'Look! Over there. A light!'),
    FilmLine(7, 'a', 'Someone is out there.'),
    FilmLine(12, 'b', 'Hey! We are here!'),
    FilmLine(17, '', 'They ran, as well as three legs can run.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(-5.0, .9)),
          (10, Offset(-1.6, .6)),
          (16, Offset(-1.6, .6)),
          (23, Offset(3.4, -1.4)),
        ],
        t,
        talk: who == 'a',
      ),
      _roams(
        b,
        const [
          (0, Offset(-5.9, -.3)),
          (10, Offset(-2.5, -.6)),
          (16.2, Offset(-2.5, -.6)),
          (23.2, Offset(2.4, -2.5)),
        ],
        t,
        talk: who == 'b',
      ),
    ],
  ),
);

const _percentLampSet = [
  On('percent_benttree', 2.6, 1.3),
  On('percent_lamp', 1.7, 1.3, y: 2.0, k: 1.9),
];

final FilmShot _percentLampAgain = _taleShot(
  light: _percentNight,
  seconds: 27,
  set: _percentLampSet,
  from: const Shot(.4, -1.8, -.62, .1, 11.6, y: 2.0),
  to: const Shot(.6, -.1, -.08, .04, 5.8, y: 2.0),
  gloom: .55,
  lines: const [
    FilmLine(7.5, '', 'It was a lamp, hanging from a bent tree.'),
    FilmLine(14, 'b', 'That is our lamp.'),
    FilmLine(20, 'a', 'We walked in a circle.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-1.3, -8.6),
        const Offset(-.85, -.3),
        .6,
        9,
        t,
        then: .5,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(.3, -8.6),
        const Offset(.75, -.4),
        .6,
        9.2,
        t,
        then: .25,
        talk: who == 'b',
      ),
    ],
  ),
);

final FilmShot _percentPrints = _taleShot(
  light: _percentNight,
  seconds: 25,
  set: _percentLampSet,
  from: const Shot(-.1, .5, -.55, .42, 5.2, y: .8),
  to: const Shot(0, -3.8, -.3, .84, 15, y: 0),
  gloom: .45,
  lines: const [
    FilmLine(1.2, 'b', 'A whole night. For nothing.'),
    FilmLine(7, 'a', 'Wait. Look down. Look at our footprints.'),
    FilmLine(13.5, 'b', 'What about them?'),
    FilmLine(18, 'a', 'We did not waste it. We drew something.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.85,
        -.3,
        .5,
        t,
        talk: who == 'a',
        nod: .25 * _pulse(6, 17, t),
      ),
      _stands(
        b,
        .75,
        -.4,
        -.3,
        t,
        talk: who == 'b',
        nod: .25 * _pulse(12, 24, t),
        seed: 2,
      ),
    ],
  ),
);

const _percentRingSet = [
  On('percent_log', 0, -.05),
  On('percent_benttree', 7.8, -3.8),
  On('percent_lamp', 6.9, -3.8, y: 2.0, k: 1.6),
];

final FilmShot _percentCircle = _taleShot(
  light: _percentBlue,
  seconds: 25,
  set: _percentRingSet,
  from: const Shot(.1, .3, .45, .08, 6, y: 1.8),
  to: const Shot(0, -1, 0, 1.02, 21, y: 0),
  lines: const [
    FilmLine(1.2, '', 'The snow had stopped.'),
    FilmLine(7, '', 'Round and round, they had walked a giant ring.'),
    FilmLine(14.5, '', 'Too big to notice from inside it.'),
    FilmLine(20, '', 'Easy to see from the sky.'),
  ],
  act: (t, a, b, who) =>
      _cut(actors: _pairUp(a, b, t, who, z: .7, gap: 1.5, nod: -.15)),
);

/// What they lay on the ring, and when: always where one of them just is.
const _percentMarks = [
  (On('percent_branch', -5.9, 1.2, r: 1.3), 6.6),
  (On('percent_foil', 5.9, 1.0, r: 1.4), 7.0),
  (On('percent_branch', -6.0, -2.2, r: 1.8), 11.0),
  (On('percent_foil', 5.7, -2.0, r: 1.8), 11.4),
  (On('percent_branch', -4.0, -5.4, r: .8), 15.0),
  (On('percent_foil', 4.0, -5.4, r: -.8), 15.4),
  (On('percent_branch', 0, -7.0), 17.0),
  (On('percent_foil', -4.4, 3.2, r: .8), 21.6),
  (On('percent_foil', 4.4, 3.2, r: -.8), 21.8),
];

/// All of the marks, lying where they were put.
List<Body> _percentLaid() => [for (final (o, _) in _percentMarks) _prop(o)];

/// Up and down the ring with their arms full.
final FilmShot _percentBrighter = _taleShot(
  light: _percentBlue,
  seconds: 26,
  set: _percentRingSet,
  from: const Shot(-2.4, .3, -.5, .3, 7.6, y: 1.4),
  to: const Shot(.4, -1.2, .3, .5, 15.4, y: .8),
  lines: const [
    FilmLine(1.2, 'a', 'Branches. Dark ones. We lay them on the ring.'),
    FilmLine(8, 'b', 'The emergency blankets shine. Use them.'),
    FilmLine(15, 'a', 'Anything a pilot could see.'),
    FilmLine(20.5, 'b', 'Now it looks like we meant it.'),
  ],
  act: (t, a, b, who) {
    Actor goes(AvatarConfig c, double s, String me, double late) => _roams(
      c,
      [
        (0, Offset(s * .75, .7)),
        (1.2 + late, Offset(s * .75, .7)),
        (6 + late, Offset(s * 4.8, 1.3)),
        (7.2 + late, Offset(s * 4.8, 1.3)),
        (10.4 + late, Offset(s * 4.9, -1.7)),
        (11.6 + late, Offset(s * 4.9, -1.7)),
        (14.4 + late, Offset(s * 3.3, -4.4)),
        (15.8 + late, Offset(s * 3.3, -4.4)),
        (20.4 + late, Offset(s * 2.5, .9)),
        (22.4 + late, Offset(s * .75, .9)),
      ],
      t,
      then: -s * .25,
      talk: who == me,
    );
    final one = goes(a, -1, 'a', 0), two = goes(b, 1, 'b', .4);
    final (left, branch) = _inHands(one, 'percent_branch', drop: .1, k: .8);
    final (right, foil) = _inHands(two, 'percent_foil', drop: .1, k: .8);
    final carry = t < 14.6;
    return _cut(
      actors: carry ? [left, right] : [one, two],
      bodies: [
        for (final (o, at) in _percentMarks)
          if (t > at) _prop(o),
        if (carry) ...[branch, foil],
      ],
    );
  },
);

final FilmShot _percentOne = _taleShot(
  light: _percentBlue,
  seconds: 27,
  set: _percentRingSet,
  from: const Shot(-.6, .2, .5, .16, 10, y: 1.9),
  to: const Shot(1.7, .2, -.12, .06, 5.6, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'One percent.'),
    FilmLine(6, '', '{a} typed something and pressed send.'),
    FilmLine(12.5, 'b', 'Who are you writing to?'),
    FilmLine(17.5, 'a', 'Somebody important.'),
    FilmLine(22.5, '', 'No signal. It did not go.'),
  ],
  act: (t, a, b, who) {
    final (held, phone) = _inHands(
      _stands(
        a,
        -.75,
        .7,
        .25,
        t,
        talk: who == 'a',
        nod: .2 * (1 - _ease(16, 17, t)),
      ),
      'percent_phone',
      drop: .2,
    );
    return _cut(
      actors: [
        held,
        _stands(
          b,
          .75,
          .7,
          -.25,
          t,
          talk: who == 'b',
          turn: -.4 * _ease(11, 13, t),
          seed: 2,
        ),
      ],
      bodies: [
        ..._percentLaid(),
        phone,
        _percentScreen(3.2, .75, 0, 1, sent: t > 9),
      ],
    );
  },
);

final FilmShot _percentDies = _taleShot(
  light: _percentBlue,
  seconds: 27,
  set: _percentRingSet,
  from: const Shot(2.5, .2, .14, .03, 5.0, y: 2.0),
  to: const Shot(.2, -1, -.44, .3, 13.4, y: 1.4),
  gloom: .35,
  lines: const [
    FilmLine(2, '', 'Then the screen went black.'),
    FilmLine(9, 'b', 'Well. That is that.'),
    FilmLine(15, 'a', 'Sit with me.'),
    FilmLine(20.5, '', 'They did not know if anyone would come.'),
  ],
  act: (t, a, b, who) {
    final down = _ease(15.5, 19, t);
    return _cut(
      actors: [
        _percentSat(a, -.8, t, down: down, face: .2, talk: who == 'a'),
        _percentSat(b, .8, t, down: down, face: -.2, talk: who == 'b', seed: 2),
      ],
      bodies: [
        ..._percentLaid(),
        if (t < 2.4)
          _percentScreen(3.2, .75, 0, 1)
        else if (t < 11.6)
          _percentScreen(
            3.2,
            .75,
            0,
            1,
            dead: true,
            grow: math.max(.01, 1 - _ease(10, 11.4, t)),
          ),
      ],
    );
  },
);

final FilmShot _percentWait = _taleShot(
  light: _percentNight,
  seconds: 26,
  set: _percentRingSet,
  from: const Shot(0, -2, .4, .02, 10.4, y: 3.4),
  to: const Shot(0, 0, -.12, .02, 5.0, y: 1.9),
  gloom: .4,
  lines: const [
    FilmLine(1.2, 'b', 'If nobody comes, I am glad it was with you.'),
    FilmLine(8.5, 'a', 'Somebody is coming.'),
    FilmLine(13.5, 'b', 'You cannot know that.'),
    FilmLine(18.5, 'a', 'No. Stay awake anyway.'),
  ],
  act: (t, a, b, who) {
    final two = _percentTwo(a, b, t, who, turn: .4 - .2 * _ease(10, 14, t));
    final lean = _ease(3, 6, t);
    return _cut(
      actors: [
        two[0].copyWith(nod: -.2 * _pulse(8, 14, t)),
        two[1].copyWith(roll: .16 * lean),
      ],
      bodies: [..._percentLaid(), _percentWrapped()],
    );
  },
);

final FilmShot _percentMorning = _taleShot(
  light: _percentDawn,
  seconds: 26,
  set: _percentRingSet,
  from: const Shot(0, 0, -.42, .02, 6.2, y: 2.1),
  to: const Shot(-.4, -2.4, .16, .14, 14.4, y: 3.4),
  lines: const [
    FilmLine(1.2, '', 'Morning came, clear and bright.'),
    FilmLine(7, 'b', '{a}. Do you hear that?'),
    FilmLine(12.5, 'a', 'Get up! Wave! Wave!'),
    FilmLine(18, '', 'A rescue pilot had seen a ring in the snow.'),
  ],
  act: (t, a, b, who) {
    final down = 1 - _ease(11, 13, t);
    final wave = _ease(13, 14, t) * (.8 + .2 * math.sin(t * 8));
    return _cut(
      actors: [
        _percentSat(
          a,
          -.8 - .7 * _ease(11.5, 13, t),
          t,
          down: down,
          face: .2,
          talk: who == 'a',
          nod: -.25 * _ease(7, 9, t),
        ).copyWith(arms: wave),
        _percentSat(
          b,
          .8 + .7 * _ease(11.5, 13, t),
          t,
          down: down,
          face: -.2,
          talk: who == 'b',
          nod: -.25 * _ease(6, 8, t),
          seed: 2,
        ).copyWith(arms: wave),
      ],
      bodies: [
        ..._percentLaid(),
        _percentChopper(
          -22 + 20 * _ease(5, 20, t),
          5.2 + .15 * math.sin(t * 1.3),
          -7.6,
          t,
          k: 1.5,
        ),
      ],
    );
  },
);

/// Down it comes, right in the middle of what they drew.
final FilmShot _percentSaved = _taleShot(
  light: _percentDawn,
  seconds: 24,
  set: const [..._percentRingSet, On('percent_drift', 1, -6.6)],
  from: const Shot(-2.6, -2, .5, .2, 14, y: 2.4),
  to: const Shot(-1.2, -.2, -.1, .08, 7.6, y: 2.0),
  lines: const [
    FilmLine(1.2, 'Pilot', 'I almost flew past. Then I saw your ring.'),
    FilmLine(8.5, 'b', 'We made it by getting lost.'),
    FilmLine(14.5, 'Pilot', 'Best mistake you ever made. Come on.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(1.0, .8)),
          (18.2, Offset(1.0, .8)),
          (23.8, Offset(-1.9, .5)),
        ],
        t,
        talk: who == 'a',
      ).copyWith(
        facing: t < 18.2
            ? turnToward(
                -.95,
                headingOf(const Offset(1.0, .8), const Offset(-1.9, .5)),
                _ease(17, 18.2, t),
              )
            : null,
      ),
      _roams(
        b,
        const [
          (0, Offset(2.6, 1.1)),
          (18.4, Offset(2.6, 1.1)),
          (24, Offset(-.3, 1.7)),
        ],
        t,
        talk: who == 'b',
      ).copyWith(
        facing: t < 18.4
            ? turnToward(
                -1.0,
                headingOf(const Offset(2.6, 1.1), const Offset(-.3, 1.7)),
                _ease(17.2, 18.4, t),
              )
            : null,
      ),
      _roams(
        _percentRescuer,
        const [
          (0, Offset(-3.6, -.6)),
          (.3, Offset(-3.6, -.6)),
          (3.4, Offset(-1.2, 1.0)),
          (17, Offset(-1.2, 1.0)),
          (22.6, Offset(-4.4, .4)),
        ],
        t,
        talk: who == 'Pilot',
      ).copyWith(
        facing: t > 3.4 && t < 17
            ? turnToward(
                turnToward(
                  headingOf(const Offset(-3.6, -.6), const Offset(-1.2, 1.0)),
                  1.35,
                  _ease(3.4, 3.8, t),
                ),
                headingOf(const Offset(-1.2, 1.0), const Offset(-4.4, .4)),
                _ease(16, 17, t),
              )
            : null,
        arms: .5 * _pulse(14.4, 17, t),
      ),
      // The other one keeps the door, and waves.
      _stands(
        _percentHelper,
        -6.6,
        -.7,
        .9,
        t,
        arms: .6 + .25 * math.sin(t * 5),
        seed: 5,
      ),
    ],
    bodies: [..._percentLaid(), _percentChopper(-5.4, .02, -3.0, t, k: 1.7)],
  ),
);

const _percentHomeSet = [On('percent_table', 2.7, -.6)];

/// The phone itself, on the table.
Body _percentOnTable() =>
    _prop(const On('percent_phone', 2.2, -.45, y: 1.07, r: _pi, k: 1.4));

/// The two cups that were promised, up in the car, stand there now.
const _percentLastSet = [
  ..._percentHomeSet,
  On('percent_cups', 3.25, -.65, y: 1.07, k: 1.2),
];

final FilmShot _percentCharge = _taleShot(
  light: _percentHome,
  seconds: 27,
  set: _percentHomeSet,
  from: const Shot(-2.4, -1, -.34, .06, 6.0, y: 2.1),
  to: const Shot(.1, -.6, .2, .18, 9.6, y: 1.8),
  chat: const [
    FilmLine(14, 'a', 'If we get out of here, I have something to tell you.'),
  ],
  lines: const [
    FilmLine(1.2, '', 'Back at home, the old phone was charging.'),
    FilmLine(7.5, 'b', 'It turns on! {a}, it still works.'),
    FilmLine(20, 'b', 'There is one message that never left.'),
  ],
  act: (t, a, b, who) {
    final (brings, cups) = _inHands(
      _walks(
        a,
        const Offset(-7.4, 1.0),
        const Offset(-.75, .4),
        8,
        13.4,
        t,
        then: .5,
        talk: who == 'a',
      ),
      'percent_cups',
      drop: .2,
      k: 1.5,
    );
    return _cut(
      actors: [
        brings,
        _stands(
          b,
          .9,
          .4,
          -.35 + 1.4 * (1 - _ease(7, 8.4, t)),
          t,
          talk: who == 'b',
          nod: .2 * (1 - _ease(6, 7, t)) + .16 * _pulse(14, 19.6, t),
          seed: 2,
        ),
      ],
      bodies: [
        cups,
        _percentOnTable(),
        _percentScreen(-3.7, 1.0, -1.9, 62 + (t * .9).floor()),
      ],
    );
  },
);

final FilmShot _percentAsk = _taleShot(
  light: _percentHome,
  seconds: 27,
  set: _percentLastSet,
  from: const Shot(.8, -.6, -.46, .2, 9.0, y: 1.8),
  to: const Shot(0, .2, .1, .06, 4.7, y: 1.95),
  lines: const [
    FilmLine(1.2, 'b', 'What was it?'),
    FilmLine(6, 'a', 'I think you already know.'),
    FilmLine(12, 'b', 'I want to hear it anyway.'),
    FilmLine(18, 'a', 'I love you. I should have said it sooner.'),
  ],
  act: (t, a, b, who) =>
      _cut(actors: _percentFacing(a, b, t, who), bodies: [_percentOnTable()]),
);

/// Before each other, near enough for hands.
List<Actor> _percentFacing(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who,
) => [
  _stands(a, -.9, .4, 1.5, t, talk: who == 'a', roll: .03 * math.sin(t)),
  _stands(
    b,
    .9,
    .4,
    -1.5,
    t,
    talk: who == 'b',
    roll: .03 * math.sin(t),
    seed: 2,
  ),
];

final FilmShot _percentFull = _taleShot(
  light: _percentHome,
  seconds: 22,
  set: _percentLastSet,
  from: const Shot(.1, .3, .42, .1, 4.8, y: 1.9),
  to: const Shot(-1.6, -.6, -.06, .1, 7.8, y: 2.0),
  lines: const [
    FilmLine(1.2, '', 'They stood close, and there was no hurry.'),
    FilmLine(9, '', 'The battery read one hundred percent.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: _percentFacing(a, b, t, who),
    bodies: [
      _percentOnTable(),
      if (t > 8) _percentShows(t, 8, -3.8, 1.0, -1.6, 100),
    ],
    air: t > 9.4 ? _sparkle(t, -3.8, -1.4) : const [],
  ),
);

final _percentFilm = Film(
  'percent',
  'Eight Percent',
  'Survival',
  'A cable car stops in a storm, and the only phone has eight percent left. '
      'The real countdown is how long two can keep each other warm.',
  const Color(0xFF4A6A9C),
  [
    _percentUp,
    _percentView,
    _percentStop,
    _percentEight,
    _percentRadio,
    _percentWarning,
    _percentClimb,
    _percentHang,
    _percentMap,
    _percentVanish,
    _percentSlip,
    _percentFound,
    _percentAnkle,
    _percentWarm,
    _percentShare,
    _percentRegret,
    _percentDreams,
    _percentBetter,
    _percentSleepy,
    _percentSong,
    _percentRise,
    _percentAgain,
    _percentGlow,
    _percentLampAgain,
    _percentPrints,
    _percentCircle,
    _percentBrighter,
    _percentOne,
    _percentDies,
    _percentWait,
    _percentMorning,
    _percentSaved,
    _percentCharge,
    _percentAsk,
    _percentFull,
    _credits('Eight Percent', const [
      'The bent tree: itself, four times',
      'No phone was charged in the cave',
    ]),
  ],
  parts: [
    (_percentUp, 'The Ride Up'),
    (_percentStop, 'Halfway'),
    (_percentEight, 'Eight Percent'),
    (_percentClimb, 'The Ladder'),
    (_percentHang, 'The Bent Tree'),
    (_percentVanish, 'White Out'),
    (_percentFound, 'The Cave'),
    (_percentRegret, 'Things Never Said'),
    (_percentSleepy, 'Stay Awake'),
    (_percentAgain, 'One More Walk'),
    (_percentCircle, 'The Ring'),
    (_percentOne, 'One Percent'),
    (_percentMorning, 'Morning'),
    (_percentCharge, 'Unsent'),
  ],
);

const _percentFaces = <String>[
  'glad happy happy',
  'happy sly/glad happy/love glad/sly',
  'worry worry/scared think/worry worry/scared',
  'worry worry think/worry brave/worry',
  'think/hope hope/hope worry sad',
  'worry/scared think/scared brave/worry brave/brave',
  'worry brave/scared strain/scared think/strain',
  'calm calm/think think/doubt soft/soft',
  'think worry/think think/doubt think/pain',
  'worry worry/scared worry brave/scared',
  'doubt/worry brave/worry scared/pain brave/pain',
  'hope hope/tired glad/soft',
  'worry worry/pain brave/soft soft/sad',
  'brave/soft soft/glad glad/happy sly/laugh',
  'sly/glad shock/sly glad/sly happy/glad',
  'soft/think sad/soft sad/soft soft/love',
  'worry/tired soft/dream sad/sad brave/hope',
  'soft/soft soft/glad glad/soft soft/love',
  'worry/tired shock/tired worry/tired brave/asleep',
  'soft/tired soft/moved sly/glad love/happy',
  'worry/tired worry/tired brave/worry worry/brave',
  'brave/tired doubt/tired doubt/tired soft/scared',
  'shock/hope hope/hope happy/happy hope/strain',
  'shock/shock sad/shock sad/sad',
  'sad/sad think/sad doubt/doubt hope/hope',
  'calm hope hope glad',
  'brave/hope brave/glad brave/brave glad/happy',
  'tired think/think soft/think soft/doubt sad/sad',
  'sad sad/sad soft/soft tired/tired',
  'soft/soft brave/tired soft/sad soft/tired',
  'calm hope/shock happy/shock happy/happy',
  'glad/glad glad/laugh happy/happy',
  'calm happy shock/happy',
  'soft/shy sly/shy glad/soft love/moved',
  'love/moved love/love',
  'happy',
];

final double _percentPoster = _percentFilm.startOf(_percentLampAgain) + 17;
