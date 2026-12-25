import 'package:material_ui/material_ui.dart';

import '../../../core/theme/new_year.dart';
import '../room/room3d.dart' show Box, Furniture, Sign;
import 'level.dart' show Put;
import 'props.dart' show signFont;

// What is put up all over our little world around New Year, and taken down
// again after it.

const _night = 0x1B2358, _gold = 0xFFD76E, _white = 0xFFF6DC, _post = 0x3A2F6B;
const _bulbs = [0xFFD76E, 0xFF7BAC, 0x7FD8FF, 0x8CF0B4];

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

/// [text] in blocks that stand on their own, [size] high, from [y] up.
List<Box> _letters(String text, double size, double y, int color) {
  final cell = size / 5;
  var wide = -cell;
  for (final ch in text.split('')) {
    wide += cell * (signFont[ch]!.first.length + 1);
  }
  final out = <Box>[];
  var x = -wide / 2;
  for (final ch in text.split('')) {
    final rows = signFont[ch]!, w = rows.first.length;
    for (var c = 0; c < w; c++) {
      // Column by column: fewer blocks than cell by cell.
      for (var r = 0; r < 5; r++) {
        if (rows[r][c] != '1') continue;
        final from = r;
        while (r + 1 < 5 && rows[r + 1][c] == '1') {
          r++;
        }
        out.add(
          _b(
            x + c * cell,
            x + (c + 1) * cell,
            y + (4 - r) * cell,
            y + (5 - from) * cell,
            -.16,
            .16,
            color,
            glow: true,
          ),
        );
      }
    }
    x += cell * (w + 1);
  }
  return out;
}

/// The pieces with a [year] on them. Null when [id] is something else.
Furniture? newYearModel(String id, [int? year]) {
  if (!id.startsWith('newyear')) return null;
  final y = '${year ?? NewYear.year()}';
  return _made['$id/$y'] ??= switch (id) {
    // A cloth down the front of a house.
    'newyearcloth' => Furniture(
      [
        _b(-3.3, 3.3, 4.45, 6.35, .16, .26, _night),
        _b(-3.4, 3.4, 6.35, 6.47, .14, .3, _gold),
        _b(-3.4, 3.4, 4.36, 4.46, .14, .3, _gold),
        for (var i = 0; i < 9; i++)
          _b(
            -2.98 + i * .73,
            -2.86 + i * .73,
            4.24,
            4.36,
            .16,
            .28,
            _bulbs[i % 4],
            glow: true,
          ),
      ],
      signs: [
        const Sign('HAPPY NEW YEAR', 0, 5.65, .28, .46, Color(0xFFFFF6DC)),
        Sign(y, 0, 4.68, .28, .72, const Color(0xFFFFD76E)),
      ],
      radius: .1,
      height: 6.5,
    ),
    // Over the pavement, to walk through.
    'newyeararch' => Furniture(
      [
        for (final s in [-1.0, 1.0]) ...[
          _b(s * 3.1 - .14, s * 3.1 + .14, 0, 4.5, -.14, .14, _post),
          _b(s * 3.1 - .24, s * 3.1 + .24, 0, .22, -.24, .24, _gold),
          _b(s * 3.1 - .2, s * 3.1 + .2, 4.5, 4.9, -.2, .2, _gold, glow: true),
        ],
        _b(-2.96, 2.96, 3.35, 4.35, -.06, .06, _night),
        for (var i = 0; i < 10; i++)
          _b(
            -2.76 + i * .6,
            -2.64 + i * .6,
            4.35,
            4.48,
            -.06,
            .06,
            _bulbs[i % 4],
            glow: true,
          ),
      ],
      signs: [
        const Sign('HAPPY NEW YEAR', 0, 3.86, .075, .34, Color(0xFFFFF6DC)),
        Sign(y, 0, 3.42, .075, .36, const Color(0xFFFFD76E)),
      ],
      radius: 3.3,
      height: 4.9,
    ),
    // The year in lights, knee high to shoulder high.
    'newyearlights' => Furniture(
      [
        _b(-2.1, 2.1, 0, .22, -.4, .4, _night),
        _b(-2.0, 2.0, .22, .3, -.3, .3, _gold),
        ..._letters(y, 1.0, .3, _white),
      ],
      radius: 2.1,
      height: 1.4,
    ),
    // On a wall indoors.
    _ => Furniture(
      [
        _b(-1.75, 1.75, 1.5, 2.65, 0, .05, _night),
        _b(-1.82, 1.82, 2.65, 2.72, 0, .08, _gold),
        _b(-1.82, 1.82, 1.43, 1.5, 0, .08, _gold),
        for (var i = 0; i < 6; i++)
          _b(
            -1.6 + i * .6,
            -1.5 + i * .6,
            1.33,
            1.43,
            .01,
            .08,
            _bulbs[i % 4],
            glow: true,
          ),
      ],
      signs: [
        const Sign('HAPPY NEW YEAR', 0, 2.24, .07, .24, Color(0xFFFFF6DC)),
        Sign(y, 0, 1.62, .07, .48, const Color(0xFFFFD76E)),
      ],
      wall: true,
      radius: 1.8,
      height: 2.8,
    ),
  };
}

final _made = <String, Furniture>{};

/// Where they go, by place and room.
const newYearPuts = <String, List<Put>>{
  'home/hall': [Put.n('newyearwall', 8.35)],
  'town/row2': [Put('newyearcloth', -.3, -.9)],
  'town/row3': [Put('newyeararch', -3.0, 2.3)],
  'mall/atrium': [Put('newyearlights', 0, 5.6)],
  'fair/gate': [Put.at('newyearlights', -5.4, 8.9)],
  'beach/boardwalk': [Put('newyeararch', 0, 2.7)],
};
