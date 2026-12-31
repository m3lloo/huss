part of 'films.dart';

// --- The Eleventh Passenger -----------------------------------------------------------
//
// A night bus, and a story about losing someone. The clues are there from the
// start: the driver tears off one ticket, nobody but {b} speaks to {a}, and in
// the window across from the two there is only one of them.
//
// The bus drives to the right of the picture when it is seen from outside, its
// door on our side. Inside there are four ways to look: at the bench where the
// two sit, over their shoulders at the bench and the windows across, down the
// aisle to the back, and past the driver at the road.

const _passengerInside = _Light(
  0x070B1C,
  0x1A2244,
  0x4C5470,
  0x464E68,
  wall: 'passenger_awall',
  wallZ: -2.4,
);
const _passengerAcross = _Light(
  0x070B1C,
  0x1A2244,
  0x4C5470,
  0x464E68,
  wall: 'passenger_bwall',
  wallZ: -2.4,
);
const _passengerAisle = _Light(
  0x070B1C,
  0x1A2244,
  0x4C5470,
  0x464E68,
  wall: 'passenger_rearwall',
  wallZ: -9,
);
const _passengerAhead = _Light(
  0x070B1C,
  0x1A2244,
  0x2C3040,
  0x2C3040,
  wall: 'passenger_frontwall',
  wallZ: -4,
);

/// The same aisle when it is nearly morning.
const _passengerAisleDawn = _Light(
  0x3A4684,
  0xF0A58A,
  0x6A6478,
  0x625C70,
  wall: 'passenger_dawnrearwall',
  wallZ: -9,
);
const _passengerHome = _Light(
  0xBFE3F7,
  0xFFF1DA,
  0xD9A679,
  0xD19E70,
  wall: 'passenger_homewall',
  wallZ: -3.4,
);

const _passengerNight = _Light(
  0x080C20,
  0x4A3A70,
  0x565C70,
  0x4C5266,
  dark: true,
  stars: .5,
);
const _passengerRain = _Light(
  0x1A2036,
  0x565E7C,
  0x4A5064,
  0x444A5E,
  dark: true,
);
const _passengerDawn = _Light(
  0x2F3F86,
  0xFFA983,
  0x7A7488,
  0x726C80,
  stars: .1,
);

// --- the props --------------------------------------------------------------------------

/// The night behind the windows, [z] away: dark above, the glow of the city
/// low down, and its towers.
List<Box> _passengerSky(double z, {bool dawn = false}) => [
  _b(0, z, 190, .2, -3, 46, dawn ? 0x4A5796 : 0x0E1433, true),
  _b(0, z + .3, 190, .2, -3, 19, dawn ? 0x9A7AA8 : 0x1C2350, true),
  _b(0, z + .6, 190, .2, -3, 11, dawn ? 0xF2A488 : 0x3A3468, true),
  for (var i = 0; i < 19; i++) ...[
    _b(
      -63.0 + i * 7,
      z + 3,
      4.6 + 2 * _rnd(i, 3.1),
      .6,
      -1,
      4.5 + 7 * _rnd(i, 7.9),
      dawn
          ? const [0x8A6A94, 0xA87A92, 0x7A6A9C][i % 3]
          : const [0x1A2048, 0x262450, 0x1E2A54][i % 3],
    ),
    for (var n = 0; n < 2; n++)
      if ((i + n) % 3 != 0)
        _b(
          -63.8 + i * 7 + n * 1.7,
          z + 3.34,
          .6,
          .06,
          1.8 + 2.6 * _rnd(i * 3 + n, 5.3),
          .7,
          dawn ? 0xFFE9C4 : 0xFFD98A,
          true,
        ),
  ],
];

/// A pane of glass from [x0] to [x1], with two streaks of light on it.
List<Box> _passengerPane(double x0, double x1, double y0, double y1) => [
  Box(x0, x1, y0, y1, .0, .02, const Color(0x186FB4E8)),
  Box(x0 + .3, x0 + .42, y0, y1, .03, .04, const Color(0x24E8F4FF), glow: true),
  Box(
    x0 + .52,
    x0 + .57,
    y0,
    y1,
    .03,
    .04,
    const Color(0x24E8F4FF),
    glow: true,
  ),
];

const _passengerRed = 0xD9584A, _passengerTeal = 0x2F7F8A;

/// One seat of the side benches at [x], looking our way.
List<Box> _passengerSeat(double x, int c, [double z = 0]) => [
  _b(x, z, 1.5, .8, .5, .24, c),
  _b(x, z - .62, 1.5, .2, .56, 1.0, _blend(c, 0x101828, .16)),
  _b(x, z - .62, 1.3, .24, 1.56, .1, 0xFFC94D),
  _b(x, z, .9, .5, 0, .5, 0x3A3F55),
];

/// One side of the bus from inside. Between [x0] and [x1] it goes down to
/// [low]: a door, or room for a wheelchair.
List<Box> _passengerSide({
  bool dawn = false,
  bool bay = false,
  bool door = false,
}) {
  const trim = 0xDDE2EC, panel = 0x3C8088, over = 0x46567C;
  final spans = [
    for (final (x0, x1) in const [
      (-10.0, -8.6),
      (-8.6, -6.9),
      (-6.9, -5.1),
      (-5.1, -1.75),
      (-1.75, 1.75),
      (1.75, 5.1),
      (5.1, 8.6),
      (8.6, 10.0),
    ])
      (
        x0,
        x1,
        door && x0 == -8.6
            ? .2
            : bay && x0 == -1.75
            ? .8
            : 1.5,
      ),
  ];
  return [
    ..._passengerSky(-38, dawn: dawn),
    for (final (x0, x1, low) in spans) ...[
      Box(x0, x1, 0, low, -.15, .15, const Color(0xFF000000 | panel)),
      Box(
        x0,
        x1,
        low,
        low + .1,
        -.16,
        .24,
        Color(0xFF000000 | (low < .5 ? 0xFFC94D : trim)),
      ),
      ..._passengerPane(x0, x1, low + .1, 3.95),
      _b(x0, 0, .16, .34, low, 3.95 - low, 0x9AA3B8),
      // What wants to be read on a long way home.
      if (x1 - x0 > 1.6 && !(door && x0 == -8.6)) ...[
        _b(
          (x0 + x1) / 2,
          .17,
          math.min(2.7, x1 - x0 - .3),
          .04,
          4.2,
          .56,
          const [
            0xF2C14E,
            0xE87BA8,
            0x6CC3D5,
            0x9BD08A,
            0xF08A5D,
          ][(x0 + 10).round() % 5],
        ),
        _b((x0 + x1) / 2 - .3, .2, .7, .03, 4.42, .1, 0xFFFFFF),
        _b((x0 + x1) / 2 + .4, .2, .5, .03, 4.3, .36, 0x3A3F5C),
      ],
    ],
    _b(0, 0, 20.4, .3, 3.95, 1.3, over),
    _b(0, .16, 20, .05, 3.95, .1, trim),
    _b(0, .7, 18, .3, 4.98, .1, dawn ? 0xFFE9D0 : 0xFFF4D0, true),
    // Something to hold on to.
    _b(0, .9, 17.4, .07, 3.8, .07, 0xFFC94D),
    for (var i = 0; i < 10; i++)
      if (!(door && i == 0)) ...[
        _b(-7.65 + i * 1.7, .9, .06, .03, 3.42, .38, 0x23262E),
        _b(-7.65 + i * 1.7, .9, .26, .06, 3.26, .16, 0xF4F6FA),
      ],
    // Press here to get off.
    for (final x in [-5.1, -1.75, 1.75, 5.1])
      _b(x, .2, .12, .06, 2.0, .16, 0xFF5A4A, true),
    if (door) ...[
      _b(-7.75, .02, .1, .2, .3, 3.65, 0x3A3F4A),
      for (final x in [-8.0, -7.5]) _b(x, .12, .06, .08, 1.2, 1.3, 0xFFC94D),
      _b(-7.75, .2, 1.3, .05, 4.24, .46, 0x2FA36B, true),
      _b(-7.75, .24, .8, .03, 4.42, .1, 0xFFFFFF, true),
    ],
  ];
}

/// Along the aisle: seats on both sides, windows, and things to hold.
List<Box> _passengerRows({bool dawn = false}) => [
  for (final s in [-1.0, 1.0]) ...[
    for (var i = 0; i < 8; i++)
      if (s > 0 ? i < 7 : (i != 4 && i != 3)) ...[
        _b(
          s * 2.36,
          -6.7 + i * 1.7,
          .8,
          1.5,
          .5,
          .24,
          s > 0 && (i == 3 || i == 4) ? _passengerRed : _passengerTeal,
        ),
        _b(
          s * 2.98,
          -6.7 + i * 1.7,
          .2,
          1.5,
          .56,
          1.0,
          s > 0 && (i == 3 || i == 4) ? 0xB8463C : 0x276A74,
        ),
        _b(s * 2.98, -6.7 + i * 1.7, .24, 1.3, 1.56, .1, 0xFFC94D),
      ],
    for (var i = 0; i < 4; i++) ...[
      _b(
        s * 3.37,
        -6.9 + i * 3.6,
        .05,
        3.2,
        1.75,
        2.2,
        dawn ? 0xB07A9A : 0x232C5C,
        true,
      ),
      _b(
        s * 3.35,
        -6.9 + i * 3.6,
        .05,
        3.2,
        1.75,
        .9,
        dawn ? 0xF2A488 : 0x3E3670,
        true,
      ),
      _b(
        s * 3.32,
        -6.9 + i * 3.6,
        .05,
        .08,
        1.75,
        2.2,
        dawn ? 0xFFD8B8 : 0x4A5AA0,
        true,
      ),
      _b(
        s * 3.33,
        -6.9 + i * 3.6,
        .06,
        2.4,
        4.2,
        .5,
        const [0xF2C14E, 0xE87BA8, 0x6CC3D5, 0x9BD08A][(i + (s > 0 ? 1 : 0)) %
            4],
      ),
    ],
    _b(s * 1.5, -2, .07, 13, 3.9, .07, 0xFFC94D),
    for (var i = 0; i < 7; i++) ...[
      _b(s * 1.5, -7.4 + i * 1.7, .03, .06, 3.5, .4, 0x23262E),
      _b(s * 1.5, -7.4 + i * 1.7, .06, .26, 3.34, .16, 0xF4F6FA),
    ],
    _b(s * 1.9, -1.5, .34, 13.6, 5.0, .08, 0xFFF4D0, true),
    _b(s * 1.62, -4.15, .1, .1, 0, 5.1, 0xFFC94D),
  ],
];

/// The back of the bus: its window with the road running away behind it.
List<Box> _passengerRear({bool dawn = false}) => [
  ..._passengerSky(-44, dawn: dawn),
  _b(0, 0, 8, .3, 0, 1.7, 0x3C8088),
  _b(0, .1, 8, .3, 1.7, .1, 0xDDE2EC),
  for (final s in [-1.0, 1.0]) _b(s * 3.2, 0, 1.4, .3, 1.7, 2.5, 0x46567C),
  _b(0, 0, 8, .3, 4.1, 1.2, 0x46567C),
  _b(0, .18, 2.6, .04, 4.3, .5, 0x14161C),
  _b(0, .21, 2.2, .03, 4.5, .1, 0xFFB648, true),
  _b(0, 0, .1, .2, 1.8, 2.3, 0x9AA3B8),
  ..._passengerPane(-2.5, 0, 1.8, 4.1),
  ..._passengerPane(0, 2.5, 1.8, 4.1),
];

/// The flower shop with the big heart.
List<Box> _passengerShop() => [
  _b(0, -1.2, 9, 2.4, 0, 6.2, 0xF08DB4),
  _b(0, -1.2, 9.5, 2.8, 6.2, .4, 0xB8446E),
  // The heart, row by row.
  _b(0, .06, 4.4, .1, 3.2, 2.8, 0xFFF1F5, true),
  for (final (y, w) in const [(0, .5), (1, 1.2), (2, 1.9), (3, 2.6), (4, 2.6)])
    _b(0, .14, w, .08, 3.4 + y * .32, .33, 0xFF2D55, true),
  for (final s in [-1.0, 1.0])
    _b(s * .68, .14, 1.0, .08, 5.0, .34, 0xFF2D55, true),
  for (final s in [-1.0, 1.0]) ...[
    _b(s * 2.75, .05, 2.7, .1, .7, 1.8, 0xFFE9B8, true),
    _b(s * 2.75, .12, .08, .06, .7, 1.8, 0xFFFFFF),
    for (var i = 0; i < 4; i++) ...[
      _b(s * 2.75 - 1.0 + i * .66, .18, .42, .1, .74, .5, 0x4FA36B),
      _b(
        s * 2.75 - 1.0 + i * .66,
        .2,
        .5,
        .14,
        1.2,
        .34,
        const [0xFF5C84, 0xFFFFFF, 0xFFC94D, 0xB69CFF][i],
      ),
    ],
  ],
  _b(0, .05, 1.7, .1, 0, 2.6, 0x8E3358),
  _b(0, .12, 1.3, .04, .3, 2.1, 0xFFF3D2, true),
  for (var i = 0; i < 9; i++)
    _b(-4.0 + i, .7, .98, 1.3, 2.72, .16, i.isEven ? 0xFFFFFF : 0xFF5C84),
  // Buckets full on the pavement.
  for (final (i, x) in const [-3.9, -2.9, -1.9, 1.9, 2.9, 3.9].indexed) ...[
    _b(x, 1.1, .56, .56, 0, .56, 0x8FA4B8),
    _b(x, 1.1, .7, .7, .56, .3, 0x4FA36B),
    _b(
      x,
      1.1,
      .84,
      .84,
      .82,
      .34,
      const [0xFF5C84, 0xFFC94D, 0xFFFFFF, 0xB69CFF, 0xFF8A65, 0xFF7EB6][i],
    ),
  ],
];

