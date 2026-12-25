import 'package:material_ui/material_ui.dart';

import '../room/room3d.dart' show Box, Furniture, Sign;
import 'rides.dart' show wheelHub;

// Everything that stands in the world and cannot be bought: kitchens, shops,
// trees, whole buildings. Each is made of blocks in its own coordinates (feet
// at y = 0, front toward +z), like the furniture in `room3d.dart`.

Color _c(int v) => Color(0xFF000000 | v);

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
}) => Box(x0, x1, y0, y1, z0, z1, _c(c), glow: glow);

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

List<Box> _legs(double hw, double hd, double h, int c, [double t = .06]) => [
  for (final x in [-hw + t, hw - t])
    for (final z in [-hd + t, hd - t]) _m(x, z, t * 2, t * 2, 0, h, c),
];

const _white = 0xF7F4EE, _steel = 0xB9C2CC, _dark = 0x2A2E38;
const _wood = 0xB9875A, _woodDark = 0x7A4F2E, _leaf = 0x4FA86B;

/// Goods on shelves: little blocks in a repeating set of colours.
List<Box> _goods(
  double x0,
  double x1,
  double y,
  double z,
  List<int> colors, {
  double w = .2,
  double h = .3,
  double d = .26,
}) {
  final n = ((x1 - x0) / (w + .05)).floor();
  final step = (x1 - x0) / n;
  return [
    for (var i = 0; i < n; i++)
      _m(
        x0 + step * (i + .5),
        z,
        w,
        d,
        y,
        h * (i % 3 == 1 ? .82 : 1),
        colors[i % colors.length],
      ),
  ];
}

const _pantry = [0xE5533D, 0xF2B632, 0x4F9D5B, 0x4B8FD8, 0xF3E3C3, 0xD9679A];
const _fruit = [0xE5533D, 0xF59A2E, 0x7FBF3F, 0xF6D743, 0x9C5BC0];

Furniture _tree(int crown, int light, [double k = 1]) => Furniture(
  [
    _m(0, 0, .36 * k, .36 * k, 0, 1.7 * k, 0x7A5236),
    _m(0, 0, 2.0 * k, 2.0 * k, 1.5 * k, 1.1 * k, crown),
    _m(.12, -.1, 1.5 * k, 1.5 * k, 2.6 * k, .8 * k, light),
    _m(-.1, .1, .85 * k, .85 * k, 3.4 * k, .5 * k, crown),
  ],
  radius: .5,
  height: 4 * k,
);

Furniture _chair(int seat, int frame) => Furniture(
  [
    ..._legs(.34, .34, .62, frame, .05),
    _m(0, 0, .76, .76, .62, .12, seat),
    _b(-.36, .36, .74, 1.55, -.38, -.28, frame),
  ],
  radius: .45,
  height: 1.55,
);

/// A shop shelf, stocked on both long sides.
Furniture _aisle(List<int> goods) => Furniture(
  [
    _b(-1.7, 1.7, 0, 1.9, -.06, .06, 0xD8DCE2),
    for (final (i, y) in const [.12, .72, 1.32].indexed) ...[
      _b(-1.7, 1.7, y - .06, y, .06, .5, 0xEDEFF2),
      _b(-1.7, 1.7, y - .06, y, -.5, -.06, 0xEDEFF2),
      ..._goods(
        -1.62,
        1.62,
        y,
        .26,
        [
          goods[i % goods.length],
          goods[(i + 2) % goods.length],
          goods[(i + 3) % goods.length],
        ],
        h: .42,
        w: .34,
      ),
      ..._goods(
        -1.62,
        1.62,
        y,
        -.26,
        [goods[(i + 1) % goods.length], goods[(i + 4) % goods.length]],
        h: .42,
        w: .34,
      ),
    ],
  ],
  radius: 1.7,
  height: 1.9,
);

/// The front of a building in the street. The door is at x = 0.
Furniture _front({
  required double w,
  required double h,
  required int wall,
  required int trim,
  required int roof,
  String? sign,
  int signColor = 0xFFFFFF,
  int board = 0x2A2E38,
  double signSize = .62,
  int floors = 2,
  int glass = 0xA9DDF5,
  int? awning,
}) {
  final hw = w / 2, storey = h / floors;
  return Furniture(
    [
      _b(-hw, hw, 0, h, -3, 0, wall),
      _b(-hw - .15, hw + .15, h, h + .3, -3.1, .2, roof),
      _b(-hw, hw, 0, .35, 0, .08, trim),
      // The door, with a step in front.
      _b(-1.25, 1.25, 0, 3.0, 0, .12, trim),
      _b(-1.05, 1.05, 0, 2.8, .12, .16, glass, glow: true),
      _b(-.04, .04, 0, 2.8, .16, .2, trim),
      _b(-1.4, 1.4, 0, .08, .16, .9, 0xCFC8BC),
      // Shop windows either side, then rows of windows above.
      for (final s in [-1.0, 1.0])
        if (hw > 3.2) ...[
          _m(s * (hw + 1.4) / 2, .06, hw - 2.0, .12, .7, 2.0, trim),
          _m(
            s * (hw + 1.4) / 2,
            .14,
            hw - 2.3,
            .04,
            .85,
            1.7,
            glass,
            glow: true,
          ),
        ],
      for (var f = 1; f < floors; f++)
        for (var i = 0; i < (w / 2.2).floor(); i++) ...[
          _m(
            -hw + (i + .5) * w / (w / 2.2).floor(),
            .05,
            1.2,
            .1,
            f * storey + .95,
            1.4,
            trim,
          ),
          _m(
            -hw + (i + .5) * w / (w / 2.2).floor(),
            .12,
            .95,
            .04,
            f * storey + 1.07,
            1.15,
            glass,
            glow: (i + f).isEven,
          ),
        ],
      if (awning != null)
        for (var i = 0; i < (w / .8).floor(); i++)
          _b(
            -hw + i * .8,
            -hw + (i + 1) * .8,
            3.15,
            3.3,
            0,
            1.0,
            i.isEven ? awning : _white,
          ),
      if (sign != null) ...[
        _b(-hw * .82, hw * .82, 3.4, 3.4 + signSize + .45, .02, .22, board),
      ],
    ],
    signs: [
      if (sign != null) Sign(sign, 0, 3.62, .24, signSize, _c(signColor)),
    ],
    radius: hw,
    height: h,
  );
}

Furniture _car(int body, int dark) => Furniture(
  [
    _b(-1.9, 1.9, .35, .95, -.8, .8, body),
    _b(-1.1, 1.0, .95, 1.6, -.7, .7, dark),
    _b(-.95, .85, 1.02, 1.5, .7, .73, 0xBFE6F7),
    _b(-.95, .85, 1.02, 1.5, -.73, -.7, 0xBFE6F7),
    _b(1.0, 1.04, 1.02, 1.5, -.6, .6, 0xBFE6F7),
    for (final x in [-1.15, 1.15])
      for (final z in [-.72, .72]) _m(x, z, .7, .24, 0, .7, 0x23262E),
    _b(1.9, 1.95, .55, .8, -.65, -.3, 0xFFF3B0, glow: true),
    _b(1.9, 1.95, .55, .8, .3, .65, 0xFFF3B0, glow: true),
    _b(-1.95, -1.9, .55, .8, -.65, -.3, 0xE5383B, glow: true),
    _b(-1.95, -1.9, .55, .8, .3, .65, 0xE5383B, glow: true),
  ],
  radius: 1.9,
  height: 1.6,
);

/// A striped changing hut, its door toward you.
Furniture _hut(int wall, int roof) => Furniture(
  [
    _b(-1.3, 1.3, 0, .15, -1.3, 1.3, _wood),
    _b(-1.2, 1.2, .15, 2.7, -1.2, 1.0, wall),
    for (var i = 0; i < 4; i++)
      _m(-.98 + i * .65, 1.01, .3, .04, .15, 2.55, 0xFFFFFF),
    _b(-.5, .5, .15, 2.1, 1.02, 1.1, roof),
    _m(.32, 1.12, .08, .06, 1.1, .1, 0xFFE27A),
    for (var i = 0; i < 4; i++)
      _b(
        -1.45 + i * .36,
        1.45 - i * .36,
        2.7 + i * .25,
        2.95 + i * .25,
        -1.35,
        1.3,
        roof,
      ),
  ],
  radius: 1.3,
  height: 3.7,
);

Furniture _poster(int back, int a, int b, String text) => Furniture(
  [
    _b(-.85, .85, .9, 3.1, 0, .1, 0xE8C45A),
    _b(-.75, .75, 1.0, 3.0, .1, .13, back, glow: true),
    _b(-.45, .05, 1.5, 2.3, .13, .16, a),
    _b(.0, .45, 1.35, 2.1, .16, .19, b),
  ],
  signs: [Sign(text, 0, 2.55, .2, .26, _c(0xFFFFFF))],
  wall: true,
  radius: .9,
  height: 3.1,
);

/// Where the giant wheel turns, and how big it is.

final _swingFrame = [
  for (final x in [-2.55, 2.55]) ...[
    _m(x, -.6, .14, .14, 0, 3.4, 0xE0605A),
    _m(x, .6, .14, .14, 0, 3.4, 0xE0605A),
    _m(x, 0, .14, 1.34, 3.4, .14, 0xE0605A),
  ],
  _b(-2.45, 2.45, 3.42, 3.52, -.06, .06, 0xE0605A),
];

