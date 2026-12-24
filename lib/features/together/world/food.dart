import 'package:material_ui/material_ui.dart';

import '../room/room3d.dart';

Box _m(double x, double z, double w, double d, double y, double h, int c) =>
    Box(
      x - w / 2,
      x + w / 2,
      y,
      y + h,
      z - d / 2,
      z + d / 2,
      Color(0xFF000000 | c),
    );

List<Box> _plate(double w, double d, [int c = 0xF7F5F0]) => [
  _m(0, 0, w, d, 0, .04, c),
];

List<Box> _bowl(double x, int soup, List<int> tops) => [
  _m(x, 0, .46, .46, 0, .06, 0x2B2F3A),
  _m(x, 0, .56, .56, .06, .16, 0xC23B3B),
  _m(x, 0, .46, .46, .2, .04, soup),
  for (final (i, c) in tops.indexed)
    _m(x - .13 + (i % 2) * .26, -.12 + (i ~/ 2) * .24, .2, .18, .24, .05, c),
];

List<Box> _cup(double x, int cup, int drink, {int? top}) => [
  _m(x, 0, .26, .26, 0, .3, cup),
  _m(x, 0, .2, .2, .28, .03, drink),
  _m(x + .17, 0, .08, .07, .08, .14, cup),
  if (top != null) _m(x, 0, .12, .12, .31, .05, top),
];