/// The bus from outside, [door] open or shut, hollow so that whoever rides in
/// it can be seen.
List<Box> _passengerBus() => [
  _b(0, -1.05, 11, .1, .16, 1.6, 0x2F8F96),
  _b(-5.45, 0, .1, 1.7, .16, 1.6, 0x2F8F96),
  _b(5.45, 0, .1, 1.7, .16, 1.6, 0x2F8F96),
  _b(3.85, -.4, 1.5, 1.1, .5, .3, 0x4C5470),
  _b(0, 0, 11, 1.9, 3.5, .62, 0x2F8F96),
  _b(0, 0, 10.6, 1.7, 4.12, .14, 0xE9EEF4),
  // Warm inside.
  _b(0, -1.05, 10.8, .1, 1.75, 1.75, 0xFFDC9A, true),
  _b(0, 0, 10.8, 1.7, 3.42, .08, 0xFFF4D0, true),
  _b(3.8, -.84, 1.6, .1, .8, 2.7, 0xFFDC9A, true),
  _b(5.46, 0, .06, 1.7, 1.75, 1.7, 0x9FD8E8, true),
  // Seats seen through the glass.
  for (final x in [-4.4, -2.65, -.85, .85, 2.3])
    _b(
      x,
      -.7,
      1.3,
      .16,
      1.4,
      1.0,
      x.abs() < 1 ? _passengerRed : _passengerTeal,
    ),
  // Where it says it goes to.
  _b(1.2, .97, 3.2, .05, 3.58, .46, 0x14161C),
  for (final z in [-.6, .6]) _b(5.53, z, .06, .4, .8, .32, 0xFFF6D0, true),
  _b(-5.53, .6, .06, .4, .9, .3, 0xFF4A3A, true),
];

/// Its side toward us, apart: whoever rides is between the two.
List<Box> _passengerBusSide() => [
  // Below the windows, but for the door.
  _b(-1.35, .9, 8.3, .1, .16, 1.6, 0x2F8F96),
  _b(5.05, .9, .9, .1, .16, 1.6, 0x2F8F96),
  _b(-1.35, .96, 8.3, .03, 1.35, .18, 0xFFC94D),
  _b(5.05, .96, .9, .03, 1.35, .18, 0xFFC94D),
  for (final x in [-5.4, -3.5, -1.75, 1.75, 2.95])
    _b(x, .88, .2, .12, 1.75, 1.75, 0x23696F),
  for (final x in [4.65, 5.42]) _b(x, .88, .12, .12, .5, 3.0, 0xE9EEF4),
  for (final x in [-3.5, 2.1]) ...[
    _b(x, .8, 1.2, .34, .0, 1.06, 0x14161C),
    _b(x, .98, .5, .05, .28, .5, 0xB8BCC6),
  ],
];

final _passengerProps = <String, List<Box>>{
  'passenger_awall': _passengerSide(),
  'passenger_bwall': _passengerSide(bay: true, door: true),
  'passenger_rearwall': _passengerRear(),
  'passenger_dawnrearwall': _passengerRear(dawn: true),
  // The windscreen, with the road before it.
  'passenger_frontwall': [
    ..._passengerSky(-52),
    _b(0, -26, 190, 51, -.06, .06, 0x2A2E44),
    _b(0, -26, 10, 51, -.06, .07, 0x343A54),
    _b(0, -8, 6.4, 9, -.06, .08, 0x4A5070),
    _b(0, 0, 8, .3, 0, 1.4, 0x3C4A6A),
    _b(0, 0, 8, .3, 4.3, 1.1, 0x46567C),
    for (final s in [-1.0, 1.0]) _b(s * 3.3, 0, .5, .3, 1.4, 2.9, 0x3C4A6A),
    _b(0, .7, 6.6, 1.2, .9, .56, 0x2A3048),
    _b(0, .5, 6.6, .8, 1.46, .1, 0x3A4464),
    for (final (i, x) in const [-2.5, -2.05, -1.35, -.9].indexed)
      _b(x, 1.31, .3, .02, 1.1, .26, i.isEven ? 0x7CF3FF : 0xFFB648, true),
    ..._passengerPane(-3.05, 3.05, 1.56, 4.3),
  ],
  // The kitchen where they had breakfast.
  'passenger_homewall': [
    _b(0, 0, 22, .3, 0, 5.4, 0xFBE3B4),
    _b(0, .2, 22, .1, 0, 1.1, 0xFFF9EC),
  ],
  // The bench of the two: theirs is red.
  'passenger_seatsa': [
    for (var i = 0; i < 9; i++)
      if (i != 8)
        ..._passengerSeat(
          -7.65 + i * 1.7,
          i == 4 || i == 5 ? _passengerRed : _passengerTeal,
        ),
  ],
  'passenger_seatsb': [
    for (final x in [-5.95, -4.25, -2.55, 2.55, 4.25, 5.95, 7.65])
      ..._passengerSeat(x, _passengerTeal),
  ],
  'passenger_poles': [
    for (final x in [-3.4, 3.4]) ...[
      _b(x, 0, .1, .1, 0, 5.0, 0xFFC94D),
      _b(x, .06, .2, .1, 1.9, .3, 0xE5484D),
    ],
  ],
  // Their own two seats from behind.
  'passenger_oursback': [
    for (final x in [-.85, .85]) ...[
      _b(x, 0, 1.5, .8, .5, .24, _passengerRed),
      _b(x, .62, 1.5, .2, .56, .86, 0xB8463C),
      _b(x, .62, 1.3, .24, 1.42, .1, 0xFFC94D),
    ],
  ],
  // The driver's place, seen from the side: he looks to the right.
  'passenger_cab': [
    _b(6.55, -.3, .12, 1.9, 0, 2.6, 0x5A6890),
    _b(6.55, -.3, .08, 1.8, 2.6, 1.3, 0xBFE4FF),
    _b(7.55, 0, .24, 1.0, .5, 1.5, 0x8C3A44),
    _b(8.1, 0, 1.0, 1.0, .4, .34, 0xA8444E),
    _b(9.45, 0, .7, 2.2, 0, 1.5, 0x2A3048),
    for (final z in [-.5, 0.0, .5])
      _b(9.08, z, .04, .3, 1.0, .3, 0x7CF3FF, true),
    _b(9.0, 0, .1, .1, 1.2, .6, 0x23262E),
    _b(8.9, 0, .1, 1.0, 1.6, .12, 0x14161C),
    _b(9.3, .5, .16, 1.5, 3.2, .8, 0x23262E),
    _b(9.2, .5, .06, 1.3, 3.3, .6, 0x9FC8E8, true),
  ],
  'passenger_rows': _passengerRows(),
  'passenger_rowsdawn': _passengerRows(dawn: true),
  'passenger_rearbench': [
    for (final x in [-.85, .85]) ..._passengerSeat(x, _passengerTeal, -7.75),
  ],
  // The driver's seat at the front of the aisle, looking our way.
  'passenger_driving': [
    _b(0, -.6, 1.3, .2, .5, 1.7, 0x8C3A44),
    _b(0, 0, 1.2, 1.0, .4, .3, 0xA8444E),
  ],
  // His seat from behind, his wheel, and the machine with the tickets.
  'passenger_driver': [
    _b(-1.7, .62, 1.3, .2, .5, 1.05, 0x8C3A44),
    _b(-1.7, 0, 1.2, 1.0, .4, .3, 0xA8444E),
    for (final (x, y) in const [(0.0, 1.5), (0.0, 2.2)])
      _b(-1.7 + x, -.92, .8, .1, y, .1, 0x14161C),
    for (final x in [-.42, .42])
      _b(-1.7 + x, -.92, .1, .1, 1.55, .72, 0x14161C),
    _b(-1.7, -.94, .7, .06, 1.82, .1, 0x14161C),
    _b(-.45, -.3, .6, .6, 0, 1.4, 0x46567C),
    _b(-.45, .02, .44, .04, .9, .34, 0x7CF3FF, true),
    _b(-.45, -.3, .4, .2, 1.4, .5, 0xFFE9A8, true),
  ],
  // The front of the bus: his side window, the door, and what hangs there.
  'passenger_front': [
    for (final s in [-1.0, 1.0]) ...[
      _b(
        s * 3.38,
        -2.1,
        .06,
        2.9,
        s > 0 ? .4 : 1.7,
        s > 0 ? 3.6 : 2.3,
        0x2A3470,
        true,
      ),
      _b(s * 3.34, -2.1, .06, 2.9, s > 0 ? .4 : 1.7, .8, 0x4A3E7C, true),
      for (final z in [-3.5, -2.1, -.7])
        _b(s * 3.32, z, .1, .12, s > 0 ? .4 : 1.7, s > 0 ? 3.6 : 2.3, 0x9AA3B8),
      _b(s * 3.34, 1.3, .06, 2.2, 1.7, 2.3, 0x2A3470, true),
      _b(s * 3.32, 1.3, .06, 2.2, 1.7, .8, 0x4A3E7C, true),
      _b(s * 3.34, 1.3, .08, 2.2, 4.3, .5, s > 0 ? 0xF2C14E : 0x6CC3D5),
      _b(s * 3.34, 5.0, .06, 3.2, 1.7, 2.3, 0x2A3470, true),
      _b(s * 2.4, .4, .34, 8, 5.0, .08, 0xFFF4D0, true),
      _b(s * 1.6, 1.0, .07, 7.6, 3.9, .07, 0xFFC94D),
      for (var i = 0; i < 4; i++)
        _b(s * 1.6, -2.2 + i * 1.5, .06, .26, 3.36, .5, 0xF4F6FA),
    ],
    _b(3.28, -1.5, .08, .08, 1.2, 1.4, 0xFFC94D),
    _b(3.28, -2.7, .08, .08, 1.2, 1.4, 0xFFC94D),
    _b(3.3, -2.1, .06, 1.6, 4.2, .5, 0x2FA36B, true),
    _b(2.9, .3, .1, .1, 0, 5.1, 0xFFC94D),
    _b(-3.3, .1, .06, .7, 2.2, .9, 0xF4F6FA),
  ],
  // The mirror in which he sees them all.
  'passenger_mirror': [
    _b(.75, 0, 3.7, .12, 2.95, 1.55, 0x14161C),
    _b(.75, .07, 3.5, .03, 3.05, 1.35, 0x3F5C86, true),
    _b(.75, .09, 3.5, .02, 4.1, .14, 0xFFF4D0, true),
    _b(.75, .1, 3.5, .02, 3.05, .3, 0x2F6F7A),
    _b(.75, .11, 1.0, .02, 3.05, .62, _passengerRed),
    _b(.75, .12, .9, .02, 3.63, .08, 0xFFC94D),
    _b(.0, 0, .1, .1, 4.4, .9, 0x14161C),
    _b(1.5, 0, .1, .1, 4.4, .9, 0x14161C),
  ],
  'passenger_box': [
    _b(0, 0, .8, .56, 0, .52, 0xC9925E),
    _b(0, 0, .18, .58, 0, .53, 0xF6E3B8),
    _b(0, 0, .82, .14, 0, .53, 0xF6E3B8),
  ],
  'passenger_case': [
    _b(0, 0, 1.0, .3, 0, .62, 0x7A4A2A),
    _b(0, 0, .34, .1, .62, .14, 0x23262E),
    for (final x in [-.32, .32]) _b(x, .16, .12, .02, .42, .12, 0xFFC94D),
  ],
  'passenger_phone': [
    _b(0, 0, .46, .08, -.1, .78, 0x14161C),
    _b(0, -.05, .4, .02, -.04, .66, 0x8FE0FF, true),
    _b(-.05, -.07, .24, .02, .36, .12, 0xFFFFFF, true),
    _b(-.02, -.07, .3, .02, .18, .1, 0xFF5C6C, true),
  ],
  'passenger_ticket': [
    _b(0, 0, .95, .04, 0, .5, 0xFFE9A8, true),
    _b(.24, .03, .05, .02, .03, .44, 0xE5484D),
    _b(-.12, .03, .5, .02, .32, .08, 0x3A3F4A),
    _b(-.12, .03, .36, .02, .14, .08, 0x3A3F4A),
  ],
  'passenger_bouquet': [
    _b(0, 0, .34, .3, -.2, .5, 0xF4E3C4),
    _b(0, 0, .5, .4, .3, .2, 0x4FA36B),
    for (final (x, y, c) in const [
      (-.2, .46, 0xFF5C84),
      (.2, .46, 0xFFC94D),
      (0.0, .6, 0xFF2D55),
    ])
      _b(x, .02, .3, .34, y, .28, c),
  ],
  'passenger_fallen': [
    _b(-.5, 0, .7, .34, .02, .14, 0xF4E3C4),
    _b(0, 0, .4, .5, .02, .16, 0x4FA36B),
    for (final (x, z, c) in const [
      (.3, -.16, 0xFF5C84),
      (.34, .2, 0xFFC94D),
      (.62, 0.0, 0xFF2D55),
      (1.1, .4, 0xFF5C84),
      (1.4, -.3, 0xFFC94D),
    ])
      _b(x, z, .3, .3, .02, .2, c),
  ],
  'passenger_bus': _passengerBus(),
  'passenger_busside': _passengerBusSide(),
  'passenger_doors': [
    for (final x in [-.42, .42]) ...[
      _b(x, 0, .8, .06, .5, 3.0, 0x2F8F96),
      _b(x, .04, .56, .03, 1.1, 2.2, 0xFFE9B8, true),
    ],
  ],
  // Where one waits for it: the sign, a roof, a bench and a poster.
  'passenger_stop': [
    _b(0, 0, .14, .14, 0, 3.4, 0x8C93A3),
    _b(0, 0, 1.3, .12, 3.4, 1.0, 0xFFC94D, true),
    _b(0, .08, .8, .04, 3.8, .34, 0x263040),
    _b(-.24, .08, .16, .04, 3.64, .16, 0x263040),
    _b(.24, .08, .16, .04, 3.64, .16, 0x263040),
    _b(0, .08, .5, .04, 1.6, .8, 0xF4F6FA),
  ],
  'passenger_shelter': [
    for (final x in [-1.9, 1.9]) _b(x, 0, .14, 1.4, 0, 3.3, 0x5A6890),
    _b(0, 0, 4.4, 1.8, 3.3, .18, 0x3C4A6A),
    _b(0, .9, 4.2, .05, 3.22, .1, 0xFFF4D0, true),
    _b(-.5, -.1, 2.4, .6, .6, .12, 0xB98A5E),
    for (final x in [-1.4, .4]) _b(x, -.1, .12, .5, 0, .6, 0x23262E),
    _b(1.35, -.3, .9, .2, .5, 2.4, 0x23262E),
    _b(1.35, -.18, .76, .04, .62, 2.16, 0xFFB5CC, true),
    _b(1.35, -.15, .4, .02, 1.6, .4, 0xFF2D55, true),
  ],
  'passenger_shopfront': _passengerShop(),
  'passenger_signal': [
    _b(0, 0, .16, .16, 0, 3.6, 0x3A3F4A),
    _b(0, .05, .6, .4, 3.0, 1.5, 0x23262E),
    _b(0, .27, .34, .04, 4.06, .34, 0xFF4A3A, true),
    _b(0, .27, .34, .04, 3.6, .34, 0x5A4A20),
    _b(0, .27, .34, .04, 3.14, .34, 0x1F4A34),
  ],
  // Laid for two.
  'passenger_breakfast': [
    _b(0, 0, 1.9, 1.5, 1.0, .1, 0xC98F5C),
    _b(0, 0, .3, .3, 0, 1.0, 0x8A5A34),
    _b(0, 0, 1.0, .8, 0, .08, 0x8A5A34),
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .58, .1, .56, .56, 1.1, .04, 0xFFFFFF),
      _b(s * .58, .1, .34, .3, 1.14, .1, 0xE0A35C),
      _b(s * .5, -.42, .2, .2, 1.1, .26, s < 0 ? 0x4FA8F7 : 0xFF7EB6),
    ],
    _b(0, -.2, .3, .3, 1.1, .34, 0x8FD3E8),
    _b(0, -.2, .44, .44, 1.44, .16, 0x4FA36B),
    _b(-.1, -.14, .24, .24, 1.56, .24, 0xFF5C84),
    _b(.12, -.26, .24, .24, 1.6, .24, 0xFFC94D),
  ],
  'passenger_chair': [
    _b(0, 0, .9, .9, .56, .14, 0xE9F2F0),
    _b(0, -.42, .9, .12, .7, 1.1, 0xE9F2F0),
    for (final x in [-.36, .36])
      for (final z in [-.36, .36]) _b(x, z, .1, .1, 0, .56, 0xC98F5C),
  ],
};