final Map<String, Furniture> worldModels = <String, Furniture>{
  // --- kitchen and dining ---------------------------------------------------
  'counter': Furniture(
    [
      _b(-1.5, 1.5, 0, .12, -.5, .4, _dark),
      _b(-1.5, 1.5, .12, 1.12, -.5, .5, 0xEFE7DA),
      _b(-1.55, 1.55, 1.12, 1.24, -.52, .56, 0x5B5F6B),
      for (final x in [-1.0, 0.0, 1.0]) ...[
        _m(x, .52, .9, .04, .22, .8, 0xFBF6EC),
        _m(x, .56, .3, .04, .84, .06, _steel),
      ],
    ],
    radius: 1.4,
    height: 1.24,
  ),
  'sinkunit': Furniture(
    [
      _b(-1.0, 1.0, 0, 1.12, -.5, .5, 0xEFE7DA),
      _b(-1.05, 1.05, 1.12, 1.2, -.52, .56, 0x5B5F6B),
      _b(-.6, .6, 1.2, 1.24, -.3, .36, _steel),
      _b(-.5, .5, 1.24, 1.26, -.22, .28, 0x8FA6B5),
      _b(-.05, .05, 1.24, 1.75, -.42, -.32, _steel),
      _b(-.05, .05, 1.65, 1.75, -.32, .05, _steel),
      _m(-.5, .52, .9, .04, .15, .85, 0xFBF6EC),
      _m(.5, .52, .9, .04, .15, .85, 0xFBF6EC),
    ],
    radius: 1,
    height: 1.75,
  ),
  'stove': Furniture(
    [
      _b(-.75, .75, 0, 1.14, -.5, .5, 0x3A3F4A),
      _b(-.8, .8, 1.14, 1.22, -.52, .54, 0x1D2027),
      _b(-.55, .55, .25, .85, .5, .54, 0x15171C),
      _b(-.45, .45, .35, .75, .54, .56, 0xFF9F45, glow: true),
      _b(-.6, .6, .95, 1.02, .5, .58, _steel),
      _b(-.55, -.1, 1.22, 1.25, -.1, .3, 0xFF5B3A, glow: true),
      _b(.1, .55, 1.22, 1.25, -.1, .3, 0x555B66),
      _m(-.32, .1, .5, .5, 1.25, .3, 0xE5533D),
      _m(-.32, .1, .4, .4, 1.55, .03, 0xF7D9A8),
      _b(-.75, .75, 2.75, 2.95, -.5, .35, _steel),
      _b(-.4, .4, 2.95, 3.4, -.5, .1, _steel),
    ],
    radius: .8,
    height: 3.4,
  ),
  'bigfridge': Furniture(
    [
      _b(-.8, .8, 0, 2.7, -.55, .45, 0xDCE4EA),
      _b(-.76, -.02, .1, 2.6, .45, .52, 0xEDF2F5),
      _b(.02, .76, .1, 2.6, .45, .52, 0xEDF2F5),
      _b(-.14, -.08, 1.0, 1.9, .52, .58, 0x8F9AA6),
      _b(.08, .14, 1.0, 1.9, .52, .58, 0x8F9AA6),
      _b(.35, .55, 1.9, 2.1, .52, .55, 0xFF6B8B),
      _b(-.6, -.35, 1.6, 1.95, .52, .55, 0xFFE08A),
    ],
    radius: .8,
    height: 2.7,
  ),
  'island': Furniture(
    [
      _b(-1.7, 1.7, 0, 1.05, -.6, .6, 0x7FA7A0),
      _b(-1.9, 1.9, 1.05, 1.18, -.75, .75, 0xF3EDE2),
      _m(-1.0, 0, .7, .5, 1.18, .05, _wood),
      _m(-1.05, 0, .22, .22, 1.23, .2, 0xE5533D),
      _m(-.8, .05, .16, .16, 1.23, .16, 0x7FBF3F),
      _m(.9, 0, .55, .55, 1.18, .16, 0xFFFFFF),
      _m(.82, .05, .2, .2, 1.34, .16, 0xF59A2E),
      _m(1.02, -.05, .2, .2, 1.34, .16, 0xF6D743),
    ],
    radius: 1.8,
    height: 1.4,
  ),
  'stool': Furniture(
    [
      ..._legs(.24, .24, .78, _woodDark, .04),
      _m(0, 0, .56, .56, .78, .12, 0xE8B27A),
    ],
    radius: .35,
    height: .9,
  ),
  'longtable': Furniture(
    [
      ..._legs(1.9, .8, .92, _woodDark, .09),
      _b(-2.05, 2.05, .92, 1.05, -.95, .95, 0xC08A5A),
      _b(-1.9, 1.9, 1.05, 1.07, -.28, .28, 0xF6EFE4),
      for (final x in [-1.2, 0.0, 1.2])
        for (final z in [-.62, .62]) _m(x, z, .42, .42, 1.05, .04, 0xFFFFFF),
      _m(1.6, 0, .24, .24, 1.07, .24, 0x6CA6C1),
      _m(1.6, 0, .36, .36, 1.31, .26, 0xFF8FA8),
    ],
    radius: 2,
    height: 1.65,
  ),
  'chair': _chair(0xE7C39A, 0x8A5A34),
  'chairred': _chair(0xE0605A, 0xF3EDE2),
  'chairmint': _chair(0x8ED6BE, 0xFFFFFF),
  'cabinet': Furniture(
    [
      _b(-1.1, 1.1, 0, 2.6, -.4, .35, 0x9A6B44),
      for (final x in [-.52, .52]) ...[
        _m(x, .36, .95, .04, 1.35, 1.15, 0xCFE8F2),
        _m(x, .36, .95, .04, .1, 1.05, 0xAE7D52),
        _m(x, .40, .08, .05, .75, .2, 0xE8C45A),
      ],
    ],
    radius: 1.1,
    height: 2.6,
  ),
  // --- bathroom -------------------------------------------------------------
  'toilet': Furniture(
    [
      _b(-.42, .42, .5, 1.35, -.55, -.25, _white),
      _b(-.46, .46, 1.35, 1.43, -.58, -.22, 0xE4E0D8),
      _b(-.3, .3, 0, .5, -.4, .35, 0xEAE6DE),
      _b(-.38, .38, .5, .68, -.25, .55, _white),
      _b(-.24, .24, .68, .7, -.1, .42, 0x9ED2E8),
    ],
    radius: .55,
    height: 1.43,
  ),
  'bathtub': Furniture(
    [
      _b(-1.45, 1.45, .1, .8, -.75, -.6, _white),
      _b(-1.45, 1.45, .1, .8, .6, .75, _white),
      _b(-1.45, -1.3, .1, .8, -.6, .6, _white),
      _b(1.3, 1.45, .1, .8, -.6, .6, _white),
      _b(-1.3, 1.3, .1, .62, -.6, .6, 0x8ED8EE),
      for (final (x, z, w) in const [
        (-.8, -.2, .5),
        (-.35, .2, .42),
        (.2, -.25, .46),
        (.7, .15, .4),
        (1.05, -.3, .3),
      ])
        _m(x, z, w, w * .8, .62, .14, 0xFFFFFF),
      _b(1.2, 1.36, .8, 1.2, -.08, .08, _steel),
      _b(.95, 1.2, 1.1, 1.2, -.06, .06, _steel),
      _m(-.55, .15, .24, .3, .62, .3, 0xFFD23F),
    ],
    radius: 1.4,
    height: 1.2,
  ),
  'shower': Furniture(
    [
      _b(-.9, .9, 0, .12, -.9, .9, 0xDDE3E6),
      _b(-.9, .9, .12, 3.1, -.92, -.84, 0xBFE3EE),
      _b(-.92, -.86, .12, 3.0, -.84, .9, 0xCDEBF3),
      _b(-.06, .06, 1.2, 2.9, -.84, -.74, _steel),
      _b(-.26, .26, 2.85, 2.93, -.6, -.1, _steel),
      _b(-.05, .05, 2.93, 3.0, -.84, -.3, _steel),
    ],
    radius: .9,
    height: 3.1,
  ),
  'vanity': Furniture(
    [
      _b(-1.0, 1.0, .2, 1.05, -.5, .4, 0x9A6B44),
      _b(-1.05, 1.05, 1.05, 1.15, -.52, .46, _white),
      _b(-.45, .45, 1.15, 1.3, -.3, .32, 0xFFFFFF),
      _b(-.35, .35, 1.3, 1.31, -.22, .24, 0xA9DDF0),
      _b(-.04, .04, 1.3, 1.6, -.42, -.34, _steel),
      _b(-.04, .04, 1.52, 1.6, -.34, -.08, _steel),
      _b(-.95, .95, 1.8, 3.1, -.52, -.46, 0xE8C45A),
      _b(-.85, .85, 1.9, 3.0, -.46, -.43, 0xD5EEF7, glow: true),
      _m(.75, -.1, .14, .14, 1.15, .3, 0xFF8FC8),
      _m(-.75, -.1, .18, .18, 1.15, .22, 0x6CCBFF),
    ],
    radius: 1,
    height: 3.1,
  ),
  'washer': Furniture(
    [
      _b(-.65, .65, 0, 1.4, -.55, .5, _white),
      _b(-.45, .45, .25, 1.0, .5, .56, 0x8F9AA6),
      _b(-.33, .33, .37, .88, .56, .58, 0x5AA9D6, glow: true),
      _b(-.5, .5, 1.12, 1.3, .5, .54, 0xDDE3E6),
      _b(.2, .4, 1.16, 1.26, .54, .57, 0x5CE8A0, glow: true),
    ],
    radius: .7,
    height: 1.4,
  ),
  'basket': Furniture(
    [
      _b(-.4, .4, 0, .75, -.35, .35, 0xD9A86A),
      _m(-.1, 0, .5, .45, .75, .18, 0x6CCBFF),
      _m(.15, .05, .35, .35, .93, .14, 0xFF8FC8),
    ],
    radius: .45,
    height: 1,
  ),
  'towels': Furniture(
    [
      _b(-.7, .7, 2.05, 2.12, 0, .16, _steel),
      _b(-.6, -.05, 1.2, 2.05, .05, .13, 0xFF9DBF),
      _b(.05, .6, 1.3, 2.05, .05, .13, 0x8ED6BE),
    ],
    wall: true,
    radius: .7,
    height: 2.1,
  ),
  // --- bedroom --------------------------------------------------------------
  'bigbed': Furniture(
    [
      _b(-2.25, 2.25, 0, .42, -1.85, 1.8, 0x8A5A3A),
      _b(-2.18, 2.18, .42, .78, -1.8, 1.74, 0xFFFFFF),
      _b(-2.32, 2.32, .42, 2.0, -2.0, -1.84, 0x6B4129),
      _b(-1.95, -.2, .78, .98, -1.66, -.66, 0xFFF3F6),
      _b(.2, 1.95, .78, .98, -1.66, -.66, 0xFFF3F6),
      _b(-2.22, 2.22, .78, .84, .7, 1.76, 0x7C8FE0),
      _b(-2.32, 2.32, 0, .7, 1.8, 1.92, 0x6B4129),
    ],
    radius: 2.4,
    height: 2,
  ),
  'nightstand': Furniture(
    [
      _b(-.4, .4, 0, .75, -.35, .35, 0x7A4F32),
      _b(-.32, .32, .4, .65, .35, .39, 0x976742),
      _m(0, 0, .2, .2, .75, .1, _dark),
      _m(0, 0, .06, .06, .85, .3, _dark),
      _m(0, 0, .5, .5, 1.12, .4, 0xFFE3A6, glow: true),
    ],
    radius: .45,
    height: 1.5,
  ),
  'dresser': Furniture(
    [
      _b(-1.1, 1.1, 0, 1.3, -.4, .35, 0xE9DCC8),
      for (final x in [-.54, .54])
        for (final y in [.12, .52, .92]) ...[
          _m(x, .36, 1.0, .04, y, .34, 0xF7EFE2),
          _m(x, .4, .2, .05, y + .14, .06, 0xE8C45A),
        ],
      _b(-.65, .65, 1.45, 2.75, -.36, -.3, 0xE8C45A),
      _b(-.55, .55, 1.55, 2.65, -.3, -.27, 0xD5EEF7, glow: true),
      _m(-.85, 0, .22, .22, 1.3, .3, 0xFF8FC8),
    ],
    radius: 1.1,
    height: 2.75,
  ),
  'guestbed': Furniture(
    [
      _b(-1.25, 1.25, 0, .42, -1.78, 1.7, 0xB9875A),
      _b(-1.18, 1.18, .42, .75, -1.74, 1.64, 0xFFFFFF),
      _b(-1.2, 1.2, .75, .85, .2, 1.66, 0x8ED6BE),
      _b(-.8, .8, .75, .95, -1.6, -.64, 0xF3FBF8),
      _b(-1.3, 1.3, .42, 1.6, -1.92, -1.78, 0x976742),
    ],
    radius: 1.7,
    height: 1.6,
  ),
  // --- computer room and games ----------------------------------------------
  'pcdesk': Furniture(
    [
      _b(-1.6, 1.6, .98, 1.08, -.6, .6, 0x2E3440),
      _b(-1.5, -1.35, 0, .98, -.5, .5, 0x1D2027),
      _b(1.35, 1.5, 0, .98, -.5, .5, 0x1D2027),
      _b(-1.05, .35, 1.35, 2.2, -.42, -.34, 0x12141A),
      _b(-.98, .28, 1.42, 2.13, -.34, -.32, 0x6A7BFF, glow: true),
      _b(-.8, -.2, 1.6, 1.95, -.32, -.31, 0xFF8FC8, glow: true),
      _b(.45, 1.25, 1.4, 2.1, -.42, -.34, 0x12141A),
      _b(.5, 1.2, 1.46, 2.04, -.34, -.32, 0x5CE8C0, glow: true),
      _m(-.35, -.4, .12, .1, 1.08, .27, 0x12141A),
      _m(.85, -.4, .12, .1, 1.08, .32, 0x12141A),
      _b(-.85, .15, 1.08, 1.13, .02, .36, 0xE8E8F0),
      _m(.42, .2, .16, .24, 1.08, .06, 0xFF5C84),
      _b(1.3, 1.34, 1.2, 1.9, -.25, .4, 0x12141A),
      _b(-1.55, -1.25, 1.08, 1.75, -.35, .05, 0x23262E),
      _b(-1.5, -1.3, 1.2, 1.6, .05, .07, 0xB69CFF, glow: true),
    ],
    radius: 1.5,
    height: 2.2,
  ),
  'gamechair': Furniture(
    [
      _m(0, 0, .9, .12, 0, .1, _dark),
      _m(0, 0, .12, .9, .0, .09, 0x23262E),
      _m(0, 0, .14, .14, .1, .45, 0x555B66),
      _m(0, .03, .86, .82, .55, .19, 0x23262E),
      _b(-.4, .4, .74, 2.0, -.45, -.3, 0x23262E),
      _b(-.14, .14, .85, 1.95, -.3, -.27, 0xFF5C84),
      _b(-.52, -.42, .74, 1.0, -.2, .35, 0xFF5C84),
      _b(.42, .52, .74, 1.0, -.2, .35, 0xFF5C84),
    ],
    radius: .55,
    height: 2,
  ),
  'server': Furniture(
    [
      _b(-.5, .5, 0, 2.4, -.45, .4, 0x1A1D25),
      for (var i = 0; i < 5; i++) ...[
        _m(0, .42, .84, .04, .2 + i * .44, .32, 0x2E3440),
        _b(
          -.34,
          -.24,
          .32 + i * .44,
          .4 + i * .44,
          .44,
          .46,
          i.isEven ? 0x5CE8A0 : 0x6CCBFF,
          glow: true,
        ),
      ],
    ],
    radius: .6,
    height: 2.4,
  ),
  'pooltable': Furniture(
    [
      ..._legs(1.7, .9, .75, _woodDark, .12),
      _b(-1.85, 1.85, .75, 1.0, -1.05, 1.05, 0x7A4326),
      _b(-1.65, 1.65, 1.0, 1.02, -.85, .85, 0x2F9E6B),
      for (final (x, z, c) in const [
        (-.9, 0.0, 0xFFFFFF),
        (.6, 0.0, 0xE5383B),
        (.78, .12, 0xF6D743),
        (.78, -.12, 0x4B8FD8),
        (.96, .22, 0x9C5BC0),
        (.96, 0.0, 0x23262E),
        (.96, -.22, 0xF59A2E),
      ])
        _m(x, z, .13, .13, 1.02, .12, c),
    ],
    radius: 1.8,
    height: 1.15,
  ),
  'bigscreen': Furniture(
    [
      _b(-2.0, 2.0, 1.0, 3.2, 0, .1, 0x12141A),
      _b(-1.88, 1.88, 1.12, 3.08, .1, .13, 0x3F5BD8, glow: true),
      _b(-1.4, -.2, 1.5, 2.6, .13, .15, 0xFF8FC8, glow: true),
      _b(.1, 1.3, 1.4, 2.2, .13, .15, 0xFFC857, glow: true),
    ],
    wall: true,
    radius: 2,
    height: 3.2,
  ),
  // --- upstairs -------------------------------------------------------------
  'tallbooks': Furniture(
    [
      _b(-1.3, 1.3, 0, 3.0, -.35, -.25, 0x6B4129),
      _b(-1.3, -1.2, 0, 3.0, -.25, .3, 0x7A4F32),
      _b(1.2, 1.3, 0, 3.0, -.25, .3, 0x7A4F32),
      for (final (i, y) in const [.08, .8, 1.52, 2.24].indexed) ...[
        _b(-1.2, 1.2, y - .08, y, -.25, .3, 0x7A4F32),
        ..._goods(
          -1.15,
          i.isEven ? 1.1 : .5,
          y,
          .0,
          [
            [0xC0504D, 0x4B8FD8, 0xF2E3C0, 0x4F9D5B],
            [0x7C5CBF, 0xE8B23A, 0x2E6F7F, 0xE07A5F],
          ][i % 2],
          w: .15,
          h: .56,
          d: .36,
        ),
      ],
      _b(-1.2, 1.2, 2.92, 3.0, -.25, .3, 0x7A4F32),
    ],
    radius: 1.3,
    height: 3,
  ),
  'readchair': Furniture(
    [
      _b(-.75, .75, .15, .55, -.7, .7, 0x3E6B5C),
      _b(-.75, .75, .55, 1.8, -.75, -.45, 0x356051),
      _b(-.75, -.52, .55, 1.0, -.45, .7, 0x356051),
      _b(.52, .75, .55, 1.0, -.45, .7, 0x356051),
      _b(-.5, .5, .55, .74, -.44, .68, 0x559079),
    ],
    radius: .9,
    height: 1.8,
  ),
  'grandpiano': Furniture(
    [
      _b(-1.1, 1.1, .75, 1.15, -1.5, .7, 0x17181D),
      for (final (x, z) in const [(-.95, .5), (.95, .5), (0.0, -1.2)])
        _m(x, z, .16, .16, 0, .75, 0x17181D),
      _b(-1.0, 1.0, .98, 1.04, .7, 1.05, _white),
      for (var i = 0; i < 9; i++)
        if (i % 4 != 3) _m(-.86 + i * .215, .8, .09, .22, 1.04, .05, 0x17181D),
      _b(-1.1, -1.02, 1.15, 2.4, -1.45, .2, 0x23252C),
      _b(-.5, .5, 1.15, 1.6, .25, .32, 0x23252C),
      _b(-.35, .35, 1.2, 1.55, .32, .34, 0xFFFFFF),
    ],
    radius: 1.5,
    height: 2.4,
  ),
  'bench': Furniture(
    [
      ..._legs(.7, .28, .6, _woodDark, .06),
      _b(-.8, .8, .6, .74, -.35, .35, 0x23252C),
    ],
    radius: .7,
    height: .74,
  ),
  'drums': Furniture(
    [
      _m(0, 0, 1.0, .7, .1, .95, 0xE0483E),
      _m(0, .37, .8, .04, .2, .75, 0xF7F4EE),
      _m(-.75, .1, .55, .55, .6, .4, 0xE0483E),
      _m(.75, .1, .55, .55, .6, .4, 0xE0483E),
      _m(-.75, .1, .06, .06, 0, .6, _steel),
      _m(.75, .1, .06, .06, 0, .6, _steel),
      _m(-1.05, -.35, .8, .8, 1.6, .05, 0xE8C45A),
      _m(-1.05, -.35, .05, .05, 0, 1.6, _steel),
      _m(1.05, -.35, .8, .8, 1.75, .05, 0xE8C45A),
      _m(1.05, -.35, .05, .05, 0, 1.75, _steel),
    ],
    radius: 1.2,
    height: 1.8,
  ),
  'mic': Furniture(
    [
      _m(0, 0, .5, .5, 0, .08, _dark),
      _m(0, 0, .06, .06, .08, 1.75, _steel),
      _m(0, .08, .18, .26, 1.83, .2, 0x3A3F4A),
    ],
    radius: .3,
    height: 2,
  ),
  'easel': Furniture(
    [
      _b(-.7, -.6, 0, 2.6, -.05, .05, _wood),
      _b(.6, .7, 0, 2.6, -.05, .05, _wood),
      _b(-.05, .05, 0, 2.4, -.6, -.5, _wood),
      _b(-.75, .75, .9, 1.0, .05, .2, _wood),
      _b(-.65, .65, 1.0, 2.35, .05, .12, 0xFFFFFF),
      _b(-.55, .55, 1.1, 1.5, .12, .14, 0x6CB8E0),
      _b(-.55, .55, 1.5, 2.25, .12, .14, 0xFFD9A0),
      _b(.05, .4, 1.75, 2.1, .14, .16, 0xFF8F5A),
    ],
    radius: .7,
    height: 2.6,
  ),
  'paints': Furniture(
    [
      ..._legs(.7, .4, .85, _woodDark),
      _b(-.8, .8, .85, .95, -.5, .5, 0xE7D3B5),
      for (final (i, c) in const [
        0xFF5C84,
        0xFFC857,
        0x5CE8C0,
        0x6CCBFF,
        0xB69CFF,
      ].indexed)
        _m(-.56 + i * .28, .1, .18, .18, .95, .22, c),
      _m(.3, -.25, .16, .16, .95, .4, 0xDDE3E6),
    ],
    radius: .8,
    height: 1.35,
  ),
  'treadmill': Furniture(
    [
      _b(-.55, .55, 0, .22, -1.2, 1.1, 0x2E3440),
      _b(-.42, .42, .22, .25, -1.0, 1.05, 0x555B66),
      _b(-.55, -.45, .22, 1.9, -1.15, -1.0, _steel),
      _b(.45, .55, .22, 1.9, -1.15, -1.0, _steel),
      _b(-.55, .55, 1.6, 2.05, -1.2, -1.08, 0x1D2027),
      _b(-.35, .35, 1.7, 1.95, -1.08, -1.06, 0x5CE8A0, glow: true),
    ],
    radius: 1.1,
    height: 2,
  ),
  'weights': Furniture(
    [
      _b(-1.2, 1.2, .5, .58, -.3, .3, _steel),
      _b(-1.2, 1.2, 1.1, 1.18, -.3, .3, _steel),
      _b(-1.25, -1.15, 0, 1.5, -.3, .3, _dark),
      _b(1.15, 1.25, 0, 1.5, -.3, .3, _dark),
      for (final (i, y) in const [.58, 1.18].indexed)
        for (var k = 0; k < 4; k++)
          _m(
            -.82 + k * .55,
            0,
            .34,
            .5,
            y,
            .26,
            i.isEven ? 0x3A3F4A : [0xFF5C84, 0x6CCBFF, 0xFFC857, 0x5CE8C0][k],
          ),
    ],
    radius: 1.2,
    height: 1.5,
  ),
  'yogamat': Furniture(
    [
      _b(-.6, .6, 0, .05, -1.3, 1.3, 0x8E7BE0),
      _b(-.5, .5, .05, .06, -1.2, 1.2, 0xA594F0),
    ],
    flat: true,
    radius: 1.1,
    height: .06,
  ),
  'gymball': Furniture(
    [
      _m(0, 0, .7, .7, 0, .9, 0x5CC8E0),
      _m(0, 0, .9, .7, .15, .6, 0x5CC8E0),
      _m(0, 0, .7, .9, .15, .6, 0x5CC8E0),
    ],
    radius: .5,
    height: .9,
  ),
  'hottub': Furniture(
    [
      _b(-1.9, 1.9, 0, .95, -1.9, -1.6, 0x9A6B44),
      _b(-1.9, 1.9, 0, .95, 1.6, 1.9, 0x9A6B44),
      _b(-1.9, -1.6, 0, .95, -1.6, 1.6, 0x9A6B44),
      _b(1.6, 1.9, 0, .95, -1.6, 1.6, 0x9A6B44),
      _b(-1.6, 1.6, 0, .72, -1.6, 1.6, 0x55C4E8, glow: true),
      for (final (x, z) in const [
        (-1.0, -.8),
        (.6, -1.1),
        (1.1, .3),
        (-.4, .9),
        (.1, -.2),
        (-1.2, .3),
      ])
        _m(x, z, .3, .3, .72, .05, 0xE6FAFF, glow: true),
    ],
    radius: 1.9,
    height: .95,
  ),
  'sunbed': Furniture(
    [
      _b(-1.08, 1.08, .3, .42, -1.8, 1.65, 0xF6EFE4),
      _b(-1.03, 1.03, .42, .52, -1.75, 1.6, 0x6CCBFF),
      _b(-1.03, 1.03, .52, .53, -.3, .0, 0xFFFFFF),
      _b(-1.03, 1.03, .52, .53, .7, 1.0, 0xFFFFFF),
      _b(-.7, .7, .52, .7, -1.5, -.6, 0xFFFFFF),
      for (final x in [-.95, .95])
        for (final z in [-1.5, 1.45]) _m(x, z, .1, .1, 0, .3, _wood),
    ],
    radius: 1.6,
    height: .7,
  ),
  'grill': Furniture(
    [
      ..._legs(.5, .35, .8, _dark, .05),
      _b(-.65, .65, .8, 1.15, -.45, .45, 0x2A2E38),
      _b(-.55, .55, 1.15, 1.17, -.35, .35, 0xFF7A3A, glow: true),
      _m(-.25, 0, .3, .16, 1.17, .08, 0x8A4A2B),
      _m(.2, .05, .3, .16, 1.17, .08, 0x8A4A2B),
      _b(-.65, .65, 1.15, 1.8, -.5, -.42, 0xC0392B),
    ],
    radius: .7,
    height: 1.8,
  ),
  // --- halls ----------------------------------------------------------------
  'stairsup': Furniture(
    [
      for (var i = 0; i < 8; i++) ...[
        _b(-1.1, 1.1, 0, .42 * (i + 1), -.45 * (i + 1), -.45 * i, 0xC79A6B),
        _b(
          -.7,
          .7,
          .42 * (i + 1),
          .42 * (i + 1) + .03,
          -.45 * (i + 1),
          -.45 * i,
          0xB5485A,
        ),
      ],
      _b(1.1, 1.22, 0, 1.3, -.2, 0, 0x7A4F32),
      _b(-1.22, -1.1, 0, 1.3, -.2, 0, 0x7A4F32),
    ],
    radius: 1.6,
    height: 3.4,
  ),
  'stairsdown': Furniture(
    [
      _b(-1.3, 1.3, 0, .06, -3.0, 0, 0x3B2A20),
      for (var i = 0; i < 5; i++)
        _b(
          -1.1,
          1.1,
          .06,
          .08,
          -.55 * (i + 1) + .05,
          -.55 * i - .05,
          [0xB5485A, 0x9C3C4C, 0x83303F, 0x6A2632, 0x511C25][i],
        ),
      _b(-1.4, -1.28, 0, 1.2, -3.0, 0, 0x7A4F32),
      _b(1.28, 1.4, 0, 1.2, -3.0, 0, 0x7A4F32),
      _b(-1.4, 1.4, 0, 1.2, -3.1, -3.0, 0x7A4F32),
    ],
    radius: 1.5,
    height: 1.2,
  ),
  'shoerack': Furniture(
    [
      _b(-.9, .9, .0, .06, -.3, .3, _wood),
      _b(-.9, .9, .5, .56, -.3, .3, _wood),
      _b(-.96, -.9, 0, .9, -.3, .3, _woodDark),
      _b(.9, .96, 0, .9, -.3, .3, _woodDark),
      for (final (i, c) in const [
        0xFF5C84,
        0x4B8FD8,
        0xFFFFFF,
        0x3A3F4A,
      ].indexed)
        for (final dx in [-.09, .09])
          _m(-.65 + i * .43 + dx, 0, .14, .4, i.isEven ? .06 : .56, .16, c),
    ],
    radius: .9,
    height: .9,
  ),
  'coats': Furniture(
    [
      _b(-.9, .9, 2.3, 2.42, 0, .12, _woodDark),
      _b(-.7, -.25, 1.1, 2.3, .06, .26, 0xE8B23A),
      _b(-.1, .3, 1.2, 2.3, .06, .26, 0x4B6FA8),
      _b(.45, .7, 1.7, 2.3, .08, .2, 0xE0605A),
    ],
    wall: true,
    radius: .9,
    height: 2.4,
  ),
  'painting': Furniture(
    [
      _b(-.9, .9, 1.5, 2.9, 0, .08, 0xE8C45A),
      _b(-.78, .78, 1.62, 2.78, .08, .1, 0x9ED2F0),
      _b(-.78, .78, 1.62, 2.0, .1, .12, 0x5FAF6B),
      _b(.25, .55, 2.35, 2.62, .1, .12, 0xFFE27A),
      _b(-.5, -.1, 1.9, 2.4, .12, .14, 0xE0605A),
    ],
    wall: true,
    radius: .9,
    height: 2.9,
  ),
  'carpet': Furniture(
    [
      _b(-2.4, 2.4, 0, .05, -1.6, 1.6, 0xD8C6E8),
      _b(-2.2, 2.2, .05, .06, -1.4, 1.4, 0xF0E6F7),
      _b(-1.7, 1.7, .06, .07, -.95, .95, 0xD8C6E8),
    ],
    flat: true,
    radius: 2,
    height: .07,
  ),
  'runner': Furniture(
    [
      _b(-4.2, 4.2, 0, .05, -.75, .75, 0xA9414F),
      _b(-4.05, 4.05, .05, .06, -.6, .6, 0xC65966),
    ],
    flat: true,
    radius: 2,
    height: .06,
  ),
  'hammock': Furniture(
    [
      _b(-1.9, -1.75, 0, 1.9, -.1, .1, _woodDark),
      _b(1.75, 1.9, 0, 1.9, -.1, .1, _woodDark),
      _b(-1.75, -1.1, 1.15, 1.3, -.35, .35, 0xFFD98A),
      _b(-1.1, 1.1, .8, .95, -.5, .5, 0xFFC857),
      _b(1.1, 1.75, 1.15, 1.3, -.35, .35, 0xFFD98A),
    ],
    radius: 1.7,
    height: 1.9,
  ),
  'planter': Furniture(
    [
      _b(-1.4, 1.4, 0, .6, -.35, .35, 0xC9744B),
      ..._goods(
        -1.3,
        1.3,
        .6,
        0,
        [_leaf, 0x3E8F58, 0x6CC27E],
        w: .4,
        h: .7,
        d: .5,
      ),
      ..._goods(
        -1.2,
        1.2,
        1.3,
        .1,
        [0xFF8FC8, 0xFFE27A, 0xFFFFFF, 0xFF6B8B],
        w: .16,
        h: .16,
        d: .16,
      ),
    ],
    radius: 1.3,
    height: 1.5,
  ),
  'pottree': _tree(0x3E9A63, 0x5CBF7E, .62),
  // --- mall -----------------------------------------------------------------
  'fountain': Furniture(
    [
      _b(-2.6, 2.6, 0, .6, -2.6, -2.2, 0xD9D4CB),
      _b(-2.6, 2.6, 0, .6, 2.2, 2.6, 0xD9D4CB),
      _b(-2.6, -2.2, 0, .6, -2.2, 2.2, 0xD9D4CB),
      _b(2.2, 2.6, 0, .6, -2.2, 2.2, 0xD9D4CB),
      _b(-2.2, 2.2, 0, .42, -2.2, 2.2, 0x5EC1E8, glow: true),
      _m(0, 0, .7, .7, .42, 1.3, 0xD9D4CB),
      _m(0, 0, 2.0, 2.0, 1.72, .22, 0xE9E5DD),
      _m(0, 0, 1.7, 1.7, 1.94, .05, 0x7FD3F0, glow: true),
      _m(0, 0, .4, .4, 1.99, .9, 0xD9D4CB),
      _m(0, 0, .3, .3, 2.89, .3, 0xBDEBFA, glow: true),
    ],
    radius: 2.6,
    height: 3.1,
  ),
  'escalator': Furniture(
    [
      for (var i = 0; i < 9; i++)
        _b(
          -.8,
          .8,
          0,
          .4 * (i + 1),
          -.5 * (i + 1),
          -.5 * i,
          i.isEven ? 0x7C8593 : 0x8E97A5,
        ),
      for (var i = 0; i < 3; i++)
        for (final x in [-.95, .95])
          _m(x, -.75 - i * 1.5, .16, 1.5, 0, 1.6 + i * 1.2, 0xBFE3EE),
    ],
    radius: 1.6,
    height: 4,
  ),
  'aisle': _aisle(_pantry),
  'aisle2': _aisle([0x4B8FD8, 0xF3E3C3, 0xE5533D, 0x9C5BC0, 0xF2B632]),
  'veg': Furniture(
    [
      _b(-1.6, 1.6, 0, .8, -.6, .6, 0x9A6B44),
      for (var i = 0; i < 5; i++)
        for (final z in [-.28, .28]) ...[
          _m(-1.24 + i * .62, z, .54, .48, .8, .12, 0xC79A6B),
          _m(
            -1.24 + i * .62,
            z,
            .44,
            .38,
            .92,
            .2,
            _fruit[(i + (z > 0 ? 2 : 0)) % 5],
          ),
        ],
    ],
    radius: 1.6,
    height: 1.2,
  ),
  'freezer': Furniture(
    [
      _b(-1.6, 1.6, 0, 2.6, -.5, .35, 0x3E4654),
      for (final x in [-1.05, 0.0, 1.05]) ...[
        _m(x, .37, .95, .04, .25, 2.1, 0xBFE9FA, glow: true),
        ..._goods(x - .4, x + .4, .55, .42, [0xFFFFFF, 0xFF8FC8], d: .04),
        ..._goods(x - .4, x + .4, 1.35, .42, [0x6CCBFF, 0xFFE27A], d: .04),
      ],
    ],
    radius: 1.6,
    height: 2.6,
  ),
  'checkout': Furniture(
    [
      _b(-1.4, 1.4, 0, 1.05, -.45, .45, 0x4F9D5B),
      _b(-1.45, 1.45, 1.05, 1.13, -.5, .5, 0x3A3F4A),
      _b(.55, 1.1, 1.13, 1.55, -.3, .15, 0x23262E),
      _b(.62, 1.03, 1.2, 1.5, -.33, -.3, 0x5CE8A0, glow: true),
      _m(-.5, 0, .3, .3, 1.13, .3, 0xE5533D),
      _m(-.95, .05, .25, .25, 1.13, .4, 0xF2B632),
    ],
    signs: [const Sign('PAY', 0, .4, .47, .4, Color(0xFFFFFFFF))],
    radius: 1.4,
    height: 1.55,
  ),
  'rack': Furniture(
    [
      _m(-1.1, 0, .08, .7, 0, .08, _steel),
      _m(1.1, 0, .08, .7, 0, .08, _steel),
      _m(-1.1, 0, .08, .08, .08, 1.95, _steel),
      _m(1.1, 0, .08, .08, .08, 1.95, _steel),
      _b(-1.14, 1.14, 2.03, 2.11, -.04, .04, _steel),
      for (final (i, c) in const [
        0xFF8FC8,
        0x6CCBFF,
        0xFFC857,
        0x5CE8C0,
        0xB69CFF,
        0xFF6B8B,
        0xF3E3C3,
      ].indexed)
        _m(-.9 + i * .3, 0, .14, .62, .85, 1.18, c),
    ],
    radius: 1.1,
    height: 2.1,
  ),
  'mannequin': Furniture(
    [
      _m(0, 0, .8, .8, 0, .16, 0xE8E2D8),
      _m(-.2, 0, .3, .34, .16, .9, 0x3A3F8F),
      _m(.2, 0, .3, .34, .16, .9, 0x3A3F8F),
      _m(0, 0, .8, .45, 1.06, 1.0, 0xFF8FC8),
      _m(-.52, 0, .22, .3, 1.15, .9, 0xF1E7DA),
      _m(.52, 0, .22, .3, 1.15, .9, 0xF1E7DA),
      _m(0, 0, .5, .5, 2.14, .55, 0xF1E7DA),
    ],
    radius: .5,
    height: 2.7,
  ),
  'mannequin2': Furniture(
    [
      _m(0, 0, .8, .8, 0, .16, 0xE8E2D8),
      _m(-.2, 0, .3, .34, .16, .9, 0x23262E),
      _m(.2, 0, .3, .34, .16, .9, 0x23262E),
      _m(0, 0, .85, .48, 1.06, 1.0, 0x6CCBFF),
      _m(-.55, 0, .22, .3, 1.15, .9, 0x6CCBFF),
      _m(.55, 0, .22, .3, 1.15, .9, 0x6CCBFF),
      _m(0, 0, .5, .5, 2.14, .55, 0xF1E7DA),
    ],
    radius: .5,
    height: 2.7,
  ),
  'shopdesk': Furniture(
    [
      _b(-1.3, 1.3, 0, 1.05, -.4, .4, 0xF3EDE2),
      _b(-1.35, 1.35, 1.05, 1.14, -.45, .45, 0xE8C45A),
      _m(.7, -.05, .5, .3, 1.14, .4, 0x23262E),
      _m(-.6, 0, .4, .3, 1.14, .45, 0xFF8FC8),
    ],
    radius: 1.3,
    height: 1.6,
  ),
  'claw': Furniture(
    [
      _b(-.8, .8, 0, 1.1, -.7, .7, 0xFF5C84),
      _b(-.8, .8, 2.7, 3.0, -.7, .7, 0xFF5C84),
      _b(-.8, -.7, 1.1, 2.7, -.7, .7, 0xFFC857),
      _b(.7, .8, 1.1, 2.7, -.7, .7, 0xFFC857),
      _b(-.7, .7, 1.1, 2.7, -.7, -.62, 0x8FE3FF, glow: true),
      for (final (x, z, c) in const [
        (-.4, .1, 0xB77B4C),
        (.0, -.2, 0xFFFFFF),
        (.4, .15, 0xFF9DBF),
        (-.1, .35, 0x6CCBFF),
        (.42, -.35, 0xFFE27A),
      ])
        _m(x, z, .34, .34, 1.1, .4, c),
      _m(.1, 0, .08, .08, 2.1, .6, _steel),
      _m(.1, 0, .34, .1, 1.95, .16, _steel),
      _m(-.3, .75, .1, .1, 1.1, .25, _dark),
    ],
    signs: [const Sign('WIN', 0, .4, .72, .42, Color(0xFFFFF3B0))],
    radius: .9,
    height: 3,
  ),
  'arcade2': Furniture(
    [
      _b(-.55, .55, 0, 1.1, -.5, .45, 0x4B3FA8),
      _b(-.55, .55, 1.1, 2.4, -.5, .05, 0x4B3FA8),
      _b(-.45, .45, 1.2, 1.95, .05, .08, 0x6CFFB5, glow: true),
      _b(-.55, .55, 2.0, 2.4, .05, .25, 0xFFC857, glow: true),
      _b(-.5, .5, 1.1, 1.16, .05, .42, 0x23262E),
      _m(-.2, .25, .08, .08, 1.16, .2, 0xFF5C84),
      _m(.2, .25, .14, .14, 1.16, .05, 0xFF5C84),
    ],
    radius: .7,
    height: 2.4,
  ),
  'dancepad': Furniture(
    [
      _b(-1.1, 1.1, 0, .18, -.8, .9, 0x23262E),
      for (final (x, z, c) in const [
        (-.7, .05, 0xFF5C84),
        (0.0, .55, 0x6CCBFF),
        (0.0, -.45, 0xFFC857),
        (.7, .05, 0x5CE8A0),
      ])
        _m(x, z, .55, .42, .18, .03, c, glow: true),
      _b(-1.1, 1.1, 1.3, 2.9, -1.1, -.8, 0x3A2F6B),
      _b(-.9, .9, 1.45, 2.75, -.8, -.77, 0xFF8FC8, glow: true),
      _b(-1.1, -.9, 0, 1.3, -1.1, -.8, 0x3A2F6B),
      _b(.9, 1.1, 0, 1.3, -1.1, -.8, 0x3A2F6B),
    ],
    radius: 1.1,
    height: 2.9,
  ),
  'foodstall': Furniture(
    [
      _b(-1.7, 1.7, 0, 1.15, -.5, .5, 0xF2A03D),
      _b(-1.75, 1.75, 1.15, 1.25, -.55, .6, 0xF6EFE4),
      _b(-1.7, 1.7, 2.9, 3.6, -.5, .3, 0xC0392B),
      _b(-1.7, -1.55, 1.25, 2.9, -.5, -.35, 0xF6EFE4),
      _b(1.55, 1.7, 1.25, 2.9, -.5, -.35, 0xF6EFE4),
      _m(-.9, 0, .5, .4, 1.25, .25, 0xF6D743),
      _m(0, 0, .5, .4, 1.25, .3, 0x8A4A2B),
      _m(.9, 0, .4, .4, 1.25, .5, 0xE5533D),
    ],
    signs: [const Sign('SNACKS', 0, 3.05, .32, .4, Color(0xFFFFFFFF))],
    radius: 1.7,
    height: 3.6,
  ),
  'roundtable': Furniture(
    [
      _m(0, 0, .8, .8, 0, .06, _dark),
      _m(0, 0, .14, .14, .06, .86, _dark),
      _m(0, 0, 1.5, 1.1, .92, .1, 0xF6EFE4),
      _m(0, 0, 1.1, 1.5, .92, .1, 0xF6EFE4),
      _m(-.12, -.6, .13, .13, 1.02, .2, 0xE5533D),
      _m(.12, -.6, .13, .13, 1.02, .14, 0xFFFFFF),
    ],
    radius: .8,
    height: 1.3,
  ),
  'photobooth': Furniture(
    [
      _b(-1.5, 1.5, 0, 3.1, -1.1, -.9, 0xFF6FA8),
      _b(-1.5, -1.3, 0, 3.1, -.9, .9, 0xFF6FA8),
      _b(.2, 1.5, 0, 3.1, -.9, .9, 0xFF8FC8),
      _b(-1.5, 1.5, 3.1, 3.75, -1.1, .95, 0xFFFFFF),
      _b(-1.3, -.7, .7, 3.1, .78, .88, 0x8E4AC0),
      _b(-1.3, .2, 0, .1, -.9, .9, 0x3A2F4B),
      _m(-.55, -.4, 1.1, .5, .1, .62, 0x5B3F8C),
      _b(.4, 1.3, 1.1, 2.7, .9, .95, 0xFFF3B0, glow: true),
      for (final (i, y) in const [1.2, 1.58, 1.96, 2.34].indexed)
        _b(
          .55,
          1.15,
          y,
          y + .3,
          .95,
          .97,
          [0x6CCBFF, 0xFFC857, 0x5CE8C0, 0xB69CFF][i],
        ),
    ],
    signs: [const Sign('PHOTO', 0, 3.25, .97, .36, Color(0xFFFF4F8B))],
    radius: 1.5,
    height: 3.75,
  ),
  'jewels': Furniture(
    [
      _b(-1.1, 1.1, 0, .9, -.45, .45, 0x3B2A50),
      _b(-1.1, 1.1, .9, 1.3, -.45, .45, 0xD5EEF7, glow: true),
      for (final (i, c) in const [0xE8C45A, 0xFF5C84, 0x6CCBFF].indexed)
        _m(-.65 + i * .65, .1, .24, .24, 1.3, .16, c, glow: true),
    ],
    radius: 1.1,
    height: 1.5,
  ),
  'plushwall': Furniture(
    [
      _b(-1.6, 1.6, 0, 2.7, -.35, -.25, 0x8ED6BE),
      for (final (r, y) in const [.1, .95, 1.8].indexed) ...[
        _b(-1.6, 1.6, y - .08, y, -.25, .35, 0xFFFFFF),
        for (var i = 0; i < 5; i++) ...[
          _m(
            -1.24 + i * .62,
            .05,
            .38,
            .34,
            y,
            .4,
            [0xB77B4C, 0xFF9DBF, 0xFFE27A, 0x9ED2F0, 0xFFFFFF][(i + r) % 5],
          ),
          _m(
            -1.24 + i * .62,
            .08,
            .3,
            .3,
            y + .4,
            .26,
            [0xB77B4C, 0xFF9DBF, 0xFFE27A, 0x9ED2F0, 0xFFFFFF][(i + r) % 5],
          ),
        ],
      ],
    ],
    radius: 1.6,
    height: 2.7,
  ),
  'catalog': Furniture(
    [
      _b(-1.3, 1.3, 0, 1.05, -.4, .4, 0xD9A86A),
      _b(-1.35, 1.35, 1.05, 1.14, -.45, .45, 0xFFFFFF),
      _m(-.6, .05, .6, .44, 1.14, .06, 0x6CCBFF),
      _m(.7, -.05, .5, .3, 1.14, .4, 0x23262E),
    ],
    signs: [const Sign('SOFAS', 0, .4, .42, .4, Color(0xFFFFFFFF))],
    radius: 1.3,
    height: 1.6,
  ),
  // --- cinema ---------------------------------------------------------------
  'cinescreen': Furniture(
    [
      _b(-11, 11, 0, 9.5, -.4, -.1, 0x1E1520),
      _b(-7.6, 7.6, 1.3, 7.9, -.1, .02, 0x0B0A0E),
      _b(-7.3, 7.3, 1.6, 7.6, .02, .05, 0xDDE9F7, glow: true),
      for (final s in [-1.0, 1.0])
        for (var i = 0; i < 6; i++)
          _m(
            s * (8.0 + i * .5),
            .16,
            .5,
            i.isEven ? .5 : .36,
            0,
            9.2,
            i.isEven ? 0xA32236 : 0x84192B,
          ),
      _b(-11, 11, 0, .5, .1, 1.3, 0x3A2028),
    ],
    radius: 8,
    height: 9.5,
  ),
  'ticketbooth': Furniture(
    [
      _b(-1.8, 1.8, 0, 1.2, -.7, .7, 0xB3263A),
      _b(-1.9, 1.9, 1.2, 1.32, -.8, .8, 0xE8C45A),
      _b(-1.8, 1.8, 2.9, 3.7, -.7, .7, 0xB3263A),
      _b(-1.8, -1.65, 1.32, 2.9, -.7, .7, 0xE8C45A),
      _b(1.65, 1.8, 1.32, 2.9, -.7, .7, 0xE8C45A),
      for (var i = 0; i < 9; i++)
        _m(-1.6 + i * .4, .74, .14, .08, 2.92, .14, 0xFFF3B0, glow: true),
      _m(.9, .2, .5, .3, 1.32, .35, 0x23262E),
    ],
    signs: [const Sign('TICKETS', 0, 3.2, .73, .36, Color(0xFFFFF3B0))],
    radius: 1.8,
    height: 3.7,
  ),
  'popcorn': Furniture(
    [
      _b(-1.6, 1.6, 0, 1.15, -.5, .5, 0x23262E),
      _b(-1.65, 1.65, 1.15, 1.25, -.55, .55, 0xE8C45A),
      _b(-1.2, -.2, 1.25, 2.5, -.4, .3, 0xFFF1C2, glow: true),
      _b(-1.25, -.15, 2.5, 2.75, -.45, .35, 0xE5383B),
      for (final x in [.2, .6, 1.0, 1.35]) ...[
        _m(x, .1, .24, .24, 1.25, .4, 0xE5383B),
        _m(x, .1, .3, .3, 1.65, .16, 0xFFE9A8),
      ],
      _b(-1.6, 1.6, 2.95, 3.5, -.5, -.3, 0xE5383B),
    ],
    signs: [const Sign('POPCORN', 0, 3.05, -.28, .34, Color(0xFFFFF3B0))],
    radius: 1.6,
    height: 3.5,
  ),
  'cineseat': Furniture(
    [
      _b(-.48, .48, 0, .5, -.4, .4, 0x5E1624),
      _b(-.42, .42, .5, .74, -.35, .45, 0xB3263A),
      _b(-.45, .45, .5, 1.75, -.5, -.3, 0x9C2032),
      _b(-.56, -.44, .5, 1.0, -.4, .4, 0x23262E),
      _b(.44, .56, .5, 1.0, -.4, .4, 0x23262E),
    ],
    radius: .5,
    height: 1.75,
  ),
  'curtainl': Furniture(
    [
      for (var i = 0; i < 5; i++)
        _b(
          -.9 + i * .36,
          -.54 + i * .36,
          0,
          5.4,
          0,
          i.isEven ? .3 : .2,
          i.isEven ? 0xB3263A : 0x8E1C2D,
        ),
    ],
    radius: .9,
    height: 5.4,
  ),
  'posterstar': _poster(0x1C2559, 0xFFE27A, 0xFF8FC8, 'STAR'),
  'postersea': _poster(0x1F7A8C, 0xF3E3C3, 0xFF8F5A, 'SEA'),
  'posterrobot': _poster(0x6B2F6B, 0xB9C2CC, 0xFF5C84, 'BOLT'),
  'rope': Furniture(
    [
      for (final x in [-1.0, 1.0]) ...[
        _m(x, 0, .3, .3, 0, .06, 0xE8C45A),
        _m(x, 0, .1, .1, .06, 1.1, 0xE8C45A),
      ],
      _b(-.95, .95, .85, .95, -.05, .05, 0xB3263A),
    ],
    radius: 1,
    height: 1.2,
  ),
  // --- Hiromitsu ------------------------------------------------------------
  'sushibar': Furniture(
    [
      _b(-4.0, 4.0, 0, 1.05, -.5, .4, 0x6B4129),
      _b(-4.1, 4.1, 1.05, 1.17, -.5, .7, 0xD9AE7A),
      _b(-3.8, 3.8, 1.17, 1.6, -.4, 0.0, 0xCDEBF3),
      for (var i = 0; i < 11; i++) ...[
        _m(-3.5 + i * .7, .3, .42, .26, 1.17, .05, 0x23262E),
        _m(-3.6 + i * .7, .3, .14, .2, 1.22, .1, 0xFFFFFF),
        _m(
          -3.6 + i * .7,
          .3,
          .14,
          .2,
          1.32,
          .05,
          [0xFF8F5A, 0xE5533D, 0xFFE0C2, 0xF6D743][i % 4],
        ),
        _m(-3.4 + i * .7, .3, .14, .2, 1.22, .12, 0x24382B),
      ],
    ],
    radius: 4,
    height: 1.6,
  ),
  'noren': Furniture(
    [
      _b(-1.8, 1.8, 2.95, 3.05, 0, .12, _woodDark),
      for (var i = 0; i < 4; i++)
        _b(-1.7 + i * .86, -.9 + i * .86, 1.95, 2.95, .03, .08, 0x26407A),
      for (var i = 0; i < 4; i++)
        _b(-1.48 + i * .86, -1.12 + i * .86, 2.25, 2.62, .08, .1, _white),
    ],
    wall: true,
    radius: 1.7,
    height: 3,
  ),
  'lantern': Furniture(
    [
      _m(0, 0, .5, .5, 2.55, .08, _dark),
      _m(0, 0, .7, .7, 1.85, .7, 0xE5432F, glow: true),
      _m(0, 0, .5, .5, 1.77, .08, _dark),
      _m(0, 0, .05, .05, 2.63, .7, _dark),
      _m(0, .36, .3, .02, 2.05, .3, 0xFFF3B0, glow: true),
    ],
    radius: .05,
    height: 3.3,
  ),
  'chabudai': Furniture(
    [
      // High enough for the legs of whoever sits on the floor.
      _b(-1.2, 1.2, .84, .95, -.8, .8, 0x7A4326),
      _b(-1.1, 1.1, .76, .84, -.72, .72, 0x5E321B),
      ..._legs(1.1, .7, .84, 0x5E321B, .09),
      // Tea at the back: the middle is for what is ordered.
      _m(0, -.6, .24, .22, .95, .22, 0x4F7F6B),
      _m(0, -.6, .08, .08, 1.17, .05, 0x3A5E50),
      for (final x in [-.42, .42]) _m(x, -.58, .15, .15, .95, .12, 0xE8E2D8),
    ],
    radius: 1.2,
    height: 1.23,
  ),
  'zabuton': Furniture(
    [
      _m(0, 0, .95, .95, 0, .16, 0xB5485A),
      _m(0, 0, .2, .2, .16, .02, 0xE8C45A),
    ],
    radius: .3,
    height: .18,
  ),
  'shoji': Furniture(
    [
      _b(-1.5, 1.5, 0, .14, -.05, .05, _woodDark),
      _b(-1.5, 1.5, 2.8, 2.95, -.05, .05, _woodDark),
      for (final x in [-1.45, 0.0, 1.45])
        _m(x, 0, .1, .1, .14, 2.66, _woodDark),
      for (final x in [-.725, .725]) ...[
        _m(x, 0, 1.35, .04, .14, 2.66, 0xFFF8E6, glow: true),
        _m(x, 0, .05, .08, .14, 2.66, _woodDark),
        for (final y in [.9, 1.8]) _m(x, 0, 1.35, .07, y, .05, _woodDark),
      ],
    ],
    radius: 1.5,
    height: 2.95,
  ),
  'bamboo': Furniture(
    [
      _b(-1.1, 1.1, 0, .5, -.35, .35, 0x3A3F4A),
      for (final (i, x) in const [-.8, -.4, .0, .4, .8].indexed) ...[
        _m(x, i.isEven ? .1 : -.1, .14, .14, .5, 2.3 + (i % 3) * .3, 0x7FB35A),
        _m(
          x + .15,
          i.isEven ? .1 : -.1,
          .4,
          .22,
          1.9 + (i % 3) * .3,
          .1,
          0x5C9A45,
        ),
        _m(
          x - .15,
          i.isEven ? .1 : -.1,
          .4,
          .22,
          2.5 + (i % 2) * .3,
          .1,
          0x8CC56A,
        ),
      ],
    ],
    radius: 1.1,
    height: 3.2,
  ),
  'koipond': Furniture(
    [
      _b(-2.2, 2.2, 0, .3, -1.5, -1.2, 0x8E9096),
      _b(-2.2, 2.2, 0, .3, 1.2, 1.5, 0x9B9DA3),
      _b(-2.2, -1.9, 0, .3, -1.2, 1.2, 0x8E9096),
      _b(1.9, 2.2, 0, .3, -1.2, 1.2, 0x9B9DA3),
      _b(-1.9, 1.9, 0, .16, -1.2, 1.2, 0x3F9FC0, glow: true),
      _m(-1.1, .4, .55, .2, .16, .05, 0xFF7A3A),
      _m(.4, -.5, .55, .2, .16, .05, 0xFFFFFF),
      _m(1.1, .5, .5, .2, .16, .05, 0xE5383B),
      _m(-.4, -.8, .5, .5, .16, .04, 0x5FAF6B),
      _m(.9, -.1, .4, .4, .16, .04, 0x5FAF6B),
    ],
    radius: 2.2,
    height: .3,
  ),
  'stonelamp': Furniture(
    [
      _m(0, 0, .8, .8, 0, .25, 0x8E9096),
      _m(0, 0, .35, .35, .25, .9, 0x9B9DA3),
      _m(0, 0, .75, .75, 1.15, .12, 0x8E9096),
      _m(0, 0, .5, .5, 1.27, .45, 0xFFDD8A, glow: true),
      _m(0, 0, 1.0, 1.0, 1.72, .22, 0x8E9096),
      _m(0, 0, .35, .35, 1.94, .2, 0x9B9DA3),
    ],
    radius: .5,
    height: 2.2,
  ),
  'tokonoma': Furniture(
    [
      _b(-1.4, 1.4, 0, .3, -.4, .4, 0x7A4326),
      _b(-1.4, 1.4, .3, 3.1, -.42, -.36, 0xDCCFA8),
      _b(-.45, .45, .9, 2.8, -.36, -.32, _white),
      _b(-.2, .2, 1.7, 2.1, -.32, -.3, 0xD23B3B),
      _b(-.06, .1, 1.1, 1.6, -.32, -.3, 0x23262E),
      _m(.95, 0, .3, .3, .3, .45, 0x4B6FA8),
      _m(.95, 0, .5, .3, .75, .5, 0xFFB3CE),
    ],
    radius: 1.4,
    height: 3.1,
  ),
  // --- cafe -----------------------------------------------------------------
  'cafebar': Furniture(
    [
      _b(-2.4, 2.4, 0, 1.1, -.5, .5, 0x5E8C7D),
      _b(-2.5, 2.5, 1.1, 1.22, -.55, .6, _wood),
      _b(-2.1, -1.1, 1.22, 2.0, -.35, .2, _steel),
      _m(-1.6, .24, .6, .06, 1.35, .3, _dark),
      _b(-.4, 2.0, 1.22, 1.95, -.3, .4, 0xDFF3F9),
      for (var i = 0; i < 4; i++)
        _m(
          -.05 + i * .56,
          .05,
          .34,
          .3,
          1.95,
          .2,
          [0xFFB3CE, 0x8A4A2B, 0xFFE27A, 0xC7E8B0][i],
        ),
    ],
    radius: 2.4,
    height: 2.2,
  ),
  'menuboard': Furniture(
    [
      _b(-1.4, 1.4, 1.3, 3.1, 0, .1, _woodDark),
      _b(-1.28, 1.28, 1.42, 2.98, .1, .12, 0x24302C),
      for (final y in [1.6, 1.85, 2.1]) ...[
        _b(-1.05, .3, y, y + .06, .12, .13, _white, glow: true),
        _b(.7, 1.0, y, y + .06, .12, .13, 0xFFC857, glow: true),
      ],
    ],
    signs: [const Sign('MENU', 0, 2.45, .14, .34, Color(0xFFFFF3B0))],
    wall: true,
    radius: 1.4,
    height: 3.1,
  ),
  'boothseat': Furniture(
    [
      _b(-1.3, 1.3, .15, .55, -.5, .5, 0x9C4A3C),
      _b(-1.3, 1.3, .55, 1.7, -.6, -.35, 0x8A3F33),
      _b(-1.25, 1.25, .55, .74, -.35, .5, 0xC46A58),
    ],
    radius: 1.3,
    height: 1.7,
  ),
  // --- outdoors -------------------------------------------------------------
  'oak': _tree(0x4C9B57, 0x6CBB6C, 1.15),
  'cherry': _tree(0xF2A6C4, 0xFFC9DC, 1.05),
  'pine': Furniture(
    [
      _m(0, 0, .3, .3, 0, .8, 0x6B4129),
      _m(0, 0, 1.9, 1.9, .8, .8, 0x2F7A55),
      _m(0, 0, 1.4, 1.4, 1.6, .8, 0x378A60),
      _m(0, 0, .95, .95, 2.4, .8, 0x429B6D),
      _m(0, 0, .45, .45, 3.2, .7, 0x4FB07D),
    ],
    radius: .5,
    height: 3.9,
  ),
  'palm': Furniture(
    [
      for (var i = 0; i < 6; i++)
        _m(
          .06 * i * (i / 6),
          0,
          .34 - i * .02,
          .34 - i * .02,
          i * .75,
          .75,
          i.isEven ? 0xB58A5A : 0xA67B4D,
        ),
      for (final (dx, dz) in const [
        (1.0, 0.0),
        (-1.0, 0.0),
        (0.0, 1.0),
        (0.0, -1.0),
      ]) ...[
        _m(
          .3 + dx * .7,
          dz * .7,
          dx != 0 ? 1.3 : .4,
          dz != 0 ? 1.3 : .4,
          4.5,
          .12,
          0x4FAE5F,
        ),
        _m(
          .3 + dx * 1.55,
          dz * 1.55,
          dx != 0 ? .7 : .34,
          dz != 0 ? .7 : .34,
          4.25,
          .12,
          0x3E9450,
        ),
      ],
      _m(.3, 0, .6, .6, 4.45, .25, 0x3E9450),
    ],
    radius: .4,
    height: 4.8,
  ),
  'bush': Furniture(
    [
      _m(0, 0, 1.3, .9, 0, .7, 0x4FA36B),
      _m(.1, 0, .8, .65, .7, .3, 0x66B97E),
      _m(-.35, .46, .12, .04, .35, .12, 0xFF8FC8),
      _m(.3, .46, .12, .04, .5, .12, 0xFFFFFF),
    ],
    radius: .6,
    height: 1,
  ),
  'hedge': Furniture(
    [
      _b(-2.0, 2.0, 0, 1.0, -.35, .35, 0x458E5B),
      _b(-1.9, 1.9, 1.0, 1.12, -.25, .25, 0x5CAB72),
    ],
    radius: 2,
    height: 1.1,
  ),
  'lamppost': Furniture(
    [
      _m(0, 0, .4, .4, 0, .2, _dark),
      _m(0, 0, .12, .12, .2, 3.3, _dark),
      _m(0, 0, .5, .5, 3.5, .5, 0xFFE9B0, glow: true),
      _m(0, 0, .6, .6, 4.0, .1, _dark),
    ],
    radius: .3,
    height: 4.1,
  ),
  'parkbench': Furniture(
    [
      _b(-1.32, 1.32, .6, .72, -.35, .35, 0xB9793F),
      _b(-1.32, 1.32, .9, 1.45, -.45, -.36, 0xB9793F),
      for (final x in [-1.1, 1.1]) ...[
        _m(x, 0, .1, .6, 0, .6, _dark),
        _m(x, -.4, .1, .06, .6, .3, _dark),
      ],
    ],
    radius: 1.3,
    height: 1.45,
  ),
  'pond': Furniture(
    [
      _b(-3.4, 3.4, 0, .05, -1.9, 1.9, 0xCBB98F),
      _b(-3.1, 3.1, .05, .07, -1.6, 1.6, 0x58B7DC),
      _b(-2.2, -.6, .07, .08, -.8, -.5, 0x8AD3EC),
      _b(.4, 2.1, .07, .08, .3, .6, 0x8AD3EC),
      _m(1.6, -.8, .7, .7, .07, .04, 0x5FAF6B),
      _m(-1.8, .9, .6, .6, .07, .04, 0x5FAF6B),
    ],
    radius: 3.2,
    height: .1,
  ),
  // Its seats move, see `Swings`.
  'swings': Furniture(_swingFrame, radius: 2.6, height: 3.5),
  'swingset': Furniture(
    [
      ..._swingFrame,
      for (final x in [-1.18, 1.18]) ...[
        _m(x, 0, 1.56, .42, .7, .08, 0x4B8FD8),
        _m(x - .72, 0, .04, .04, .78, 2.64, _steel),
        _m(x + .72, 0, .04, .04, .78, 2.64, _steel),
      ],
    ],
    radius: 2.45,
    height: 3.5,
  ),
  'slide': Furniture(
    [
      for (var i = 0; i < 5; i++)
        _b(
          -.5,
          .5,
          .36 * (4 - i),
          .36 * (5 - i),
          -.2 + i * .55,
          .35 + i * .55,
          0xFFC857,
        ),
      _b(-.6, .6, 0, 1.8, -.75, -.2, 0x4B8FD8),
      _b(-.6, -.5, 1.8, 2.5, -.75, -.2, 0xE0605A),
      _b(.5, .6, 1.8, 2.5, -.75, -.2, 0xE0605A),
    ],
    radius: 1.2,
    height: 2.5,
  ),
  'icecart': Furniture(
    [
      _b(-.95, .95, .4, 1.3, -.5, .5, 0xFFB3CE),
      _b(-1.0, 1.0, 1.3, 1.4, -.55, .55, 0xFFFFFF),
      _m(-.6, .55, .5, .1, 0, .5, _dark),
      _m(.6, .55, .5, .1, 0, .5, _dark),
      _m(0, 0, .08, .08, 1.4, 1.4, _steel),
      for (var i = 0; i < 4; i++)
        _b(
          -1.2 + i * .6,
          -.6 + i * .6,
          2.8,
          2.95,
          -.8,
          .8,
          i.isEven ? 0xFF6B8B : 0xFFFFFF,
        ),
      _m(-.5, .52, .3, .06, .7, .35, 0x8FE3C4),
      _m(0, .52, .3, .06, .7, .35, 0x8A4A2B),
      _m(.5, .52, .3, .06, .7, .35, 0xFFE27A),
    ],
    radius: 1,
    height: 3,
  ),
  'signpost': Furniture(
    [
      _m(0, 0, .16, .16, 0, 3.3, _woodDark),
      _b(-.1, 1.7, 2.5, 3.0, .08, .18, 0xD9A86A),
      _b(-1.7, .1, 1.8, 2.3, .08, .18, 0xD9A86A),
    ],
    signs: [
      const Sign('BEACH', .85, 2.63, .2, .24, Color(0xFF4A2E1B)),
      const Sign('FAIR', -.85, 1.93, .2, .24, Color(0xFF4A2E1B)),
    ],
    radius: .3,
    height: 3.3,
  ),
  'fhome': _front(
    w: 10,
    h: 7.2,
    wall: 0xF2D9C2,
    trim: 0xFFFFFF,
    roof: 0xB5485A,
    sign: 'OUR HOME',
    board: 0xB5485A,
    signSize: .5,
  ),
  'fcafe': _front(
    w: 9,
    h: 6.4,
    wall: 0xE9C98F,
    trim: 0x5E8C7D,
    roof: 0x4C7467,
    sign: 'SUNNY CAFE',
    board: 0x4C7467,
    signSize: .46,
    awning: 0x5E8C7D,
  ),
  'fhiro': Furniture(
    [
      _b(-5, 5, 0, 4.6, -3, 0, 0x4A3226),
      _b(-5.9, 5.9, 4.6, 4.95, -3.6, 1.1, 0x2B2F3A),
      _b(-5.2, 5.2, 4.95, 5.35, -3.2, .5, 0x353A47),
      _b(-4.4, 4.4, 5.35, 6.6, -2.8, -.4, 0x5B3E2E),
      _b(-5.1, 5.1, 6.6, 6.95, -3.4, .4, 0x2B2F3A),
      _b(-4.3, 4.3, 6.95, 7.3, -3.0, -.1, 0x353A47),
      _b(-1.3, 1.3, 0, 3.0, 0, .1, 0x7A4326),
      _b(-1.1, 1.1, 0, 2.85, .1, .14, 0xFFF0C8, glow: true),
      for (var i = 0; i < 4; i++)
        _b(-1.15 + i * .59, -.6 + i * .59, 2.0, 2.95, .2, .24, 0xB3263A),
      for (final s in [-1.0, 1.0]) ...[
        _m(s * 3.1, .05, 2.6, .1, .8, 2.0, 0x7A4326),
        _m(s * 3.1, .12, 2.4, .04, .9, 1.8, 0xFFF0C8, glow: true),
        _m(s * 3.1, .16, .08, .04, .9, 1.8, 0x7A4326),
        _m(s * 3.1, .16, 2.4, .05, 1.75, .08, 0x7A4326),
        _m(s * 1.75, .55, .55, .55, 2.6, .8, 0xE5432F, glow: true),
      ],
      _b(-3.7, 3.7, 3.35, 4.35, .02, .25, 0x1E1A18),
      _b(-1.5, 1.5, 0, .08, .14, .9, 0x8E9096),
    ],
    signs: [const Sign('HIROMITSU', 0, 3.55, .27, .58, Color(0xFFFFD98A))],
    radius: 5,
    height: 7.3,
  ),
  'fmall': Furniture(
    [
      _b(-10, 10, 0, 9.5, -3, 0, 0xE6E9EE),
      _b(-10.2, 10.2, 9.5, 9.9, -3.1, .3, 0x4B5BD0),
      _b(-3.2, 3.2, 0, 11.2, -3, .5, 0x4B5BD0),
      _b(-3.4, 3.4, 11.2, 11.5, -3.1, .7, 0xFFC857),
      _b(-1.7, 1.7, 0, 3.1, .5, .62, 0xFFFFFF),
      _b(-1.5, 1.5, 0, 2.95, .62, .66, 0xBDEBFA, glow: true),
      _b(-.04, .04, 0, 2.95, .66, .7, 0xFFFFFF),
      _b(-2.2, 2.2, 0, .08, .62, 1.3, 0xCFC8BC),
      _b(-2.4, 2.4, 4.2, 5.9, .5, .64, 0xBDEBFA, glow: true),
      for (final s in [-1.0, 1.0])
        for (final y in [.6, 3.6, 6.6]) ...[
          _m(s * 6.6, .05, 6.0, .1, y, 2.2, 0xFFFFFF),
          _m(s * 6.6, .12, 5.7, .04, y + .15, 1.9, 0xA9DDF5, glow: true),
          for (final k in [-1.0, 1.0])
            _m(s * 6.6 + k * .95, .16, .1, .04, y + .15, 1.9, 0xFFFFFF),
        ],
    ],
    signs: [
      const Sign('HUSS', 0, 8.6, .52, 1.3, Color(0xFFFFFFFF)),
      const Sign('MALL', 0, 6.6, .52, 1.3, Color(0xFFFFC857)),
    ],
    radius: 10,
    height: 11.5,
  ),
  'fhouse1': _front(
    w: 7,
    h: 6.4,
    wall: 0x9CC3D5,
    trim: 0xFFFFFF,
    roof: 0x4F6F86,
  ),
  'fhouse2': _front(
    w: 7,
    h: 9,
    wall: 0xD98C78,
    trim: 0xF6EFE4,
    roof: 0x7A3F33,
    floors: 3,
  ),
  'arch': Furniture(
    [
      _b(-2.6, -1.9, 0, 4.2, -.3, .3, 0xFF5C84),
      _b(1.9, 2.6, 0, 4.2, -.3, .3, 0xFF5C84),
      _b(-3.0, 3.0, 4.2, 5.4, -.35, .35, 0x3A2F6B),
      for (var i = 0; i < 8; i++)
        _m(-2.6 + i * .743, .4, .18, .08, 5.1, .18, 0xFFE27A, glow: true),
    ],
    signs: [const Sign('FAIR', 0, 4.35, .37, .62, Color(0xFFFFE27A))],
    radius: 2.8,
    height: 5.4,
  ),
  'car1': _car(0xFF6B6B, 0x8E3A3A),
  'car2': _car(0x4FB3A5, 0x2E6F66),
  'car3': _car(0xFFC857, 0x9A7426),
  // --- beach ----------------------------------------------------------------
  'umbrella': Furniture(
    [
      _m(0, 0, .1, .1, 0, 2.9, _white),
      for (var i = 0; i < 4; i++)
        _b(
          -1.4 + i * .7,
          -.7 + i * .7,
          2.7,
          2.85,
          -1.4,
          1.4,
          i.isEven ? 0xFF6B8B : _white,
        ),
      _m(0, 0, 1.7, 1.7, 2.85, .2, 0xFF6B8B),
    ],
    radius: .3,
    height: 3,
  ),
  'sandcastle': Furniture(
    [
      _m(0, 0, 1.7, 1.7, 0, .5, 0xE3C388),
      for (final x in [-.65, .65])
        for (final z in [-.65, .65]) _m(x, z, .4, .4, .5, .45, 0xD9B677),
      _m(0, 0, .7, .7, .5, .8, 0xE3C388),
      _m(0, 0, .05, .05, 1.3, .5, _woodDark),
      _b(.03, .4, 1.55, 1.8, -.02, .02, 0xFF5C84),
    ],
    radius: .9,
    height: 1.8,
  ),
  'bonfire': Furniture(
    [
      for (final (x, z) in const [
        (-.6, 0.0),
        (.6, 0.0),
        (0.0, -.6),
        (0.0, .6),
        (-.45, -.45),
        (.45, .45),
        (.45, -.45),
        (-.45, .45),
      ])
        _m(x, z, .34, .34, 0, .24, 0x8E9096),
      _m(0, 0, .75, .2, 0, .2, 0x6B4129),
      _m(0, 0, .2, .75, .2, .16, 0x7A4F32),
      _m(0, 0, .45, .45, .36, .5, 0xFF8A2B, glow: true),
      _m(0, 0, .25, .25, .86, .4, 0xFFE066, glow: true),
    ],
    radius: .7,
    height: 1.3,
  ),
  'log': Furniture(
    [
      _b(-1.32, 1.32, .1, .6, -.28, .28, 0x8A5A36),
      _b(-1.36, -1.32, .16, .54, -.22, .22, 0xD9AE7A),
      _b(1.32, 1.36, .16, .54, -.22, .22, 0xD9AE7A),
    ],
    radius: 1.3,
    height: .6,
  ),
  'boat': Furniture(
    [
      _b(-1.8, 1.8, .2, .8, -.7, -.55, 0xE0605A),
      _b(-1.8, 1.8, .2, .8, .55, .7, 0xE0605A),
      _b(-1.95, -1.8, .2, .9, -.7, .7, 0xF6EFE4),
      _b(1.8, 1.95, .2, .9, -.7, .7, 0xF6EFE4),
      _b(-1.8, 1.8, .1, .25, -.55, .55, _wood),
      _b(-.2, .2, .55, .65, -.55, .55, _wood),
      _b(-1.4, -.95, .5, .6, -.55, .55, _wood),
      _m(.2, 0, .1, .1, .65, 3.0, _woodDark),
      _b(.3, 1.6, 1.2, 3.3, -.03, .03, _white),
    ],
    radius: 1.9,
    height: 3.6,
  ),
  'beachhut1': _hut(0xFF8FA8, 0xE0607F),
  'beachhut2': _hut(0x7CC8E8, 0x3F8FBF),
  'beachhut3': _hut(0xFFD27A, 0xE09A3C),
  'guardtower': Furniture(
    [
      for (final x in [-1.0, 1.0])
        for (final z in [-.8, .8]) _m(x, z, .2, .2, 0, 2.0, _wood),
      _b(-1.4, 1.4, 2.0, 2.2, -1.2, 1.4, 0xC29468),
      _b(-1.1, 1.1, 2.2, 4.1, -1.0, .5, 0xF4F1EA),
      _b(-1.12, 1.12, 2.2, 2.7, -1.02, .52, 0xE5484D),
      _b(-.7, .7, 2.9, 3.8, .5, .54, 0x8FD0F5, glow: true),
      _b(-1.5, 1.5, 4.1, 4.35, -1.4, 1.1, 0xE5484D),
      _b(-1.4, 1.4, 2.9, 3.0, 1.32, 1.4, _white),
      for (final x in [-1.35, 0.0, 1.35])
        _m(x, 1.36, .08, .08, 2.2, .75, _white),
      for (var i = 0; i < 6; i++)
        _m(0, 1.5 + (5 - i) * .16, .9, .16, .2 + i * .32, .1, _wood),
      _m(1.3, -1.1, .08, .08, 4.3, 1.5, _white),
      _b(1.34, 2.2, 5.1, 5.7, -1.12, -1.08, 0xFFC857),
    ],
    radius: 1.6,
    height: 5.8,
  ),
  'volleynet': Furniture(
    [
      for (final s in [-1.0, 1.0]) _m(s * 3.2, 0, .16, .16, 0, 2.7, _wood),
      for (final y in [1.5, 1.9, 2.3])
        _b(-3.2, 3.2, y, y + .05, -.02, .02, _white),
      for (var i = 1; i < 12; i++)
        _m(-3.2 + i * .533, 0, .04, .03, 1.5, .85, _white),
      _b(-3.2, 3.2, 2.35, 2.5, -.03, .03, 0xFFC857),
    ],
    radius: 3.2,
    height: 2.7,
  ),
  'beachball': Furniture(
    [
      _m(0, 0, .5, .34, .08, .34, 0xFF6B8B),
      _m(0, 0, .34, .5, .08, .34, 0xFFFFFF),
      _m(0, 0, .34, .34, 0, .5, 0x6CCBFF),
    ],
    radius: .3,
    height: .5,
  ),
  'beachtowels': Furniture(
    [
      _b(-1.3, -.2, 0, .04, -1, 1, 0xFF8FC8),
      _b(-1.3, -.2, .04, .05, -.2, .2, 0xFFFFFF),
      _b(.2, 1.3, 0, .04, -1, 1, 0x6CCBFF),
      _b(.2, 1.3, .04, .05, -.2, .2, 0xFFFFFF),
      _b(-1.1, -.4, .04, .2, -.95, -.6, 0xFFE3F0),
      _b(.4, 1.1, .04, .2, -.95, -.6, 0xE3F4FF),
    ],
    radius: 1.3,
    height: .2,
  ),
  'shells': Furniture(
    [
      _m(-.3, 0, .22, .18, 0, .1, 0xFFE3D3),
      _m(.25, .3, .16, .16, 0, .08, 0xF6C9D6),
      _m(.3, -.3, .4, .1, 0, .06, 0xFF9B6B),
      _m(.3, -.3, .1, .4, 0, .06, 0xFF9B6B),
    ],
    radius: .4,
    height: .1,
  ),
  'rowboat': Furniture(
    [
      _b(-1.7, 1.7, .1, .7, -.75, -.6, 0x3F8FBF),
      _b(-1.7, 1.7, .1, .7, .6, .75, 0x3F8FBF),
      _b(-1.9, -1.7, .1, .8, -.6, .6, 0xF6EFE4),
      _b(1.7, 2.1, .2, .85, -.45, .45, 0xF6EFE4),
      _b(-1.7, 1.7, 0, .14, -.6, .6, _wood),
      _b(-.9, -.5, .45, .55, -.6, .6, _woodDark),
      _b(.4, .8, .45, .55, -.6, .6, _woodDark),
      _b(-1.4, 1.2, .72, .8, .1, .2, _wood),
    ],
    radius: 1.9,
    height: .85,
  ),
  'searocks': Furniture(
    [
      _m(0, 0, 2.6, 2.0, 0, .9, 0x8A8F98),
      _m(-1.2, .5, 1.4, 1.3, 0, .6, 0x7B808A),
      _m(1.3, -.4, 1.3, 1.5, 0, .7, 0x959AA3),
      _m(.2, -.2, 1.4, 1.1, .9, .5, 0x9CA1AA),
    ],
    radius: 2,
    height: 1.4,
  ),
  'beachlight': Furniture(
    [
      _m(0, 0, 6.0, 5.0, 0, .5, 0x7B808A),
      _m(.4, -.2, 4.6, 4.0, .5, .5, 0x959AA3),
      for (var i = 0; i < 6; i++)
        _m(
          0,
          0,
          2.6 - i * .18,
          2.6 - i * .18,
          1 + i * 1.3,
          1.3,
          i.isEven ? 0xF4F1EA : 0xE5484D,
        ),
      _m(0, 0, 2.3, 2.3, 8.8, .2, 0x3A3F4A),
      _m(0, 0, 1.2, 1.2, 9.0, 1.2, 0xFFF3B0, glow: true),
      for (final x in [-.75, .75])
        for (final z in [-.75, .75]) _m(x, z, .12, .12, 9.0, 1.2, 0x3A3F4A),
      _m(0, 0, 1.9, 1.9, 10.2, .3, 0xE5484D),
      _m(0, 0, 1.1, 1.1, 10.5, .5, 0xE5484D),
    ],
    radius: 3,
    height: 11,
  ),
  'surfboard': Furniture(
    [
      _b(-.3, .3, 0, 2.4, -.05, .05, 0x5CC8E0),
      _b(-.2, .2, 2.4, 2.7, -.05, .05, 0x5CC8E0),
      _b(-.06, .06, .1, 2.6, .05, .07, 0xFFFFFF),
    ],
    radius: .3,
    height: 2.7,
  ),
  'fishrod': Furniture(
    [
      _b(-.5, .5, 0, .5, -.4, .4, 0x4B8FD8),
      _b(-.52, .52, .5, .62, -.42, .42, 0xF7F4EE),
      _b(.5, .58, .3, 1.9, -.9, -.82, _woodDark),
      _b(.5, .58, 1.82, 1.9, -2.2, -.9, _woodDark),
      _b(.53, .55, .1, 1.82, -2.2, -2.18, 0xFFFFFF),
    ],
    radius: .6,
    height: 1.9,
  ),
  // --- fair -----------------------------------------------------------------
  'wheelbase': Furniture(
    [
      for (final s in [-1.0, 1.0])
        for (var i = 0; i < 12; i++)
          _m(
            s * (5.2 - i * .42),
            -1.08,
            .6,
            .36,
            i * wheelHub / 12,
            wheelHub / 12,
            i.isEven ? 0x5B6BE0 : 0x6F7EEC,
          ),
      for (final y in [3.1, 6.2])
        _m(0, -1.08, (5.2 - y / wheelHub * 12 * .42) * 2, .2, y, .3, 0x4453C4),
      _m(0, -1.08, 1.7, .5, wheelHub - .85, 1.7, 0xFFC857),
      _m(0, -.8, 1.0, .06, wheelHub - .5, 1.0, 0xFFF3B0, glow: true),
      _b(-5.8, 5.8, 0, .2, -1.4, 1.5, 0x3A2F6B),
      for (var i = 0; i < 11; i++)
        _m(-5.5 + i * 1.1, 1.52, .22, .08, .05, .12, 0xFFE27A, glow: true),
    ],
    loose: true,
    radius: 5.8,
    height: 26,
  ),
  'balloonstall': Furniture(
    [
      _b(-1.8, 1.8, 0, 1.0, .1, .5, 0x3FA7D6),
      _b(-1.8, 1.8, 0, 3.0, -.7, -.6, 0x3A2F6B),
      for (var r = 0; r < 3; r++)
        for (var i = 0; i < 6; i++)
          _m(
            -1.4 + i * .56,
            -.52,
            .36,
            .14,
            1.2 + r * .55,
            .42,
            [0xFF5C84, 0xFFC857, 0x5CE8C0, 0x6CCBFF][(i + r) % 4],
          ),
      for (var i = 0; i < 6; i++)
        _b(
          -1.8 + i * .6,
          -1.2 + i * .6,
          3.0,
          3.2,
          -.75,
          .9,
          i.isEven ? 0x3FA7D6 : _white,
        ),
    ],
    radius: 1.8,
    height: 3.2,
  ),
  'candystall': Furniture(
    [
      _b(-1.4, 1.4, 0, 1.05, -.4, .5, 0xFF9DBF),
      _b(-1.4, -1.28, 1.05, 2.9, -.4, -.28, _white),
      _b(1.28, 1.4, 1.05, 2.9, -.4, -.28, _white),
      for (final (x, c) in const [
        (-.8, 0xFFB3D9),
        (0.0, 0xB3E0FF),
        (.8, 0xFFE0F0),
      ]) ...[
        _m(x, 0, .06, .06, 1.05, .6, _wood),
        _m(x, 0, .55, .5, 1.6, .55, c),
      ],
      for (var i = 0; i < 5; i++)
        _b(
          -1.5 + i * .6,
          -.9 + i * .6,
          2.9,
          3.1,
          -.6,
          .9,
          i.isEven ? 0xFF6FA8 : _white,
        ),
    ],
    radius: 1.4,
    height: 3.1,
  ),
  'flagline': Furniture(
    [
      _m(-3, 0, .12, .12, 0, 4.0, _white),
      _m(3, 0, .12, .12, 0, 4.0, _white),
      _b(-2.94, 2.94, 3.9, 3.94, -.02, .02, _white),
      for (var i = 0; i < 9; i++)
        _m(
          -2.6 + i * .65,
          0,
          .34,
          .04,
          3.5,
          .4,
          [0xFF5C84, 0xFFC857, 0x5CE8C0, 0x6CCBFF][i % 4],
        ),
    ],
    radius: .2,
    height: 4,
  ),
};

