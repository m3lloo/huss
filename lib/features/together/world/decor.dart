import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../room/room3d.dart' show Box, Furniture, Sign;

// Small things that make the places feel lived in: curtains, pictures, flowers,
// lights. None of them can be bought or used. Made like the pieces in
// `props.dart`: feet at y = 0, front toward +z, wall pieces with their back at
// z = 0.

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
}) => Box(
  x - w / 2,
  x + w / 2,
  y,
  y + h,
  z - d / 2,
  z + d / 2,
  Color(0xFF000000 | c),
  glow: glow,
);

/// Hung on a wall: [out] from it to [out] + [d].
Box _w(
  double x,
  double y,
  double w,
  double h,
  int c, {
  double out = 0,
  double d = .06,
  bool glow = false,
}) => _m(x, out + d / 2, w, d, y, h, c, glow: glow);

const _white = 0xF7F4EE, _dark = 0x2A2E38, _gold = 0xE8C45A;
const _wood = 0xB9875A, _woodDark = 0x7A4F2E;
const _leaf = 0x4FA86B, _leafDark = 0x3E8F58, _leafLight = 0x6CC27E;
const _clay = 0xC9744B, _pink = 0xFF8FC8, _red = 0xE0605A, _sun = 0xFFD66B;

/// Drapes at both sides of a window [window] wide, on a rod.
Furniture _curtains(int cloth, int fold, [double window = 2.6]) {
  final h = window / 2;
  return Furniture(
    [
      _w(0, 3.0, window + 1.1, .08, _woodDark, out: .06, d: .08),
      for (final s in [-1, 1]) ...[
        _w(s * (h + .57), 2.96, .12, .16, _gold, out: .04, d: .12),
        _w(s * (h + .16), .5, .58, 2.52, cloth, out: .03, d: .1),
        for (final x in [-.06, .16, .38])
          _w(s * (h + x), .5, .09, 2.52, fold, out: .13, d: .03),
        _w(s * (h + .16), 1.35, .62, .1, _gold, out: .02, d: .16),
      ],
    ],
    wall: true,
    radius: h + .4,
    height: 3.1,
  );
}

/// Pixels of a heart, for frames and lights.
const _heart = [
  '0110110',
  '1111111',
  '1111111',
  '0111110',
  '0011100',
  '0001000',
];

List<Box> _hearts(
  double x,
  double y,
  double size,
  int color, {
  double out = .08,
  bool glow = false,
}) => [
  for (final (r, row) in _heart.indexed)
    for (final (from, to) in _runs(row))
      _w(
        x + ((from + to) / 2 - 3.5) * size,
        y + (5 - r) * size,
        (to - from) * size,
        size,
        color,
        out: out,
        d: .04,
        glow: glow,
      ),
];

/// Where the ones in [row] begin and end, so a row is few blocks.
Iterable<(int, int)> _runs(String row) sync* {
  for (var i = 0; i < row.length; i++) {
    if (row[i] == '0') continue;
    final from = i;
    while (i < row.length && row[i] == '1') {
      i++;
    }
    yield (from, i);
  }
}

/// A flower: a stalk with a head on it.
List<Box> _flower(double x, double z, double y, double h, int c) => [
  _m(x, z, .05, .05, y, h, _leafDark),
  _m(x, z, .2, .2, y + h, .18, c),
];

const _petals = [_pink, _sun, 0xFFFFFF, 0xFF6B8B, 0xB79BFF, 0xFF9F5A];