// --- the people ---------------------------------------------------------------------------

/// The nine others.
const _passengerFolk = [
  AvatarConfig(skin: 4, hair: 3, shirt: 11, pants: 2, accessory: 6),
  // The old woman with the box.
  AvatarConfig(skin: 0, hair: 9, hairColor: 5, shirt: 4, pants: 3, body: 1),
  // The man in the suit.
  AvatarConfig(skin: 1, hair: 1, shirt: 9, pants: 9, top: 12),
  // The one who sleeps.
  AvatarConfig(skin: 3, hair: 3, hairColor: 2, shirt: 7, pants: 2),
  // The teenager with the headphones.
  AvatarConfig(skin: 2, hair: 7, hairColor: 3, shirt: 5, accessory: 3),
  // The one who looks out.
  AvatarConfig(skin: 5, hair: 12, hairColor: 1, shirt: 25, pants: 9, body: 1),
  AvatarConfig(skin: 0, hair: 3, hairColor: 3, shirt: 1, pants: 2),
  AvatarConfig(skin: 4, hair: 5, shirt: 6, pants: 3, body: 1),
  AvatarConfig(skin: 3, hair: 1, hairColor: 5, shirt: 16, pants: 9),
];

const _passengerDriver = AvatarConfig(
  skin: 3,
  hair: 1,
  hairColor: 1,
  shirt: 9,
  pants: 9,
  accessory: 1,
);

/// On which side each of them sits (true: with the two), and how far from the
/// middle toward the front.
const _passengerSeats = [
  (true, -5.95),
  (false, 2.55),
  (false, 4.25),
  (false, -2.55),
  (false, 5.95),
  (false, -4.25),
  (true, -4.25),
  (true, 4.25),
  (false, -5.95),
];

/// The ways to look: at the bench of the two, over it at the one across, and
/// down the aisle.
enum _Bus { side, across, aisle }

/// Where a seat is in the picture, and which way it looks.
(double, double, double) _passengerSpot(_Bus view, bool ours, double s) =>
    switch (view) {
      _Bus.side => ours ? (s, -1.4, 0) : (s, 2.8, _pi),
      _Bus.across => ours ? (-s, 2.8, _pi) : (-s, -1.4, 0),
      _Bus.aisle => (ours ? 2.3 : -2.3, s - .75, ours ? -_pi / 2 : _pi / 2),
    };

/// On that seat, or with [up] from 0 to 1 getting up from it.
Actor _passengerOn(
  AvatarConfig c,
  _Bus view,
  bool ours,
  double s,
  double t, {
  double up = 0,
  bool talk = false,
  double turn = 0,
  double nod = 0,
  double roll = 0,
  double seed = 0,
  double reach = .3,
}) {
  final (x, z, face) = _passengerSpot(view, ours, s);
  return _passengerRises(
    c,
    x,
    z,
    face,
    t,
    up: up,
    talk: talk,
    turn: turn,
    nod: nod,
    roll: roll,
    seed: seed,
    reach: reach,
  );
}

Actor _passengerRises(
  AvatarConfig c,
  double x,
  double z,
  double face,
  double t, {
  double up = 0,
  bool talk = false,
  double turn = 0,
  double nod = 0,
  double roll = 0,
  double seed = 0,
  double reach = .3,
}) {
  final d = .1 + .8 * up;
  return _stands(
    c,
    x + d * math.sin(face),
    z + d * math.cos(face),
    face,
    t,
    y: .74 * (1 - up),
    sit: 1 - up,
    knee: 1 - up,
    reach: reach * (1 - up),
    wrap: .4 * (1 - up),
    talk: talk,
    turn: turn,
    nod: nod,
    roll: roll,
    seed: seed,
  );
}

/// The [two] of them on their red seats. With [hold] they hold hands, [phone]
/// is how far it is up in {b}'s hands.
Moment _passengerTwo(
  _Bus view,
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  double hold = 0,
  double phone = 0,
  double turnA = 0,
  double turnB = 0,
  double nodA = 0,
  double nodB = 0,
}) {
  var one = _passengerOn(
    a,
    view,
    true,
    -.85,
    t,
    reach: .3 - .1 * hold,
    talk: who == 'a',
    turn: turnA,
    nod: nodA,
  );
  var two = _passengerOn(
    b,
    view,
    true,
    .85,
    t,
    reach: .3 - .1 * hold,
    talk: who == 'b',
    turn: turnB,
    nod: nodB,
    seed: 2,
  );
  if (hold > 0) {
    // Both hands meet half way, and are pressed now and then.
    final y = 1.3 + .02 * math.sin(t * 1.4);
    // With a little room between them for both arms.
    final room = (one.pos - two.pos).unit * (.1 * hold);
    one = one.copyWith(
      pos: one.pos + room,
      handRight: V3(.78, y, .66),
      grip: hold,
      busy: 1,
    );
    two = two.copyWith(
      pos: two.pos - room,
      handLeft: V3(-.78, y, .66),
      grip: hold,
      busy: 1,
    );
  }
  final bodies = <Body>[];
  if (phone > 0) {
    final (held, thing) = _inHands(two, 'passenger_phone', take: phone, up: .1);
    two = held;
    bodies.add(thing);
  }
  return _cut(actors: [one, two], bodies: bodies);
}

/// The others in their seats, those of [who], each with something to do.
Moment _passengerOthers(
  _Bus view,
  double t, {
  List<int> who = const [0, 1, 2, 3, 4, 5, 6, 7, 8],
  String says = '',
  Map<int, double> turns = const {},
}) {
  final actors = <Actor>[], bodies = <Body>[];
  for (final i in who) {
    final (ours, s) = _passengerSeats[i];
    final beat = i == 4 ? math.sin(t * 5.2) : 0.0;
    var p = _passengerOn(
      _passengerFolk[i],
      view,
      ours,
      s,
      t,
      seed: i * 1.3,
      talk: says == 'The woman' && i == 1 || says == 'The man' && i == 2,
      // One nods in his sleep, one to her music, one looks out all the time.
      nod: i == 3
          ? .34 + .05 * math.sin(t * .9)
          : i == 4
          ? .1 + .09 * beat
          : i == 1
          ? .16
          : 0,
      roll: i == 3
          ? .22
          : i == 4
          ? .06 * math.sin(t * 2.6)
          : 0,
      turn:
          turns[i] ??
          (i == 5
              ? (ours ? -1 : 1) * 1.05
              : i == 3
              ? 0
              : .3 * math.sin(t * .4 + i * 2)),
    );
    if (i == 3) p = p.copyWith(asleep: true);
    if (i == 1 || i == 2) {
      final (held, thing) = _inHands(
        p,
        i == 1 ? 'passenger_box' : 'passenger_case',
        drop: i == 1 ? .3 : .45,
      );
      p = held;
      bodies.add(thing);
    }
    actors.add(p);
  }
  return _cut(actors: actors, bodies: bodies);
}

/// All that is in [all], together.
Moment _passengerAll(List<Moment> all) => _cut(
  actors: [for (final m in all) ...m.actors],
  bodies: [for (final m in all) ...m.bodies],
  air: [for (final m in all) ...m.air],
);

// --- what is seen in the glass -------------------------------------------------------------

/// [p] as glass gives it back: pale, and one can see through it. Only what is
/// higher than [low].
Body _passengerGhost(
  Actor p, {
  double alpha = .62,
  double low = 0,
  double pale = .28,
}) {
  final out = <Poly>[];
  for (final q in p.faces(null)) {
    if (q.n.z < -.12) continue;
    final at = [
      for (var i = 0; i < q.pts.length; i += 3)
        V3(q.pts[i], q.pts[i + 1], q.pts[i + 2]),
    ];
    if (at.every((v) => v.y < low)) continue;
    final made = Poly.from(
      at,
      at.first - q.n,
      Color.lerp(
        Color(q.argb),
        const Color(0xFFA8CCF8),
        pale,
      )!.withValues(alpha: alpha),
      q.finish,
    );
    if (made != null) out.add(made);
  }
  return Body(out);
}

/// Boxes in the glass, as pale as the people.
Body _passengerPale(List<Box> all, double x, double z, {double alpha = .6}) {
  final out = <Poly>[];
  for (final b in all) {
    addBox(
      out,
      V3(x + b.x0, b.y0, z + b.z0),
      V3(x + b.x1, b.y1, z + b.z1),
      Color.lerp(
        b.color,
        const Color(0xFFA8CCF8),
        .22,
      )!.withValues(alpha: alpha),
      finish: b.glow ? Finish.glow : Finish.lit,
      bottom: false,
    );
  }
  return Body([
    for (final q in out)
      if (q.n.z > -.1) q,
  ]);
}

/// Just behind the glass.
const _passengerGlassZ = -3.5;

/// What the window across shows of the two: {b} on the one seat, and the other
/// one with nobody on it.
List<Body> _passengerMirrored(
  double t,
  AvatarConfig b, {
  Mood? mood,
  double alpha = .62,
  bool phone = false,
  bool here = true,
}) {
  var p = _sits(
    b,
    -.85,
    _passengerGlassZ,
    0,
    t,
    seed: 2,
  ).copyWith(mood: mood ?? Mood.calm);
  final bodies = <Body>[
    for (final x in [.85, -.85])
      _passengerPale(
        _passengerSeat(x, _passengerRed),
        0,
        _passengerGlassZ - .1,
        alpha: alpha,
      ),
  ];
  if (phone) {
    final (held, _) = _inHands(p, 'passenger_phone', up: .1);
    p = held;
  }
  if (here) bodies.add(_passengerGhost(p, alpha: alpha + .1, low: .7));
  return bodies;
}

/// The mirror over the driver, with [c] in it, as big as a face in a mirror.
Body _passengerInMirror(
  AvatarConfig c,
  Mood mood,
  double t, {
  double alpha = 1,
  double nod = 0,
}) {
  const s = .78, x = .75, y = 3.72, z = -3.2;
  final p = _stands(
    c,
    0,
    0,
    .12 * math.sin(t * .5),
    t,
    nod: nod,
  ).copyWith(mood: mood);
  final out = <Poly>[];
  for (final q in p.faces(null)) {
    if (q.n.z < .1) continue;
    final at = [
      for (var i = 0; i < q.pts.length; i += 3)
        V3(
          x + q.pts[i] * s,
          y + (q.pts[i + 1] - 2.2) * s,
          z + q.pts[i + 2] * .12,
        ),
    ];
    // Only what fits into the frame.
    if (at.any((v) => v.y < 3.06 || v.y > 4.42)) {
      if (at.every((v) => v.y < 3.06) || at.every((v) => v.y > 4.42)) continue;
    }
    final cut = [for (final v in at) V3(v.x, v.y.clamp(3.06, 4.4), v.z)];
    final made = Poly.from(
      cut,
      cut.first - const V3(0, 0, 1),
      Color(q.argb).withValues(alpha: alpha),
      q.finish,
    );
    if (made != null) out.add(made);
  }
  return Body(out);
}

// --- the city that goes by --------------------------------------------------------------------

void _passengerQuad(
  List<Poly> out,
  double x0,
  double x1,
  double y0,
  double y1,
  double z,
  int c, {
  bool glow = true,
  double alpha = 1,
}) {
  final q = Poly.from(
    [V3(x0, y0, z), V3(x0, y1, z), V3(x1, y1, z), V3(x1, y0, z)],
    V3(x0, y0, z - 1),
    Color(0xFF000000 | c).withValues(alpha: alpha),
    glow ? Finish.glow : Finish.flat,
  );
  if (q != null) out.add(q);
}

/// First in what goes by, and never seen: with it all of that is sorted among
/// the things of the room.
Poly _passengerFirst(double z) => Poly.from(
  [V3(0, -3, z), V3(.1, -3, z), V3(.1, -3, z + .1)],
  V3(0, -4, z),
  const Color(0xFF000000),
)!;

