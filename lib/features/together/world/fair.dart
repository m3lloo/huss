import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../room/room3d.dart' show Box, Furniture, Sign;
import 'props.dart' show worldModels;
import 'rides.dart';

// What stands still at the Starlight Fair: what the rides turn on, the stalls
// and the games. What moves is in `rides.dart`. Made like the pieces in
// `props.dart`, with round and leaning parts on top (see [Furniture.shape]).

const _pi = math.pi;
const _white = 0xF7F4EE, _steel = 0xB9C2CC, _dark = 0x2A2E38;
const _gold = 0xFFC857, _lamp = 0xFFF3B0, _red = 0xE5486A, _night = 0x3A2F6B;

/// From one corner to the other.
Box _b(
  double x0,
  double x1,
  double y0,
  double y1,
  double z0,
  double z1,
  int c, {
  bool glow = false,
}) => Box(x0, x1, y0, y1, z0, z1, Color(0xFF000000 | c), glow: glow);

/// Centred on [x], [z]: [w] wide, [d] deep, from [y] up to [y] + [h].
Box _m(
  double x,
  double z,
  double w,
  double d,
  double y,
  double h,
  int c, {
  bool glow = false,
}) => _b(x - w / 2, x + w / 2, y, y + h, z - d / 2, z + d / 2, c, glow: glow);

/// A round thing with [n] sides: [r0] wide at [y0] and [r1] at [y1], its sides
/// in turn in [colors]. Without a [top] it is open there.
List<Poly> _round(
  V3 Function(V3) place,
  double r0,
  double r1,
  double y0,
  double y1,
  List<int> colors, {
  int n = 12,
  int? top,
  bool glow = false,
}) {
  V3 at(int i, double r, double y) {
    final a = (i + .5) * 2 * _pi / n;
    return V3(math.sin(a) * r, y, math.cos(a) * r);
  }

  final inside = place(V3(0, (y0 + y1) / 2, 0));
  final finish = glow ? Finish.glow : Finish.lit;
  return [
    for (var i = 0; i < n; i++)
      ?Poly.from(
        [
          place(at(i, r0, y0)),
          place(at(i + 1, r0, y0)),
          if (r1 > .01) place(at(i + 1, r1, y1)),
          place(at(i, r1, y1)),
        ],
        inside,
        Color(0xFF000000 | colors[i % colors.length]),
        finish,
      ),
    if (top != null)
      ?Poly.from(
        [for (var i = 0; i < n; i++) place(at(i, r1, y1))],
        inside,
        Color(0xFF000000 | top),
        finish,
      ),
  ];
}

/// A beam from [a] to [b].
void _beam(
  List<Poly> out,
  V3 Function(V3) place,
  V3 a,
  V3 b,
  double w,
  int color,
) {
  final f = Frame.along(a, b - a, const V3(0, 0, 1));
  addBox(
    out,
    V3(-w, -w, 0),
    V3(w, w, (b - a).length),
    Color(0xFF000000 | color),
    place: (p) => place(f.put(p)),
  );
}

/// [id] as a part of something bigger, moved to [x], [z].
List<Box> _moved(String id, double x, double z, [double k = 1]) => [
  for (final b in worldModels[id]!.boxes)
    Box(
      x + b.x0 * k,
      x + b.x1 * k,
      b.y0 * k,
      b.y1 * k,
      z + b.z0 * k,
      z + b.z1 * k,
      b.color,
      glow: b.glow,
    ),
];

/// The striped cloth over a stall, [w] to each side.
List<Box> _awning(double w, double y, int color, {double z0 = -.75, z1 = .95}) {
  final n = (w * 2 / .56).round() | 1, s = w * 2 / n;
  return [
    for (var i = 0; i < n; i++) ...[
      _b(
        -w + i * s,
        -w + (i + 1) * s,
        y,
        y + .18,
        z0,
        z1,
        i.isEven ? color : _white,
      ),
      _b(
        -w + i * s,
        -w + (i + 1) * s,
        y - .26,
        y,
        z1 - .06,
        z1,
        i.isEven ? color : _white,
      ),
    ],
  ];
}