final Map<String, Furniture> decorModels = <String, Furniture>{
  // --- on a wall ------------------------------------------------------------
  'curtainrose': _curtains(0xF2B8C6, 0xE59BAE),
  'curtainmint': _curtains(0xBFE5D3, 0x9BD0B8),
  'curtainviolet': _curtains(0xCDBDF0, 0xB3A0E2),
  'curtainsun': _curtains(0xF8DC96, 0xEBC56C, 4),
  'curtainblue': _curtains(0xB9D6F2, 0x96BDE2),
  'valance': Furniture(
    [
      _w(0, 3.0, 2.8, .08, _woodDark, out: .06, d: .08),
      for (var i = 0; i < 7; i++)
        _w(
          -1.14 + i * .38,
          i.isEven ? 2.55 : 2.62,
          .36,
          i.isEven ? .45 : .38,
          i.isEven ? 0xE0605A : _white,
          out: .04,
        ),
    ],
    wall: true,
    radius: 1.3,
    height: 3.1,
  ),
  'wallclock': Furniture(
    [
      _w(0, 2.0, .9, .9, _woodDark),
      _w(0, 2.08, .74, .74, _white, out: .06, d: .03),
      _w(0, 2.43, .05, .3, _dark, out: .09, d: .02),
      _w(.1, 2.43, .24, .05, _dark, out: .09, d: .02),
      _w(0, 2.42, .08, .08, _red, out: .11, d: .02),
    ],
    wall: true,
    radius: .5,
    height: 2.9,
  ),
  'heartframe': Furniture(
    [
      _w(0, 1.5, 1.7, 1.4, _gold),
      _w(0, 1.6, 1.5, 1.2, 0xFFF3F6, out: .06, d: .02),
      ..._hearts(0, 1.74, .15, 0xFF5C84),
    ],
    wall: true,
    radius: .85,
    height: 2.9,
  ),
  'neonheart': Furniture(
    [
      _w(0, 1.45, 1.9, 1.5, 0x2B2440),
      ..._hearts(0, 1.66, .2, 0xFF5CA8, glow: true),
      _w(0, 1.52, 1.5, .06, 0x5CE8E0, out: .06, glow: true),
    ],
    wall: true,
    radius: .95,
    height: 2.95,
  ),
  'photos': Furniture(
    [
      for (final (x, y, w, h, frame, sky, hill) in [
        (-.72, 2.12, .62, .74, _white, 0x9ED2F0, 0x5FAF6B),
        (.04, 2.3, .74, .56, _woodDark, 0xFFC9A0, 0xE07A6B),
        (.76, 2.02, .56, .7, _gold, 0xCDBDF0, 0x6B7FD0),
        (-.62, 1.36, .74, .62, _woodDark, 0xFFE3A8, 0xF2A65A),
        (.14, 1.42, .58, .74, _white, 0xF7C5D6, 0xE0708F),
        (.76, 1.36, .5, .54, _white, 0xBFE5D3, 0x3E9A63),
      ]) ...[
        _w(x, y, w, h, frame),
        _w(x, y + .06, w - .12, h - .12, sky, out: .06, d: .02),
        _w(x, y + .06, w - .12, h * .3, hill, out: .08, d: .02),
      ],
    ],
    wall: true,
    radius: 1,
    height: 2.9,
  ),
  'wallshelf': Furniture(
    [
      _w(0, 1.7, 1.9, .1, _wood, d: .4),
      for (final x in [-.7, .7]) _w(x, 1.5, .08, .2, _woodDark, d: .28),
      for (final (i, c) in [_red, _sun, 0x4B8FD8, 0x8ED6BE].indexed)
        _w(-.8 + i * .15, 1.8, .13, .42 - (i % 2) * .08, c, out: .06, d: .26),
      _w(.08, 1.8, .36, .42, _gold, out: .08, d: .05),
      _w(.08, 1.86, .24, .3, 0x9ED2F0, out: .13, d: .02),
      _w(.64, 1.8, .26, .2, _clay, out: .08, d: .24),
      _w(.64, 2.0, .4, .26, _leaf, out: .04, d: .32),
      _w(.78, 1.62, .12, .4, _leafLight, out: .34, d: .08),
    ],
    wall: true,
    radius: .95,
    height: 2.3,
  ),
  'sconce': Furniture(
    [
      _w(0, 1.9, .2, .5, _gold, d: .05),
      _w(0, 2.0, .08, .08, _gold, out: .05, d: .14),
      _w(0, 2.08, .32, .36, 0xFFE9B0, out: .08, d: .26, glow: true),
    ],
    wall: true,
    radius: .2,
    height: 2.5,
  ),
  'plates': Furniture(
    [
      for (final (x, y, c) in [
        (-.62, 2.2, 0x8FB8E8),
        (0.0, 2.42, _red),
        (.62, 2.2, 0x8ED6BE),
        (-.32, 1.6, _sun),
        (.32, 1.6, 0xB79BFF),
      ]) ...[
        _w(x, y, .52, .52, _white),
        _w(x, y + .1, .32, .32, c, out: .06, d: .02),
      ],
    ],
    wall: true,
    radius: .9,
    height: 2.95,
  ),
  'hangpots': Furniture(
    [
      _w(0, 2.5, 2.2, .09, 0xB9C2CC, out: .02, d: .1),
      for (final (x, c, s) in [
        (-.8, 0xC98A4B, .46),
        (-.24, _dark, .4),
        (.28, 0xC98A4B, .36),
        (.8, _red, .46),
      ]) ...[
        _w(x, 2.2, .06, .34, _dark, out: .08, d: .04),
        _w(x, 2.22 - s, s, s, c, out: .04, d: .12),
      ],
    ],
    wall: true,
    radius: 1.1,
    height: 2.6,
  ),
  'hangplants': Furniture(
    [
      _w(0, 2.72, 2.1, .1, _wood, d: .1),
      for (final (x, drop) in [(-.7, .5), (0.0, .85), (.7, .4)]) ...[
        _w(x, 2.72 - drop, .04, drop, _white, out: .1, d: .04),
        _w(x, 2.46 - drop, .36, .28, _clay, out: .04, d: .3),
        _w(x, 2.7 - drop, .54, .2, _leaf, out: 0, d: .44),
        _w(x - .2, 2.1 - drop, .1, .62, _leafLight, out: .32, d: .08),
        _w(x + .18, 2.24 - drop, .1, .48, _leafDark, out: .32, d: .08),
      ],
    ],
    wall: true,
    radius: 1,
    height: 2.8,
  ),
  'records': Furniture(
    [
      for (final (i, c) in [
        _red,
        _sun,
        0x5CC8E0,
        _pink,
        0x8ED6BE,
        0xB79BFF,
      ].indexed) ...[
        _w(-.74 + (i % 3) * .74, 1.5 + (i ~/ 3) * .74, .62, .62, _dark),
        _w(
          -.74 + (i % 3) * .74,
          1.7 + (i ~/ 3) * .74,
          .22,
          .22,
          c,
          out: .06,
          d: .02,
        ),
      ],
    ],
    wall: true,
    radius: 1.1,
    height: 2.9,
  ),
  'dartboard': Furniture(
    [
      _w(0, 1.45, 1.2, 1.2, _woodDark),
      _w(0, 1.55, 1.0, 1.0, _dark, out: .06, d: .03),
      _w(0, 1.7, .7, .7, _white, out: .09, d: .02),
      _w(0, 1.84, .42, .42, 0x3E9A63, out: .11, d: .02),
      _w(0, 1.96, .18, .18, _red, out: .13, d: .02),
      _w(.24, 2.2, .05, .05, _sun, out: .1, d: .24),
      _w(-.06, 2.02, .05, .05, 0x5CC8E0, out: .14, d: .22),
    ],
    wall: true,
    radius: .6,
    height: 2.65,
  ),
  'medals': Furniture(
    [
      _w(0, 2.6, 1.7, .1, _woodDark, d: .1),
      for (final (x, c) in [
        (-.6, _gold),
        (-.2, 0xC6CCD6),
        (.2, 0xC98A4B),
        (.6, _gold),
      ]) ...[
        _w(x, 2.1, .14, .52, x.isNegative ? _red : 0x4B8FD8, out: .03),
        _w(x, 1.84, .3, .3, c, out: .03, d: .08),
      ],
    ],
    wall: true,
    radius: .85,
    height: 2.7,
  ),
  'fans': Furniture(
    [
      for (final (x, y, c, e) in [
        (-.36, 1.9, 0xC63D3D, _gold),
        (.36, 1.5, 0x27406B, 0xF7C5D6),
      ])
        for (var i = 0; i < 7; i++) ...[
          _w(
            x + (i - 3) * .15,
            y + .1 + (3 - (i - 3).abs()) * .03,
            .14,
            .62 + (3 - (i - 3).abs()) * .1,
            i.isEven ? c : e,
            out: .02 + (i % 2) * .02,
          ),
        ],
    ],
    wall: true,
    radius: .9,
    height: 2.95,
  ),

  // --- in a room ------------------------------------------------------------
  'floorplant': Furniture(
    [
      _m(0, 0, .5, .5, 0, .55, _white),
      _m(0, 0, .56, .56, .46, .1, 0xE3DCCF),
      _m(0, 0, .08, .08, .5, 1.0, _woodDark),
      _m(-.26, .06, .5, .16, 1.0, .5, _leaf),
      _m(.28, -.06, .5, .16, 1.25, .5, _leafDark),
      _m(.04, .26, .16, .5, 1.5, .46, _leafLight),
      _m(-.04, -.24, .16, .5, 1.1, .5, _leafDark),
      _m(0, 0, .3, .3, 1.7, .5, _leaf),
    ],
    radius: .4,
    height: 2.2,
  ),
  'cornerlamp': Furniture(
    [
      _m(0, 0, .5, .5, 0, .08, _dark),
      _m(0, 0, .07, .07, .08, 1.9, _gold),
      _m(0, 0, .62, .62, 1.9, .52, 0xFFEBC2, glow: true),
      _m(0, 0, .66, .66, 1.86, .06, _gold),
    ],
    radius: .35,
    height: 2.4,
  ),
  'flowertable': Furniture(
    [
      for (final x in [-.6, .6]) _m(x, .28, .09, .34, 0, .92, _woodDark),
      _m(0, .28, 1.5, .46, .92, .08, _wood),
      _m(0, .28, .26, .24, 1.0, .36, 0x8FB8E8),
      for (final (i, c) in _petals.take(4).indexed)
        ..._flower(
          -.18 + i * .12,
          .24 + (i % 2) * .1,
          1.36,
          .2 + (i % 2) * .12,
          c,
        ),
      _m(.5, .28, .3, .2, 1.0, .08, _red),
      _m(.5, .28, .26, .18, 1.08, .07, _sun),
    ],
    wall: true,
    radius: .75,
    height: 1.9,
  ),
  'plushpile': Furniture(
    [
      _m(0, 0, 1.1, .8, 0, .18, 0xB79BFF),
      _m(-.26, 0, .44, .36, .18, .42, 0xC98F5A),
      _m(-.26, .02, .4, .36, .6, .34, 0xD9A670),
      for (final x in [-.4, -.12]) _m(x, 0, .12, .12, .92, .12, 0xC98F5A),
      _m(-.32, .21, .05, .02, .74, .06, _dark),
      _m(-.2, .21, .05, .02, .74, .06, _dark),
      _m(.28, .04, .36, .32, .18, .3, _white),
      _m(.28, .06, .32, .3, .48, .28, _white),
      for (final x in [.2, .36]) _m(x, .04, .09, .08, .76, .3, _pink),
      _m(.22, .22, .05, .02, .6, .06, _dark),
      _m(.34, .22, .05, .02, .6, .06, _dark),
    ],
    radius: .55,
    height: 1.05,
  ),
  'umbrellas': Furniture(
    [
      _m(0, 0, .44, .44, 0, .6, 0x4B6FA8),
      _m(-.08, 0, .1, .1, .5, .7, _red),
      _m(.1, .06, .1, .1, .5, .6, _sun),
      _m(-.08, 0, .16, .05, 1.2, .06, _woodDark),
      _m(.1, .06, .16, .05, 1.1, .06, _woodDark),
    ],
    radius: .3,
    height: 1.25,
  ),
  'doormat': Furniture(
    [
      _m(0, 0, 1.8, .9, 0, .05, 0x8A5A34),
      _m(0, 0, 1.6, .7, .05, .01, 0xC99A62),
      _m(-.1, 0, .26, .26, .06, .01, _red),
      _m(.1, 0, .26, .26, .06, .01, _red),
      _m(0, .1, .2, .2, .06, .01, _red),
    ],
    flat: true,
    radius: .8,
    height: .07,
  ),
  'bathmat': Furniture(
    [_m(0, 0, 1.6, 1.0, 0, .06, 0x8ED6BE), _m(0, 0, 1.3, .7, .06, .01, _white)],
    flat: true,
    radius: .7,
    height: .07,
  ),
  'globe': Furniture(
    [
      _m(0, 0, .6, .6, 0, .1, _woodDark),
      _m(0, 0, .1, .1, .1, .7, _woodDark),
      _m(0, 0, .7, .7, .85, .7, 0x5CB4E0),
      _m(.1, .33, .3, .06, 1.1, .32, _leaf),
      _m(-.33, .05, .06, .36, 1.0, .3, _leaf),
      _m(0, 0, .8, .06, 1.17, .06, _gold),
    ],
    radius: .45,
    height: 1.6,
  ),
  'watercooler': Furniture(
    [
      _m(0, 0, .55, .5, 0, 1.1, _white),
      _m(0, .27, .3, .06, .7, .16, 0x4B8FD8),
      _m(0, 0, .42, .42, 1.1, .6, 0x8AD3EC),
    ],
    radius: .35,
    height: 1.7,
  ),
  'giftstack': Furniture(
    [
      _m(0, 0, .9, .8, 0, .6, 0xFF7FA8),
      _m(0, 0, .16, .82, 0, .62, _white),
      _m(.05, 0, .66, .6, .62, .46, 0x5CC8E0),
      _m(.05, 0, .12, .62, .62, .48, _sun),
      _m(-.02, 0, .44, .4, 1.1, .34, _sun),
      _m(-.02, 0, .1, .42, 1.1, .36, _red),
      _m(-.02, 0, .3, .12, 1.46, .12, _red),
      _m(.75, .1, .5, .5, 0, .44, 0xB79BFF),
      _m(.75, .1, .1, .52, 0, .46, _white),
    ],
    radius: .7,
    height: 1.6,
  ),
  'bonsai': Furniture(
    [
      _m(0, 0, .9, .6, 0, .5, _woodDark),
      _m(0, 0, .6, .4, .5, .16, 0x27406B),
      _m(0, 0, .12, .12, .66, .4, 0x7A5236),
      _m(.16, 0, .3, .1, .98, .1, 0x7A5236),
      _m(-.14, 0, .56, .42, 1.06, .2, _leafDark),
      _m(.3, .02, .44, .36, 1.2, .18, _leaf),
      _m(0, 0, .34, .3, 1.36, .16, _leafLight),
    ],
    radius: .45,
    height: 1.55,
  ),

  // --- outside --------------------------------------------------------------
  'flowertub': Furniture(
    [
      _m(0, 0, 1.0, .7, 0, .42, _clay),
      _m(0, 0, 1.1, .8, .36, .1, 0xB3633E),
      _m(0, 0, .86, .56, .44, .16, _leaf),
      for (final (i, c) in _petals.indexed)
        ..._flower(
          -.32 + (i % 3) * .32,
          i < 3 ? .14 : -.14,
          .58,
          .08 + (i % 2) * .12,
          c,
        ),
    ],
    radius: .55,
    height: 1,
  ),
  'tulips': Furniture(
    [
      _m(0, 0, 2.6, .9, 0, .14, 0x6B4A32),
      for (var i = 0; i < 14; i++)
        ..._flower(
          -1.14 + (i % 7) * .38,
          i < 7 ? .22 : -.2,
          .14,
          .32 + (i * 5 % 3) * .07,
          [0xFF6B8B, _sun, 0xFFFFFF, 0xB79BFF][(i ~/ 2) % 4],
        ),
    ],
    radius: 1.2,
    height: .85,
  ),
  'wildflowers': Furniture(
    [
      for (var i = 0; i < 9; i++) ...[
        _m(
          math.cos(i * 2.4) * (.3 + i * .12),
          math.sin(i * 2.4) * (.2 + i * .09),
          .05,
          .05,
          0,
          .16,
          _leafDark,
        ),
        _m(
          math.cos(i * 2.4) * (.3 + i * .12),
          math.sin(i * 2.4) * (.2 + i * .09),
          .16,
          .16,
          .16,
          .1,
          _petals[i % _petals.length],
        ),
      ],
    ],
    radius: .9,
    height: .3,
  ),
  'mushrooms': Furniture(
    [
      for (final (x, z, s) in [
        (0.0, 0.0, 1.0),
        (.42, .16, .7),
        (-.34, .22, .55),
      ]) ...[
        _m(x, z, .16 * s, .16 * s, 0, .3 * s, _white),
        _m(x, z, .5 * s, .5 * s, .3 * s, .2 * s, _red),
        _m(x, z, .3 * s, .3 * s, .5 * s, .08 * s, _white),
      ],
    ],
    radius: .5,
    height: .6,
  ),
  'mailbox': Furniture(
    [
      _m(0, 0, .12, .12, 0, 1.0, _woodDark),
      _m(0, 0, .46, .7, 1.0, .42, 0xE5533D),
      _m(0, .36, .32, .03, 1.08, .24, _white),
      _m(.26, .1, .05, .24, 1.2, .3, _sun),
    ],
    radius: .35,
    height: 1.5,
  ),
  'hydrant': Furniture(
    [
      _m(0, 0, .46, .46, 0, .12, 0xB03A30),
      _m(0, 0, .32, .32, .12, .6, 0xE5533D),
      _m(0, 0, .6, .16, .42, .16, _sun),
      _m(0, 0, .22, .22, .72, .14, _sun),
    ],
    radius: .3,
    height: .9,
  ),
  'trash': Furniture(
    [
      _m(0, 0, .56, .56, 0, .86, 0x3E7F6B),
      _m(0, 0, .64, .64, .86, .1, _dark),
      _m(0, .29, .3, .02, .4, .24, _white),
    ],
    radius: .35,
    height: 1,
  ),
  'bike': Furniture(
    [
      for (final x in [-.62, .62]) ...[
        _m(x, 0, .62, .07, .04, .1, _dark),
        _m(x, 0, .62, .07, .56, .1, _dark),
        _m(x - .26, 0, .1, .07, .1, .5, _dark),
        _m(x + .26, 0, .1, .07, .1, .5, _dark),
        _m(x, 0, .1, .1, .3, .1, 0xB9C2CC),
      ],
      _m(0, 0, 1.2, .07, .36, .08, 0x5CC8E0),
      _m(-.05, 0, .9, .07, .74, .08, 0x5CC8E0),
      _m(-.4, 0, .08, .07, .4, .56, 0x5CC8E0),
      _m(.5, 0, .08, .07, .4, .72, 0x5CC8E0),
      _m(-.4, 0, .34, .18, .96, .08, _woodDark),
      _m(.5, 0, .08, .56, 1.1, .07, _dark),
      _m(.78, 0, .34, .4, .8, .28, _wood),
      _m(.74, .06, .14, .14, 1.08, .12, _pink),
      _m(.84, -.08, .14, .14, 1.08, .12, _sun),
    ],
    radius: .9,
    height: 1.25,
  ),
  'chalkboard': Furniture(
    [
      _m(0, .1, .9, .08, 0, 1.3, _woodDark),
      _m(0, -.2, .9, .08, 0, 1.2, _woodDark),
      _m(0, .15, .74, .02, .3, .9, 0x24302C),
      _m(0, .17, .4, .02, .5, .05, _white, glow: true),
      _m(0, .17, .5, .02, .64, .05, _sun, glow: true),
    ],
    signs: const [Sign('CAFE', 0, .98, .18, .2, Color(0xFFFFF3B0))],
    radius: .5,
    height: 1.3,
  ),
  'ducks': Furniture(
    [
      for (final (x, z, s, c) in [
        (-1.1, .2, 1.0, 0xFFFFFF),
        (-.1, -.3, 1.0, 0xC9A36B),
        (.5, -.1, .6, _sun),
        (.9, -.35, .6, _sun),
      ]) ...[
        _m(x, z, .4 * s, .26 * s, .08, .13 * s, c),
        _m(x + .16 * s, z, .15 * s, .15 * s, .08 + .13 * s, .14 * s, c),
        _m(x + .27 * s, z, .08 * s, .08 * s, .1 + .16 * s, .05 * s, 0xFF9F2E),
      ],
    ],
    radius: .1,
    height: .36,
  ),
  'birdbath': Furniture(
    [
      _m(0, 0, .6, .6, 0, .12, 0xCFCBC0),
      _m(0, 0, .24, .24, .12, .7, 0xBDB8AC),
      _m(0, 0, 1.0, 1.0, .82, .16, 0xCFCBC0),
      _m(0, 0, .8, .8, .98, .02, 0x58B7DC),
      _m(.3, .3, .2, .14, 1.0, .14, 0x4B8FD8),
      _m(.38, .34, .1, .1, 1.12, .1, 0x4B8FD8),
    ],
    radius: .5,
    height: 1.2,
  ),
  // Two poles with bulbs on a line that sags between them.
  'stringlights': Furniture(
    [
      for (final s in [-1, 1]) ...[
        _m(s * 2.4, 0, .3, .3, 0, .16, _dark),
        _m(s * 2.4, 0, .12, .12, .16, 3.2, _woodDark),
        _m(s * 2.4, 0, .22, .22, 3.36, .1, _gold),
      ],
      for (var i = 0; i < 16; i++) ...[
        _m(
          -2.25 + i * .3,
          0,
          .33,
          .04,
          2.62 + .68 * math.pow((i - 7.5) / 7.5, 2),
          .1,
          _dark,
        ),
        if (i.isOdd)
          _m(
            -2.25 + i * .3,
            0,
            .17,
            .17,
            2.42 + .68 * math.pow((i - 7.5) / 7.5, 2),
            .2,
            [0xFFE9A0, 0xFFB6D2, 0xA8E8FF, 0xC8F5B0][(i ~/ 2) % 4],
            glow: true,
          ),
      ],
    ],
    radius: .3,
    height: 3.5,
  ),
  'lovesign': Furniture(
    [
      _m(0, 0, 3.6, .8, 0, .3, _white),
      _m(0, .3, 3.4, .3, .3, .16, _leaf),
      for (var i = 0; i < 9; i++)
        _m(-1.5 + i * .375, .36, .18, .18, .46, .14, _petals[i % 6]),
      for (final (r, row) in _heart.indexed)
        for (final (a, b) in _runs(row))
          _m(
            ((a + b) / 2 - 3.5) * .32,
            -.1,
            (b - a) * .32,
            .3,
            .5 + (5 - r) * .32,
            .32,
            0xFF5C84,
          ),
    ],
    signs: const [Sign('HUSS', 0, 1.72, .06, .3, Color(0xFFFFFFFF))],
    radius: 1.7,
    height: 2.45,
  ),
  'gazebo': Furniture(
    [
      _m(0, 0, 4.2, 4.2, 0, .14, 0xE6D3B3),
      for (final x in [-1.9, 1.9])
        for (final z in [-1.9, 1.9]) _m(x, z, .22, .22, .14, 2.7, _white),
      for (final x in [-1.9, 1.9]) _m(x, 0, .12, 3.6, .8, .1, _white),
      _m(0, -1.9, 3.6, .12, .8, .1, _white),
      _m(0, 0, 4.7, 4.7, 2.84, .2, _white),
      _m(0, 0, 4.0, 4.0, 3.04, .34, 0xF28FB0),
      _m(0, 0, 2.8, 2.8, 3.38, .34, 0xF7A8C2),
      _m(0, 0, 1.5, 1.5, 3.72, .34, 0xF28FB0),
      _m(0, 0, .3, .3, 4.06, .34, _gold),
      for (var i = 0; i < 8; i++)
        _m(-1.6 + i * .457, 2.2, .16, .16, 2.62, .2, 0xFFE9A0, glow: true),
    ],
    radius: 2,
    height: 4.3,
  ),

  // --- by the sea -----------------------------------------------------------
  'tikitorch': Furniture(
    [
      _m(0, 0, .12, .12, 0, 1.7, 0xB9875A),
      _m(0, 0, .3, .3, 1.6, .3, _woodDark),
      _m(0, 0, .2, .2, 1.9, .26, 0xFFB13D, glow: true),
      _m(.02, 0, .1, .1, 2.14, .2, 0xFFF0A0, glow: true),
    ],
    radius: .2,
    height: 2.3,
  ),
  'cooler': Furniture(
    [
      _m(0, 0, .9, .55, 0, .5, 0x4B8FD8),
      _m(0, 0, .94, .6, .5, .12, _white),
      _m(-.2, 0, .14, .14, .62, .3, 0x5CC27E),
      _m(.14, .06, .14, .14, .62, .26, 0xFF9F5A),
    ],
    radius: .5,
    height: .95,
  ),
  'starfish': Furniture(
    [
      for (final (x, z, s, c) in [
        (0.0, 0.0, 1.0, 0xFF8F6B),
        (.9, .5, .7, 0xFFC25C),
        (-.7, .6, .6, 0xF27FA8),
      ]) ...[
        _m(x, z, .5 * s, .15 * s, 0, .07, c),
        _m(x, z, .15 * s, .5 * s, 0, .07, c),
        _m(x, z, .28 * s, .28 * s, 0, .09, c),
      ],
    ],
    radius: .7,
    height: .1,
  ),
};