/// What is on the plate, about a table setting wide.
final _food = <String, List<Box>>{
  'sushi': [
    _m(0, 0, 1.3, .6, 0, .06, 0x3A2418),
    for (var i = 0; i < 6; i++)
      for (var j = 0; j < 2; j++) ...[
        _m(-.5 + i * .2, -.14 + j * .28, .15, .2, .06, .08, 0xF7F5F0),
        _m(
          -.5 + i * .2,
          -.14 + j * .28,
          .16,
          .22,
          .14,
          .04,
          const [0xFF7F50, 0xE5484D, 0xF7C948, 0x8CCB6E][(i + j) % 4],
        ),
      ],
  ],
  'ramen': [
    ..._bowl(-.42, 0xE0A85A, const [0xF7F5F0, 0xB5533C, 0x4FA36B, 0xF7C948]),
    ..._bowl(.42, 0xE0A85A, const [0xB5533C, 0xF7C948, 0xF7F5F0, 0x4FA36B]),
  ],
  'tempura': [
    ..._plate(1.1, .6, 0x3A2418),
    for (var i = 0; i < 6; i++)
      _m(
        -.4 + i * .16,
        i.isEven ? -.06 : .06,
        .1,
        .42,
        .04,
        .12,
        i.isEven ? 0xE9B65B : 0xF0C878,
      ),
  ],
  'gyoza': [
    ..._plate(1.0, .6),
    for (var i = 0; i < 8; i++)
      _m(-.3 + (i % 4) * .2, i < 4 ? -.13 : .13, .16, .18, .04, .12, 0xEBC98F),
  ],
  'mochi': [
    ..._plate(.8, .4, 0x2B2F3A),
    _m(-.24, 0, .2, .2, .04, .16, 0x9CC77A),
    _m(0, 0, .2, .2, .04, .16, 0xD9CFC4),
    _m(.24, 0, .2, .2, .04, .16, 0xFFB3CE),
  ],
  'matcha': [
    ..._cup(-.26, 0x4B5D4F, 0x8FBF5A),
    ..._cup(.26, 0x6B4B3A, 0x8FBF5A),
  ],
  'latte': [
    ..._cup(-.26, 0xFFFFFF, 0xB98254, top: 0xFF8FA3),
    ..._cup(.26, 0xFFFFFF, 0xB98254, top: 0xFFE9A8),
  ],
  'cocoa': [
    ..._cup(-.26, 0xE5484D, 0x5E3420, top: 0xFFFFFF),
    ..._cup(.26, 0x3F6FD8, 0x5E3420, top: 0xFFFFFF),
  ],
  'croissant': [
    ..._plate(.9, .5),
    for (final x in [-.22, .22]) ...[
      _m(x, 0, .34, .16, .04, .12, 0xD99A4A),
      _m(x, .02, .18, .22, .04, .17, 0xE9B262),
    ],
  ],
  'waffle': [
    ..._plate(.9, .8),
    _m(0, 0, .62, .56, .04, .1, 0xDDA24B),
    for (var i = 0; i < 3; i++)
      _m(-.18 + i * .18, 0, .05, .56, .14, .03, 0xF0C070),
    _m(0, 0, .2, .2, .17, .12, 0xFFFFFF),
    _m(.02, 0, .1, .1, .29, .09, 0xFF4F6D),
  ],
  'parfait': [
    _m(0, 0, .24, .24, 0, .08, 0xDDEBFA),
    _m(0, 0, .28, .28, .08, .16, 0xFF8FA3),
    _m(0, 0, .3, .3, .24, .14, 0xFFF7F0),
    _m(0, 0, .32, .32, .38, .14, 0xFF5C84),
    _m(0, 0, .24, .24, .52, .12, 0xFFFFFF),
    _m(.02, 0, .1, .1, .64, .1, 0xE5484D),
  ],
  'popcorn': [
    _m(0, 0, .42, .42, 0, .5, 0xE5484D),
    for (final x in [-.12, .12]) _m(x, .215, .08, .02, 0, .5, 0xFFFFFF),
    for (var i = 0; i < 9; i++)
      _m(
        -.14 + (i % 3) * .14,
        -.14 + (i ~/ 3) * .14,
        .15,
        .15,
        .48,
        .08 + (i * 5 % 3) * .05,
        i.isEven ? 0xFFF2C4 : 0xFFE08A,
      ),
  ],
  'icecream': [
    for (final (x, a, b) in [
      (-.18, 0xFFB3CE, 0xFFF3DC),
      (.18, 0xA8E6CF, 0x7A4B30),
    ]) ...[
      _m(x, 0, .1, .1, 0, .16, 0xD9A05B),
      _m(x, 0, .18, .18, .14, .14, 0xE3B06C),
      _m(x, 0, .26, .26, .28, .18, a),
      _m(x, 0, .22, .22, .46, .15, b),
    ],
  ],
  'candy': [
    _m(0, 0, .05, .05, 0, .4, 0xF3EDE2),
    _m(0, 0, .46, .4, .36, .34, 0xFFB3E0),
    _m(-.04, 0, .34, .34, .66, .16, 0xBFE3FF),
  ],
  'soda': [
    _m(0, 0, .3, .3, 0, .46, 0x3F6FD8),
    _m(0, 0, .34, .34, .46, .05, 0xFFFFFF),
    _m(-.06, 0, .04, .04, .5, .26, 0xE5484D),
    _m(.08, 0, .04, .04, .5, .22, 0xFFC857),
  ],
  'hotdog': [
    for (final x in [-.2, .2]) ...[
      _m(x, 0, .24, .5, 0, .12, 0xE3B06C),
      _m(x, 0, .1, .58, .1, .1, 0xB5452F),
      _m(x, 0, .03, .44, .2, .02, 0xFFD84D),
    ],
  ],
  'omelette': [
    ..._plate(.9, .7),
    _m(0, 0, .6, .4, .04, .12, 0xFFD763),
    _m(-.09, 0, .12, .1, .16, .03, 0xE5484D),
    _m(.09, 0, .12, .1, .16, .03, 0xE5484D),
    _m(0, .08, .2, .08, .16, .03, 0xE5484D),
  ],
  'onigiri': [
    ..._plate(1.0, .5, 0x2B2F3A),
    for (final x in [-.28, 0.0, .28]) ...[
      _m(x, 0, .24, .18, .04, .12, 0xF7F5F0),
      _m(x, 0, .15, .18, .16, .1, 0xF7F5F0),
      _m(x, 0, .1, .2, .04, .13, 0x22382B),
    ],
  ],
  'pancakes': [
    ..._plate(.8, .8),
    for (var i = 0; i < 4; i++)
      _m(
        i.isEven ? .02 : -.02,
        0,
        .54,
        .54,
        .04 + i * .09,
        .08,
        i.isEven ? 0xE3A857 : 0xEDBB72,
      ),
    _m(0, 0, .4, .4, .4, .02, 0xA85A24),
    _m(0, 0, .14, .14, .42, .06, 0xFFF0B0),
  ],
  'salad': [
    _m(0, 0, .4, .4, 0, .05, 0xE3D3BC),
    _m(0, 0, .7, .7, .05, .18, 0xF3E8D6),
    for (var i = 0; i < 9; i++)
      _m(
        -.2 + (i % 3) * .2,
        -.2 + (i ~/ 3) * .2,
        .18,
        .18,
        .2,
        .08,
        const [0x5DB06F, 0xE5484D, 0x7CC98A, 0xF28C38][i % 4],
      ),
  ],
  'pasta': [
    ..._plate(.9, .9),
    _m(0, 0, .6, .6, .04, .14, 0xF2D27A),
    _m(0, 0, .38, .38, .18, .08, 0xD9412F),
    _m(0, 0, .12, .12, .26, .04, 0x4FA36B),
  ],
  'curry': [
    ..._plate(1.0, .8),
    _m(-.2, 0, .44, .56, .04, .16, 0xF7F5F0),
    _m(.22, 0, .4, .56, .04, .1, 0xA8642A),
    _m(.16, .1, .12, .12, .14, .06, 0xF28C38),
    _m(.3, -.1, .12, .12, .14, .06, 0xE8C27A),
  ],
  'cake': [
    _m(0, 0, .8, .8, 0, .04, 0xF7F5F0),
    _m(0, 0, .62, .62, .04, .2, 0xF6D9A8),
    _m(0, 0, .64, .64, .14, .05, 0xFF8FA3),
    _m(0, 0, .64, .64, .24, .08, 0xFFFFFF),
    for (final (x, z) in [(-.2, -.2), (.2, -.2), (-.2, .2), (.2, .2)])
      _m(x, z, .12, .12, .32, .1, 0xE5304F),
  ],
  'brownies': [
    ..._plate(.8, .6),
    for (var i = 0; i < 4; i++)
      _m(
        -.14 + (i % 2) * .28,
        -.13 + (i ~/ 2) * .26,
        .22,
        .2,
        .04,
        .14,
        0x5A3220,
      ),
  ],
};

final _models = {
  for (final e in _food.entries) e.key: Furniture(e.value, height: .8),
};

/// The model of a dish, or of a covered plate when there is none.
Furniture foodFor(String id) => _models[id] ?? _models['brownies']!;

bool hasFood(String id) => _models.containsKey(id);