/// Houses, trees and lamps behind the side windows, [gone] metres on: to the
/// left, or with [right] to the right. Nothing stands near [free].
Body _passengerCity(
  double gone, {
  bool right = false,
  double? free,
  bool dawn = false,
  bool lonely = false,
}) {
  final out = <Poly>[_passengerFirst(-5)];
  double at(double home, double span, double k) =>
      (home + (right ? gone : -gone) * k) % span - span / 2;
  void box(double x, double z, double w, double y0, double y1, int c) => addBox(
    out,
    V3(x - w / 2, y0, z - .6),
    V3(x + w / 2, y1, z),
    Color(0xFF000000 | c),
    bottom: false,
  );
  if (!lonely) {
    for (var i = 0; i < 8; i++) {
      final x = at(i * 8.0, 64, .8);
      if (free != null && (x - free).abs() < 8.4) continue;
      final h = 5.4 + 3.4 * _rnd(i, 3.7);
      box(
        x,
        -14,
        6.4,
        -1,
        h,
        dawn
            ? const [0xA8748C, 0xC98A86, 0x8A76A8][i % 3]
            : const [0x3A4A86, 0x6A4470, 0x2E6A78][i % 3],
      );
      for (var f = 0; f < 3; f++) {
        for (var n = 0; n < 2; n++) {
          final lit = (i * 5 + n * 3 + f) % 4 != 0;
          _passengerQuad(
            out,
            x - 1.9 + n * 2.3,
            x - .5 + n * 2.3,
            .9 + f * 2.1,
            2.2 + f * 2.1,
            -13.96,
            lit ? (dawn ? 0xFFF0D0 : 0xFFD98A) : 0x242C56,
          );
        }
      }
    }
  }
  for (var i = 0; i < 4; i++) {
    final x = at(i * 14.0 + 3, 56, 1.3);
    if (free == null || (x - free).abs() > 5.6) {
      box(x, -7.4, .14, 0, 4.4, 0x8C93A3);
      _passengerQuad(out, x - .5, x + .5, 4.1, 4.5, -7.3, 0xFFF3C0);
      _passengerQuad(
        out,
        x - 1.3,
        x + 1.3,
        3.3,
        5.2,
        -7.35,
        0xFFD98A,
        alpha: .16,
      );
    }
    final y = at(i * 14.0 + 9, 56, 1.15);
    if (free != null && (y - free).abs() < 6.4) continue;
    box(y, -8.8, .3, 0, 1.6, 0x4A3A44);
    box(y, -8.6, 2.2, 1.4, 3.2, dawn ? 0x6A9A78 : 0x2A5A58);
  }
  return Body(out);
}

/// The road and what stands along it, coming toward us through the windscreen
/// or, with [behind], running away from the back window.
Body _passengerRoad(double gone, {bool behind = false, bool dawn = false}) {
  final near = behind ? -11.0 : -6.0;
  final out = <Poly>[_passengerFirst(near)];
  double at(double home, double span) =>
      near - (home + (behind ? gone : -gone)) % span;
  for (var i = 0; i < 10; i++) {
    final z = at(i * 4.6, 46);
    final q = Poly.from(
      [
        V3(-.16, .03, z),
        V3(.16, .03, z),
        V3(.16, .03, z - 1.8),
        V3(-.16, .03, z - 1.8),
      ],
      V3(0, -1, z),
      const Color(0xFFF4EBC8),
      Finish.glow,
    );
    if (q != null) out.add(q);
  }
  for (final s in [-1.0, 1.0]) {
    for (var i = 0; i < 4; i++) {
      final z = at(i * 11.5 + (s > 0 ? 5 : 0), 46), x = s * 5.6;
      addBox(
        out,
        V3(x - .08, 0, z - .08),
        V3(x + .08, 5, z + .08),
        const Color(0xFF8C93A3),
        bottom: false,
      );
      addBox(
        out,
        V3(math.min(x, x - s * 1.4), 5, z - .1),
        V3(math.max(x, x - s * 1.4), 5.24, z + .1),
        const Color(0xFFFFF0B8),
        finish: Finish.glow,
      );
    }
    for (var i = 0; i < 5; i++) {
      final z = at(i * 9.2 + 3, 46), h = 5 + 5 * _rnd(i + (s > 0 ? 9 : 0), 3.3);
      final x0 = s > 0 ? 8.0 : -14.0;
      addBox(
        out,
        V3(x0, -.5, z - 5),
        V3(x0 + 6, h, z),
        Color(
          0xFF000000 |
              (dawn
                  ? const [0xA8748C, 0xC98A86, 0x8A76A8][i % 3]
                  : const [0x3A4A86, 0x6A4470, 0x2E6A78][i % 3]),
        ),
        bottom: false,
      );
      for (var f = 0; f < 2; f++) {
        final e = s > 0 ? 7.96 : -7.96;
        final q = Poly.from(
          [
            V3(e, 1.2 + f * 2, z - 1),
            V3(e, 2.5 + f * 2, z - 1),
            V3(e, 2.5 + f * 2, z - 3.4),
            V3(e, 1.2 + f * 2, z - 3.4),
          ],
          V3(e + s, 2, z),
          Color(dawn ? 0xFFFFF0D0 : 0xFFFFD98A),
          Finish.glow,
        );
        if (q != null) out.add(q);
        _passengerQuad(
          out,
          x0 + 1 + f * 2.4,
          x0 + 2.4 + f * 2.4,
          1.2,
          2.6,
          z + .02,
          (i + f).isEven ? 0xFFD98A : 0x242C56,
        );
      }
    }
  }
  return Body(out);
}

/// Lights that slide along the windows of the aisle, [gone] metres on.
Body _passengerSlides(double gone) {
  final out = <Poly>[_passengerFirst(-5)];
  for (final s in [-1.0, 1.0]) {
    for (var i = 0; i < 9; i++) {
      final z = 7 - (i * 1.75 + gone * (i % 3 == 0 ? 1.3 : .8)) % 15.6;
      // Not over the pillars.
      final k = (z + 8.5) % 3.6;
      if (k > 2.5 || z < -8.4) continue;
      final y = 2.0 + 1.2 * _rnd(i + (s > 0 ? 20 : 0), 4.1);
      final x = s * 3.29;
      final q = Poly.from(
        [
          V3(x, y, z),
          V3(x, y + (i % 3 == 0 ? .3 : .55), z),
          V3(x, y + (i % 3 == 0 ? .3 : .55), z + .6),
          V3(x, y, z + .6),
        ],
        V3(x + s, y, z),
        Color(i % 3 == 0 ? 0xFFFFF3C0 : 0xFFE8B868),
        Finish.glow,
      );
      if (q != null) out.add(q);
    }
  }
  return Body(out);
}

// --- the places ---------------------------------------------------------------------------------

/// How fast it goes, in metres a second.
const _passengerPace = 6.0;

_Place? _passengerPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  const inside = _Walls(10, -2.4, 5.2, 0x46567C, 0x3C8088, 0x6A7698, 0x525E82);
  const aisle = _Walls(3.45, -9, 5.2, 0x46567C, 0x3C8088, 0x6A7698, 0x525E82);
  final floor = <_Patch>[
    ..._boards(10, -2.4, 0x5C6684, 0x566080, 0x464E68),
    (-10, .1, 10, .24, 0xFFC94D),
    (-10, 1.7, 10, 1.84, 0xFFC94D),
  ];
  final run = <_Patch>[
    (-3.45, -9, 3.45, 9, 0x5C6684),
    (-1.3, -9, 1.3, 9, 0x6C7898),
    (-1.36, -9, -1.24, 9, 0xFFC94D),
    (1.24, -9, 1.36, 9, 0xFFC94D),
    for (var i = 0; i < 9; i++)
      (-1.2, -8.6 + i * 2, 1.2, -8.5 + i * 2, 0x5C6684),
    (-60, -60, 60, -9.2, 0x2A2E44),
    (-5, -60, 5, -9.2, 0x343A54),
  ];
  if (has('passenger_awall')) {
    return _Place(
      'passengerSide',
      walls: inside,
      patches: floor,
      glows: const [(0, .4, 4.0, 0xFFE9B8, .5), (6, .4, 3.0, 0xFFE9B8, .4)],
      moves: (t, s) => [
        _passengerCity(t * _passengerPace, lonely: s.gloom > .5),
      ],
    );
  }
  if (has('passenger_bwall')) {
    if (identical(s, _passengerShopOne)) {
      return _Place(
        'passengerAcrossShop',
        walls: inside,
        patches: floor,
        glows: const [(0, 0, 4.0, 0xFFB0CC, .6)],
        moves: (t, s) {
          final x = -11.0 + t * 1.15;
          return [
            _passengerCity(t * 1.6, right: true, free: x),
            _passengerAtShop(x),
          ];
        },
      );
    }
    return _Place(
      'passengerAcross',
      walls: inside,
      patches: floor,
      glows: const [(0, .4, 4.0, 0xFFE9B8, .5), (-5, .4, 3.0, 0xFFE9B8, .4)],
      moves: (t, s) => [
        _passengerCity(t * _passengerPace, right: true, lonely: s.gloom > .3),
      ],
    );
  }
  if (has('passenger_rearwall') || has('passenger_dawnrearwall')) {
    final dawn = has('passenger_dawnrearwall');
    return _Place(
      'passengerAisle$dawn',
      walls: aisle,
      patches: run,
      glows: const [
        (0, -5, 2.6, 0xFFE9B8, .6),
        (0, 0, 2.6, 0xFFE9B8, .6),
        (0, 5, 2.6, 0xFFE9B8, .6),
      ],
      moves: (t, s) => [
        _passengerRoad(dawn ? 3 : t * _passengerPace, behind: true, dawn: dawn),
        if (!dawn) _passengerSlides(t * _passengerPace),
      ],
    );
  }
  if (has('passenger_frontwall')) {
    return _Place(
      'passengerAhead',
      walls: const _Walls(
        3.45,
        -4,
        5.2,
        0x3C4A6A,
        0x34628A,
        0x525E82,
        0x46567C,
      ),
      patches: const [
        (-3.45, -4, 3.45, 9, 0x5C6684),
        (-60, -60, 60, -4.2, 0x2A2E44),
        (-5, -60, 5, -4.2, 0x343A54),
      ],
      glows: const [(0, -9, 4, 0xFFF3C0, .9), (0, -14, 5, 0xFFF3C0, .6)],
      moves: (t, s) => [_passengerRoad(t * _passengerPace)],
    );
  }
  if (has('passenger_homewall')) {
    return _Place(
      'passengerHome',
      walls: const _Walls(
        8.6,
        -3.4,
        5.4,
        0xFBE3B4,
        0xFFF9EC,
        0xFFF6E2,
        0xE0B070,
        stripe: 0xFDEBC6,
      ),
      patches: [
        ..._boards(8.6, -3.4, 0xD9A679, 0xD19E70, 0xBF8D5C),
        ..._carpet(0, .2, 3.4, 1.7, 0x7FB6A6, 0xFFF6E2),
        ..._sunOn(0, -2.2, 0xFFE2A8),
      ],
      things: const [
        On('curtainsun', 0, -3.1),
        On('wallclock', -2.9, -3.2),
        On('photos', 3.2, -3.18),
        On('stove', -4.6, -2.5),
        On('counter', -6.6, -2.6),
        On('hangpots', -5.4, -3.2, y: .4),
        On('fridge', 5.6, -2.6),
        On('frames', 7.4, -3.18),
        On('floorplant', 3.6, -2.7),
        On('floorplant', -8.0, 1.0),
        On('cabinet', 8.0, .4, r: -_pi / 2),
        On('pendant', 0, -.2),
        On('cat', 2.9, 1.7, r: -.6, k: .8),
      ],
    );
  }
  if (!s.set.any((o) => o.id.startsWith('passenger_'))) return null;
  final day = !s.dark, rain = s.rain;
  final shop = has('passenger_shopfront');
  return _Place(
    'passengerStreet$day$rain$shop',
    patches: [
      // The far pavement, the road, and ours.
      (-60, -30, 60, -9.6, 0x6A7080),
      (-60, -9.6, 60, -9.3, 0x8C93A3),
      (-60, -9.3, 60, -.9, 0x3A3E4B),
      for (var i = 0; i < 16; i++)
        (-32.0 + i * 4, -5.4, -30.0 + i * 4, -5.2, 0xE4E0C8),
      (-60, -.9, 60, -.6, 0x9AA1B2),
      (-60, -.6, 60, 12, 0x6A7080),
      for (var i = 0; i < 26; i++)
        (-26.0 + i * 2, -.6, -25.95 + i * 2, 12, 0x5A6070),
      (-60, 1.6, 60, 1.65, 0x5A6070),
      if (rain)
        for (var i = 0; i < 6; i++)
          (-1.2, -8.8 + i * 1.3, 2.2, -8.1 + i * 1.3, 0xD8DCE6),
      if (!day) ...[
        (-4.4, 1.9, -2.6, 2.5, 0x7A8AC0),
        (3.6, 2.6, 5.2, 3.1, 0x7A8AC0),
        (-9.0, -3.4, -6.4, -2.8, 0x56649A),
        (5.8, -4.2, 8.8, -3.5, 0x56649A),
      ],
    ],
    things: [
      if (!shop) ...const [
        On('fcafe', 0, -11.6),
        On('fhouse1', -9.4, -11.6),
        On('fhouse2', 9.4, -11.6),
      ],
      const On('fhouse2', -17.4, -11.6),
      const On('fhouse1', 17.4, -11.6),
      const On('fhouse1', -25.4, -11.6),
      const On('fhouse2', 25.4, -11.6),
      const On('lamppost', -13.2, -10.2),
      const On('lamppost', 5.6, -10.2),
      const On('lamppost', -5.4, -10.2),
      const On('lamppost', 13.4, -10.2),
      const On('pottree', -11.2, -10.3),
      const On('pottree', 11.4, -10.3),
      const On('hydrant', -7.6, -10.1),
      const On('mailbox', 7.8, -10.2),
      const On('bike', 3.6, -10.6),
      const On('car2', 15.2, -8.2),
      const On('car3', -16.4, -8.2),
      const On('lamppost', -9.6, .1),
      const On('lamppost', 11.6, .1),
      const On('trash', 10.4, .2),
      const On('planter', -11.4, .4),
      const On('flowertub', 13.2, .4),
    ],
    glows: [
      if (!rain) const (-6.6, .6, 2.4, 0xFFD890, .4),
      if (!rain && !shop) const (7.4, .8, 2.8, 0xFFF0C8, .5),
      if (shop) const (0, -9.4, 5.0, 0xFF8FB8, .6),
    ],
    far: (s) => _town(s, at: 25, tall: 12, lit: .55),
    moves: (t, s) => [
      if (day) ..._clouds(t, c: 0xFFD8C8),
      if (day) ..._birds(t),
    ],
  );
}

