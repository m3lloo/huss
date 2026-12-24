import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'room3d.dart' show Box, Furniture;

Color _c(int v) => Color(0xFF000000 | v);

Box _b(
  double x0,
  double x1,
  double y0,
  double y1,
  double z0,
  double z1,
  int color, {
  bool glow = false,
}) => Box(x0, x1, y0, y1, z0, z1, _c(color), glow: glow);

/// Four legs under a top, for tables and desks.
List<Box> _legs(double hw, double hd, double h, int color, [double t = .07]) =>
    [
      for (final sx in [-hw + t, hw - t])
        for (final sz in [-hd + t, hd - t])
          _b(sx - t, sx + t, 0, h, sz - t, sz + t, color),
    ];

/// How far a string between two hooks hangs down at [u] (0 to 1) along it.
double _sag(double u, double deep) => (1 - (2 * u - 1) * (2 * u - 1)) * deep;

/// A string from hook to hook, in short pieces that follow the sag.
List<Box> _string(double span, double top, double deep, int color) {
  const n = 16;
  double y(int i) => top - _sag(i / n, deep);
  return [
    for (final x in [-span, span])
      _b(x - .05, x + .05, top - .05, top + .05, 0, .08, 0xC9A86A),
    for (var i = 0; i < n; i++)
      _b(
        -span + i * 2 * span / n,
        -span + (i + 1) * 2 * span / n,
        math.min(y(i), y(i + 1)) - .012,
        math.max(y(i), y(i + 1)) + .012,
        .03,
        .055,
        color,
      ),
  ];
}

/// Lamps on a string, each hanging right from it.
List<Box> _bulbs(List<int> colors, double span, double top) {
  const deep = .26;
  final n = colors.length;
  return [
    ..._string(span, top, deep, 0x6B5A4A),
    for (var i = 0; i < n; i++)
      ...() {
        final u = (i + .5) / n, x = -span + u * span * 2;
        final y = top - _sag(u, deep);
        return [
          _b(x - .025, x + .025, y - .06, y, .02, .07, 0x6B5A4A),
          _b(
            x - .055,
            x + .055,
            y - .2,
            y - .06,
            .0,
            .11,
            colors[i],
            glow: true,
          ),
        ];
      }(),
  ];
}

/// Little flags on a string, each running to a point.
List<Box> _pennants(List<int> colors, int n, double span, double top) {
  const deep = .16;
  final w = 2 * span / n;
  return [
    ..._string(span, top, deep, 0xE9D8C4),
    for (var i = 0; i < n; i++)
      for (final (k, part) in const [1.0, .66, .32].indexed)
        () {
          final u = (i + .5) / n, x = -span + u * span * 2;
          final y = top - _sag(u, deep) - k * .1, h = w * .42 * part;
          return _b(
            x - h,
            x + h,
            y - .1,
            y,
            .02,
            .05,
            colors[i % colors.length],
          );
        }(),
  ];
}