/// Which way letters are drawn: rows of a small block font.
const signFont = <String, List<String>>{
  'A': ['0110', '1001', '1111', '1001', '1001'],
  'B': ['1110', '1001', '1110', '1001', '1110'],
  'C': ['0111', '1000', '1000', '1000', '0111'],
  'D': ['1110', '1001', '1001', '1001', '1110'],
  'E': ['111', '100', '110', '100', '111'],
  'F': ['111', '100', '110', '100', '100'],
  'G': ['0111', '1000', '1011', '1001', '0111'],
  'H': ['1001', '1001', '1111', '1001', '1001'],
  'I': ['1', '1', '1', '1', '1'],
  'K': ['1001', '1010', '1100', '1010', '1001'],
  'L': ['100', '100', '100', '100', '111'],
  'M': ['10001', '11011', '10101', '10001', '10001'],
  'N': ['1001', '1101', '1011', '1001', '1001'],
  'O': ['0110', '1001', '1001', '1001', '0110'],
  'P': ['1110', '1001', '1110', '1000', '1000'],
  'R': ['1110', '1001', '1110', '1010', '1001'],
  'S': ['0111', '1000', '0110', '0001', '1110'],
  'T': ['111', '010', '010', '010', '010'],
  'U': ['1001', '1001', '1001', '1001', '0110'],
  'V': ['1001', '1001', '1001', '0110', '0110'],
  'W': ['10001', '10001', '10101', '11011', '10001'],
  'Y': ['101', '101', '010', '010', '010'],
  'J': ['001', '001', '001', '101', '010'],
  'Q': ['0110', '1001', '1001', '1011', '0111'],
  'X': ['101', '101', '010', '101', '101'],
  'Z': ['111', '001', '010', '100', '111'],
  '0': ['0110', '1001', '1001', '1001', '0110'],
  '1': ['01', '11', '01', '01', '01'],
  '2': ['1110', '0001', '0110', '1000', '1111'],
  '3': ['1110', '0001', '0110', '0001', '1110'],
  '4': ['1001', '1001', '1111', '0001', '0001'],
  '5': ['1111', '1000', '1110', '0001', '1110'],
  '6': ['0110', '1000', '1110', '1001', '0110'],
  '7': ['1111', '0001', '0010', '0100', '0100'],
  '8': ['0110', '1001', '0110', '1001', '0110'],
  '9': ['0110', '1001', '0111', '0001', '0110'],
};