/// The pink shop on the far side of the glass, [x] along.
Body _passengerAtShop(double x) => Body([
  _passengerFirst(-5),
  for (final q in _stand(On('passenger_shopfront', x, -9.4, k: .92))) q,
]);

// --- in the street ----------------------------------------------------------------------------------

/// What the bus says it goes to, in small lights.
Body _passengerSign(double x, double z) {
  const word = 'RETURN', dot = .062;
  final out = <Poly>[];
  var at = x + 1.2 - (word.length * 3 + 2 + word.length - 1) * dot / 2;
  for (var i = 0; i < word.length; i++) {
    final rows = _dots[word[i]]!;
    for (final (down, row) in rows.indexed) {
      for (var n = 0; n < row.length; n++) {
        if (row[n] != '1') continue;
        _passengerQuad(
          out,
          at + n * dot,
          at + (n + 1) * dot,
          3.92 - down * dot,
          3.92 - (down - 1) * dot,
          z + 1.01,
          0xFFB648,
        );
      }
    }
    at += (rows.first.length + 1) * dot;
  }
  return Body(out);
}

/// The bus in the street, [x] along, its light on the road before it. [shut]
/// is how far the doors are closed.
List<Body> _passengerRolls(double x, {double shut = 1, double z = -2.2}) {
  final beam = <Poly>[];
  for (final (w, a) in const [(1.0, .2), (1.7, .12)]) {
    final q = Poly.from(
      [
        V3(x + 5.6, .02, z - w * .5),
        V3(x + 5.6, .02, z + w * .5),
        V3(x + 13, .02, z + w * 1.5),
        V3(x + 13, .02, z - w * 1.5),
      ],
      V3(x + 6, -1, z),
      const Color(0xFFFFF3C0).withValues(alpha: a),
      Finish.glow,
    );
    if (q != null) beam.add(q);
  }
  return [
    _prop(On('passenger_bus', x, z)),
    _prop(On('passenger_busside', x, z)),
    _passengerSign(x, z),
    Body(beam),
    if (shut > .02)
      _prop(On('passenger_doors', x + 3.8 + .9 * (1 - shut), z + .9)),
  ];
}

/// Riding in the bus that is [x] along, on seat [s], seen through the window.
Actor _passengerRiding(
  AvatarConfig c,
  double x,
  double s,
  double t, {
  double z = -2.2,
  double turn = 0,
  double wave = 0,
  double seed = 0,
}) => _stands(
  c,
  x + s,
  z - .15,
  0,
  t,
  y: 1.14,
  sit: 1,
  knee: 1,
  reach: .2 + 1.5 * wave,
  left: 0,
  turn: turn,
  seed: seed,
);

// --- the film ---------------------------------------------------------------------------------------

const _passengerSideSet = [
  On('passenger_seatsa', 0, -1.4),
  On('passenger_poles', 0, .9),
  On('passenger_cab', 0, -1.2),
];
const _passengerNearSet = [On('passenger_seatsa', 0, -1.4)];
const _passengerAcrossSet = [
  On('passenger_seatsb', 0, -1.4),
  On('passenger_oursback', 0, 2.8),
];
const _passengerStandSet = [On('passenger_seatsb', 0, -1.4)];
const _passengerAisleSet = [
  On('passenger_rows', 0, 0),
  On('passenger_rearbench', 0, 0),
];
const _passengerDawnSet = [
  On('passenger_rowsdawn', 0, 0),
  On('passenger_rearbench', 0, 0),
];
const _passengerDriveSet = [
  ..._passengerAisleSet,
  On('passenger_driving', 1.7, 5.6),
];
const _passengerAheadSet = [
  On('passenger_front', 0, 0),
  On('passenger_driver', 0, -1.4),
  On('passenger_mirror', 0, -3.4),
];
const _passengerStreet = [
  On('passenger_stop', 6.0, -.2),
  On('passenger_shelter', -7.4, .3),
];

/// The driver at his wheel, seen from behind.
Actor _passengerSteers(
  double t,
  String who, {
  double turn = 0,
  double nod = 0,
}) {
  final p = _sits(
    _passengerDriver,
    -1.7,
    -1.4,
    _pi,
    t,
    talk: who == 'Driver',
    turn: turn,
    nod: nod,
  );
  final way = .06 * math.sin(t * .9);
  return p.copyWith(
    handLeft: V3(-.42, 1.38 + way, .78),
    handRight: V3(.42, 1.38 - way, .78),
    grip: 1,
    busy: 1,
  );
}

final FilmShot _passengerBoard = _taleShot(
  light: _passengerNight,
  set: _passengerStreet,
  seconds: 25,
  title: 'The Eleventh Passenger',
  kicker: 'A story about losing someone',
  from: const Shot(-2.4, -2, -.4, .14, 15, y: 2.6),
  to: const Shot(2.2, -.8, .16, .08, 8.6, y: 2.0),
  lines: const [
    FilmLine(6, '', 'This is a story about losing someone.'),
    FilmLine(11.5, '', 'Eleven forty-nine at night. The last bus.'),
    FilmLine(17, 'b', 'Come on, {a}. It will not wait.'),
  ],
  act: (t, a, b, who) {
    final x = -30 + 30 * _ease(-3, 8, t);
    // Across the pavement, and in at the door.
    List<Actor> boards(
      AvatarConfig c,
      double from,
      double start,
      double there,
    ) => t > there + 2.2
        ? const []
        : [
            _roams(
              c,
              [
                (start, Offset(from, 2.3)),
                (there - 1.5, const Offset(2.2, 2.3)),
                (there, const Offset(3.8, .5)),
                (there + 2.2, const Offset(3.8, -2.3)),
              ],
              t,
              talk: who == 'b' && identical(c, b),
            ),
          ];
    return _cut(
      actors: [
        ...boards(b, -6.4, 9, 19),
        ...boards(a, -8.2, 9, 21.4),
        // Some of the nine, in the light behind the glass.
        _passengerRiding(_passengerFolk[1], x, -2.65, t, turn: .3),
        _passengerRiding(_passengerFolk[5], x, .85, t, seed: 2),
        _passengerRiding(_passengerDriver, x, 4.75, t, turn: .8, seed: 1),
      ],
      bodies: _passengerRolls(x, shut: 1 - _ease(8.4, 9.4, t)),
    );
  },
);

/// Up the aisle to a seat of the two, and down on it.
Actor _passengerTakes(
  AvatarConfig c,
  double seat,
  double start,
  double there,
  double t,
  String who,
  String me,
) {
  final (x, z, face) = _passengerSpot(_Bus.aisle, true, seat);
  final sat = there + 1.0;
  if (t < sat) {
    return _roams(
      c,
      [
        (start, Offset(-.1, z + 5.6)),
        (there - 1.1, Offset(-.1, z)),
        (there, Offset(x - .9, z)),
      ],
      t,
      then: face,
    );
  }
  return _passengerRises(
    c,
    x,
    z,
    face,
    t,
    up: 1 - _ease(sat, sat + .9, t),
    talk: who == me,
    turn: me == 'a'
        ? .75 * _ease(sat + 1, sat + 2, t)
        : -.75 * _ease(sat + 1, sat + 2, t),
    seed: me == 'a' ? 0 : 2,
  );
}

final FilmShot _passengerSeated = _taleShot(
  light: _passengerAisle,
  set: _passengerAisleSet,
  seconds: 25,
  from: const Shot(.2, -3.4, -.06, .26, 10.6, y: 2.0),
  to: const Shot(1.9, -.7, -.62, .1, 5.2, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'Nine others were already sitting inside.'),
    FilmLine(7, '', '{a} and {b} took two seats side by side.'),
    FilmLine(13, 'b', 'Just in time.'),
    FilmLine(18.5, 'a', 'I would not miss it.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(
      _Bus.aisle,
      t,
      who: const [0, 1, 2, 3, 5, 6, 8],
      turns: {1: .7 * _pulse(1, 6, t), 2: .8 * _pulse(2, 7, t)},
    ),
    _cut(
      actors: [
        _passengerTakes(a, -.85, .6, 6.2, t, who, 'a'),
        _passengerTakes(b, .85, .6, 7.0, t, who, 'b'),
      ],
    ),
  ]),
);

/// The driver looking our way, with one ticket held up in his hand.
(Actor, Body) _passengerTears1(double t, String who, {double turn = 0}) =>
    _inHands(
      _sits(
        _passengerDriver,
        1.7,
        5.6,
        0,
        t,
        talk: who == 'Driver',
        turn: turn,
      ),
      'passenger_ticket',
      take: _ease(3.4, 5.2, t),
      up: .28 * _pulse(5.4, 11.5, t),
      r: 0,
      k: 1.15,
      from: const On('passenger_ticket', .75, 5.7, y: 1.35, r: 0),
    );

final FilmShot _passengerTicket = _taleShot(
  light: _passengerAisle,
  set: _passengerDriveSet,
  seconds: 25,
  from: const Shot(1.4, 5.2, .3, .1, 5.0, y: 1.9),
  to: const Shot(.7, 3.0, -.2, .16, 6.8, y: 2.0),
  lines: const [
    FilmLine(1.2, '', 'The driver looked nervous.'),
    FilmLine(6.5, '', 'He tore off one ticket. Only one.'),
    FilmLine(12.5, 'Driver', 'Seven. Eight. Nine.'),
    FilmLine(19, 'Driver', 'Ten. Good. Ten of you.'),
  ],
  act: (t, a, b, who) {
    final (driver, ticket) = _passengerTears1(
      t,
      who,
      // Over his shoulder, counting them one by one.
      turn:
          .35 * math.sin(t * 1.3) * (1 - _ease(4, 5, t)) -
          (.7 + .2 * math.sin(t * 2.4)) *
              _ease(11.8, 12.6, t) *
              (1 - _ease(21.5, 22.5, t)),
    );
    return _passengerAll([
      _passengerOthers(_Bus.aisle, t, who: const [1, 2, 3, 5]),
      _passengerTwo(_Bus.aisle, t, a, b, who, turnA: .6, turnB: .3),
      _cut(actors: [driver], bodies: [ticket]),
    ]);
  },
);

final FilmShot _passengerHands = _taleShot(
  light: _passengerInside,
  set: _passengerSideSet,
  seconds: 25,
  from: const Shot(3.2, -1.2, -.6, .12, 8.6, y: 2.0),
  to: const Shot(0, -1.0, .12, .12, 4.2, y: 1.75),
  lines: const [
    FilmLine(1.2, 'b', 'The driver keeps looking over here.'),
    FilmLine(7, 'a', 'At you. He keeps looking at you.'),
    FilmLine(13, 'b', 'Give me your hand. I like night buses.'),
    FilmLine(19, 'a', 'I remember.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.side, t, who: const [0, 6]),
    _passengerTwo(
      _Bus.side,
      t,
      a,
      b,
      who,
      hold: _ease(14.5, 16, t),
      turnA: .75,
      turnB: .9 - 1.6 * _ease(5.6, 7.2, t),
    ),
    _cut(
      actors: [
        _sits(
          _passengerDriver,
          8.1,
          -1.2,
          _pi / 2,
          t,
          turn: -1.2 * (_pulse(.6, 3.6, t) + _pulse(5, 9, t)),
        ),
      ],
    ),
  ]),
);

final FilmShot _passengerMessage = _taleShot(
  light: _passengerAcross,
  set: _passengerAcrossSet,
  seconds: 25,
  from: const Shot(1.0, -.4, .34, .16, 9.0, y: 2.0),
  to: const Shot(-.5, 1.4, -.12, .26, 5.4, y: 1.9),
  chat: const [
    FilmLine(
      5.5,
      'Unknown',
      'There are eleven passengers. Find the one who doesn\u2019t belong.',
    ),
  ],
  lines: const [
    FilmLine(1.2, '', 'A message, from a number nobody knew.'),
    FilmLine(12, 'b', 'Eleven? {a}, look at this.'),
    FilmLine(19, 'a', 'The driver said ten.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.across, t, who: const [1, 3, 2]),
    _passengerTwo(
      _Bus.across,
      t,
      a,
      b,
      who,
      phone: _ease(1.4, 3, t),
      nodB: .22 * (1 - _ease(11, 12, t)),
      turnB: -.8 * _ease(11.6, 12.6, t),
      turnA: .85 * _ease(12.6, 13.8, t),
    ),
    // Nobody remarks on it yet.
    _cut(bodies: _passengerMirrored(t, b, alpha: .46, phone: t > 2)),
  ]),
);

final FilmShot _passengerCount = _taleShot(
  light: _passengerAisle,
  set: _passengerAisleSet,
  seconds: 25,
  from: const Shot(.2, -.6, .3, .12, 6.0, y: 2.0),
  to: const Shot(.1, -2.8, -.14, .3, 9.8, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'Nine others. Then me. Ten.'),
    FilmLine(7.5, 'b', 'And you. Eleven.'),
    FilmLine(13.5, 'a', 'So the driver counted wrong.'),
    FilmLine(19.5, 'b', 'He counted very slowly.'),
  ],
  act: (t, a, b, who) {
    // {b} stands in the aisle and points at one after the other.
    final counts = _ease(1.4, 2.2, t) * (1 - _ease(6, 7, t));
    final you = _ease(7.4, 8.2, t) * (1 - _ease(11, 12, t));
    final away = _pi + .75 * math.sin(t * 1.15) * counts;
    final two =
        _stands(
          b,
          .1,
          -.2,
          turnToward(away, _pi / 2 + .75, _ease(6.4, 7.4, t)),
          t,
          talk: who == 'b',
          nod: .06,
          seed: 2,
        ).copyWith(
          reach: 1.35 * math.max(counts, you * .9),
          leftArm: 0,
          rightArm: 1,
        );
    return _passengerAll([
      _passengerOthers(_Bus.aisle, t, who: const [0, 1, 2, 3, 5, 6, 8]),
      _cut(
        actors: [
          _passengerOn(
            a,
            _Bus.aisle,
            true,
            -.85,
            t,
            talk: who == 'a',
            turn: .6,
          ),
          two,
        ],
      ),
    ]);
  },
);