/// The extra furniture, decor and pets. Ids match `room_catalog.dart`.
final Map<String, Furniture> extraFurniture = <String, Furniture>{
  'beanbag': Furniture(
    [
      _b(-.62, .62, 0, .34, -.58, .58, 0xFF9DBF),
      _b(-.5, .5, .34, .62, -.48, .48, 0xFFB3CE),
      _b(-.36, .36, .62, .78, -.4, .4, 0xFFC9DC),
      _b(-.45, .45, .3, .5, .5, .68, 0xFF86AE),
    ],
    radius: .8,
    height: .8,
  ),
  'armchair': Furniture(
    [
      _b(-.62, .62, .18, .5, -.55, .55, 0x6BC4B0),
      _b(-.62, .62, .5, 1.3, -.55, -.3, 0x58B09C),
      _b(-.62, -.42, .5, .9, -.3, .55, 0x58B09C),
      _b(.42, .62, .5, .9, -.3, .55, 0x58B09C),
      _b(-.42, .42, .5, .68, -.3, .55, 0x8EE0CB),
      _b(-.55, -.4, 0, .18, -.45, -.3, 0x6B3A2A),
      _b(.4, .55, 0, .18, .35, .5, 0x6B3A2A),
      _b(-.55, -.4, 0, .18, .35, .5, 0x6B3A2A),
      _b(.4, .55, 0, .18, -.45, -.3, 0x6B3A2A),
    ],
    radius: .8,
    height: 1.3,
  ),
  'desk': Furniture(
    [
      _b(-1.0, 1.0, .74, .86, -.5, .5, 0xC79A6B),
      ..._legs(1.0, .5, .74, 0x9A6B43),
      _b(-.9, -.2, .1, .72, -.42, .42, 0xB5855A),
      _b(-.82, -.28, .5, .66, .4, .46, 0x8A5A34),
      _b(-.3, .5, .86, .9, -.05, .35, 0xB8BDC9),
      _b(-.3, .5, .9, 1.5, -.1, -.05, 0x2B2F3A),
      _b(-.25, .45, .95, 1.45, -.05, -.03, 0x7CC4FF, glow: true),
      _b(.62, .85, .86, 1.04, .1, .3, 0xFFFFFF),
      _b(.64, .83, 1.0, 1.05, .12, .28, 0x6B3A2A),
      _b(-.85, -.55, .86, 1.3, -.4, -.2, 0xFFB02E, glow: true),
    ],
    radius: 1.1,
    height: 1.5,
  ),
  'coffee': Furniture(
    [
      _b(-.7, .7, .38, .48, -.42, .42, 0xE0B98A),
      ..._legs(.7, .42, .38, 0xB5855A, .06),
      _b(-.45, -.25, .48, .64, -.12, .08, 0xFFFFFF),
      _b(-.25, -.2, .52, .6, -.08, -.02, 0xFFFFFF),
      _b(.1, .55, .48, .52, -.2, .2, 0xFFF3F6),
      _b(.2, .4, .52, .86, -.04, .1, 0x43A870),
      _b(.2, .4, .86, 1.0, -.08, .14, 0xFF6B8B),
    ],
    radius: .8,
    height: 1.0,
  ),
  'fridge': Furniture(
    [
      _b(-.45, .45, 0, 1.55, -.4, .4, 0xCFE9F5),
      _b(-.45, .45, .95, 1.0, .4, .43, 0x8FB8CC),
      _b(-.4, .4, 1.0, 1.5, .4, .45, 0xE2F4FC),
      _b(-.4, .4, .05, .9, .4, .45, 0xE2F4FC),
      _b(.28, .36, 1.1, 1.4, .45, .52, 0x7A8CA0),
      _b(.28, .36, .3, .7, .45, .52, 0x7A8CA0),
      _b(-.32, -.12, 1.15, 1.35, .45, .47, 0xFF6B8B),
      _b(-.08, .08, 1.18, 1.32, .45, .47, 0xFFC857),
    ],
    radius: .6,
    height: 1.6,
  ),
  'wardrobe': Furniture(
    [
      _b(-.8, .8, 0, 2.3, -.4, .35, 0xE8D3F5),
      _b(-.76, -.02, .1, 2.2, .35, .4, 0xD2B8EA),
      _b(.02, .76, .1, 2.2, .35, .4, 0xD2B8EA),
      _b(-.14, -.06, 1.0, 1.4, .4, .46, 0xFFC857),
      _b(.06, .14, 1.0, 1.4, .4, .46, 0xFFC857),
      _b(-.9, .9, 2.3, 2.42, -.45, .4, 0xB69CFF),
      _b(-.7, -.5, 0, .1, .2, .4, 0x7A5CB0),
      _b(.5, .7, 0, .1, .2, .4, 0x7A5CB0),
    ],
    radius: 1.0,
    height: 2.4,
  ),
  'piano': Furniture(
    [
      _b(-1.1, 1.1, .5, 1.5, -.4, .1, 0x23262E),
      _b(-1.1, 1.1, .75, .82, .1, .6, 0x23262E),
      _b(-1.0, 1.0, .82, .9, .12, .58, 0xFFFFFF),
      for (var i = 0; i < 7; i++)
        _b(-.82 + i * .3, -.62 + i * .3, .9, .98, .12, .36, 0x1B1E25),
      _b(-1.1, -.95, 0, .75, -.35, .05, 0x23262E),
      _b(.95, 1.1, 0, .75, -.35, .05, 0x23262E),
      _b(-.9, .9, 1.5, 1.58, -.4, .1, 0x2D3340),
      _b(-.4, .4, .08, .5, .75, 1.25, 0xB5651D),
      _b(-.45, .45, .4, .5, .7, 1.3, 0x8E4A12),
    ],
    radius: 1.3,
    height: 1.6,
  ),
  'guitar': Furniture(
    [
      _b(-.4, .4, 0, .08, -.3, .3, 0x3A3F4A),
      _b(-.04, .04, .08, .7, -.04, .04, 0x3A3F4A),
      _b(-.3, .3, .55, 1.0, -.07, .07, 0xE0A06B),
      _b(-.22, .22, .95, 1.3, -.07, .07, 0xE0A06B),
      _b(-.1, .1, .75, .95, .07, .1, 0x2A2A30),
      _b(-.05, .05, 1.3, 2.05, -.04, .04, 0x6B3A2A),
      _b(-.1, .1, 2.05, 2.3, -.05, .05, 0x3A2418),
      _b(-.04, .04, 1.0, 1.3, .07, .09, 0xFFD36B),
    ],
    radius: .6,
    height: 2.3,
  ),
  'aquarium': Furniture(
    [
      _b(-.95, .95, 0, .75, -.4, .4, 0x6B4A33),
      _b(-.9, .9, .75, 1.7, -.35, .0, 0x7CC4FF, glow: true),
      _b(-.9, .9, .75, .85, .0, .35, 0xF3D9A6),
      _b(-.9, -.84, .85, 1.7, .29, .35, 0x2B2F3A),
      _b(.84, .9, .85, 1.7, .29, .35, 0x2B2F3A),
      _b(-.9, .9, 1.7, 1.78, -.38, .38, 0x2B2F3A),
      _b(-.6, -.35, 1.1, 1.25, .1, .2, 0xFF8F3C),
      _b(.2, .45, 1.35, 1.5, .1, .2, 0xFFD36B),
      _b(.55, .75, 1.0, 1.1, .05, .15, 0xFF6B8B),
      _b(-.8, -.65, .85, 1.3, .04, .14, 0x43A870),
      _b(.6, .72, .85, 1.45, .02, .04, 0x4FBF82),
      _b(-.3, -.22, 1.45, 1.53, .15, .22, 0xFFFFFF, glow: true),
    ],
    radius: 1.0,
    height: 1.8,
  ),
  'balloons': Furniture(
    [
      _b(-.25, .25, 0, .1, -.25, .25, 0x8E8B88),
      _b(-.01, .01, .1, 1.7, -.01, .01, 0xFFFFFF),
      _b(-.5, -.05, 1.7, 2.4, -.22, .22, 0xFF6B8B),
      _b(-.4, -.15, 2.4, 2.55, -.12, .12, 0xFF6B8B),
      _b(.05, .5, 1.9, 2.6, -.22, .22, 0x6CCBFF),
      _b(.15, .4, 2.6, 2.75, -.12, .12, 0x6CCBFF),
      _b(-.22, .22, 2.2, 2.9, -.22, .22, 0xFFC857),
      _b(-.12, .12, 2.9, 3.05, -.12, .12, 0xFFC857),
    ],
    radius: .6,
    height: 3.0,
  ),
  'disco': Furniture(
    [
      _b(-.3, .3, 0, .12, -.3, .3, 0x3A3F4A),
      _b(-.04, .04, .12, 2.0, -.04, .04, 0x3A3F4A),
      _b(-.4, .4, 2.0, 2.8, -.4, .4, 0xD9DEE8, glow: true),
      for (var i = 0; i < 4; i++)
        _b(
          -.36 + i * .18,
          -.24 + i * .18,
          2.05 + (i % 2) * .4,
          2.25 + (i % 2) * .4,
          .38,
          .43,
          i.isEven ? 0xFF8FC8 : 0x6CCBFF,
          glow: true,
        ),
      _b(-.45, .45, 2.4, 2.48, -.45, .45, 0xFFFFFF, glow: true),
    ],
    radius: .6,
    height: 2.8,
  ),
  'candles': Furniture(
    [
      _b(-.5, .5, 0, .06, -.35, .35, 0xE9D8C4),
      _b(-.3, -.14, .06, .6, -.1, .06, 0xFFF3F6),
      _b(-.25, -.19, .6, .78, -.04, 0, 0xFFB02E, glow: true),
      _b(.06, .24, .06, .95, -.06, .12, 0xFFD6E4),
      _b(.12, .18, .95, 1.15, 0, .06, 0xFFB02E, glow: true),
      _b(.3, .44, .06, .4, .0, .14, 0xFFFFFF),
      _b(.34, .4, .4, .56, .04, .1, 0xFFB02E, glow: true),
    ],
    radius: .6,
    height: 1.2,
  ),
  'swing': Furniture(
    [
      _b(-1.1, -.95, 0, 2.7, -.1, .1, 0x9A6A43),
      _b(.95, 1.1, 0, 2.7, -.1, .1, 0x9A6A43),
      _b(-1.15, 1.15, 2.7, 2.85, -.12, .12, 0x7A4F2E),
      _b(-.5, -.45, .6, 2.7, -.02, .02, 0xE9D8C4),
      _b(.45, .5, .6, 2.7, -.02, .02, 0xE9D8C4),
      _b(-.58, .58, .5, .62, -.3, .3, 0xFF8FC8),
      _b(-.58, .58, .62, .66, -.3, -.2, 0xFFB3CE),
    ],
    radius: 1.3,
    height: 2.9,
  ),
  'telescope': Furniture(
    [
      _b(-.04, .04, .1, 1.2, -.04, .04, 0x3A3F4A),
      _b(-.4, -.3, 0, .1, -.4, -.3, 0x3A3F4A),
      _b(.3, .4, 0, .1, -.4, -.3, 0x3A3F4A),
      _b(-.05, .05, 0, .1, .3, .4, 0x3A3F4A),
      _b(-.12, .12, 1.1, 1.3, -.2, .8, 0xD9DEE8),
      _b(-.16, .16, 1.08, 1.32, .6, .95, 0x6CCBFF),
      _b(-.08, .08, 1.3, 1.5, -.2, -.05, 0x2B2F3A),
    ],
    radius: .6,
    height: 1.5,
  ),
  'cactus': Furniture(
    [
      _b(-.28, .28, 0, .38, -.28, .28, 0xE9835F),
      _b(-.3, .3, .35, .45, -.3, .3, 0xC96A48),
      _b(-.2, .2, .45, 1.25, -.2, .2, 0x4FA36B),
      _b(-.5, -.2, .75, .88, -.08, .08, 0x4FA36B),
      _b(-.5, -.38, .75, 1.1, -.08, .08, 0x4FA36B),
      _b(.2, .48, .6, .72, -.08, .08, 0x4FA36B),
      _b(.36, .48, .6, 1.0, -.08, .08, 0x4FA36B),
      _b(-.08, .08, 1.25, 1.38, -.08, .08, 0xFF6B8B),
    ],
    radius: .4,
    height: 1.4,
  ),
  'flowers': Furniture(
    [
      _b(-.22, .22, 0, .5, -.22, .22, 0xBFE3F5),
      _b(-.18, .18, .5, .56, -.18, .18, 0x8FC4DD),
      _b(-.03, .03, .56, 1.2, -.03, .03, 0x2E7D4F),
      _b(-.3, -.24, .56, 1.0, -.03, .03, 0x2E7D4F),
      _b(.24, .3, .56, 1.05, -.03, .03, 0x2E7D4F),
      _b(-.14, .14, 1.2, 1.44, -.14, .14, 0xFF6B8B),
      _b(-.44, -.16, 1.0, 1.22, -.12, .12, 0xFFC857),
      _b(.16, .44, 1.05, 1.27, -.12, .12, 0xB69CFF),
      _b(-.06, .06, 1.26, 1.38, -.16, .16, 0xFFF3C0),
    ],
    radius: .5,
    height: 1.5,
  ),
  'monstera': Furniture(
    [
      _b(-.34, .34, 0, .6, -.34, .34, 0xFFFFFF),
      _b(-.38, .38, .55, .66, -.38, .38, 0xE2DFD5),
      _b(-.05, .05, .66, 1.5, -.05, .05, 0x2E7D4F),
      _b(-.8, -.1, 1.2, 1.32, -.3, .3, 0x2F8F5B),
      _b(.1, .8, 1.5, 1.62, -.3, .3, 0x3AA56B),
      _b(-.55, .1, 1.8, 1.92, -.3, .3, 0x46BA7B),
      _b(-.1, .5, 2.1, 2.2, -.25, .25, 0x2F8F5B),
      _b(-.5, -.4, 1.2, 1.34, -.3, .3, 0x1F6B43),
    ],
    radius: .8,
    height: 2.2,
  ),
  'dog': Furniture(
    [
      _b(-.3, .3, .2, .7, -.55, .35, 0xE0A66B),
      _b(-.28, -.12, 0, .22, .1, .3, 0xE0A66B),
      _b(.12, .28, 0, .22, .1, .3, 0xE0A66B),
      _b(-.28, -.12, 0, .22, -.5, -.3, 0xE0A66B),
      _b(.12, .28, 0, .22, -.5, -.3, 0xE0A66B),
      _b(-.26, .26, .55, 1.05, .2, .72, 0xE0A66B),
      _b(-.34, -.22, .6, 1.0, .25, .45, 0xA8703F),
      _b(.22, .34, .6, 1.0, .25, .45, 0xA8703F),
      _b(-.12, .12, .6, .8, .72, .86, 0xFFE0B5),
      _b(-.05, .05, .72, .8, .86, .9, 0x2A2A30),
      _b(-.17, -.09, .85, .93, .7, .74, 0x2A2A30),
      _b(.09, .17, .85, .93, .7, .74, 0x2A2A30),
      _b(-.05, .05, .5, .9, -.7, -.55, 0xC98B4B),
      _b(-.26, .26, .52, .6, .2, .5, 0xFF6B8B),
    ],
    radius: .6,
    height: 1.1,
  ),
  'bunny': Furniture(
    [
      _b(-.28, .28, 0, .5, -.4, .3, 0xF3EEF0),
      _b(-.2, .2, .35, .85, .05, .5, 0xF3EEF0),
      _b(-.16, -.05, .85, 1.5, .18, .3, 0xF3EEF0),
      _b(.05, .16, .85, 1.5, .18, .3, 0xF3EEF0),
      _b(-.13, -.08, 1.0, 1.35, .3, .32, 0xFFB3CE),
      _b(.08, .13, 1.0, 1.35, .3, .32, 0xFFB3CE),
      _b(-.12, -.06, .55, .62, .5, .54, 0x2A2A30),
      _b(.06, .12, .55, .62, .5, .54, 0x2A2A30),
      _b(-.04, .04, .46, .52, .5, .54, 0xFF8FA3),
      _b(-.12, .12, .2, .45, -.55, -.4, 0xFFFFFF),
    ],
    radius: .5,
    height: 1.5,
  ),
  'unicorn': Furniture(
    [
      _b(-.34, .34, .2, 1.0, -.3, .3, 0xFFFFFF),
      _b(-.3, -.1, 0, .25, -.1, .25, 0xFFE4F0),
      _b(.1, .3, 0, .25, -.1, .25, 0xFFE4F0),
      _b(-.3, .3, 1.0, 1.6, -.3, .32, 0xFFFFFF),
      _b(-.05, .05, 1.6, 2.05, .05, .15, 0xFFD36B, glow: true),
      _b(-.34, -.2, 1.5, 1.7, -.1, .1, 0xFFFFFF),
      _b(.2, .34, 1.5, 1.7, -.1, .1, 0xFFFFFF),
      _b(-.36, -.24, 1.1, 1.65, -.34, -.2, 0xFF8FC8),
      _b(-.24, -.12, 1.0, 1.5, -.38, -.28, 0xB69CFF),
      _b(-.14, -.06, 1.18, 1.26, .3, .34, 0x2A2A30),
      _b(.06, .14, 1.18, 1.26, .3, .34, 0x2A2A30),
      _b(-.14, .14, 1.0, 1.1, .3, .36, 0xFFB3CE),
    ],
    radius: .7,
    height: 2.1,
  ),
  'cake': Furniture(
    [
      _b(-.5, .5, 0, .65, -.5, .5, 0xFFF3F6),
      _b(-.6, .6, .65, .72, -.6, .6, 0xE9D8C4),
      _b(-.45, .45, .72, 1.05, -.45, .45, 0xFFB3CE),
      _b(-.32, .32, 1.05, 1.3, -.32, .32, 0xFFF3F6),
      _b(-.45, .45, 1.0, 1.1, -.45, .45, 0xFF86AE),
      _b(-.03, .03, 1.3, 1.55, -.03, .03, 0xFFFFFF),
      _b(-.05, .05, 1.55, 1.7, -.05, .05, 0xFFB02E, glow: true),
      _b(.2, .3, 1.3, 1.4, .1, .2, 0xFF6B8B),
      _b(-.3, -.2, 1.3, 1.4, -.2, -.1, 0xFF6B8B),
    ],
    radius: .7,
    height: 1.7,
  ),
  'arcade': Furniture(
    [
      _b(-.5, .5, 0, 1.9, -.4, .4, 0x3B2F6B),
      _b(-.42, .42, 1.2, 1.7, .35, .43, 0x1B1E25),
      _b(-.36, .36, 1.28, 1.64, .43, .46, 0x6CFFB5, glow: true),
      _b(-.42, .42, .85, 1.1, .1, .5, 0x5A4A9A),
      _b(-.3, -.14, 1.1, 1.2, .3, .44, 0xFF6B8B, glow: true),
      _b(.1, .22, 1.1, 1.18, .36, .44, 0xFFC857, glow: true),
      _b(.26, .38, 1.1, 1.18, .36, .44, 0x6CCBFF, glow: true),
      _b(-.5, .5, 1.9, 2.1, -.4, .3, 0xFF8FC8, glow: true),
    ],
    radius: .7,
    height: 2.1,
  ),
  'cushions': Furniture(
    [
      _b(-.55, .15, 0, .32, -.35, .35, 0xFF86AE),
      _b(-.1, .6, 0, .3, -.3, .4, 0xB69CFF),
      _b(-.3, .35, .3, .56, -.28, .28, 0xFFD36B),
      _b(-.4, -.1, .56, .66, -.2, .2, 0xFFF3F6),
    ],
    radius: .7,
    height: .7,
  ),
  'picnic': Furniture(
    [
      _b(-1.2, 1.2, 0, .04, -1.0, 1.0, 0xFF6B8B),
      for (var i = 0; i < 5; i++)
        _b(-1.2 + i * .5, -.95 + i * .5, .04, .06, -1.0, 1.0, 0xFFF3F6),
      for (var j = 0; j < 4; j++)
        _b(-1.2, 1.2, .04, .06, -.9 + j * .5, -.7 + j * .5, 0xFFF3F6),
      _b(-.5, .1, .06, .5, -.3, .3, 0xC79A6B),
      _b(-.5, .1, .5, .56, -.34, .34, 0x9A6A43),
      _b(.4, .6, .06, .3, .1, .3, 0xFF8F3C),
      _b(.5, .55, .3, .4, .17, .23, 0x43A870),
    ],
    radius: 1.3,
    height: .6,
    flat: true,
  ),
  'cloud': Furniture(
    [
      _b(-.7, .7, 1.0, 1.4, -.25, .25, 0xFFFFFF, glow: true),
      _b(-.45, .2, 1.4, 1.8, -.2, .2, 0xFFFFFF, glow: true),
      _b(.0, .5, 1.4, 1.65, -.2, .2, 0xFFF3F6, glow: true),
      _b(-.55, -.45, .35, 1.0, .0, .02, 0xE9D8C4),
      _b(.45, .55, .35, 1.0, .0, .02, 0xE9D8C4),
      _b(-.7, .7, 0, .35, -.25, .25, 0x7A5CB0),
      _b(-.6, .6, .35, .4, -.2, .2, 0xB69CFF),
    ],
    radius: .8,
    height: 1.8,
  ),
  // --- hung on a wall ---------------------------------------------------------
  'shelf': Furniture(
    [
      _b(-.9, .9, 1.5, 1.6, 0, .4, 0xC79A6B),
      _b(-.8, -.45, 1.6, 2.0, .05, .3, 0xFF6B8B),
      _b(-.4, -.1, 1.6, 1.9, .08, .28, 0x6CCBFF),
      _b(.2, .45, 1.6, 2.15, .1, .3, 0x43A870),
      _b(.2, .45, 2.15, 2.3, .08, .32, 0xFFC857),
      _b(.55, .8, 1.6, 1.85, .08, .3, 0xB69CFF),
    ],
    wall: true,
    radius: .9,
    height: 2.3,
  ),
  'fairy': Furniture(
    _bulbs(
      [
        0xFFD36B,
        0xFF8FC8,
        0x6CCBFF,
        0xC7FF63,
        0xFFD36B,
        0xFF8FC8,
        0x6CCBFF,
        0xC7FF63,
        0xFFD36B,
      ],
      1.6,
      3.42,
    ),
    wall: true,
    radius: 1.6,
    height: 3.47,
  ),
  'frames': Furniture(
    [
      _b(-1.0, -.35, 1.9, 2.75, 0, .06, 0x6B4A33),
      _b(-.93, -.42, 1.97, 2.68, .06, .08, 0xFFC9DC),
      _b(-.1, .5, 2.3, 3.0, 0, .06, 0xE0A06B),
      _b(-.04, .44, 2.36, 2.94, .06, .08, 0xBFE3F5),
      _b(.6, 1.05, 1.7, 2.3, 0, .06, 0x6B4A33),
      _b(.66, .99, 1.76, 2.24, .06, .08, 0xFFE9A8),
      _b(-.2, .1, 2.45, 2.7, .08, .1, 0xFF5C84),
    ],
    wall: true,
    radius: 1.1,
    height: 3.0,
  ),
  'mirror': Furniture(
    [
      _b(-.55, .55, .6, 2.6, 0, .08, 0xC79A6B),
      _b(-.45, .45, .7, 2.5, .08, .1, 0xCFE9F5, glow: true),
      _b(-.3, -.1, 1.6, 2.4, .1, .11, 0xFFFFFF, glow: true),
    ],
    wall: true,
    radius: .7,
    height: 2.6,
  ),
  'clock': Furniture(
    [
      _b(-.45, .45, 2.0, 2.9, 0, .1, 0xFFFFFF),
      _b(-.4, .4, 2.05, 2.85, .1, .12, 0xFFF3F6),
      _b(-.03, .03, 2.45, 2.8, .12, .15, 0x2A2A30),
      _b(0, .25, 2.42, 2.48, .12, .15, 0xFF5C84),
      _b(-.05, .05, 2.4, 2.5, .12, .17, 0x2A2A30),
    ],
    wall: true,
    radius: .55,
    height: 2.9,
  ),
  'bunting': Furniture(
    _pennants(
      const [0xFF6B8B, 0xFFC857, 0x5CC98A, 0x6CCBFF, 0xB69CFF],
      10,
      1.5,
      3.42,
    ),
    wall: true,
    radius: 1.5,
    height: 3.47,
  ),
  'neon': Furniture(
    [
      _b(-.8, .8, 1.3, 2.6, 0, .06, 0x2A2A40),
      _b(-.55, -.25, 1.9, 2.4, .06, .12, 0xFF5C84, glow: true),
      _b(.25, .55, 1.9, 2.4, .06, .12, 0xFF5C84, glow: true),
      _b(-.45, .45, 1.6, 1.95, .06, .12, 0xFF5C84, glow: true),
      _b(-.2, .2, 1.4, 1.65, .06, .12, 0xFF5C84, glow: true),
      _b(-.04, .04, 1.3, 1.4, .06, .1, 0xFFB3CE, glow: true),
    ],
    wall: true,
    radius: .9,
    height: 2.6,
  ),
};