/// Little lamps in a row.
List<Box> _lamps(double x0, double x1, double y, double z, int n) => [
  for (var i = 0; i < n; i++)
    _m(
      x0 + (x1 - x0) * i / (n - 1),
      z,
      .13,
      .08,
      y,
      .13,
      [_lamp, 0xFFB3CE, 0xA8E6FF][i % 3],
      glow: true,
    ),
];

final fairModels = <String, Furniture>{
  'fairgate': Furniture(
    [
      for (final s in [-1.0, 1.0]) ...[
        _m(s * 4.4, 0, 1.1, 1.1, 0, .5, _night),
        for (var i = 0; i < 5; i++)
          _m(s * 4.4, 0, .8, .8, .5 + i * .8, .8, i.isEven ? _red : _white),
        _m(s * 4.4, 0, 1.0, 1.0, 4.5, .25, _gold),
        _m(s * 4.4, 0, .5, .5, 4.75, .5, _lamp, glow: true),
      ],
      _b(-4.4, 4.4, 4.5, 5.9, -.2, .2, _night),
      _b(-4.5, 4.5, 5.9, 6.05, -.26, .26, _gold),
      _b(-4.0, 4.0, 4.35, 4.5, -.26, .26, _gold),
      ..._lamps(-3.8, 3.8, 5.95 + .12, .1, 15),
    ],
    signs: const [Sign('STARLIGHT FAIR', 0, 4.9, .21, .6, Color(0xFFFFE9A8))],
    radius: 1,
    height: 6,
  ),
  'coaster': Furniture(
    [
      // The fence round it, and the platform where one gets on.
      for (final z in [-16.0, 13.5]) ...[
        _b(-18.2, 15.6, .55, .7, z, z + .1, _white),
        for (var i = 0; i < 18; i++)
          _m(-18.1 + i * 1.98, z + .05, .14, .14, 0, .86, _white),
      ],
      for (final x in [-18.2, 15.5]) ...[
        _b(x, x + .1, .55, .7, -16, 13.6, _white),
        for (var i = 1; i < 15; i++)
          _m(x + .05, -16 + i * 1.98, .14, .14, 0, .86, _white),
      ],
      _b(-6.4, 6.6, 0, 1.15, 12.3, 13.3, 0x9A7BD0),
      _b(-6.4, 6.6, 1.15, 1.24, 12.25, 13.36, _gold),
      _b(-6.4, 6.6, 0, .9, 8.6, 9.6, 0x9A7BD0),
      for (final x in [-6.2, 6.4]) ...[
        _m(x, 8.8, .4, .4, .9, 4.9, _night),
        _m(x, 8.8, .5, .5, 5.8, .5, _lamp, glow: true),
      ],
      _b(-6.2, 6.4, 4.2, 5.7, 8.66, 8.94, _night),
      _b(-6.3, 6.5, 5.7, 5.84, 8.6, 9.0, _gold),
      ..._lamps(-5.6, 5.8, 4.28, 8.98, 14),
      // A little wood in the middle of it all.
      for (final (x, z, k) in const [
        (-3.6, -4.6, .9),
        (3.4, -7.2, 1.0),
        (9.4, -.8, .85),
        (-9.6, -7.0, .8),
        (-15.6, 9.6, .9),
        (11.6, 8.4, .7),
      ])
        ..._moved('pine', x, z, k),
      for (final (x, z) in const [(1.4, -3.0), (-7.0, -1.2), (6.6, 6.0)])
        ..._moved('bush', x, z),
    ],
    signs: const [Sign('COMET', 0, 4.5, 8.96, .95, Color(0xFFFFE27A))],
    shape: (_) => Coaster.comet.rails(),
    radius: 17,
    height: 16,
  ),
  'bigslide': Furniture(
    [
      // The fence, open where the raft waits, and the platform to step on from.
      _b(-23.2, 23.6, .55, .7, -18.6, -18.5, _white),
      for (var i = 0; i < 24; i++)
        _m(-23.1 + i * 2.02, -18.55, .14, .14, 0, .86, _white),
      for (final x in [-23.2, 23.5]) ...[
        _b(x, x + .1, .55, .7, -18.6, 19.6, _white),
        for (var i = 1; i < 19; i++)
          _m(x + .05, -18.6 + i * 2.02, .14, .14, 0, .86, _white),
      ],
      _b(-23.2, -4.6, .55, .7, 19.5, 19.6, _white),
      for (var i = 0; i < 10; i++)
        _m(-23.1 + i * 2.02, 19.55, .14, .14, 0, .86, _white),
      _b(-4.4, 15, 0, .56, 18.4, 19.4, 0x9A7BD0),
      _b(-4.4, 15, .56, .64, 18.35, 19.46, _gold),
      // The arch over the way in.
      for (final x in [-3.9, 8.1]) ...[
        _m(x, 19.1, .5, .5, .6, 5.4, _night),
        _m(x, 19.1, .66, .66, 6.0, .3, _gold),
        _m(x, 19.1, .4, .4, 6.3, .5, _lamp, glow: true),
      ],
      _b(-3.9, 8.1, 4.2, 5.7, 18.96, 19.24, _night),
      _b(-4.0, 8.2, 5.7, 5.84, 18.9, 19.3, _gold),
      ..._lamps(-3.1, 7.3, 4.28, 19.28, 14),
      // A flag on the very top.
      _m(17.6, -17.4, .16, .16, 0, 21.6, _white),
      for (final (i, c) in const [_red, _gold, 0x5BB8F0].indexed)
        _b(17.7, 20.2, 20.7 - i * .42, 21.12 - i * .42, -17.44, -17.36, c),
      for (final (x, z, k) in const [
        (-20.6, 9.4, .7),
        (-11.0, 14.0, .6),
        (-3.4, 7.8, .6),
        (10.2, 13.8, .6),
      ])
        ..._moved('bush', x, z, k),
    ],
    signs: const [
      Sign('RAINBOW SLIDE', 2.1, 4.55, 19.26, .8, Color(0xFFFFE27A)),
    ],
    shape: (_) => BigSlide.rainbow.shape(),
    radius: 23,
    height: 17,
  ),
  'fireworks': Furniture(
    [
      ..._rug(_red, 0xFFC9D6),
      // A basket, two cups and a lantern.
      _b(-2.0, -1.36, .1, .5, .5, 1.0, 0xB98552),
      _b(-2.04, -1.32, .5, .58, .46, 1.04, 0x9A6B3E),
      _b(-1.71, -1.65, .58, .9, .5, 1.0, 0x9A6B3E),
      for (final x in [-1.1, -.85]) _m(x, 1.0, .18, .18, .1, .26, _white),
      _m(1.8, .8, .4, .4, .1, .08, _night),
      _m(1.8, .8, .3, .3, .18, .36, _lamp, glow: true),
      _m(1.8, .8, .4, .4, .54, .1, _night),
    ],
    radius: 2.2,
    height: 1,
  ),
  'hillrug': Furniture(_rug(0x5BB8F0, 0xDDF1FF), radius: 1.8, height: .3),
  'hillrug2': Furniture(_rug(0x9A7BD0, 0xE9DEFF), radius: 1.8, height: .3),
  'hillsign': Furniture(
    [
      for (final x in [-1.9, 1.9]) ...[
        _m(x, 0, .22, .22, 0, 3.3, 0x7A5233),
        _m(x, 0, .34, .34, 3.3, .4, _lamp, glow: true),
      ],
      _b(-2.3, 2.3, 1.9, 3.1, -.08, .08, _night),
      _b(-2.4, 2.4, 3.1, 3.2, -.12, .12, _gold),
      _b(-2.4, 2.4, 1.8, 1.9, -.12, .12, _gold),
    ],
    signs: const [Sign('FIREWORKS', 0, 2.2, .1, .62, Color(0xFFFFE27A))],
    radius: 2,
    height: 3.6,
  ),
  'carousel': Furniture(
    [
      // Under the round floor: what one bumps into.
      _b(-4.0, 4.0, 0, .2, -1.5, 1.5, 0xC9A03A),
      _b(-1.5, 1.5, 0, .2, -4.0, 4.0, 0xC9A03A),
    ],
    shape: (p) => [
      ..._round(p, 4.35, 4.2, 0, .3, [_gold, 0xF6B53C], n: 16, top: 0xF3E2C4),
      ..._round(p, .95, .95, .3, 3.75, [_white, 0xFFB3CE, _white, 0x9ED2F0]),
      ..._round(p, 4.55, 4.55, 3.7, 4.05, [_red, _white], n: 16),
      ..._round(p, 4.55, .5, 4.05, 5.3, [_red, _white], n: 16, top: _gold),
      ..._round(p, .28, .02, 5.3, 6.0, [_gold], n: 6),
      // Its ceiling, seen from below.
      ?Poly.from(
        [
          for (var i = 0; i < 16; i++)
            p(
              V3(
                math.sin((i + .5) * _pi / 8) * 4.5,
                3.72,
                math.cos((i + .5) * _pi / 8) * 4.5,
              ),
            ),
        ],
        p(const V3(0, 4, 0)),
        const Color(0xFFFFF0D8),
        Finish.glow,
      ),
      for (var i = 0; i < 16; i++)
        ..._bulb(p, 4.62, 3.8, i * _pi / 8, i.isEven ? _lamp : 0xFFB3CE),
    ],
    loose: true,
    radius: 4.4,
    height: 6,
  ),
  'pirateship': Furniture(
    [
      _b(-5.2, 5.2, 0, .5, -2.6, 2.6, _night),
      _b(-3.0, 3.0, .5, 1.2, -1.4, 1.4, 0x9A7BD0),
      _b(-3.1, 3.1, 1.2, 1.3, -1.5, 1.5, _gold),
      ..._lamps(-4.8, 4.8, .3, 2.62, 13),
    ],
    shape: (p) {
      final out = <Poly>[];
      for (final z in [-2.05, 2.05]) {
        for (final x in [-4.7, 4.7]) {
          _beam(out, p, V3(x, .5, z), V3(0, 9.6, z), .2, 0x6CCBFF);
        }
        _beam(out, p, V3(-2.5, 5.0, z), V3(2.5, 5.0, z), .12, _gold);
      }
      _beam(out, p, const V3(0, 9.4, -2.3), const V3(0, 9.4, 2.3), .26, _gold);
      return out;
    },
    signs: const [Sign('PIRATES', 0, .62, 1.52, .5, Color(0xFFFFE27A))],
    loose: true,
    radius: 5.2,
    height: 10,
  ),
  'droptower': Furniture(
    [
      _b(-2.6, 2.6, 0, .5, -2.6, 2.6, _night),
      for (var i = 0; i < 12; i++)
        _m(0, 0, 1.5, 1.5, .5 + i * 1.85, 1.85, i.isEven ? _white : 0x6CCBFF),
      _m(0, 0, 2.2, 2.2, 22.7, .5, _gold),
      _m(0, 0, 1.2, 1.2, 23.2, .7, _red),
      _m(0, 0, .4, .4, 23.9, .5, _lamp, glow: true),
      for (final (x, z) in const [(0.0, .77), (.77, 0.0), (-.77, 0.0)])
        for (var i = 0; i < 6; i++)
          _m(x, z, .3, .3, 3.0 + i * 3.6, .3, _lamp, glow: true),
      ..._lamps(-2.3, 2.3, .3, 2.62, 7),
    ],
    loose: true,
    radius: 2.6,
    height: 24,
  ),
  'flyingchairs': Furniture(
    [
      _b(-4.8, 4.8, 0, .2, -1.8, 1.8, 0xC9A03A),
      _b(-1.8, 1.8, 0, .2, -4.8, 4.8, 0xC9A03A),
    ],
    shape: (p) => [
      ..._round(p, 5.3, 5.1, 0, .3, [_gold, 0xF6B53C], n: 16, top: 0xF3E2C4),
      ..._round(p, 1.6, 1.2, .3, 1.0, [_red, _white], top: _gold),
      ..._round(p, .62, .5, 1.0, 10.1, [_white, 0xFFD9E4], n: 8, top: _gold),
      ..._round(p, .24, .02, 10.1, 11.0, [_gold], n: 6),
    ],
    loose: true,
    radius: 5.2,
    height: 11,
  ),
  'bumpercars': Furniture(
    [
      _b(-7, 7, 0, .2, -4.6, 4.6, 0x4A4F63),
      for (var i = 0; i < 6; i++)
        for (var j = 0; j < 4; j++)
          if ((i + j).isEven)
            _b(
              -6.7 + i * 2.24,
              -6.7 + (i + 1) * 2.24,
              .2,
              .21,
              -4.4 + j * 2.2,
              -4.4 + (j + 1) * 2.2,
              0x5B6178,
            ),
      for (final z in [-4.75, 4.45]) _b(-7.1, 7.1, 0, .6, z, z + .3, _red),
      for (final x in [-7.1, 6.8]) _b(x, x + .3, 0, .6, -4.45, 4.45, _red),
      for (final x in [-6.95, 6.95])
        for (final z in [-4.6, 4.6]) _m(x, z, .26, .26, .6, 3.4, _white),
      for (final z in [-4.6, 4.6]) _m(0, z, 14.2, .24, 3.9, .24, _gold),
      for (final x in [-6.95, 6.95]) _m(x, 0, .24, 9.2, 3.9, .24, _gold),
      for (var i = 1; i < 6; i++)
        _m(-6.95 + i * 2.316, 0, .05, 9.2, 3.92, .05, _steel),
      _b(-3.8, 3.8, 4.14, 5.1, -4.72, -4.5, _night),
      ..._lamps(-6.6, 6.6, 4.14, 4.6, 17),
    ],
    signs: const [Sign('BUMPER CARS', 0, 4.3, -4.48, .64, Color(0xFFFFE27A))],
    loose: true,
    radius: 7,
    height: 4.1,
  ),
  'teacups': Furniture(
    [
      _b(-5.0, 5.0, 0, .2, -1.9, 1.9, 0xB98AC9),
      _b(-1.9, 1.9, 0, .2, -5.0, 5.0, 0xB98AC9),
    ],
    shape: (p) => [
      ..._round(
        p,
        5.5,
        5.35,
        0,
        .3,
        [0xC9A6F0, 0xB48BE0],
        n: 16,
        top: 0xF6E8FF,
      ),
      // The teapot in the middle.
      ..._round(p, .8, 1.25, .3, 1.1, [0xFF9DBF, 0xFFB3CE]),
      ..._round(p, 1.25, .75, 1.1, 2.0, [0xFF9DBF, 0xFFB3CE], top: _white),
      ..._round(p, .8, .2, 2.0, 2.35, [_white], top: _white),
      ..._round(p, .2, .16, 2.35, 2.65, [_gold], n: 6, top: _gold),
      for (var i = 0; i < 16; i++)
        ..._bulb(p, 5.5, .1, i * _pi / 8, i.isEven ? _lamp : 0xA8E6FF),
    ],
    loose: true,
    radius: 5.4,
    height: 2.6,
  ),
  // --- stalls ---------------------------------------------------------------
  'churrostall': Furniture(
    [
      _b(-1.6, 1.6, 0, 1.12, -.4, .5, 0x8A4A2B),
      _b(-1.66, 1.66, 1.12, 1.22, -.45, .58, 0xF2D3A0),
      for (final x in [-1.52, 1.52]) _m(x, -.34, .12, .12, 1.22, 1.7, _white),
      _b(-1.3, -.2, 1.22, 2.0, -.3, .3, 0xFFF1C2, glow: true),
      for (var i = 0; i < 6; i++)
        _m(-1.18 + i * .17, .06, .1, .1, 1.3, .55, 0xC98242),
      _m(.3, .1, .3, .3, 1.22, .26, 0x5A2E1B),
      _m(.75, .1, .3, .3, 1.22, .26, 0xE8A33A),
      _m(1.2, .1, .3, .3, 1.22, .26, 0xFF9DBF),
      ..._awning(1.7, 2.9, 0xD98A3E),
      _b(-1.35, 1.35, 3.08, 3.7, -.2, -.06, 0x5A2E1B),
    ],
    signs: const [Sign('CHURROS', 0, 3.21, -.04, .36, Color(0xFFFFE9A8))],
    radius: 1.6,
    height: 3.7,
  ),
  'drinkstall': Furniture(
    [
      _b(-1.6, 1.6, 0, 1.12, -.4, .5, 0x3FA7D6),
      _b(-1.66, 1.66, 1.12, 1.22, -.45, .58, _white),
      for (final x in [-1.52, 1.52]) _m(x, -.34, .12, .12, 1.22, 1.7, _white),
      for (final (x, c) in const [
        (-1.1, 0xFFE27A),
        (-.55, 0xFF9DBF),
        (0.0, 0x9BE07A),
      ]) ...[
        _m(x, 0, .42, .42, 1.22, .16, _steel),
        _m(x, 0, .38, .38, 1.38, .56, c, glow: true),
        _m(x, 0, .44, .44, 1.94, .1, _steel),
      ],
      for (var i = 0; i < 3; i++) ...[
        _m(.6 + i * .32, .14, .2, .2, 1.22, .32, _white),
        _m(.6 + i * .32, .14, .04, .04, 1.54, .16, _red),
      ],
      ..._awning(1.7, 2.9, 0x2F8FBF),
      _b(-1.2, 1.2, 3.08, 3.7, -.2, -.06, 0x1F5F86),
    ],
    signs: const [Sign('DRINKS', 0, 3.2, -.04, .38, Color(0xFFFFFFFF))],
    radius: 1.6,
    height: 3.7,
  ),
  'grillstall': Furniture(
    [
      _b(-1.6, 1.6, 0, 1.12, -.4, .5, 0xA8323E),
      _b(-1.66, 1.66, 1.12, 1.22, -.45, .58, 0x3A3F4A),
      for (final x in [-1.52, 1.52]) _m(x, -.34, .12, .12, 1.22, 1.7, _white),
      _b(-1.3, .5, 1.22, 1.3, -.3, .36, 0xFF8A3D, glow: true),
      for (var i = 0; i < 9; i++)
        _m(-1.2 + i * .2, .03, .05, .7, 1.3, .05, _dark),
      for (var i = 0; i < 4; i++) ...[
        _m(-1.05 + i * .42, .05, .14, .5, 1.35, .13, 0x9A4B2A),
        _m(-1.05 + i * .42, .38, .04, .3, 1.38, .04, 0xE8D3A8),
      ],
      _m(.9, .1, .2, .2, 1.22, .42, 0xE5383B),
      _m(1.2, .1, .2, .2, 1.22, .42, 0xFFC83D),
      ..._awning(1.7, 2.9, 0xC0392B),
      _b(-1.0, 1.0, 3.08, 3.7, -.2, -.06, 0x5C1A22),
    ],
    signs: const [Sign('GRILL', 0, 3.2, -.04, .38, Color(0xFFFFE27A))],
    radius: 1.6,
    height: 3.7,
  ),
  // --- games ----------------------------------------------------------------
  'highstriker': Furniture(
    [
      _b(-.9, .9, 0, .35, -.7, .9, _night),
      _m(0, .45, .7, .7, .35, .16, _red),
      _m(0, .45, .5, .5, .51, .08, _gold),
      _b(-.42, .42, .35, 5.6, -.5, -.34, _white),
      _b(-.08, .08, .5, 5.3, -.34, -.3, _dark),
      for (var i = 0; i < 6; i++) ...[
        _b(
          -.4,
          -.14,
          .8 + i * .72,
          1.3 + i * .72,
          -.34,
          -.31,
          [0x6CCBFF, 0x5CE8C0, 0x9BE07A, _gold, 0xFF9A4D, _red][i],
        ),
        _b(
          .14,
          .4,
          .8 + i * .72,
          1.3 + i * .72,
          -.34,
          -.31,
          [0x6CCBFF, 0x5CE8C0, 0x9BE07A, _gold, 0xFF9A4D, _red][i],
        ),
      ],
      _m(0, -.3, .24, .14, .62, .24, _red),
      _m(0, -.42, .9, .5, 5.6, .5, _gold),
      _m(0, -.42, .5, .4, 6.1, .36, _lamp, glow: true),
      // The hammer, leaning on it.
      _m(1.15, .3, .1, .1, 0, 1.5, 0xB9875A),
      _m(1.15, .3, .5, .3, 1.5, .3, _red),
    ],
    radius: 1,
    height: 6.4,
  ),
  'ringtoss': Furniture(
    [
      _b(-1.7, 1.7, 0, 1.0, .1, .5, 0x4FB58A),
      _b(-1.76, 1.76, 1.0, 1.1, .05, .58, _white),
      _b(-1.7, 1.7, 0, 3.0, -.95, -.85, _night),
      for (var r = 0; r < 3; r++)
        _b(
          -1.6,
          1.6,
          .3 + r * .3,
          .4 + r * .3,
          -.8 + r * .26,
          -.56 + r * .26,
          0x6B4A2E,
        ),
      for (var r = 0; r < 3; r++)
        for (var i = 0; i < 5; i++) ...[
          _m(
            -1.3 + i * .65,
            -.68 + r * .26,
            .17,
            .17,
            .4 + r * .3,
            .4,
            [0x5CE8C0, 0xFF9DBF, 0x6CCBFF][(i + r) % 3],
          ),
          _m(
            -1.3 + i * .65,
            -.68 + r * .26,
            .08,
            .08,
            .8 + r * .3,
            .16,
            _white,
          ),
        ],
      for (final (x, c) in const [(-1.1, _red), (0.0, _gold), (1.1, 0x9A7BD0)])
        _m(x, -.8, .5, .12, 2.1, .6, c),
      for (final x in [-1.66, 1.66]) _m(x, -.8, .1, .1, 0, 3.0, _white),
      ..._awning(1.8, 3.0, 0x4FB58A, z0: -1.0),
    ],
    signs: const [Sign('RINGS', 0, .38, .52, .36, Color(0xFFFFFFFF))],
    radius: 1.8,
    height: 3.2,
  ),
  'duckpond': Furniture(
    [
      _b(-1.7, 1.7, 0, .8, -.9, .9, 0x3FA7D6),
      _b(-1.78, 1.78, .8, .92, -.98, -.8, _white),
      _b(-1.78, 1.78, .8, .92, .8, .98, _white),
      _b(-1.78, -1.6, .8, .92, -.8, .8, _white),
      _b(1.6, 1.78, .8, .92, -.8, .8, _white),
      _b(-1.6, 1.6, .8, .84, -.8, .8, 0x8FE3FF, glow: true),
      for (final (x, z, c) in const [
        (-1.1, .3, 0xFFD84D),
        (-.45, -.35, 0xFFD84D),
        (.2, .4, 0xFFB3CE),
        (.75, -.2, 0xFFD84D),
        (1.2, .45, 0xFFD84D),
      ]) ...[
        _m(x, z, .36, .26, .84, .2, c),
        _m(x + .12, z, .18, .18, 1.04, .18, c),
        _m(x + .24, z, .08, .1, 1.08, .06, 0xFF8A3D),
      ],
      for (final x in [-1.68, 1.68]) _m(x, -.88, .12, .12, .9, 2.1, _white),
      ..._awning(1.8, 3.0, _gold, z0: -1.0, z1: .5),
    ],
    signs: const [Sign('DUCKS', 0, .24, .92, .36, Color(0xFFFFFFFF))],
    radius: 1.8,
    height: 3.2,
  ),
  'fairboard': Furniture(
    [
      for (final x in [-.95, .95]) _m(x, 0, .14, .14, 0, 2.9, _night),
      _b(-1.1, 1.1, 1.0, 2.7, -.07, .07, 0xF6EFE4),
      _b(-1.16, 1.16, 2.7, 2.84, -.1, .1, _gold),
      _b(-1.16, 1.16, .9, 1.0, -.1, .1, _gold),
      for (final (x, y, c) in const [
        (-.7, 1.75, 0x9A7BD0),
        (-.1, 1.95, 0x6CCBFF),
        (.55, 1.7, 0xFF6B8B),
        (-.45, 1.25, _gold),
        (.2, 1.3, 0x4FB58A),
        (.75, 1.2, 0xFF9A4D),
      ])
        _m(x, .08, .34, .04, y, .26, c),
      ..._lamps(-.9, .9, 2.86, 0, 6),
    ],
    signs: const [Sign('RIDES', 0, 2.32, .09, .3, Color(0xFF3A2F6B))],
    radius: 1.1,
    height: 2.9,
  ),
  'picnictable': Furniture(
    [
      _m(0, 0, 2.6, 1.0, .98, .12, 0xF2D3A0),
      for (final x in [-.95, .95]) _m(x, 0, .16, .7, 0, .98, 0xB9875A),
      for (final (x, z, c) in const [
        (-.6, .1, 0xFF9DBF),
        (.1, -.2, 0x9BE07A),
        (.7, .15, 0xFFE27A),
      ])
        _m(x, z, .18, .18, 1.1, .26, c),
      _m(0, 0, .08, .08, 1.1, 2.1, _white),
      for (var i = 0; i < 5; i++)
        _b(
          -1.0 + i * .4,
          -.6 + i * .4,
          3.1,
          3.2,
          -.95,
          .95,
          i.isEven ? _red : _white,
        ),
    ],
    radius: 1.3,
    height: 3.2,
  ),
};

/// One lamp on the rim of something round.
List<Poly> _bulb(V3 Function(V3) place, double r, double y, double a, int c) {
  final out = <Poly>[];
  final f = Frame.flat(V3(math.sin(a) * r, y, math.cos(a) * r), a);
  addBox(
    out,
    const V3(-.09, 0, -.05),
    const V3(.09, .18, .06),
    Color(0xFF000000 | c),
    finish: Finish.glow,
    place: (p) => place(f.put(p)),
  );
  return out;
}

/// A picnic blanket with checks.
List<Box> _rug(int c, int light) => [
  _b(-2.3, 2.3, 0, .08, -1.3, 1.3, light),
  for (var i = 0; i < 4; i++)
    _b(-2.0 + i * 1.15, -1.45 + i * 1.15, .08, .1, -1.3, 1.3, c),
  for (var i = 0; i < 2; i++)
    _b(-2.3, 2.3, .1, .115, -.85 + i * 1.2, -.35 + i * 1.2, c),
];