final FilmShot _passengerQuiet = _taleShot(
  light: _passengerInside,
  set: _passengerSideSet,
  seconds: 24,
  from: const Shot(.6, -1.2, .32, .1, 4.6, y: 1.9),
  to: const Shot(4.4, -1.3, -.86, .13, 7.6, y: 1.9),
  chat: const [FilmLine(3.5, 'Unknown', 'Do not tell the driver.')],
  lines: const [
    FilmLine(1.2, '', 'Then another one.'),
    FilmLine(9, 'a', 'Then we do not tell him.'),
    FilmLine(16, 'b', 'We only watch.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.side, t, who: const [0, 6]),
    _passengerTwo(
      _Bus.side,
      t,
      a,
      b,
      who,
      phone: 1 - _ease(13.5, 15, t),
      nodB: .2 * (1 - _ease(7, 8, t)),
      turnA: .8 * _ease(4, 5, t),
      turnB: -.7 * _pulse(8, 14, t) + 1.0 * _ease(14.5, 16, t),
    ),
    _cut(
      actors: [
        _sits(
          _passengerDriver,
          8.1,
          -1.2,
          _pi / 2,
          t,
          turn: -1.3 * _pulse(15, 22, t),
        ),
      ],
    ),
  ]),
);

final FilmShot _passengerOldWoman = _taleShot(
  light: _passengerAcross,
  set: _passengerAcrossSet,
  seconds: 25,
  from: const Shot(-2.7, -1.5, -.3, .1, 4.2, y: 1.8),
  to: const Shot(-1.3, -.4, .3, .16, 7.2, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'That old woman has a box, taped shut.'),
    FilmLine(7.5, 'a', 'She has not let go of it once.'),
    FilmLine(13.5, 'b', 'What do you hold that tightly?'),
    FilmLine(19, 'a', 'Something you are not ready to open.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(
      _Bus.across,
      t,
      who: const [1, 2, 3],
      turns: {1: -.5 * _pulse(5, 10, t), 2: .7 * _pulse(8, 14, t)},
    ),
    _passengerTwo(
      _Bus.across,
      t,
      a,
      b,
      who,
      turnB: .4 - 1.2 * _ease(12, 13.4, t),
      turnA: .6 * _ease(17.6, 19, t),
    ),
    _cut(bodies: _passengerMirrored(t, b, alpha: .4)),
  ]),
);

final FilmShot _passengerOrdinary = _taleShot(
  light: _passengerAisle,
  set: _passengerAisleSet,
  seconds: 24,
  from: const Shot(-2.2, 3.4, .62, .12, 4.6, y: 1.9),
  to: const Shot(-.6, 1.6, .34, .2, 7.4, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'A man in a suit, with a case.'),
    FilmLine(7, 'b', 'A teenager with headphones.'),
    FilmLine(13, 'a', 'Perfectly ordinary.'),
    FilmLine(18, 'b', 'That is what worries me.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(
      _Bus.aisle,
      t,
      who: const [1, 2, 3, 4, 5],
      // He feels that he is being looked at.
      turns: {2: .3 * math.sin(t * .8) + .7 * _pulse(4, 7, t)},
    ),
    _passengerTwo(
      _Bus.aisle,
      t,
      a,
      b,
      who,
      turnB: .8 - 1.5 * _ease(16.6, 18, t),
      turnA: .9,
    ),
  ]),
);

final FilmShot _passengerSleepers = _taleShot(
  light: _passengerAcross,
  set: _passengerStandSet,
  seconds: 25,
  from: const Shot(2.3, -1.4, -.42, .12, 4.4, y: 1.9),
  to: const Shot(3.5, -1.5, .2, .1, 6.4, y: 2.1),
  lines: const [
    FilmLine(1.2, 'b', 'That man has slept since we got on.'),
    FilmLine(9, 'b', 'And she only looks out of the window.'),
    FilmLine(15, 'a', 'She is looking for somewhere.'),
    FilmLine(20.5, 'b', 'Where?'),
  ],
  act: (t, a, b, who) => _passengerOthers(
    _Bus.across,
    t,
    who: const [3, 5, 8],
    turns: {5: 1.15 - .5 * _pulse(12, 16, t)},
  ),
);

final FilmShot _passengerShopOne = _taleShot(
  light: _passengerAcross,
  set: _passengerAcrossSet,
  seconds: 25,
  from: const Shot(-1.4, -2.4, -.2, .02, 9.4, y: 2.5),
  to: const Shot(.4, -1.4, .24, .1, 6.8, y: 2.1),
  lines: const [
    FilmLine(2, 'b', 'Look. A pink shop with a big heart.'),
    FilmLine(8.5, 'a', 'We bought flowers there once.'),
    FilmLine(14.5, 'b', 'Did we? When?'),
    FilmLine(19.5, 'a', 'A long time ago.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.across, t, who: const [1, 3]),
    _passengerTwo(
      _Bus.across,
      t,
      a,
      b,
      who,
      turnB: .4 - .4 * _ease(3, 8, t) - .8 * _ease(12.6, 14, t),
      turnA: .2 + .6 * _ease(17, 19, t),
    ),
  ]),
);

final FilmShot _passengerShopTwo = _taleShot(
  light: _passengerNight,
  set: const [
    On('passenger_shopfront', 0, -10.4, k: 1.35),
    On('passenger_signal', 7.6, -.2),
  ],
  seconds: 25,
  nerves: .15,
  from: const Shot(-.4, -5, -.24, .06, 15.5, y: 3.6),
  to: const Shot(2.0, -3, .14, .1, 7.6, y: 2.9),
  lines: const [
    FilmLine(1.2, '', 'Some minutes later, the same pink heart.'),
    FilmLine(7.5, 'b', 'Driver, we have passed that shop already.'),
    FilmLine(14, 'Driver', 'The route has not changed.'),
    FilmLine(20, 'Driver', 'The route never changes.'),
  ],
  act: (t, a, b, who) {
    // At a red light, right in front of it.
    final x = -24 + 24 * _ease(-3, 6, t);
    return _cut(
      actors: [
        _passengerRiding(a, x, .7, t, turn: .5, seed: 3),
        _passengerRiding(
          b,
          x,
          2.35,
          t,
          turn: 1.1,
          seed: 2,
          wave: .5 * _pulse(6.6, 12, t),
        ).copyWith(mouth: who == 'b' ? .5 * math.sin(t * 11).abs() : 0),
        _passengerRiding(
          _passengerDriver,
          x,
          4.4,
          t,
          turn: .9 - 1.9 * _ease(12.6, 14, t),
          seed: 1,
        ).copyWith(mouth: who == 'Driver' ? .5 * math.sin(t * 11).abs() : 0),
        _passengerRiding(_passengerFolk[4], x, -2.65, t, seed: 4),
      ],
      bodies: _passengerRolls(x),
    );
  },
);

final FilmShot _passengerThird = _taleShot(
  light: _passengerInside,
  set: _passengerSideSet,
  seconds: 25,
  gloom: .5,
  nerves: .2,
  from: const Shot(.9, -1.0, .3, .16, 3.8, y: 1.8),
  to: const Shot(-.3, -1.2, -.3, .1, 6.2, y: 1.9),
  chat: const [FilmLine(4, 'Unknown', 'One of them has already died.')],
  lines: const [
    FilmLine(1.2, '', 'A third message.'),
    FilmLine(9, 'b', 'Which one? Which one of them?'),
    FilmLine(15, 'a', 'Do not look at them. Look at me.'),
    FilmLine(20.5, 'b', 'All right.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.side, t, who: const [0, 6]),
    _passengerTwo(
      _Bus.side,
      t,
      a,
      b,
      who,
      phone: 1 - _ease(14, 15.4, t),
      hold: _ease(16.4, 18, t),
      nodB: .24 * (1 - _ease(7, 8, t)),
      turnB:
          .9 *
              math.sin((t - 8) * 1.1) *
              _ease(8, 9, t) *
              (1 - _ease(14, 15, t)) -
          .8 * _ease(15.4, 17, t),
      turnA: .8 * _ease(5, 6, t),
    ),
    _cut(actors: [_sits(_passengerDriver, 8.1, -1.2, _pi / 2, t)]),
  ]),
);

/// The one who sleeps, as the glass still has him.
Body _passengerSleepsOn(double t, {double alpha = .72, double x = 2.55}) =>
    _passengerGhost(
      _sits(
        _passengerFolk[3],
        x,
        _passengerGlassZ,
        0,
        t,
        nod: .3 + .05 * math.sin(t * .9),
        roll: .2,
      ).copyWith(asleep: true),
      alpha: alpha,
      low: .7,
    );

final FilmShot _passengerGone = _taleShot(
  light: _passengerAcross,
  set: _passengerAcrossSet,
  seconds: 25,
  gloom: .5,
  nerves: .2,
  from: const Shot(2.7, -1.3, .34, .12, 4.4, y: 1.9),
  to: const Shot(1.0, -.8, -.12, .18, 8.4, y: 1.9),
  shade: (t) => .8 * _flicker(t, 5) + .8 * _flicker(t, 6.6),
  lines: const [
    FilmLine(1.2, '', 'Then the lights began to stutter.'),
    FilmLine(9.5, 'b', 'His seat. {a}, his seat is empty.'),
    FilmLine(16, '', 'The sleeping man was gone.'),
    FilmLine(21, 'b', 'We never stopped.'),
  ],
  act: (t, a, b, who) {
    // {b} jumps up and points at the empty seat.
    final up = _ease(8, 8.9, t);
    final two = _passengerOn(
      b,
      _Bus.across,
      true,
      .85,
      t,
      up: up,
      talk: who == 'b',
      turn: .8 * _ease(8.4, 9.4, t),
      seed: 2,
    );
    final points = _ease(9.2, 10, t) * (1 - _ease(14, 15, t));
    return _passengerAll([
      _passengerOthers(
        _Bus.across,
        t,
        who: [1, if (t < 7.2) 3, 5],
        turns: {5: t < 11 ? 1.05 : 1.05 - 1.9 * _ease(11, 12, t)},
      ),
      _cut(
        actors: [
          _passengerOn(
            a,
            _Bus.across,
            true,
            -.85,
            t,
            turn: .7 * _ease(9.5, 11, t),
          ),
          two.copyWith(reach: two.reach + 1.3 * points, leftArm: 1 - points),
        ],
        // His reflection stays.
        bodies: [if (t >= 7.2) _passengerSleepsOn(t)],
      ),
    ]);
  },
);

final FilmShot _passengerStill = _taleShot(
  light: _passengerAcross,
  set: _passengerStandSet,
  seconds: 25,
  gloom: .4,
  from: const Shot(2.5, -1.6, .34, .08, 7.4, y: 2.0),
  to: const Shot(2.55, -2.2, -.04, .06, 4.4, y: 2.15),
  lines: const [
    FilmLine(1.2, 'a', 'Look at the window.'),
    FilmLine(7, 'b', 'He is still there. In the glass.'),
    FilmLine(13.5, '', 'The seat was empty. The reflection slept on.'),
    FilmLine(20, 'b', 'How can that be?'),
  ],
  act: (t, a, b, who) {
    final up = _ease(6, 7, t) * (1 - _ease(12, 13, t));
    return _passengerAll([
      _passengerOthers(_Bus.across, t, who: const [1]),
      _cut(
        actors: [
          _stands(
            a,
            4.1,
            -.5,
            _pi + .95,
            t,
            talk: who == 'a',
            reach: 1.2 * _pulse(1, 5.6, t),
            left: 0,
          ),
          _walks(
            b,
            const Offset(-.6, .9),
            const Offset(1.0, -.5),
            2.6,
            4.6,
            t,
            then: _pi - .95,
            talk: who == 'b',
          ).copyWith(reach: 1.25 * up, leftArm: 0),
        ],
        bodies: [_passengerSleepsOn(t, alpha: .8)],
      ),
    ]);
  },
);

final FilmShot _passengerAngry = _taleShot(
  light: _passengerAhead,
  set: _passengerAheadSet,
  seconds: 25,
  from: const Shot(-.2, -2.0, .2, .1, 8.6, y: 2.2),
  to: const Shot(.5, -1.6, -.32, .14, 5.8, y: 2.0),
  lines: const [
    FilmLine(1.2, 'The man', 'Stop this bus! Let me off!'),
    FilmLine(7.5, 'Driver', 'Not before your stop.'),
    FilmLine(13.5, 'b', 'Is it you who sends these messages?'),
    FilmLine(19.5, 'The man', 'Me? I do not even know why I am here.'),
  ],
  act: (t, a, b, who) {
    final fist = _pulse(2, 6.6, t) * (.7 + .3 * math.sin(t * 9));
    return _cut(
      actors: [
        _passengerSteers(
          t,
          who,
          turn: -.9 * _ease(6.4, 7.6, t) * (1 - _ease(12, 13, t)),
        ),
        _roams(
          _passengerFolk[2],
          [
            (0, const Offset(.9, 2.2)),
            (1.9, const Offset(.55, -.9)),
            (12.4, const Offset(.55, -.9)),
            (13.4, const Offset(.6, -.85)),
          ],
          t,
          then: t < 12.4 ? -_pi / 2 : 1.25,
          talk: who == 'The man',
        ).copyWith(reach: 1.1 * fist, leftArm: 0),
        _walks(
          b,
          const Offset(2.2, 3.2),
          const Offset(2.3, -.2),
          8.6,
          11.2,
          t,
          then: -_pi / 2 - .5,
          talk: who == 'b',
        ),
      ],
    );
  },
);

final FilmShot _passengerTears = _taleShot(
  light: _passengerAcross,
  set: _passengerStandSet,
  seconds: 25,
  gloom: .35,
  from: const Shot(-1.8, -1.2, .4, .14, 6.8, y: 1.9),
  to: const Shot(-2.2, -1.3, -.22, .12, 4.1, y: 1.7),
  lines: const [
    FilmLine(1.2, '', 'The old woman began to cry.'),
    FilmLine(7, 'The woman', 'I have been keeping this for somebody.'),
    FilmLine(13.5, 'b', 'For who?'),
    FilmLine(18.5, 'The woman', 'I cannot remember. That is the worst.'),
  ],
  act: (t, a, b, who) {
    final (her, box) = _inHands(
      _sits(
        _passengerFolk[1],
        -2.55,
        -1.4,
        0,
        t,
        talk: who == 'The woman',
        nod: .24 - .2 * _ease(6, 7, t),
        turn: .8 * _ease(6, 7, t) * (1 - .8 * _ease(20.5, 22, t)),
      ),
      'passenger_box',
      drop: .3,
      k: 1.1,
    );
    // {b} comes over and bends down to her.
    final down = _ease(4.6, 5.8, t);
    return _cut(
      actors: [
        her,
        _passengerOthers(_Bus.across, t, who: const [2]).actors.first,
        _walks(
          b,
          const Offset(.6, .8),
          const Offset(-1.05, -.45),
          1.6,
          4.0,
          t,
          then: -1.9,
          talk: who == 'b',
        ).copyWith(
          bend: .35 * down,
          reach: .75 * _ease(8.4, 9.6, t),
          rightArm: 0,
        ),
      ],
      bodies: [
        box,
        _passengerOthers(_Bus.across, t, who: const [2]).bodies.first,
      ],
    );
  },
);

final FilmShot _passengerWont = _taleShot(
  light: _passengerAisle,
  set: _passengerDriveSet,
  seconds: 25,
  nerves: .15,
  from: const Shot(.4, 3.6, -.3, .16, 6.4, y: 2.0),
  to: const Shot(1.0, 5.0, .22, .08, 4.0, y: 2.0),
  lines: const [
    FilmLine(1.2, 'b', 'Please. Stop the bus.'),
    FilmLine(7, 'Driver', 'I cannot. Not yet.'),
    FilmLine(12.5, 'b', 'Why not?'),
    FilmLine(18, 'Driver', 'Because you are not ready to get off.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.aisle, t, who: const [1, 2, 5], turns: const {2: .8}),
    _cut(
      actors: [
        _passengerOn(a, _Bus.aisle, true, -.85, t, turn: .7),
        _walks(
          b,
          const Offset(-.1, 2.2),
          const Offset(-.1, 5.1),
          -1.2,
          1.0,
          t,
          then: 1.05,
          talk: who == 'b',
        ).copyWith(reach: .8 * _pulse(1, 6, t), rightArm: 0),
        _sits(
          _passengerDriver,
          1.7,
          5.6,
          0,
          t,
          talk: who == 'Driver',
          turn:
              -.9 * _ease(6, 7, t) * (1 - _ease(10, 11, t)) -
              .9 * _ease(17, 18, t),
          nod: .15 * _pulse(11, 17, t),
        ),
      ],
    ),
  ]),
);

final FilmShot _passengerEveryGlass = _taleShot(
  light: _passengerAcross,
  set: _passengerStandSet,
  seconds: 25,
  gloom: .35,
  from: const Shot(-4.0, -1.8, .52, .06, 5.4, y: 2.1),
  to: const Shot(2.2, -1.6, -.42, .08, 8.2, y: 2.1),
  lines: const [
    FilmLine(1.2, '', 'Then {b} noticed something.'),
    FilmLine(7, '', 'Every seat had its reflection in the glass.'),
    FilmLine(13.5, 'b', 'The box. The case. The headphones.'),
    FilmLine(20, 'b', 'All there. All but one.'),
  ],
  act: (t, a, b, who) {
    final all = _passengerOthers(_Bus.across, t, who: const [1, 2, 4, 5]);
    return _passengerAll([
      all,
      _cut(
        actors: [
          // Along the whole row of windows, looking into each.
          _roams(
            b,
            const [
              (1.5, Offset(-4.6, .9)),
              (6, Offset(-2.2, .9)),
              (10, Offset(-2.2, .9)),
              (14, Offset(1.0, .9)),
            ],
            t,
            then: _pi - .5,
            talk: who == 'b',
          ).copyWith(turn: t < 6 ? .9 : null),
        ],
        bodies: [
          for (final p in all.actors)
            _passengerGhost(
              p.copyWith(pos: V3(p.pos.x, p.pos.y, _passengerGlassZ)),
              alpha: .8,
              low: 1.3,
            ),
          _passengerSleepsOn(t, alpha: .8),
        ],
      ),
    ]);
  },
);

final FilmShot _passengerMine = _taleShot(
  light: _passengerAcross,
  set: _passengerAcrossSet,
  seconds: 28,
  gloom: .3,
  from: const Shot(-.3, -.6, .42, .2, 9.6, y: 1.9),
  to: const Shot(0, -2.4, 0, .07, 7.0, y: 2.0),
  lines: const [
    FilmLine(1.2, '', '{b} looked at the window across from them.'),
    FilmLine(7.5, '', 'It showed {b}.'),
    FilmLine(13, '', 'And next to {b}, an empty seat.'),
    FilmLine(21, 'b', '{a}? Where are you in the glass?'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.across, t, who: const [1, 5]),
    _passengerTwo(
      _Bus.across,
      t,
      a,
      b,
      who,
      turnB: -.8 * _ease(19.4, 21, t),
      turnA: .5 * _ease(22, 23.4, t),
    ),
    _cut(
      bodies: _passengerMirrored(
        t,
        b,
        alpha: .5 + .3 * _ease(5, 8, t),
        mood: t < 13 ? Mood.think : Mood.shock,
      ),
    ),
  ]),
);

final FilmShot _passengerHeld = _taleShot(
  light: _passengerInside,
  set: _passengerNearSet,
  seconds: 25,
  gloom: .35,
  from: const Shot(.1, -.8, -.34, .24, 3.0, y: 1.45),
  to: const Shot(0, -1.2, .3, .1, 5.6, y: 1.85),
  lines: const [
    FilmLine(1.2, 'a', 'I am still holding your hand.'),
    FilmLine(7, 'b', 'I can feel it.'),
    FilmLine(13, 'a', 'Can you? Or do you remember it?'),
    FilmLine(19.5, 'b', 'Do not say that.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.side, t, who: const [6, 7]),
    _passengerTwo(
      _Bus.side,
      t,
      a,
      b,
      who,
      hold: 1,
      turnA: .85,
      turnB: -.8 + 1.1 * _ease(18, 19.4, t),
      nodB: .22 * _ease(18.4, 19.6, t),
      nodA: .16 * (1 - _ease(4, 6, t)),
    ),
  ]),
);

final FilmShot _passengerSenders = _taleShot(
  light: _passengerAisle,
  set: _passengerAisleSet,
  seconds: 25,
  gloom: .35,
  from: const Shot(1.5, -1.2, -.42, .16, 6.8, y: 1.9),
  to: const Shot(2.2, -.7, -1.02, .1, 4.1, y: 1.85),
  lines: const [
    FilmLine(1.2, 'b', 'The messages. Who is sending them?'),
    FilmLine(7.5, 'a', 'Nobody strange. You are.'),
    FilmLine(13.5, 'a', 'It is the part of you that knows.'),
    FilmLine(20, 'b', 'Knows what?'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.aisle, t, who: const [0, 5, 6]),
    _passengerTwo(
      _Bus.aisle,
      t,
      a,
      b,
      who,
      phone: 1 - .4 * _ease(16, 18, t),
      nodB: .22 * (1 - _ease(6, 7, t)) + .22 * _pulse(8, 14, t),
      turnA: .85,
      turnB: -.8 * _ease(14, 15.4, t),
    ),
  ]),
);

/// Years ago: {a} comes home across the road, with flowers.
final FilmShot _passengerAccident = _taleShot(
  light: _passengerRain,
  set: const [On('passenger_signal', 3.4, -.3), On('passenger_stop', 6.0, -.2)],
  seconds: 28,
  gloom: .2,
  rain: true,
  from: const Shot(.4, -5.4, -.34, .1, 6.4, y: 1.9),
  to: const Shot(1.4, -3.0, .3, .22, 8.6, y: 1.5),
  flash: (t) => _ease(10.3, 10.9, t) * (1 - _ease(11.6, 13.4, t)),
  lines: const [
    FilmLine(1.5, 'a', 'There was an accident, {b}.'),
    FilmLine(7.5, 'a', 'Years ago. I did not come home.'),
    FilmLine(14.5, 'b', 'No. You are right here.'),
    FilmLine(21, 'b', 'We had breakfast. You laughed.'),
  ],
  act: (t, a, b, who) {
    if (t < 11.2) {
      final (me, flowers) = _inHands(
        _walks(
          a,
          const Offset(.4, -9.0),
          const Offset(.4, -3.6),
          .8,
          10.6,
          t,
        ).copyWith(turn: -.9 * _ease(9.2, 10, t)),
        'passenger_bouquet',
        k: 1.15,
        drop: 0,
      );
      final x = -46 + 40 * _ease(7, 11.4, t);
      return _cut(
        actors: [me],
        bodies: [flowers, if (t > 7) _prop(On('car1', x, -4.0))],
      );
    }
    return _cut(
      actors: [
        _roams(
          b,
          const [
            (12.4, Offset(5.4, 1.0)),
            (15.6, Offset(4.6, -2.0)),
            (18, Offset(2.4, -3.0)),
          ],
          t,
          then: -_pi / 2 + .5,
          talk: who == 'b',
        ).copyWith(nod: .3 * _ease(18, 19, t), bend: .3 * _ease(18.4, 20, t)),
      ],
      bodies: [_prop(const On('passenger_fallen', .4, -3.5, k: 1.25))],
    );
  },
);

/// That breakfast: warm, and for two. Then there is only one of them.
final FilmShot _passengerEleventh = _taleShot(
  light: _passengerHome,
  set: const [
    On('window', 0, -3.2),
    On('passenger_breakfast', 0, .1),
    On('passenger_chair', -1.75, .1, r: _pi / 2),
    On('passenger_chair', 1.75, .1, r: -_pi / 2),
  ],
  seconds: 27,
  from: const Shot(-.5, .1, .4, .14, 5.0, y: 1.8),
  to: const Shot(0, -.2, -.16, .16, 7.8, y: 1.9),
  lines: const [
    FilmLine(1.2, 'a', 'You remembered that. You always do.'),
    FilmLine(7.5, '', '{a} was the one who was missing.'),
    FilmLine(13.5, 'a', 'The driver never counted me.'),
    FilmLine(20, 'b', 'Because only I can see you.'),
  ],
  act: (t, a, b, who) {
    Actor one(double nod) => _sits(
      a,
      -1.75,
      .1,
      1.25,
      t,
      talk: who == 'a',
      nod: nod,
      roll: t < 7 ? .08 * math.sin(t * 5) : 0,
      reach: .3 + .5 * _pulse(2, 6, t),
      turn: .1,
    );
    // Slowly gone, and later there again for whoever remembers.
    final fades = 1 - _ease(7.4, 9.4, t), back = .62 * _ease(12, 13.6, t);
    return _cut(
      actors: [
        if (t < 7.4) one(-.06),
        _sits(
          b,
          1.75,
          .1,
          -1.25,
          t,
          talk: who == 'b',
          seed: 2,
          nod: .24 * _pulse(8.4, 13.6, t),
          reach: .3 + .7 * _pulse(19.4, 26, t),
          right: 0,
        ),
      ],
      bodies: [
        if (t >= 7.4 && t < 9.3)
          _passengerGhost(
            one(0).copyWith(mood: Mood.soft),
            alpha: fades,
            pale: .3 * (1 - fades),
          ),
        if (t > 12.1)
          _passengerGhost(
            one(0).copyWith(mood: Mood.soft),
            alpha: back,
            pale: .24,
          ),
      ],
      air: t < 7 ? _sparkle(t, 0, -.4, kind: 'heart') : const [],
    );
  },
);

/// On the last bench, with the back window behind them.
Moment _passengerLast(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  double hold = 1,
  double turnA = .8,
  double turnB = -.75,
  double nodB = 0,
  bool hasB = true,
}) {
  final one = _sits(
    a,
    -.95,
    -7.75,
    0,
    t,
    reach: .2,
    talk: who == 'a',
    turn: turnA,
  );
  final two = _sits(
    b,
    .95,
    -7.75,
    0,
    t,
    reach: .2,
    talk: who == 'b',
    turn: turnB,
    nod: nodB,
    seed: 2,
  );
  final y = 1.3 + .02 * math.sin(t * 1.4);
  return _cut(
    actors: [
      hold > 0
          ? one.copyWith(handRight: V3(.78, y, .66), grip: hold, busy: 1)
          : one,
      if (hasB)
        hold > 0
            ? two.copyWith(handLeft: V3(-.78, y, .66), grip: hold, busy: 1)
            : two,
    ],
  );
}

final FilmShot _passengerRound = _taleShot(
  light: _passengerAisle,
  set: _passengerAisleSet,
  seconds: 27,
  from: const Shot(.1, -5.4, .1, .2, 10.6, y: 2.0),
  to: const Shot(0, -7.8, -.24, .08, 5.0, y: 2.1),
  lines: const [
    FilmLine(1.2, 'a', 'This bus goes between here and gone.'),
    FilmLine(7.5, 'a', 'You ride it so you can sit with me.'),
    FilmLine(14, 'b', 'Then I will ride it for ever.'),
    FilmLine(20.5, 'a', 'I know. That is why it comes round.'),
  ],
  act: (t, a, b, who) => _passengerAll([
    _passengerOthers(_Bus.aisle, t, who: const [1, 2, 7]),
    _passengerLast(
      t,
      a,
      b,
      who,
      turnA: .8 - .5 * _pulse(2, 6.4, t),
      turnB: -.75 + 1.0 * _pulse(2.6, 7, t),
    ),
  ]),
);

final FilmShot _passengerFading = _taleShot(
  light: _passengerAisle,
  set: _passengerNearRear,
  seconds: 26,
  from: const Shot(-1.7, -4.4, .6, .12, 5.8, y: 1.9),
  to: const Shot(-.2, -7.4, .16, .1, 4.4, y: 2.0),
  lines: const [
    FilmLine(1.2, 'b', 'And the man who was asleep?'),
    FilmLine(7, 'a', 'He was real. You had begun to forget him.'),
    FilmLine(14, 'a', 'I am the other way round.'),
    FilmLine(20, 'a', 'You see me, and I am not here.'),
  ],
  act: (t, a, b, who) {
    final (x, z, face) = _passengerSpot(_Bus.aisle, false, -2.55);
    final k = .75 * _ease(5.6, 7.4, t) * (1 - _ease(11, 13.6, t));
    return _passengerAll([
      _passengerLast(
        t,
        a,
        b,
        who,
        turnA: .7,
        turnB: -.75 + .5 * _pulse(.4, 6, t),
      ),
      _cut(
        bodies: [
          // As long as somebody thinks of him.
          if (k > .02)
            _passengerGhost(
              _sits(
                _passengerFolk[3],
                x,
                z,
                face,
                t,
                nod: .3,
                roll: .2,
              ).copyWith(asleep: true),
              alpha: k,
            ),
        ],
      ),
    ]);
  },
);

const _passengerNearRear = [
  ..._passengerAisleSet,
  On('passenger_case', 2.2, -3.3, y: .74, r: -_pi / 2),
];

/// The others go out by the door, and off along the street.
final FilmShot _passengerHalt = _taleShot(
  light: _passengerDawn,
  set: _passengerStreet,
  seconds: 26,
  from: const Shot(2.6, -1.0, .34, .1, 8.4, y: 2.0),
  to: const Shot(-.6, -1.6, -.16, .1, 11.4, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'At last, the bus stopped.'),
    FilmLine(6.5, 'Driver', 'Last stop. Mind the step.'),
    FilmLine(13, '', 'One by one, the others stepped off.'),
    FilmLine(19.5, '', '{a} and {b} did not move.'),
  ],
  act: (t, a, b, who) {
    final x = -9 + 9 * _ease(-4, 4, t);
    final going = <Actor>[], carried = <Body>[];
    // The box and the case go along with whoever rode with them.
    void goes(int f, Actor p) {
      if (f != 1 && f != 2) {
        going.add(p);
        return;
      }
      final (who, thing) = _inHands(
        p,
        f == 1 ? 'passenger_box' : 'passenger_case',
        drop: f == 1 ? .3 : .45,
      );
      going.add(who);
      carried.add(thing);
    }

    for (final (i, f) in const [2, 0, 5, 1].indexed) {
      final from = 2.6 - i * 1.35, start = 7.0 + i * 2.6;
      final door = start + (3.8 - from) / 1.5 + .3;
      if (t < start) {
        goes(
          f,
          _stands(
            _passengerFolk[f],
            x + from,
            -2.4,
            _pi / 2,
            t, // The bus carries them along.
            sit: t < 4.2 ? .06 : 0,
            seed: i * 1.7,
          ),
        );
        continue;
      }
      if (t > door + 11.8) continue;
      goes(
        f,
        _roams(_passengerFolk[f], [
          (start, Offset(from, -2.3)),
          // Not so close to the driver, and turning before going on.
          for (final wait in const [0.0, .4])
            (door + wait, const Offset(3.3, -2.3)),
          for (final wait in const [0.0, .4])
            (door + 2.2 + wait, const Offset(3.8, .95)),
          (door + 12, Offset(19, i.isEven ? 1.0 : 1.7)),
        ], t),
      );
    }
    return _cut(
      actors: [
        ...going,
        _passengerRiding(
          _passengerDriver,
          x,
          4.75,
          t,
          turn: -.7 * _ease(5.6, 6.6, t),
          seed: 1,
        ).copyWith(mouth: who == 'Driver' ? .5 * math.sin(t * 11).abs() : 0),
        _passengerRiding(a, x, -4.3, t, turn: .6),
        _passengerRiding(b, x, -2.75, t, turn: -.6, seed: 2),
      ],
      bodies: [
        ..._passengerRolls(x, shut: 1 - _ease(4.6, 5.6, t)),
        ...carried,
      ],
    );
  },
);

final FilmShot _passengerGoodbye = _taleShot(
  light: _passengerAisleDawn,
  set: _passengerDawnSet,
  seconds: 28,
  from: const Shot(.2, -7.4, -.3, .14, 7.4, y: 1.9),
  to: const Shot(0, -7.7, .16, .08, 4.0, y: 1.9),
  lines: const [
    FilmLine(1.5, 'a', 'You do not have to keep taking this bus.'),
    FilmLine(8.5, 'b', 'I don\u2019t want to forget you.'),
    FilmLine(15.5, 'a', 'You won\u2019t.'),
    FilmLine(21, 'a', 'But you have to keep living.'),
  ],
  act: (t, a, b, who) => _passengerLast(
    t,
    a,
    b,
    who,
    turnA: .85,
    turnB: -.75 + .5 * _pulse(5, 10, t),
    nodB: .24 * _pulse(5, 14, t),
  ),
);

final FilmShot _passengerGo = _taleShot(
  light: _passengerAisleDawn,
  set: _passengerDawnSet,
  seconds: 28,
  from: const Shot(-.3, -7.4, .36, .16, 5.6, y: 1.8),
  to: const Shot(.1, -4.0, -.1, .14, 10.4, y: 1.9),
  lines: const [
    FilmLine(1.2, 'b', 'Will you be all right?'),
    FilmLine(6.5, 'a', 'I have all your best days with me.'),
    FilmLine(12, 'b', 'Then look after them.'),
    FilmLine(17.5, 'a', 'Go on. It is nearly morning.'),
  ],
  act: (t, a, b, who) {
    const up = 19.4;
    if (t < up) {
      return _passengerLast(
        t,
        a,
        b,
        who,
        hold: 1 - _ease(18, 19.2, t),
        turnB: -.75 * (1 - _ease(18.6, 19.4, t)),
      );
    }
    return _passengerAll([
      _passengerLast(
        t,
        a,
        b,
        who,
        hold: 0,
        hasB: false,
        turnA: .8 - .8 * _ease(20, 22, t),
      ),
      _cut(
        actors: [
          if (t < up + 1)
            _passengerRises(
              b,
              .95,
              -7.75,
              0,
              t,
              up: _ease(up, up + .95, t),
              seed: 2,
            )
          else
            _roams(
              b,
              const [
                (up + 1, Offset(.95, -6.85)),
                (up + 2, Offset(.3, -5.6)),
                (26.6, Offset(.1, 1.4)),
              ],
              t,
              then: -.9,
            ),
        ],
      ),
    ]);
  },
);

final FilmShot _passengerStepOff = _taleShot(
  light: _passengerDawn,
  set: _passengerStreet,
  seconds: 25,
  from: const Shot(3.4, -1, -.34, .08, 6.8, y: 1.9),
  to: const Shot(.6, -1.2, .2, .12, 9.6, y: 2.1),
  lines: const [
    FilmLine(2, '', '{b} stepped down onto the pavement.'),
    FilmLine(8.5, '', 'The doors closed. {a} stayed inside.'),
    FilmLine(15, 'b', 'Goodbye, {a}.'),
    FilmLine(20, '', 'This time, {b} was not on board.'),
  ],
  act: (t, a, b, who) {
    final waves = _ease(12.6, 13.6, t) * (.85 + .15 * math.sin(t * 7));
    return _cut(
      actors: [
        _roams(
          b,
          const [
            (.8, Offset(3.8, -2.3)),
            (3.4, Offset(3.8, .9)),
            (6.4, Offset(.9, 1.5)),
          ],
          t,
          then: _pi + .45,
          talk: who == 'b',
        ).copyWith(reach: 1.9 * waves, leftArm: 0),
        _passengerRiding(a, 0, -.85, t, turn: .3, wave: .9 * waves),
        _passengerRiding(_passengerDriver, 0, 4.75, t, turn: .3, seed: 1),
      ],
      bodies: _passengerRolls(0, shut: _ease(8, 9.2, t)),
    );
  },
);

final FilmShot _passengerAway = _taleShot(
  light: _passengerDawn,
  set: _passengerStreet,
  seconds: 26,
  from: const Shot(1.4, -.4, .5, .12, 6.4, y: 1.9),
  to: const Shot(4.4, -1.6, -.12, .16, 13.4, y: 2.6),
  lines: const [
    FilmLine(1.2, '', 'The bus pulled away into the dark.'),
    FilmLine(8, '', 'And it did not come round again.'),
    FilmLine(14.5, 'b', 'I will keep going. I promise.'),
    FilmLine(20.5, 'b', 'And I will keep you.'),
  ],
  act: (t, a, b, who) {
    final x = 46 * math.pow(_ease(.6, 11, t), 1.4).toDouble();
    return _cut(
      actors: [
        // A long look after it, and then the other way: home.
        _roams(
          b,
          const [
            (0, Offset(.9, 1.5)),
            (13, Offset(.9, 1.5)),
            (22.6, Offset(8.6, 2.2)),
          ],
          t,
          then: .25,
          talk: who == 'b',
        ).copyWith(turn: t < 12 ? -.5 * _ease(2, 5, t) : 0),
        if (t < 10.6) ...[
          _passengerRiding(a, x, -.85, t, turn: -.3),
          _passengerRiding(_passengerDriver, x, 4.75, t, turn: .8, seed: 1),
        ],
      ],
      bodies: [if (t < 10.8) ..._passengerRolls(x)],
    );
  },
);

final FilmShot _passengerTenTickets = _taleShot(
  light: _passengerAhead,
  set: _passengerAheadSet,
  seconds: 28,
  from: const Shot(-.6, -1.8, -.24, .16, 7.6, y: 2.0),
  to: const Shot(.5, -3.2, .06, .02, 4.0, y: 3.2),
  shade: (t) => _ease(25, 27.5, t),
  lines: const [
    FilmLine(1.2, 'Driver', 'Eight. Nine. Ten.'),
    FilmLine(7, '', 'The driver looked up into his mirror.'),
    FilmLine(13.5, '', '{a} smiled at him.'),
    FilmLine(21, '', 'When he looked again, the seat was empty.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _passengerSteers(
        t,
        who,
        turn: -.35 * _ease(6, 7.4, t) * (1 - _pulse(16.6, 20, t)),
        nod: .2 - .4 * _ease(6, 7.4, t) + .3 * _pulse(16.6, 20, t),
      ),
    ],
    bodies: [
      if (t < 19)
        _passengerInMirror(
          a,
          t < 11 ? Mood.calm : Mood.happy,
          t,
          nod: .1 * _pulse(12, 15, t),
        ),
    ],
  ),
);

const _passengerFaces = <String>[
  'calm calm/happy hope/happy',
  'calm/calm/calm calm/happy/calm calm/happy/calm soft/glad/calm',
  'calm/calm/worry calm/calm/worry calm/calm/worry calm/calm/worry',
  'calm/doubt soft/think soft/happy moved/soft',
  'calm/think calm/doubt doubt/think',
  'calm/think calm/worry calm/doubt think/worry',
  'calm/worry calm/worry think/brave',
  'soft/think/sad soft/think/sad soft/think/sad soft/worry/sad',
  'calm/think/calm calm/think/calm glad/calm/calm calm/worry/calm',
  'calm/think calm/think soft/think soft/doubt',
  'soft/glad soft/think soft/doubt soft/worry',
  'calm/worry/calm calm/worry/calm calm/doubt/worry calm/scared/blank',
  'worry/scared worry/scared soft/worry soft/worry',
  'worry/worry/calm worry/scared/shock worry/shock/shock worry/scared/shock',
  'worry/shock think/shock think/scared soft/scared',
  'worry/worry/angry worry/worry/blank worry/doubt/angry '
      'worry/worry/worry',
  'soft/sad/sad soft/sad/cry soft/think/cry sad/sad/cry',
  'worry/angry/worry worry/worry/sad worry/doubt/sad sad/shock/sad',
  'soft/think soft/think soft/think sad/scared',
  'soft/think soft/think sad/shock sad/scared',
  'soft/sad soft/soft soft/worry sad/angry',
  'soft/worry soft/doubt soft/worry sad/shock',
  'glad/calm soft/calm sad/scared sad/cry',
  'laugh/happy sad/sad soft/cry soft/cry',
  'soft/sad love/cry love/love moved/cry',
  'soft/think soft/sad soft/sad love/cry',
  'calm/calm/calm calm/calm/calm sad/sad/calm love/moved/calm',
  'soft/cry soft/cry moved/cry love/moved',
  'love/sad love/moved love/moved love/cry',
  'sad/cry sad/sad soft/moved soft/soft',
  'soft/sad soft/sad soft/brave soft/moved',
  'calm//calm calm//worry happy//moved calm//shock',
  'happy',
];

final _passengerFilm = Film(
  'passenger',
  'The Eleventh Passenger',
  'Thriller',
  'The last bus, ten tickets and eleven people. A quiet mystery about losing '
      'someone, and going on.',
  const Color(0xFF2F6F7A),
  [
    _passengerBoard,
    _passengerSeated,
    _passengerTicket,
    _passengerHands,
    _passengerMessage,
    _passengerCount,
    _passengerQuiet,
    _passengerOldWoman,
    _passengerOrdinary,
    _passengerSleepers,
    _passengerShopOne,
    _passengerShopTwo,
    _passengerThird,
    _passengerGone,
    _passengerStill,
    _passengerAngry,
    _passengerTears,
    _passengerWont,
    _passengerEveryGlass,
    _passengerMine,
    _passengerHeld,
    _passengerSenders,
    _passengerAccident,
    _passengerEleventh,
    _passengerRound,
    _passengerFading,
    _passengerHalt,
    _passengerGoodbye,
    _passengerGo,
    _passengerStepOff,
    _passengerAway,
    _passengerTenTickets,
    _credits('The Eleventh Passenger', const [
      'Ten tickets were sold',
      'For everybody who still saves a seat',
    ]),
  ],
  parts: [
    (_passengerBoard, 'The Last Bus'),
    (_passengerTicket, 'Ten'),
    (_passengerMessage, 'Unknown Number'),
    (_passengerCount, 'Eleven'),
    (_passengerOldWoman, 'The Others'),
    (_passengerShopOne, 'Round Again'),
    (_passengerThird, 'One Has Died'),
    (_passengerStill, 'In The Glass'),
    (_passengerAngry, 'Stop The Bus'),
    (_passengerEveryGlass, 'All But One'),
    (_passengerAccident, 'The Accident'),
    (_passengerHalt, 'Last Stop'),
    (_passengerGoodbye, 'Keep Living'),
    (_passengerTenTickets, 'Ten Tickets'),
  ],
);

final double _passengerPoster = _passengerFilm.startOf(_passengerMine) + 16;
