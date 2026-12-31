part of 'films.dart';

// --- The Things We Left Behind ----------------------------------------------------
//
// A lost-property office in an old train station. The clue is there from the
// start: the bottom drawer is never quite shut, and something dark blue with a
// wooden handle looks out of it.

const _leftOfficeDay = _Light(
  0x8FA3B0,
  0xE9D9B8,
  0x9A6E48,
  0x8E6340,
  wall: 'left_officewall',
);
const _leftOfficeDusk = _Light(
  0x3A3350,
  0x9A6A5A,
  0x7A563C,
  0x704E36,
  wall: 'left_officewall',
  dark: true,
);
const _leftCar = _Light(
  0x6C7F92,
  0xC9CDD0,
  0x5A5F6B,
  0x545964,
  wall: 'left_carwall',
  wallZ: -2.6,
);
const _leftNoon = _Light(0x7FB2D9, 0xF2E3C4, 0x8C8478, 0x847C70);
const _leftEvening = _Light(0x3A3766, 0xE89A72, 0x6E6670, 0x675F69, dark: true);
const _leftNight = _Light(
  0x121831,
  0x3A3E63,
  0x4A4E5E,
  0x444857,
  dark: true,
  stars: .25,
);
const _leftStorm = _Light(0x252C3E, 0x6A7488, 0x474D5C, 0x424856, dark: true);

// --- its own things ---------------------------------------------------------------

const _leftWood = 0x7A5134;
const _leftDarkWood = 0x553722;
const _leftBlue = 0x2F62C4;
const _leftHandle = 0xC08A4E;
const _leftPaper = 0xFFF9EC;

/// The chest of drawers, without its bottom drawer.
List<Box> _leftChest() => [
  _b(0, 0, 1.7, .9, 0, 1.8, _leftWood),
  _b(0, 0, 1.86, 1.0, 1.8, .1, _leftDarkWood),
  for (final y in [.68, 1.24]) ...[
    _b(0, .46, 1.5, .04, y, .46, 0x8C6040),
    _b(0, .5, .3, .06, y + .18, .1, 0xE8C45A),
  ],
];

/// A wall calendar with [n] red days.
List<Box> _leftCalendar(int n) => [
  _b(0, 0, 1.3, .05, 2.7, 1.2, _leftPaper),
  _b(0, .03, 1.3, .03, 3.66, .24, 0xC0392B),
  for (var i = 0; i < 12; i++)
    _b(
      -.45 + (i % 4) * .3,
      .03,
      .18,
      .02,
      3.34 - (i ~/ 4) * .28,
      .18,
      i < n ? 0xC0392B : 0xC9CED8,
    ),
];

// --- walls with a view --------------------------------------------------------------

/// What lies behind a window, [z] away: sky, hills and the trees by the line.
List<Box> _leftOutlook(double z, {bool dusk = false}) => [
  _b(0, z, 150, .2, -3, 40, dusk ? 0x4A4478 : 0x9CCBEA, true),
  _b(0, z + .2, 150, .2, -3, 12, dusk ? 0xB8709A : 0xC4E2F2, true),
  _b(0, z + .4, 150, .2, -3, 7, dusk ? 0xF0A070 : 0xF7ECCB, true),
  for (var i = 0; i < 13; i++) ...[
    _b(
      -42.0 + i * 7,
      z + 1.4,
      7.6,
      1,
      -2,
      4.6 + 2.6 * _rnd(i, 4.3),
      dusk ? 0x5A4A78 : 0x8DB48A,
    ),
    _b(-40.0 + i * 6.4, z + 4, .5, .5, -1, 3, dusk ? 0x3A2E48 : 0x7A5A40),
    _b(
      -40.0 + i * 6.4,
      z + 4,
      2.6,
      2.2,
      1.6,
      2.2 + 1.4 * _rnd(i, 7.7),
      dusk
          ? const [0x3E4468, 0x4A3F66][i % 2]
          : const [0x5E9A5A, 0x76AE5E][i % 2],
    ),
  ],
];

/// A wall with [gaps] in it, from side to side and from low to high, in their
/// frames.
List<Box> _leftWallOf(
  List<(double, double, double, double)> gaps,
  int wall,
  int dado,
  int trim, {
  double high = 5.4,
  int bars = 1,
}) {
  final out = <Box>[];
  void solid(double x0, double x1, double y0, double y1) {
    if (x1 - x0 < .01 || y1 - y0 < .01) return;
    out.add(Box(x0, x1, y0, y1, -.15, .15, Color(0xFF000000 | wall)));
    if (y0 < .01) {
      final top = math.min(1.2, y1);
      out.add(Box(x0, x1, 0, top, .15, .22, Color(0xFF000000 | dado)));
      if (y1 > 1.3) {
        // Its paper has stripes.
        for (var s = (x0 / 1.1).ceil(); s * 1.1 + .5 < x1; s++) {
          out.add(
            _b(
              s * 1.1 + .25,
              .16,
              .46,
              .02,
              1.3,
              y1 - 1.3,
              _blend(wall, 0xFFFFFF, .1),
            ),
          );
        }
        out.add(Box(x0, x1, 1.2, 1.3, .15, .27, Color(0xFF000000 | trim)));
      }
    }
  }

  var x = -11.0;
  for (final (x0, x1, y0, y1) in gaps) {
    solid(x, x0, 0, high);
    solid(x0, x1, 0, y0);
    solid(x0, x1, y1, high);
    out.addAll([
      for (final e in [x0, x1]) _b(e, .1, .18, .4, y0, y1 - y0 + .1, trim),
      _b((x0 + x1) / 2, .1, x1 - x0 + .3, .42, y1, .16, trim),
      if (y0 > .3) ...[
        _b((x0 + x1) / 2, .2, x1 - x0 + .4, .6, y0 - .1, .12, trim),
        for (var i = 1; i <= bars; i++)
          _b(x0 + (x1 - x0) * i / (bars + 1), 0, .1, .12, y0, y1 - y0, trim),
        _b((x0 + x1) / 2, 0, x1 - x0, .1, y0 + (y1 - y0) * .64, .09, trim),
        Box(x0, x1, y0, y1, -.02, 0, const Color(0x1888C8F0)),
      ],
    ]);
    x = x1;
  }
  solid(x, 11, 0, high);
  return out;
}

/// The wall with the door and the two windows onto the platform.
List<Box> _leftDoorWall({bool dusk = false}) => [
  ..._leftOutlook(-34, dusk: dusk),
  // The platform, and the fence behind the line.
  _b(0, -19.6, 150, 27, -.4, .3, dusk ? 0x54506A : 0x9CC07E),
  _b(0, -3.2, 60, 6.2, -.3, .28, dusk ? 0x6A5A70 : 0xC9BDA8),
  _b(0, -6.2, 60, .3, -.3, .34, 0xF2C14E),
  for (var i = 0; i < 24; i++)
    _b(-23.0 + i * 2, -11.6, 1.7, .1, 0, 1.3, dusk ? 0x7A6A88 : 0xF4F1E6),
  ..._leftWallOf(
    const [(-6.8, -3.0, 1.3, 4.0), (-1.05, 1.05, 0, 3.7), (3.0, 6.8, 1.3, 4.0)],
    0x7FA08C,
    0x5E4430,
    0xE0B880,
  ),
  _b(0, .2, 2.3, .1, 4.05, .7, 0x23402F),
  _b(0, .27, 2.1, .04, 4.12, .56, 0xE8C45A, true),
  _b(-.55, .3, .5, .02, 4.26, .28, 0x2F62C4),
  _b(.35, .3, .9, .02, 4.36, .08, 0x23402F),
  _b(.35, .3, .7, .02, 4.22, .06, 0x23402F),
  // Lamps beside the door.
  for (final x in [-1.9, 1.9]) ...[
    _b(x, .3, .1, .3, 3.0, .1, 0x553722),
    _b(x, .45, .4, .4, 2.8, .5, 0xFFE2A0, true),
  ],
];

/// The end of the store, with its window.
List<Box> _leftStoreWall({bool dusk = false}) => [
  ..._leftOutlook(-34, dusk: dusk),
  ..._leftWallOf(
    const [(-1.5, 1.5, 1.6, 4.3)],
    dusk ? 0x6E5648 : 0x9A7A5A,
    0x5E4430,
    0xE0B880,
  ),
];

/// The big hall of the station, with the window of the office in it.
List<Box> _leftHallWall() => [
  ..._leftOutlook(-34),
  ..._leftWallOf(
    const [
      (-9.4, -7.0, 1.4, 5.2),
      (-5.8, -3.4, 1.4, 5.2),
      (1.0, 5.6, 1.15, 3.7),
      (7.0, 9.4, 1.4, 5.2),
    ],
    0xE4CFA8,
    0x8A4A3A,
    0xFFF3D8,
    high: 6.4,
    bars: 0,
  ),
  // The office behind: warm light and full shelves.
  _b(3.3, -3.3, 8, .2, 0, 6, 0x9A6A44),
  for (final x in [-.8, 7.4]) _b(x, -1.8, .2, 3.2, 0, 6, 0x8A5C3A),
  _b(3.3, -1.8, 8, 3.2, 4.4, .2, 0xFFE9B8, true),
  for (final y in [1.4, 2.3, 3.2]) ...[
    _b(3.3, -2.9, 7.6, .6, y, .08, _leftWood),
    for (var i = 0; i < 9; i++)
      _b(
        .2 + i * .78,
        -2.9,
        .5,
        .45,
        y + .08,
        .3 + .4 * _rnd(i + (y * 10).round(), 2.7),
        const [
          0xC0392B,
          0x3F6FD8,
          0xF2C14E,
          0x4FA36B,
          0x8A6FB0,
          0xE59A2F,
        ][(i * 5 + (y * 10).round()) % 6],
      ),
  ],
  _b(3.3, .35, 4.9, .9, 1.06, .12, 0xC98F5C),
  _b(3.3, .2, 5.0, .2, 3.95, .86, 0x23402F),
  _b(3.3, .32, 4.8, .04, 4.02, .72, 0x2F5D45),
  // The timetable, and the clock over it.
  _b(-1.2, .24, 3.0, .14, 1.9, 1.9, 0x23262E),
  for (var i = 0; i < 6; i++) ...[
    _b(-1.9, .32, 1.1, .02, 3.42 - i * .26, .12, 0xFFE2A0, true),
    _b(
      -.4,
      .32,
      .7,
      .02,
      3.42 - i * .26,
      .12,
      i == 1 ? 0xFF7A5A : 0x9FD8E8,
      true,
    ),
  ],
  _b(-1.2, .24, 1.5, .2, 4.3, 1.5, 0x553722),
  _b(-1.2, .36, 1.26, .03, 4.42, 1.26, _leftPaper, true),
  _b(-1.2, .39, .08, .02, 5.02, .46, 0x14161C),
  _b(-1.02, .39, .4, .02, 5.0, .08, 0x14161C),
];

/// The old carriage inside, with the country behind its windows.
List<Box> _leftCarWall({bool dusk = false}) => [
  ..._leftOutlook(-38, dusk: dusk),
  ..._leftWallOf(
    const [
      (-9.4, -6.6, 1.7, 3.7),
      (-5.8, -3.0, 1.7, 3.7),
      (-2.2, .6, 1.7, 3.7),
      (1.4, 4.2, 1.7, 3.7),
      (5.0, 7.8, 1.7, 3.7),
    ],
    0xA8483C,
    0x6E2A26,
    0xE8C98A,
    high: 5,
  ),
  _b(0, .3, 20, .5, 4.1, .08, 0xC9A23A),
  // What others have up on the rack.
  _b(-5.0, .34, 1.3, .5, 4.18, .5, 0x7A5134),
  _b(-3.4, .34, .9, .5, 4.18, .4, 0x3F6FD8),
  _b(3.4, .34, 1.4, .5, 4.18, .46, 0x4FA36B),
  for (final x in [-2.6, 1.0]) _b(x, .3, .3, .3, 3.0, .4, 0xFFE2A0, true),
];

/// The last desk, and the window over the way out.
List<Box> _leftDeskWall() => [
  ..._leftOutlook(-34, dusk: true),
  _b(3.4, -3.4, 40, 6.4, -.3, .3, 0x6A5A70),
  for (final x in [-1.0, 8.2]) ...[
    _b(x, -5.6, .14, .14, 0, 3.6, 0x23262E),
    _b(x, -5.6, .5, .5, 3.6, .5, 0xFFD890, true),
  ],
  ..._leftWallOf(
    const [(1.5, 6.4, 1.1, 4.3)],
    0x7FA08C,
    0x5E4430,
    0xE0B880,
    bars: 2,
  ),
];

/// A tall shelf full of what has been found, or [bare].
List<Box> _leftRack({bool bare = false}) => [
  for (final x in [-1.3, 1.3]) _b(x, 0, .12, .8, 0, 4.2, _leftDarkWood),
  _b(0, -.38, 2.6, .05, 0, 4.2, 0x6A4630),
  for (final y in [.2, 1.45, 2.7, 3.9]) _b(0, 0, 2.7, .8, y, .1, _leftWood),
  if (!bare) ...[
    // Suitcases.
    _b(-.55, .05, 1.2, .5, .3, .8, 0xB5563C),
    _b(-.55, .32, .3, .04, .62, .14, 0xE8C45A),
    _b(-.55, .05, .4, .12, 1.1, .12, 0x553722),
    _b(.7, .05, .8, .55, .3, .55, 0x3F7F9A),
    _b(.7, .05, .7, .5, .85, .35, 0xE59A2F),
    // A clock, a bear and a ball.
    _b(-.8, .05, .7, .4, 1.55, .8, 0x7A5134),
    _b(-.8, .27, .5, .03, 1.7, .5, _leftPaper, true),
    _b(-.8, .3, .05, .02, 1.94, .2, 0x14161C),
    _b(.05, .05, .5, .4, 1.55, .5, 0xC08A4E),
    _b(.05, .08, .46, .4, 2.05, .42, 0xD09A5E),
    for (final s in [-.2, .2]) _b(.05 + s, .05, .16, .14, 2.42, .16, 0xC08A4E),
    for (final s in [-.1, .1]) _b(.05 + s, .3, .06, .02, 2.26, .07, 0x14161C),
    _b(.85, .05, .55, .55, 1.55, .55, 0xE5484D),
    _b(.85, .34, .55, .02, 1.76, .12, _leftPaper),
    // Books and hats.
    for (var i = 0; i < 6; i++)
      _b(
        -1.05 + i * .2,
        .05,
        .15,
        .5,
        2.8,
        .6 + (i % 3) * .12,
        const [0xC0392B, 0x3F6FD8, 0xF2C14E, 0x4FA36B][i % 4],
      ),
    _b(.7, .05, .95, .7, 2.8, .08, 0x3A3F4A),
    _b(.7, .05, .55, .5, 2.88, .4, 0x3A3F4A),
    _b(.7, .05, .57, .52, 2.92, .1, 0xC0392B),
    // Umbrellas, rolled, on top.
    for (final (x, c) in const [
      (-.7, 0xC0392B),
      (.2, 0xF2C14E),
      (.95, 0x4FA36B),
    ]) ...[
      _b(x, .1, .7, .22, 4.0, .22, c),
      _b(x + .42, .1, .2, .1, 4.06, .1, _leftHandle),
    ],
  ] else ...[
    _b(.6, 0, .5, .4, 1.55, .3, 0xC99A66),
    _b(-.7, .1, .3, .2, .3, .02, _leftPaper),
  ],
];

/// The bottom drawer by itself, its front at 0, with what lies in it.
List<Box> _leftBottom({bool brolly = true}) => [
  _b(0, -.42, 1.5, .84, .1, .06, _leftDarkWood),
  for (final x in [-.74, .74]) _b(x, -.42, .06, .84, .1, .34, _leftWood),
  _b(0, .02, 1.56, .08, .08, .46, 0xA5744E),
  _b(0, .08, .4, .08, .24, .1, 0xE8C45A),
  // Every form, in a neat pile.
  _b(-.36, -.5, .6, .56, .16, .2, _leftPaper),
  for (final z in [-.66, -.5, -.34]) _b(-.36, z, .44, .05, .36, .01, 0x3F6FD8),
  if (brolly) ...[
    // Never quite shut because of this: the crook of a wooden handle.
    _b(-.42, -.12, .3, .1, .38, .1, 0xD8DCE6),
    _b(-.1, -.12, .44, .2, .34, .18, _leftBlue),
    _b(.28, -.12, .4, .26, .32, .22, _leftBlue),
    _b(.54, -.12, .2, .1, .4, .1, 0xF4C07A),
    _b(.62, -.12, .1, .1, .4, .3, 0xF4C07A),
    _b(.54, -.12, .2, .1, .62, .1, 0xF4C07A),
  ],
];

/// A carriage from outside, its middle door open.
List<Box> _leftCoach() => [
  _b(0, -.95, 13, .1, .3, 1.4, 0x2F6B58),
  _b(0, -.95, 12.8, .08, 1.7, 1.7, 0xFFDFA0, true),
  _b(0, 0, 12.8, 1.8, .4, .12, 0x3A3F4A),
  _b(0, 0, 13.1, 2.1, 3.4, .3, 0x23402F),
  _b(0, 0, 12.4, 1.5, 3.7, .16, 0x3A5A4A),
  for (final x in [-6.5, 6.5]) _b(x, 0, .1, 1.9, .3, 3.1, 0x2F6B58),
  for (final x in [-5.2, -3.6, -2.0, 2.0, 3.6, 5.2])
    _b(x, -.72, 1.2, .16, 1.3, 1.1, 0xB8463C),
];

/// Its side toward us, apart: whoever rides is between the two.
List<Box> _leftCoachSide() => [
  for (final s in [-1.0, 1.0]) ...[
    _b(s * 3.7, .9, 5.6, .1, .24, 1.4, 0x2F6B58),
    _b(s * 3.7, .96, 5.6, .03, 1.3, .16, 0xE8C45A),
    _b(s * 3.7, .9, 5.6, .1, 3.14, .28, 0x2F6B58),
    for (final x in [.95, 2.8, 4.6, 6.44])
      _b(s * x, .9, .16, .12, 1.6, 1.6, 0x23503F),
    for (final x in [2.2, 5.0]) ...[
      _b(s * x, .7, .9, .4, -.02, .84, 0x14161C),
      _b(s * x, .92, .4, .04, .2, .4, 0xB8BCC6),
    ],
  ],
  _b(0, .98, 2.2, .04, 3.44, .22, 0xE8C45A, true),
];

/// What pulls it.
List<Box> _leftEngine() => [
  _b(0, 0, 4.6, 1.9, .4, 2.3, 0x23503F),
  _b(-1.1, 0, 2.4, 2.0, 2.7, .9, 0x2F6B58),
  _b(-1.1, .98, 1.2, .06, 2.8, .6, 0xFFDFA0, true),
  _b(0, .97, 4.6, .03, 1.3, .16, 0xE8C45A),
  _b(2.3, 0, .3, 1.7, .6, 1.7, 0xC0392B),
  _b(2.5, 0, .1, .6, 1.5, .5, 0xFFF6D0, true),
  _b(1.2, 0, .6, .6, 2.7, .8, 0x14161C),
  for (final x in [-1.4, 0.0, 1.4]) _b(x, .8, 1.0, .34, -.02, 1.0, 0x14161C),
];

final _leftProps = <String, List<Box>>{
  // The side wall of the office, its keys and its pictures.
  'left_officewall': [
    ..._leftWallOf(const [], 0x7FA08C, 0x5E4430, 0xE0B880),
    _b(-7.2, .2, 2.6, .1, 1.9, 1.7, _leftDarkWood),
    for (var i = 0; i < 12; i++) ...[
      _b(-8.2 + (i % 6) * .4, .28, .1, .04, 3.1 - (i ~/ 6) * .7, .1, 0xE8C45A),
      _b(
        -8.2 + (i % 6) * .4,
        .28,
        .06,
        .04,
        2.76 - (i ~/ 6) * .7,
        .34,
        0xB8BCC6,
      ),
    ],
  ],
  'left_doorwall': _leftDoorWall(),
  'left_duskwall': _leftDoorWall(dusk: true),
  'left_hallwall': _leftHallWall(),
  'left_carwall': _leftCarWall(),
  'left_deskwall': _leftDeskWall(),
  'left_storewall': _leftStoreWall(),
  'left_storeduskwall': _leftStoreWall(dusk: true),
  // The corner where Pim keeps the record.
  'left_pimwall': [
    ..._leftWallOf(const [], 0xC98A6A, 0x6E3F34, 0xF0C898),
    _b(.6, .2, 7.2, .1, 1.7, 3.1, _leftDarkWood),
    _b(.6, .26, 6.9, .04, 1.84, 2.8, 0xE9D3A4),
    _b(.6, .3, 6.9, .03, 4.02, .62, 0x2F6B58),
  ],
  // A big notice hangs in the hall.
  'left_bignotice': [
    _b(0, 0, 4.2, .1, 1.6, 2.8, _leftDarkWood),
    _b(0, .07, 3.9, .04, 1.75, 2.5, _leftPaper),
    _b(0, .1, 3.9, .03, 3.98, .27, 0xC0392B),
    for (var i = 0; i < 4; i++)
      _b(0, .1, 3.0 - i * .4, .02, 2.75 - i * .24, .09, 0x8C93A3),
  ],
  'left_shelf': _leftRack(),
  'left_shelfbare': _leftRack(bare: true),
  // The long counter, its bell, its lamp and its papers.
  'left_long': [
    _b(0, 0, 6.6, .9, 0, 1.02, _leftWood),
    _b(0, 0, 6.8, 1.1, 1.02, .1, 0xD9A878),
    for (final s in [-1.0, 1.0])
      for (final x in [-2.2, 0.0, 2.2])
        _b(x, s * .46, 1.9, .04, .2, .64, 0x9A6A46),
    _b(-1.5, .1, .4, .4, 1.12, .08, 0x553722),
    _b(-1.5, .1, .3, .3, 1.2, .16, 0xE8C45A),
    _b(-1.5, .1, .08, .08, 1.36, .1, 0xE8C45A),
    _b(2.6, 0, .4, .4, 1.12, .08, 0x23402F),
    _b(2.6, 0, .08, .08, 1.2, .6, 0xE8C45A),
    _b(2.6, 0, .9, .44, 1.76, .24, 0x3F9A6A, true),
    _b(-2.6, 0, .9, .7, 1.12, .14, 0x553722),
    _b(-2.6, 0, .76, .56, 1.26, .06, _leftPaper),
  ],
  // The chest without its bottom drawer, which moves by itself.
  'left_chest': [
    _b(0, 0, 1.7, .9, .56, 1.24, _leftWood),
    for (final x in [-.82, .82]) _b(x, 0, .08, .9, 0, .56, _leftWood),
    _b(0, -.4, 1.6, .06, 0, .56, _leftDarkWood),
    _b(0, 0, 1.86, 1.0, 1.8, .1, _leftDarkWood),
    for (final y in [.68, 1.24]) ...[
      _b(0, .46, 1.5, .04, y, .46, 0x9A6A46),
      _b(0, .5, .3, .06, y + .18, .1, 0xE8C45A),
    ],
    _b(-.4, 0, .5, .4, 1.9, .5, 0x3F9A6A),
    _b(-.4, 0, .6, .5, 2.4, .3, 0x5EB46A),
    _b(.4, 0, .5, .3, 1.9, .16, 0xC0392B),
    _b(.4, 0, .44, .3, 2.06, .12, 0x3F6FD8),
  ],
  'left_bottom': _leftBottom(),
  'left_bottomforms': _leftBottom(brolly: false),
  'left_leaf': [
    _b(1.0, 0, 2.0, .12, 0, 3.66, 0x8A3A34),
    _b(1.0, 0, 1.4, .16, 1.7, 1.5, 0xCFE8F4, true),
    _b(1.0, 0, .1, .18, 1.7, 1.5, 0x8A3A34),
    _b(1.0, 0, 1.4, .18, .3, 1.0, 0x6E2A26),
    _b(1.78, 0, .12, .3, 1.3, .2, 0xE8C45A),
  ],
  'left_coach': _leftCoach(),
  'left_coachside': _leftCoachSide(),
  'left_engine': _leftEngine(),
  'left_seat': [
    _b(0, 0, 1.3, .8, .3, .44, 0x2F6F62),
    _b(0, -.46, 1.3, .16, .3, 1.4, 0x3D8A74),
    _b(0, -.46, 1.34, .2, 1.7, .1, 0xE8D3A8),
    _b(-.68, 0, .08, .8, 0, .9, _leftDarkWood),
  ],
  'left_scarf': [
    _b(0, 0, .95, .22, .1, .26, 0xE98A1F),
    _b(-.36, .02, .26, .2, -.62, .74, 0xE98A1F),
    _b(.36, .02, .26, .2, -.8, .92, 0xE98A1F),
    for (final (x, y) in const [
      (-.36, -.3),
      (-.36, -.52),
      (.36, -.42),
      (.36, -.66),
    ])
      _b(x, .13, .27, .02, y, .1, _leftPaper),
    for (final x in [-.12, .16]) _b(x, .12, .1, .02, .1, .26, _leftPaper),
  ],
  'left_bear': [
    _b(0, 0, .5, .36, -.2, .52, 0xC08A4E),
    _b(0, .19, .3, .02, -.14, .36, 0xE8C48A),
    _b(0, .03, .48, .4, .32, .42, 0xD09A5E),
    for (final s in [-.2, .2]) ...[
      _b(s, 0, .17, .14, .7, .17, 0xC08A4E),
      _b(s * .5, .24, .07, .02, .54, .08, 0x14161C),
      _b(s * 1.4, .06, .14, .2, -.02, .3, 0xC08A4E),
      _b(s * .8, .16, .18, .3, -.3, .18, 0xC08A4E),
    ],
    _b(0, .24, .2, .06, .4, .12, 0xF0D8AC),
    _b(0, .28, .08, .03, .47, .06, 0x14161C),
    _b(0, .22, .3, .04, .24, .1, 0xE5484D),
  ],
  'left_card': [
    _b(0, 0, 1.12, .03, 0, 1.6, _leftPaper),
    _b(0, .03, .16, .03, 1.46, .14, 0xE5484D),
  ],
  'left_face': [
    _b(0, 0, .76, .04, .1, .76, 0xF6C24E),
    for (final s in [-.16, .16]) _b(s, .03, .12, .02, .52, .16, 0x14161C),
    _b(0, .03, .44, .02, .3, .1, 0x9A2F2A),
    for (final s in [-.26, .26]) _b(s, .03, .1, .02, .38, .1, 0x9A2F2A),
    _b(.08, .04, .16, .02, .16, .16, 0xFF6F7A),
  ],
  'left_type': [
    _b(0, 0, .9, .7, 0, .26, 0x23262E),
    _b(0, -.2, 1.0, .24, .26, .16, 0x3A3F4A),
    _b(0, -.24, .6, .04, .36, .5, _leftPaper),
    for (var i = 0; i < 3; i++)
      _b(0, .02 + i * .13, .7, .08, .26, .05, 0xE8D3A8),
  ],
  // Lights over the street.
  'left_street': [
    for (var i = 0; i < 17; i++) ...[
      _b(
        -6.4 + i * .8,
        0,
        .84,
        .04,
        4.5 - .9 * math.sin((i % 8) / 8 * _pi),
        .04,
        0x3A2E40,
      ),
      _b(
        -6.4 + i * .8,
        0,
        .2,
        .2,
        4.24 - .9 * math.sin((i % 8) / 8 * _pi),
        .24,
        const [0xFFD890, 0xFF9A8A, 0xFFF3C0][i % 3],
        true,
      ),
    ],
  ],
  // Where the evening train runs.
  'left_track': [
    for (final z in [-.92, .92]) _b(0, z, 90, .14, 0, .1, 0xD8C8C0),
  ],
  // Along the river.
  'left_rail': [
    _b(0, 0, 24, .5, 0, .34, 0xB8A48C),
    _b(0, 0, 24, .36, 1.16, .16, 0xE4D2B4),
    for (var i = 0; i < 21; i++) _b(-10.0 + i, 0, .22, .22, .34, .84, 0xD0BC9E),
    for (final x in [-5.0, 0.0, 5.0]) ...[
      _b(x, 0, .56, .56, 0, 1.6, 0xB8A48C),
      _b(x, 0, .12, .12, 1.6, 1.5, 0x23262E),
      _b(x, 0, .56, .56, 3.1, .56, 0xFFD890, true),
      _b(x, 0, .7, .7, 3.66, .12, 0x23262E),
    ],
  ],
  'left_kiosk': [
    _b(0, 0, 3.4, 1.8, 0, 1.2, 0xC0563C),
    _b(0, -.7, 3.4, .4, 1.2, 1.9, 0x8A3A34),
    _b(0, -.3, 3.0, .3, 1.5, 1.4, 0xFFE2A0, true),
    for (final x in [-1.6, 1.6]) _b(x, .7, .14, .14, 1.2, 1.9, 0x8A3A34),
    for (var i = 0; i < 7; i++)
      _b(
        -1.62 + i * .54,
        .5,
        .54,
        1.7,
        3.1,
        .18,
        i.isEven ? _leftPaper : 0xE5484D,
      ),
    for (var i = 0; i < 5; i++)
      _b(
        -1.2 + i * .6,
        .5,
        .4,
        .5,
        1.2,
        .3,
        const [0xF2C14E, 0x4FA36B, 0xE59A2F, 0x3F6FD8, 0xFF7EB6][i],
      ),
  ],
  'left_counter': [
    _b(0, 0, .6, 1.8, 0, 1.0, _leftWood),
    _b(0, 0, .74, 1.94, 1.0, .08, 0xC9A27A),
    _b(.31, 0, .04, 1.5, .2, .6, 0x8C6040),
    // A bell and a form.
    _b(0, -.6, .26, .26, 1.08, .1, 0xE8C45A),
    _b(0, -.6, .08, .08, 1.18, .08, 0xE8C45A),
    _b(0, .35, .42, .6, 1.08, .02, _leftPaper),
    _b(0, .25, .3, .05, 1.1, .01, 0x3F6FD8),
    _b(0, .45, .3, .05, 1.1, .01, 0x3F6FD8),
  ],
  // Never quite shut.
  'left_drawers': [
    ..._leftChest(),
    _b(0, .55, 1.5, .2, .1, .42, 0x8C6040),
    _b(0, .68, .3, .06, .24, .1, 0xE8C45A),
    _b(-.3, .58, .7, .18, .52, .16, _leftBlue),
    _b(.14, .58, .3, .12, .52, .1, _leftHandle),
    _b(.28, .66, .08, .12, .44, .16, _leftHandle),
  ],
  'left_day1': _leftCalendar(1),
  'left_day2': _leftCalendar(2),
  'left_day3': _leftCalendar(3),
  'left_day4': _leftCalendar(9),
  'left_packed': [
    _b(0, 0, 1.1, .9, 0, .75, 0xC99A66),
    _b(0, .46, .2, .02, 0, .75, 0xE8D3A8),
    _b(.1, 0, .9, .8, .75, .6, 0xD4A874),
    _b(1.0, .2, .7, .7, 0, .55, 0xB98652),
  ],
  'left_desk': [
    _b(0, 0, 4.6, 1.2, .8, .14, _leftWood),
    for (final x in [-2.1, 2.1]) _b(x, 0, .16, 1.0, 0, .8, _leftDarkWood),
    _b(1.9, .3, .3, .3, .94, .3, 0x3A3F4A),
    _b(-1.9, .3, .5, .2, .94, .1, 0xC0392B),
  ],
  'left_bench': [
    _b(0, 0, 3.0, .7, .62, .12, _leftWood),
    _b(0, -.42, 3.0, .12, 1.0, .5, _leftWood),
    for (final x in [-1.3, 1.3]) ...[
      _b(x, 0, .14, .6, 0, .62, 0x23262E),
      _b(x, -.42, .12, .1, .62, .5, 0x23262E),
    ],
  ],
  'left_clock': [
    _b(0, 0, .18, .18, 0, 3.0, 0x23262E),
    _b(0, 0, 1.2, .3, 3.0, 1.2, 0x23262E),
    _b(0, .16, 1.0, .03, 3.1, 1.0, _leftPaper, true),
    _b(0, .19, .07, .02, 3.6, .4, 0x14161C),
    _b(.16, .19, .34, .02, 3.57, .07, 0x14161C),
  ],
  'left_canopy': [
    for (final x in [-6.0, 6.0]) _b(x, 0, .24, .24, 0, 4.4, 0x5E4430),
    _b(0, 0, 13.0, 1.4, 4.4, .2, 0x8C4A3C),
    for (var i = 0; i < 13; i++)
      _b(-6.0 + i, .68, .6, .06, 4.16, .24, 0xE8D3A8),
  ],
  'left_lamp': [
    _b(0, 0, .14, .14, 0, 3.2, 0x23262E),
    _b(0, 0, .42, .42, 3.2, .4, 0xFFD890, true),
    _b(0, 0, .54, .54, 3.6, .1, 0x23262E),
  ],
  // The front of the station, with its doorway.
  'left_front': [
    for (final x in [-4.2, 4.2]) ...[
      _b(x, 0, 6.2, .5, 0, 5.2, 0xA8604A),
      _b(x, .27, 1.4, .04, 1.4, 2.0, 0xFFD98A, true),
      _b(x, .3, .1, .03, 1.4, 2.0, 0x553722),
    ],
    _b(0, 0, 2.2, .5, 3.6, 1.6, 0xA8604A),
    _b(0, -.2, 2.2, .1, 0, 3.6, 0x14161C),
    _b(0, .1, 15.0, .9, 5.2, .3, 0x553722),
    _b(0, .3, 1.0, .08, 3.95, 1.0, _leftPaper, true),
    _b(0, .36, .07, .02, 4.45, .36, 0x14161C),
    _b(.14, .36, .3, .02, 4.42, .07, 0x14161C),
  ],
  'left_door': [
    _b(0, 0, 1.1, .12, 0, 3.55, _leftDarkWood),
    _b(0, .08, .7, .04, 1.7, 1.4, 0xFFD98A, true),
    _b(0, .08, .8, .04, .3, 1.0, _leftWood),
  ],
  // Held by the handle: it starts at the ground of its own.
  'left_brolly': [
    _b(.08, 0, .24, .1, 0, .08, _leftHandle),
    _b(0, 0, .09, .09, 0, .45, _leftHandle),
    _b(0, 0, .06, .06, .45, 1.45, 0xB8BCC6),
    _b(0, 0, 2.5, 1.7, 1.78, .1, _leftBlue),
    _b(0, 0, 1.9, 1.9, 1.84, .14, _leftBlue),
    _b(0, 0, 1.35, 1.35, 1.98, .15, 0x27407A),
    _b(0, 0, .7, .7, 2.13, .13, _leftBlue),
    _b(0, 0, .08, .08, 2.26, .2, _leftHandle),
  ],
  'left_brollyshut': [
    _b(.1, 0, .28, .12, 0, .1, _leftHandle),
    _b(0, 0, .11, .11, 0, .36, _leftHandle),
    _b(0, 0, .28, .28, .36, .7, _leftBlue),
    _b(0, 0, .18, .18, 1.06, .3, _leftBlue),
    _b(0, 0, .06, .06, 1.36, .18, 0xB8BCC6),
  ],
  'left_slip': [
    _b(0, 0, .55, .04, -.1, .7, _leftPaper),
    for (var i = 0; i < 4; i++)
      _b(0, .03, .4, .01, .05 + i * .12, .03, 0x3F6FD8),
  ],
  'left_glove': [
    _b(0, 0, .34, .18, 0, .32, 0xC0392B),
    _b(0, 0, .36, .2, 0, .1, _leftPaper),
    for (var i = 0; i < 4; i++)
      _b(-.13 + i * .087, 0, .07, .16, .32, .16, 0xC0392B),
    _b(.23, 0, .1, .16, .14, .2, 0xC0392B),
  ],
  'left_book': [
    _b(0, 0, .5, .14, 0, .62, 0x6D4C9F),
    _b(.03, 0, .46, .1, .04, .54, _leftPaper),
    _b(0, .08, .5, .02, 0, .62, 0x6D4C9F),
    _b(0, .1, .3, .01, .38, .1, 0xE8C45A),
  ],
  'left_notebook': [
    _b(0, 0, .5, .06, -.05, .62, 0x2F5D50),
    _b(0, .04, .42, .02, 0, .52, _leftPaper),
  ],
  'left_shoe': [
    _b(0, 0, .28, .54, 0, .06, _leftPaper),
    _b(0, 0, .26, .5, .06, .12, 0xE5484D),
    _b(0, -.1, .26, .28, .18, .16, 0xE5484D),
    _b(0, .06, .2, .1, .18, .03, _leftPaper),
  ],
  'left_lunch': [
    _b(0, 0, .46, .24, 0, .08, 0xE8C47A),
    _b(0, 0, .48, .26, .08, .05, 0x4FA36B),
    _b(0, 0, .48, .26, .13, .04, 0xC0392B),
    _b(0, 0, .46, .24, .17, .08, 0xE8C47A),
  ],
  // A little wooden umbrella to hang on a key.
  'left_charm': [
    _b(0, 0, .34, .12, .2, .08, _leftBlue),
    _b(0, 0, .2, .12, .28, .08, _leftBlue),
    _b(0, 0, .05, .05, .02, .18, _leftHandle),
    _b(.04, 0, .12, .05, 0, .05, _leftHandle),
  ],
  'left_carton': [
    _b(0, 0, .7, .5, -.2, .5, 0xC99A66),
    _b(0, 0, .14, .52, -.2, .51, 0xE8D3A8),
  ],
};

// --- the places -------------------------------------------------------------------

_Place? _leftPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  if (!s.set.any((o) => o.id.startsWith('left_'))) return null;
  if (has('left_officewall'))
    return _leftOfficePlace(s.dark, has('left_chest'));
  if (has('left_doorwall')) return _leftDoorPlace(false);
  if (has('left_duskwall')) return _leftDoorPlace(true);
  if (has('left_hallwall')) return _leftHallPlace;
  if (has('left_storewall') || has('left_storeduskwall'))
    return _leftStorePlace(s.dark);
  if (has('left_pimwall')) return _leftPimPlace;
  if (has('left_deskwall')) return _leftDeskPlace;
  if (has('left_carwall')) return _leftCarPlace;
  if (has('left_rail')) return _leftRiverPlace;
  if (has('left_street')) return _leftStreetPlace;
  if (has('left_track')) return _leftTrackPlace;
  if (has('left_front')) return _leftFrontPlace;
  return _leftStationPlace(s.dark, s.rain);
}

_Walls _leftRoomWalls(bool dusk) => dusk
    ? const _Walls(8.6, -3.6, 5.4, 0x5E7A74, 0x4A342A, 0x6A5A58, 0x3E2E28)
    : const _Walls(8.6, -3.6, 5.4, 0x7FA08C, 0x5E4430, 0xEADFC2, 0x8A6444);

_Place _leftOfficePlace(bool dusk, bool chest) => _Place(
  'leftoffice$dusk$chest',
  walls: _leftRoomWalls(dusk),
  patches: [
    ..._boards(8.6, -3.6, 0xB07F54, 0xA6764C, 0x865C3A),
    ..._carpet(-.2, 1.0, 3.6, 1.9, 0x9C3F3A, 0xE8C48A),
  ],
  glows: [(0, .4, 3.4, 0xFFE2A8, dusk ? .55 : .3)],
  things: const [
    On('pendant', -2.8, -.4),
    On('pendant', 2.8, -.4),
    On('cornerlamp', 6.9, -2.6),
    On('wallclock', 1.3, -3.4),
    On('left_packed', -7.0, .6, r: .3),
    On('crate', 7.2, .6, r: -.3),
    On('bookstack', 6.0, 1.6, r: .5),
    On('floorplant', -5.9, -2.6),
    On('globe', 5.6, -2.6),
    On('guitar', 4.4, -3.0),
    On('bike', -6.9, 3.0, r: .4),
  ],
);

_Place _leftDoorPlace(bool dusk) => _Place(
  'leftdoor$dusk',
  walls: _leftRoomWalls(dusk),
  patches: [
    ..._boards(8.6, -3.6, 0xB07F54, 0xA6764C, 0x865C3A),
    ..._carpet(0, -1.6, 1.5, 1.4, 0x3F6FA0, 0xE8D3A8),
    if (!dusk) ...[
      ..._sunOn(-4.8, -2.4, 0xE8BE84),
      ..._sunOn(4.8, -2.4, 0xE8BE84),
    ],
  ],
  glows: [(0, -1, 3.2, 0xFFE2A8, dusk ? .6 : .3)],
  things: const [
    On('curtainrose', -7.3, -3.3, k: .01),
    On('pendant', -3.2, -.6),
    On('pendant', 3.2, -.6),
    On('coats', 2.4, -3.2),
    On('left_bench', -4.9, -2.7),
    On('floorplant', -7.6, -2.8),
    On('cabinet', 7.9, .6, r: -_pi / 2),
    On('armchair', 5.4, -2.0, r: -.5),
    On('bookstack', 3.8, -2.6, r: .4),
    On('tallbooks', -8.0, .8, r: _pi / 2),
    On('photos', -2.4, -3.2, k: .6),
  ],
);

final _leftHallPlace = _Place(
  'lefthall',
  walls: const _Walls(10.4, -4.6, 6.4, 0xE4CFA8, 0x8A4A3A, 0xF6E6C4, 0xB07A4A),
  patches: [
    ..._tiles(10.4, -4.6, 1.2, 0xE9DCC4, 0xC98F78),
    (-1.2, -4.6, 1.2, 9, 0xB8503F),
    (-1.05, -4.6, 1.05, 9, 0xC7604C),
  ],
  glows: const [
    (-4.6, -1.8, 2.6, 0xFFF1C8, .6),
    (3.3, -2.6, 2.6, 0xFFE2A8, .6),
    (-8.2, -1.6, 2.2, 0xFFF1C8, .5),
  ],
  things: const [
    On('left_bench', -4.6, -2.6),
    On('left_bench', -8.0, -2.4),
    On('floorplant', -2.9, -4.0),
    On('floorplant', 6.3, -4.0),
    On('trash', .4, -4.0),
    On('left_packed', 8.6, -3.2, r: -.2, k: .8),
    On('left_kiosk', 9.2, -.4, r: -_pi / 2),
    On('boxes', -9.4, 1.6, r: .3),
    On('pendant', -4.6, -1.4),
    On('pendant', 3.3, -1.8),
  ],
  moves: (t, s) => [_leftTrainBy(t, -9.6)],
);

_Place _leftStorePlace(bool dusk) => _Place(
  'leftstore$dusk',
  walls: _Walls(
    4.3,
    -7,
    5.4,
    dusk ? 0x6E5648 : 0x9A7A5A,
    0x5E4430,
    dusk ? 0x4A3C38 : 0xC9AE88,
    0x6E4C34,
  ),
  patches: [
    ..._boards(4.3, -7, 0xA2754C, 0x986C45, 0x7A5434),
    (-1.2, -6.4, 1.2, 9, 0x3F7F78),
    (-1.05, -6.4, 1.05, 9, 0x4C8F86),
  ],
  glows: [
    (0, -5, 2.4, 0xFFE2A8, dusk ? .6 : .5),
    (0, -1, 2.8, 0xFFE2A8, dusk ? .7 : .5),
  ],
  things: const [
    On('pendant', 0, -4.6),
    On('pendant', 0, -1.2),
    On('globe', -2.0, -6.2),
    On('bike', 2.1, -6.3),
    On('crate', -2.6, 4.4),
  ],
);

final _leftPimPlace = _Place(
  'leftpim',
  walls: const _Walls(
    8.6,
    -3.4,
    5.4,
    0xC98A6A,
    0x6E3F34,
    0xF0DCC0,
    0x8A5A40,
    stripe: 0xD29878,
  ),
  patches: [
    ..._boards(8.6, -3.4, 0xB07F54, 0xA6764C, 0x865C3A),
    ..._carpet(0, .6, 4.2, 1.7, 0x3F6A7A, 0xE8D3A8),
  ],
  glows: const [(.6, -1.8, 3.6, 0xFFE9B8, .6)],
  things: const [
    On('cornerlamp', -4.4, -2.7),
    On('pendant', -2.0, -.6),
    On('pendant', 3.2, -.6),
    On('cabinet', -7.0, -2.6),
    On('tallbooks', 7.4, -2.7),
    On('floorplant', 5.9, -2.7),
    On('window', -8.4, .4, r: _pi / 2),
    On('cat', -5.6, -.6, r: .6, k: .8),
  ],
);

final _leftDeskPlace = _Place(
  'leftdesk',
  walls: _leftRoomWalls(true),
  patches: [
    ..._boards(8.6, -3.6, 0x9A6E50, 0x90664A, 0x744E38),
    ..._carpet(-1.2, -.2, 3.2, 1.7, 0x7A3A44, 0xD9B080),
  ],
  glows: const [(-1.4, .2, 3.2, 0xFFE2A8, .8), (4, -2, 2, 0xFFB890, .5)],
  things: const [
    On('cornerlamp', -5.4, -2.5),
    On('left_packed', -7.2, -2.4),
    On('left_packed', 7.4, -1.4, r: -.4),
    On('chair', -4.4, -.2, r: .8),
    On('left_shelfbare', -7.8, 1.2, r: _pi / 2),
  ],
);

final _leftCarPlace = _Place(
  'leftcar',
  walls: const _Walls(8.6, -2.6, 5, 0xA8483C, 0x6E2A26, 0xF0DDB4, 0xC9A23A),
  patches: [
    for (var i = 0; i < 12; i++)
      (-8.6, -2.6 + i * .8, 8.6, -1.8 + i * .8, i.isEven ? 0x6A7080 : 0x636978),
    (-8.6, .4, 8.6, 1.9, 0x9C3F3A),
    (-8.6, .5, 8.6, 1.8, 0xAE4C44),
  ],
  glows: const [(-1, 0, 2.6, 0xFFF1C8, .4), (4, 0, 2.6, 0xFFF1C8, .4)],
  moves: (t, s) => [_leftFields(t * 7.5)],
);

/// Along the line: grass, stones and the rails.
final _leftTrackPlace = _Place(
  'lefttrack',
  patches: [
    (-60, -40, 60, -5.0, 0x8A6A72),
    (-60, -5.0, 60, .4, 0x6A5A62),
    (-60, .4, 60, 12, 0x7A6A5C),
    (-60, 1.6, 60, 1.8, 0x8A7866),
  ],
  far: (s) => _hills(s, 0x5A4A78, high: 6),
  moves: (t, s) => [
    ..._clouds(t, c: 0xF4A890),
    _leftFields(t * 7.5, dusk: true, behind: -9),
    _leftPoles(t * 7.5),
  ],
);

final _leftRiverPlace = _Place(
  'leftriver',
  patches: [
    (-60, -60, 60, -2.6, 0x3E4C86),
    for (var i = 0; i < 22; i++)
      (
        -18.0 + (i * 7.3) % 36,
        -24.0 + i * .95,
        -16.4 + (i * 7.3) % 36 + 1.4 * _rnd(i, 2.1),
        -23.9 + i * .95,
        const [0xF0A878, 0x8A7AB8, 0xFFD890][i % 3],
      ),
    (-60, -2.6, 60, 12, 0x9A7A74),
    for (var i = 0; i < 15; i++) (-60, -2.2 + i, 60, -2.15 + i, 0x86685F),
    for (var i = 0; i < 24; i++)
      (-24.0 + i * 2, -2.2, -23.95 + i * 2, 12, 0x86685F),
  ],
  glows: const [
    (-5, -1, 2.6, 0xFFD890, .7),
    (0, -1, 2.6, 0xFFD890, .7),
    (5, -1, 2.6, 0xFFD890, .7),
  ],
  things: const [
    On('pottree', -7.4, -1.2),
    On('pottree', 7.4, -1.2),
    On('flowertub', 3.4, -1.1),
    On('flowertub', -3.4, -1.1),
    On('left_bench', 8.6, .4, r: -.5),
  ],
  far: (s) => _town(s, at: 24, tall: 10, lit: .7),
  moves: (t, s) => [
    ..._clouds(t, c: 0xE8909A),
    ..._fireflies(t, wide: 8, by: -1),
  ],
);

final _leftStreetPlace = _Place(
  'leftstreet',
  patches: [
    (-60, -30, 60, -5.4, 0x7A6E80),
    (-60, -5.4, 60, -5.1, 0xB0A0A8),
    (-60, -5.1, 60, -1.6, 0x4A4658),
    for (var i = 0; i < 16; i++)
      (-32.0 + i * 4, -3.5, -30.0 + i * 4, -3.3, 0xE4D8C8),
    (-60, -1.6, 60, -1.3, 0xB0A0A8),
    (-60, -1.3, 60, 12, 0x8E7E8A),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -1.3, -25.95 + i * 2, 12, 0x7E6F7C),
    (-60, 2.4, 60, 2.45, 0x7E6F7C),
  ],
  glows: const [
    (-6.4, .2, 2.6, 0xFFD890, .7),
    (0, -5.4, 4.0, 0xFFD890, .6),
    (6.4, .2, 2.6, 0xFFD890, .7),
  ],
  things: const [
    On('fcafe', 0, -9.6),
    On('fhouse1', -9.2, -9.6),
    On('fhouse2', 9.2, -9.6),
    On('fhouse2', -17.2, -9.6),
    On('fhouse1', 17.2, -9.6),
    On('lamppost', -6.4, -.9),
    On('lamppost', 6.4, -.9),
    On('lamppost', -4.4, -7.6),
    On('lamppost', 12.6, -7.6),
    On('pottree', 4.4, -7.7),
    On('pottree', -11.4, -7.7),
    On('flowertub', 2.4, -7.6),
    On('mailbox', -7.6, -.9),
    On('car2', 11.0, -4.2),
    On('bike', -2.9, -7.7),
    On('hydrant', 9.4, -.8),
  ],
  far: (s) => _town(s, at: 21, tall: 11, lit: .6),
  moves: (t, s) => _clouds(t, c: 0xE8909A),
);

final _leftFrontPlace = _Place(
  'leftfront',
  patches: [
    (-60, -30, 60, 3.6, 0x5E6478),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -4, -25.95 + i * 2, 3.6, 0x505669),
    for (var i = 0; i < 4; i++)
      (-60, -2.6 + i * 1.6, 60, -2.55 + i * 1.6, 0x505669),
    (-60, 3.6, 60, 3.9, 0x9AA1B2),
    (-60, 3.9, 60, 12, 0x3A3E4E),
    // Light on the wet stones.
    (-1.0, -3.4, 1.0, 1.4, 0xA08A6A),
    (-5.2, -3.4, -3.2, -.6, 0x8E7C68),
    (3.2, -3.4, 5.2, -.6, 0x8E7C68),
    (-4.0, 1.8, -2.2, 2.3, 0x7A86B0),
    (2.8, 2.2, 4.6, 2.7, 0x7A86B0),
  ],
  glows: const [
    (-4.6, -1.0, 2.8, 0xFFD890, .8),
    (4.6, -1.0, 2.8, 0xFFD890, .8),
    (0, -2.6, 2.4, 0xFFE2A8, .8),
  ],
  things: const [
    On('fhouse2', -12.6, -4.4),
    On('fhouse1', 12.6, -4.4),
    On('pottree', -7.4, -2.6),
    On('pottree', 7.4, -2.6),
    On('left_bench', -6.2, -2.8),
    On('bike', 6.0, -3.0),
    On('flowertub', -2.3, -3.0),
    On('flowertub', 2.3, -3.0),
    On('lamppost', -11.0, .6),
    On('lamppost', 11.0, .6),
  ],
  far: (s) => _town(s, at: 21, tall: 11, lit: .6),
);

_Place _leftStationPlace(bool dark, bool rain) => _Place(
  'leftstation$dark$rain',
  patches: [
    (-60, -40, 60, -6.4, dark ? 0x4E5A58 : 0x8FB87A),
    // The rails, then the platform.
    (-60, -6.4, 60, -3.2, dark ? 0x3E3A40 : 0x7A6E64),
    for (var i = 0; i < 44; i++)
      (-22.0 + i, -5.9, -21.5 + i, -3.5, dark ? 0x54403A : 0x6A4A34),
    (-60, -5.5, 60, -5.36, 0xC8CCD4),
    (-60, -4.0, 60, -3.86, 0xC8CCD4),
    (-60, -3.2, 60, -2.9, 0xF2C14E),
    (-60, -2.9, 60, 12, dark ? 0x5E6274 : 0xD2C2A8),
    for (var i = 0; i < 26; i++)
      (-26.0 + i * 2, -2.9, -25.95 + i * 2, 12, dark ? 0x4E5264 : 0xBCAA90),
    for (var i = 0; i < 6; i++)
      (-60, -1.4 + i * 1.6, 60, -1.35 + i * 1.6, dark ? 0x4E5264 : 0xBCAA90),
    if (rain) ...[
      (-4.6, .8, -2.4, 1.5, 0x8A98C0),
      (2.6, 1.4, 5.4, 2.1, 0x8A98C0),
      (-1.2, 2.6, 1.2, 3.1, 0x8A98C0),
    ],
  ],
  glows: [
    if (dark) ...const [
      (-5.4, -1.2, 2.8, 0xFFD890, .7),
      (5.4, -1.2, 2.8, 0xFFD890, .7),
    ],
  ],
  things: [
    const On('left_lamp', -5.4, -2.0),
    const On('left_lamp', 5.4, -2.0),
    const On('left_kiosk', 9.6, -.6, r: -.4),
    const On('left_kiosk', -10.6, -.4, r: .5),
    const On('left_packed', -7.6, -.6, r: .3, k: .9),
    const On('left_bench', 6.8, .6, r: -.5),
    const On('flowertub', -3.6, -2.2),
    const On('flowertub', 3.6, -2.2),
    const On('trash', 7.8, -2.0),
    const On('oak', -13, -10.4),
    const On('oak', -6.4, -11.4),
    const On('oak', 1.0, -10.8),
    const On('oak', 7.8, -11.2),
    const On('oak', 14.4, -10.4),
  ],
  far: (s) => _town(s, at: 25, tall: 9, lit: dark ? .6 : .2),
  moves: (t, s) => [
    if (!rain) ..._clouds(t, c: dark ? 0x6A6488 : 0xFFFFFF),
    if (!rain && !dark) ..._birds(t),
  ],
);

// --- what goes by -----------------------------------------------------------------

/// Trees, barns and hedges behind the windows of the train, [gone] metres on.
Body _leftFields(double gone, {bool dusk = false, double behind = -6}) {
  final out = <Poly>[_passengerFirst(-5)];
  double at(double home, double k) => (home - gone * k) % 64 - 32;
  void box(double x, double z, double w, double y0, double y1, int c) => addBox(
    out,
    V3(x - w / 2, y0, z - .5),
    V3(x + w / 2, y1, z + .5),
    Color(0xFF000000 | c),
    bottom: false,
  );
  for (var i = 0; i < 9; i++) {
    final x = at(i * 7.1, 1), z = behind - 2 - 3 * _rnd(i, 3.9);
    box(x, z, .4, 0, 1.8, dusk ? 0x3A2E40 : 0x7A5A40);
    box(
      x,
      z,
      2.6,
      1.5,
      3.8 + _rnd(i, 6.1),
      dusk
          ? const [0x4A4A70, 0x5A4668][i % 2]
          : const [0x5E9A5A, 0x86B45E][i % 2],
    );
  }
  for (var i = 0; i < 3; i++) {
    final x = at(i * 21.0 + 5, .7), z = behind - 7.5;
    box(x, z, 5, -.5, 3.4, dusk ? 0x7A4660 : 0xC0563C);
    box(x, z, 5.6, 3.4, 4.0, dusk ? 0x3E3050 : 0x6E3F34);
    _passengerQuad(out, x - 1.6, x - .6, 1.4, 2.5, z + .52, 0xFFE2A0);
    _passengerQuad(out, x + .7, x + 1.7, 1.4, 2.5, z + .52, 0xFFE2A0);
  }
  return Body(out);
}

/// The poles between us and the train.
Body _leftPoles(double gone) {
  final out = <Poly>[_passengerFirst(1)];
  for (var i = 0; i < 3; i++) {
    final x = (i * 22.0 - gone * 1.2) % 66 - 33;
    addBox(
      out,
      V3(x - .09, 0, .9),
      V3(x + .09, 5.6, 1.08),
      const Color(0xFF3A2E40),
    );
    addBox(
      out,
      V3(x - .8, 4.8, .92),
      V3(x + .8, 4.95, 1.06),
      const Color(0xFF3A2E40),
    );
  }
  return Body(out);
}

/// A train far behind the windows, now and then.
Body _leftTrainBy(double t, double z) {
  final out = <Poly>[_passengerFirst(-6)];
  final x = -46 + (t * 6) % 92;
  for (var n = 0; n < 3; n++) {
    final at = x - n * 9.4;
    addBox(
      out,
      V3(at - 4.5, .4, z - 1),
      V3(at + 4.5, 3.6, z),
      const Color(0xFF2F6B58),
    );
    for (var i = 0; i < 4; i++) {
      _passengerQuad(
        out,
        at - 3.9 + i * 2.1,
        at - 2.4 + i * 2.1,
        1.7,
        2.9,
        z + .02,
        0xFFE2A0,
      );
    }
  }
  return Body(out);
}

/// The train with its middle door at [x].
List<Body> _leftTrain(double x, [double z = -4.75]) => [
  for (final at in [x, x - 13.4]) ...[
    _prop(On('left_coach', at, z)),
    _prop(On('left_coachside', at, z)),
  ],
  _prop(On('left_engine', x + 9.2, z)),
];

/// On a seat of the train that is [x] along.
Actor _leftRides(
  AvatarConfig c,
  double x,
  double s,
  double t, {
  double z = -4.75,
  double turn = 0,
  double nod = 0,
  double seed = 0,
}) => _stands(
  c,
  x + s,
  z - .15,
  0,
  t,
  y: 1.02,
  sit: 1,
  knee: 1,
  reach: .2,
  turn: turn,
  nod: nod,
  seed: seed,
);

/// [c] in the train that stands [x] along, riding on seat [s] until [up]: then
/// up, along to the door, and out along [path].
Actor _leftGetsOff(
  AvatarConfig c,
  double x,
  double s,
  double up,
  List<(double, Offset)> path,
  double t, {
  double? then,
  bool talk = false,
  double seed = 0,
}) {
  final rides = _leftRides(c, x, s, t, seed: seed);
  if (t < up + .7) {
    final k = _ease(up, up + .7, t);
    return rides.copyWith(
      pos: rides.pos - V3(0, (rides.pos.y - _leftFloor) * k, 0),
      sit: 1 - k,
      knee: 1 - k,
      reach: .2 * (1 - k),
      facing: turnToward(0, s < 0 ? _pi / 2 : -_pi / 2, k),
    );
  }
  final seat = Offset(rides.pos.x, rides.pos.z), door = Offset(x, seat.dy);
  final p = _roams(
    c,
    [(up + .7, seat), (up + 1.5, door), (up + 1.9, door), ...path],
    t,
    then: then,
    talk: talk,
  );
  return p.copyWith(
    pos: p.pos + V3(0, _leftFloor * (1 - _ease(up + 1.9, up + 2.6, t)), 0),
  );
}

/// [c] along [path] into the train, stepping up at [up].
Actor _leftGetsOn(
  AvatarConfig c,
  List<(double, Offset)> path,
  double up,
  double t, {
  double? then,
  bool talk = false,
}) {
  final p = _roams(c, path, t, then: then, talk: talk);
  return p.copyWith(pos: p.pos + V3(0, _leftFloor * _ease(up, up + .8, t), 0));
}

/// [id] out of the hands of [one] and into those of [other], [k] of the way.
(Actor, Actor, Body) _leftPasses(
  Actor one,
  Actor other,
  String id,
  double k, {
  required double size,
  double gives = 0,
  double takes = 0,
  double up = 0,
}) {
  Body make(V3 at, double face) =>
      _prop(On(id, at.x, at.z, y: at.y - .05, r: face, k: size));
  var from = one.pos;
  final (giver, held) = _holdsUp(one, (at, face) {
    from = at;
    return make(at, face);
  }, out: gives);
  if (k <= 0) return (giver, other, held);
  final (taker, passed) = _holdsUp(
    other,
    (at, face) => make(at, turnToward(one.facing, face, k)),
    take: k,
    up: up,
    out: takes,
    from: from,
  );
  return (
    k < 1 ? giver.copyWith(grip: 1 - k, busy: math.max(one.busy, 1 - k)) : one,
    taker,
    passed,
  );
}

/// How high the floor of a carriage is.
const _leftFloor = .52;

// --- what is written --------------------------------------------------------------

const _leftDots = {
  'B': ['110', '101', '110', '101', '110'],
  'C': ['111', '100', '100', '100', '111'],
  'D': ['110', '101', '101', '101', '110'],
  'G': ['111', '100', '101', '101', '111'],
  'L': ['100', '100', '100', '100', '111'],
  'P': ['111', '101', '111', '100', '100'],
  'W': ['10001', '10001', '10101', '11011', '10001'],
};

/// Like [_painted], with the letters this film needs as well.
Body _leftWritten(
  String words,
  double y,
  double z, {
  double at = 0,
  double dot = .075,
  double shown = 1,
  Color color = const Color(0xFF1F3566),
}) {
  final polys = <Poly>[];
  final letters = [
    for (var i = 0; i < words.length; i++)
      _leftDots[words[i]] ?? _dots[words[i]]!,
  ];
  var left = (shown * words.length).ceil();
  var x = at - (letters.fold(-1, (n, l) => n + l.first.length + 1)) * dot / 2;
  for (final letter in letters) {
    if (left-- <= 0) break;
    for (final (down, line) in letter.indexed) {
      for (var n = 0; n < line.length; n++) {
        if (line[n] != '1') continue;
        final px = x + n * dot, py = y - down * dot;
        addBox(
          polys,
          V3(px, py, z),
          V3(px + dot, py + dot, z + .03),
          color,
          finish: Finish.flat,
        );
      }
    }
    x += (letter.first.length + 1) * dot;
  }
  return Body(polys);
}

/// The same lying down, to be read from our side: [x] is the middle.
Body _leftFlat(
  String words,
  double x,
  double y,
  double z, {
  double dot = .05,
  double shown = 1,
  Color color = const Color(0xFF1F3566),
}) {
  final polys = <Poly>[];
  final letters = [
    for (var i = 0; i < words.length; i++)
      _leftDots[words[i]] ?? _dots[words[i]]!,
  ];
  var left = (shown * words.length).ceil();
  var at = x - (letters.fold(-1, (n, l) => n + l.first.length + 1)) * dot / 2;
  for (final letter in letters) {
    if (left-- <= 0) break;
    for (final (down, line) in letter.indexed) {
      for (var n = 0; n < line.length; n++) {
        if (line[n] != '1') continue;
        addBox(
          polys,
          V3(at + n * dot, y, z + down * dot),
          V3(at + (n + 1) * dot, y + .015, z + (down + 1) * dot),
          color,
          finish: Finish.flat,
          bottom: false,
        );
      }
    }
    at += (letter.first.length + 1) * dot;
  }
  return Body(polys);
}

/// The big form that is left on the desk, [x] along.
List<Body> _leftLastForm(double t, double x) {
  final sheet = <Poly>[];
  addBox(
    sheet,
    V3(x - 1.95, .96, -.9),
    V3(x + 1.95, 3.9, -.82),
    const Color(0xFFFFF9EC),
  );
  const red = Color(0xFFB3262E), green = Color(0xFF2E7D4F);
  return [
    Body(sheet),
    _leftWritten('ITEM', 3.5, -.8, at: x, shown: _ease(5, 6.5, t)),
    _leftWritten(
      'TWO PEOPLE',
      2.9,
      -.8,
      at: x,
      shown: _ease(7, 10, t),
      color: red,
    ),
    _leftWritten('STATUS', 2.15, -.8, at: x, shown: _ease(12, 13.5, t)),
    _leftWritten(
      'FOUND',
      1.55,
      -.8,
      at: x,
      shown: _ease(14, 16, t),
      color: green,
    ),
  ];
}

// --- the acting -------------------------------------------------------------------

const _leftDoorDay = _Light(
  0x8FA3B0,
  0xE9D9B8,
  0xB07F54,
  0xA6764C,
  wall: 'left_doorwall',
);
const _leftDoorDusk = _Light(
  0x4A4478,
  0xF0A070,
  0x9A6E50,
  0x90664A,
  wall: 'left_duskwall',
  dark: true,
);
const _leftHall = _Light(
  0x9CCBEA,
  0xF7ECCB,
  0xE9DCC4,
  0xD8C8AC,
  wall: 'left_hallwall',
  wallZ: -4.6,
);
const _leftStore = _Light(
  0x9CCBEA,
  0xF7ECCB,
  0xA2754C,
  0x986C45,
  wall: 'left_storewall',
  wallZ: -7,
);
const _leftStoreDusk = _Light(
  0x4A4478,
  0xF0A070,
  0x86604A,
  0x7C5844,
  wall: 'left_storeduskwall',
  wallZ: -7,
  dark: true,
);
const _leftPimLight = _Light(
  0x9CCBEA,
  0xF7ECCB,
  0xB07F54,
  0xA6764C,
  wall: 'left_pimwall',
  wallZ: -3.4,
);
const _leftDeskLight = _Light(
  0x4A4478,
  0xF0A070,
  0x9A6E50,
  0x90664A,
  wall: 'left_deskwall',
  dark: true,
);
const _leftSunset = _Light(0x4A4A8C, 0xF4A07A, 0x8A6A72, 0x80626A, stars: .1);

/// The one who also works there, and writes things down.
const _leftPim = AvatarConfig(
  skin: 3,
  hair: 2,
  hairColor: 3,
  shirt: 6,
  accessory: 1,
);

/// The side of the office: the counter from its end, shelves behind.
const _leftSide = [
  On('left_shelf', -4.0, -3.0),
  On('left_shelf', -1.1, -3.0),
  On('left_counter', 0, .4),
];

/// Behind the counter, as one sees it who has lost something.
const _leftFrontSet = [
  On('left_shelf', -6.0, -3.0),
  On('left_shelf', -3.0, -3.0),
  On('left_shelf', 0, -3.0),
  On('left_shelf', 3.0, -3.0),
  On('left_shelf', 6.0, -3.0),
  On('left_long', 0, 1.0),
];

/// Between the shelves at the back.
List<On> _leftAisle(String shelf) => [
  for (final z in [-5.4, -2.6, .2]) ...[
    On(shelf, -3.65, z, r: _pi / 2),
    On(shelf, 3.65, z, r: -_pi / 2),
  ],
];

const _leftInHall = [On('left_bench', -4.6, -2.6)];

const _leftPlatform = [
  On('left_canopy', 0, -2.4),
  On('left_clock', -8.6, -1.9),
];

const _leftSeats = [
  On('left_seat', -4.9, -1.0),
  On('left_seat', -3.5, -1.0),
  On('left_seat', -.7, -1.0),
  On('left_seat', .7, -1.0),
  On('left_seat', 3.5, -1.0),
  On('left_seat', 4.9, -1.0),
];

/// The chest of drawers and the shelves round it.
const _leftByChest = [
  On('left_shelf', -4.2, -3.0),
  On('left_shelf', 4.2, -3.0),
  On('left_chest', 0, -1.9, k: 1.5),
];

/// Its bottom drawer, [out] of it from 0 to 1.
Body _leftSlides(double out, {bool brolly = true}) => _prop(
  On(
    brolly ? 'left_bottom' : 'left_bottomforms',
    0,
    -1.9 + (.43 + .74 * out) * 1.5,
    k: 1.5,
  ),
);

/// The door of the office, [open] from 0 to 1.
Body _leftSwings(double open) =>
    _prop(On('left_leaf', -1.0, -3.55, r: -1.35 * open));

/// Hopping about for crumbs.
List<Body> _leftPigeons(double t) => [
  for (var i = 0; i < 4; i++)
    () {
      final hop = _pulse(.0, .5, (t * .8 + i * .37) % 1.6);
      final x = -2.6 + i * 1.7 + .5 * math.sin(t * .3 + i * 2);
      final z = 2.0 + .4 * math.sin(t * .23 + i), out = <Poly>[];
      void box(double dx, double y, double w, double h, int c) => addBox(
        out,
        V3(x + dx - w / 2, y + .12 * hop, z - .09),
        V3(x + dx + w / 2, y + h + .12 * hop, z + .09),
        Color(0xFF000000 | c),
      );
      final s = i.isEven ? 1.0 : -1.0;
      box(0, .1, .34, .2, const [0x8C93A3, 0xB8BCC6, 0x7A7F94][i % 3]);
      box(.18 * s, .24, .15, .16, 0x5E6A8A);
      box(.28 * s, .28, .08, .05, 0xF2C14E);
      box(-.22 * s, .16, .16, .08, 0x5A6070);
      return Body(out);
    }(),
];

/// The two with the blue umbrella between them, [a] on the left of the
/// picture. [a] holds it, and [given] is how far it has gone over to [b].
Moment _leftUnder(Actor a, Actor b, {double given = 0, bool open = true}) {
  Body brolly(V3 at, double face) => _prop(
    On(
      open ? 'left_brolly' : 'left_brollyshut',
      at.x,
      at.z,
      y: at.y - .4,
      r: face + _pi,
    ),
  );
  if (given >= 1) {
    final (me, held) = _holdsUp(b, brolly, side: -1);
    return _cut(actors: [a, me], bodies: [held]);
  }
  var from = a.pos;
  final (me, held) = _holdsUp(a, (at, face) {
    from = at;
    return brolly(at, face);
  }, side: 1);
  if (given <= 0) return _cut(actors: [me, b], bodies: [held]);
  final (you, passed) = _holdsUp(
    b,
    (at, face) => brolly(at, turnToward(a.facing, face, given)),
    take: given,
    side: -1,
    from: from,
  );
  return _cut(
    actors: [
      me.copyWith(grip: 1 - given, busy: math.max(a.busy, 1 - given)),
      you,
    ],
    bodies: [passed],
  );
}

// --- the film ---------------------------------------------------------------------

final FilmShot _leftStation = _taleShot(
  light: _leftNoon,
  seconds: 23,
  set: _leftPlatform,
  title: 'The Things We Left Behind',
  kicker: 'A love story about lost things.',
  from: const Shot(-3.4, -3, .4, .16, 15.5, y: 3.0),
  to: const Shot(1.4, -.6, -.14, .08, 7.4, y: 2.0),
  lines: const [
    FilmLine(6, '', 'An old train station, and a very small office.'),
    FilmLine(11.5, '', '{b} looks after the things that people lose.'),
    FilmLine(17, '', 'Some are asked for. Most are not.'),
  ],
  act: (t, a, b, who) {
    final x = -44 + 44 * _ease(-4, 6.4, t);
    return _cut(
      actors: [
        _walks(
          b,
          const Offset(8.6, 1.2),
          const Offset(1.6, .9),
          4,
          10.4,
          t,
          then: -.1,
        ).copyWith(turn: .7 * _pulse(12.6, 17, t)),
        // One gets off, and one gets on.
        if (t > 1)
          _leftGetsOff(_passer(1), x, -2.0, 6.4, const [
            (9.8, Offset(-.4, -1.7)),
            (17, Offset(-9.6, -1.2)),
          ], t),
        _leftGetsOn(
          _passer(3),
          const [
            (10.4, Offset(3.2, -1.6)),
            (13.0, Offset(.2, -1.9)),
            (15.6, Offset(.1, -4.9)),
            (16.1, Offset(.1, -4.9)),
            (17.3, Offset(1.9, -4.9)),
          ],
          14.5,
          t,
          then: 0,
        ),
        if (t > 1) _leftRides(_passer(6), x, -3.6, t, turn: .4),
        if (t > 1) _leftRides(_passer(8), x, 3.6, t, turn: -.4, seed: 2),
      ],
      bodies: _leftTrain(x),
    );
  },
);

final FilmShot _leftWork = _taleShot(
  light: _leftStore,
  seconds: 23,
  set: _leftAisle('left_shelf'),
  from: const Shot(-1.7, -4.6, .5, .16, 6.4, y: 2.6),
  to: const Shot(.3, -1.0, -.2, .08, 4.0, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'Umbrellas, bags, keys and books.'),
    FilmLine(7, 'b', 'One red glove. Found on the seven o\u2019clock train.'),
    FilmLine(13, '', 'Every day is the same as the one before.'),
    FilmLine(18, '', 'Until the door opened that afternoon.'),
  ],
  act: (t, a, b, who) {
    final (me, glove) = _inHands(
      _walks(
        b,
        const Offset(0, -5.4),
        const Offset(0, -1.2),
        .8,
        5.4,
        t,
        then: .15,
        talk: who == 'b',
      ).copyWith(
        nod: .2 * _ease(6, 7, t) * (1 - _ease(17, 18, t)),
        turn: -.7 * _ease(18, 19, t),
      ),
      'left_glove',
      k: 1.5,
      drop: .3,
      up: .1 * _pulse(6.4, 12, t),
    );
    return _cut(actors: [me], bodies: [glove]);
  },
);

/// Through the door and up to the counter, where {b} waits.
Moment _leftEnters(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  double shows = 0,
  double nodB = 0,
}) => _cut(
  actors: [
    _walks(
      a,
      const Offset(.2, -6.2),
      const Offset(-.5, .3),
      1.6,
      7,
      t,
      then: .5,
      talk: who == 'a',
    ).copyWith(
      reach: shows > 0 ? .75 * shows : null,
      arms: shows > 0 ? .25 * shows : null,
    ),
    _stands(b, 1.1, 3.5, _pi + .45, t, talk: who == 'b', nod: nodB, seed: 2),
  ],
  bodies: [_leftSwings(_ease(1.4, 2.6, t) * (1 - _ease(6, 7.4, t)))],
);

const _leftDoorSet = [On('left_long', 0, 1.95), On('left_bench', -4.9, -2.7)];

final FilmShot _leftFirst = _taleShot(
  light: _leftDoorDay,
  seconds: 24,
  set: _leftDoorSet,
  from: const Shot(.2, -1.6, -.3, .16, 8.6, y: 2.2),
  to: const Shot(-.3, .2, .16, .1, 5.6, y: 1.95),
  lines: const [
    FilmLine(8, 'a', 'Hello. I lost an umbrella. A long time ago.'),
    FilmLine(13.5, 'a', 'It is dark blue, with a wooden handle.'),
    FilmLine(19, '', '{b} was quiet for a very long moment.'),
  ],
  act: (t, a, b, who) => _leftEnters(t, a, b, who),
);

final FilmShot _leftSearch = _taleShot(
  light: _leftOfficeDay,
  seconds: 26,
  set: const [..._leftSide, On('left_drawers', 4.0, -1.7, k: 1.35)],
  from: const Shot(-2.7, -1.9, -.3, .14, 5.8, y: 2.1),
  to: const Shot(2.8, -1.0, .3, .2, 5.4, y: 1.5),
  lines: const [
    FilmLine(1.2, 'b', 'Dark blue. Let me look on the shelves.'),
    FilmLine(9, '', '{b} looked everywhere. Well, nearly everywhere.'),
    FilmLine(16, 'b', 'It is not here. I am sorry.'),
    FilmLine(21, 'b', 'Could you come back tomorrow?'),
  ],
  act: (t, a, b, who) {
    final up = _pulse(3.6, 6, t) + _pulse(7.4, 9.6, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.3,
          .9,
          turnToward(_pi, 1.3, _ease(9, 11, t)),
          t,
          talk: who == 'a',
          turn: -.3 * _pulse(2, 8, t),
        ),
        _roams(
          b,
          const [
            (0, Offset(-2.6, -1.8)),
            (.2, Offset(-2.6, -1.8)),
            (3.0, Offset(-4.0, -1.8)),
            (6.0, Offset(-4.0, -1.8)),
            (7.4, Offset(-1.2, -1.8)),
            (9.8, Offset(-1.2, -1.8)),
            (13.4, Offset(2.4, -.9)),
            (15.0, Offset(2.4, -.9)),
          ],
          t,
          then: turnToward(
            headingOf(const Offset(-1.2, -1.8), const Offset(2.4, -.9)),
            -1.15,
            _ease(14, 14.9, t),
          ),
          talk: who == 'b',
        ).copyWith(
          reach: up > .02 ? 1.7 * up : null,
          // One look at the bottom drawer, and quickly away again.
          turn: 1.0 * _pulse(12.6, 14.8, t),
        ),
      ],
    );
  },
);

final FilmShot _leftForm = _taleShot(
  light: _leftOfficeDay,
  seconds: 24,
  set: _leftFrontSet,
  from: const Shot(-.3, .4, .42, .16, 6.8, y: 1.8),
  to: const Shot(.35, .8, -.06, .56, 4.0, y: 1.3),
  lines: const [
    FilmLine(1.2, 'b', 'We need a form. Item: one umbrella.'),
    FilmLine(7, 'a', 'Dark blue. Please write that the handle is wood.'),
    FilmLine(13, 'b', 'I know. I mean, I have written it.'),
    FilmLine(19, 'a', 'Then I will see you tomorrow.'),
  ],
  act: (t, a, b, who) {
    final sheet = <Poly>[];
    addBox(
      sheet,
      const V3(-.75, 1.12, .52),
      const V3(1.35, 1.14, 1.5),
      const Color(0xFFFFFFFF),
    );
    return _cut(
      actors: [
        _stands(
          a,
          -1.35,
          2.5,
          _pi - .55,
          t,
          talk: who == 'a',
          reach: .7 * _pulse(6.6, 11, t),
          left: 0,
        ),
        _atDesk(
          _stands(
            b,
            .3,
            0,
            0,
            t,
            talk: who == 'b',
            nod: .3 - .3 * _ease(12, 13, t),
            turn: -.45 * _ease(12, 13, t),
            seed: 2,
          ),
          t,
          busy: 1 - _ease(12, 13, t),
        ),
      ],
      bodies: [
        Body(sheet),
        _leftFlat('ITEM', -.35, 1.141, .6, dot: .035),
        _leftFlat(
          'UMBRELLA',
          .3,
          1.141,
          .84,
          dot: .052,
          shown: _ease(2, 6, t),
          color: const Color(0xFFB3262E),
        ),
        _leftFlat('BLUE', .3, 1.141, 1.18, dot: .045, shown: _ease(8, 11, t)),
      ],
    );
  },
);

final FilmShot _leftAfter = _taleShot(
  light: _leftOfficeDusk,
  seconds: 23,
  set: _leftByChest,
  gloom: .15,
  from: const Shot(.8, -1.4, .42, .16, 7.4, y: 1.9),
  to: const Shot(.2, -.9, -.16, .36, 4.2, y: .9),
  lines: const [
    FilmLine(2, '', 'That evening {b} did not go home at once.'),
    FilmLine(9, '', 'The bottom drawer never quite shuts.'),
    FilmLine(15.5, 'b', 'A long time ago. That is what you said.'),
  ],
  act: (t, a, b, who) {
    // Pushed shut, and slowly out again.
    final out = .2 - .2 * _ease(9.4, 10.2, t) + .24 * _ease(11.4, 13.4, t);
    return _cut(
      actors: [
        _walks(
          b,
          const Offset(4.2, 1.2),
          const Offset(1.75, -.35),
          2.4,
          5.4,
          t,
          then: -2.2,
          talk: who == 'b',
        ).copyWith(
          bend: .5 * _ease(8.4, 9.4, t) * (1 - _ease(10.4, 11.2, t)),
          nod: .3 * _ease(6, 7, t),
        ),
      ],
      bodies: [_leftSlides(out)],
    );
  },
);

/// The others in the hall, on their way.
List<Actor> _leftTravels(double t) => [
  _sits(_passer(4), -5.4, -2.6, 0, t, turn: .5, seed: 1),
  _sits(_passer(7), -3.8, -2.6, 0, t, turn: -.5, seed: 3),
  _walks(_passer(2), const Offset(9.4, -.6), const Offset(-9.6, .4), 1, 15, t),
];

final FilmShot _leftSecond = _taleShot(
  light: _leftHall,
  seconds: 24,
  set: _leftInHall,
  from: const Shot(-1.8, -3.4, .34, .12, 12.0, y: 2.8),
  to: const Shot(3.1, -4.4, -.06, .08, 5.8, y: 2.2),
  lines: const [
    FilmLine(2, '', 'The next afternoon.'),
    FilmLine(8, 'a', 'Today it is a glove.'),
    FilmLine(13, 'b', 'What happened to the umbrella?'),
    FilmLine(18, 'a', 'One thing at a time.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7.4, .8),
        const Offset(1.9, -2.9),
        .4,
        7,
        t,
        then: _pi - .5,
        talk: who == 'a',
      ),
      _stands(
        b,
        3.6,
        -5.7,
        -.35,
        t,
        talk: who == 'b',
        turn: -.3,
        reach: .5 * _pulse(12.6, 17, t),
        right: 0,
        seed: 2,
      ),
      ..._leftTravels(t),
    ],
    bodies: [
      _leftWritten(
        'LOST AND FOUND',
        4.52,
        -4.2,
        dot: .082,
        color: const Color(0xFFFFE2A0),
        at: 3.3,
      ),
    ],
  ),
);

final FilmShot _leftScarfDay = _taleShot(
  light: _leftOfficeDay,
  seconds: 24,
  set: _leftFrontSet,
  from: const Shot(.7, .2, .36, .12, 6.2, y: 1.9),
  to: const Shot(-1.0, -.5, -.1, .08, 5.0, y: 1.95),
  lines: const [
    FilmLine(1.2, 'a', 'My scarf. I have lost my scarf.'),
    FilmLine(7, 'b', 'Is it this one? Orange, very long?'),
    FilmLine(13, 'a', 'That is the one. How lucky.'),
    FilmLine(18, 'Pim', 'Third day in a row. I am writing this down.'),
  ],
  act: (t, a, b, who) {
    var me = _stands(
      b,
      .5,
      0,
      .5 - .7 * _ease(17, 18, t),
      t,
      talk: who == 'b',
      seed: 2,
    );
    final bodies = <Body>[];
    if (t > 5) {
      final (held, scarf) = _inHands(
        me,
        'left_scarf',
        k: 1.35,
        take: _ease(5, 6.4, t),
        up: .3 * _pulse(6.4, 13, t),
        r: 0,
        from: const On('left_scarf', .5, .5, y: .9, r: 0),
      );
      me = held;
      bodies.add(scarf);
    }
    final (pim, book) = _inHands(
      _walks(
        _leftPim,
        const Offset(-5.6, -1.5),
        const Offset(-2.4, -.3),
        12,
        15,
        t,
        then: .5,
        talk: who == 'Pim',
      ),
      'left_notebook',
      k: 1.3,
    );
    return _cut(
      actors: [
        _stands(
          a,
          2.3,
          2.4,
          _pi + .5,
          t,
          talk: who == 'a',
          reach: .9 * _pulse(12.6, 17, t),
        ),
        me,
        pim,
      ],
      bodies: [...bodies, book],
    );
  },
);

/// Under the window, on the bench where people wait.
final FilmShot _leftBookDay = _taleShot(
  light: _leftDoorDay,
  seconds: 26,
  set: const [On('left_bench', -4.9, -2.3, k: 1.2)],
  from: const Shot(-3.0, -2.0, .46, .1, 7.6, y: 2.1),
  to: const Shot(-4.9, -2.2, -.16, .16, 4.3, y: 1.75),
  lines: const [
    FilmLine(1.2, 'a', 'And a book, while I am here.'),
    FilmLine(7, 'b', 'What is it about?'),
    FilmLine(12.5, 'a', 'I never got to the end. You may read it first.'),
    FilmLine(19, 'b', 'Then I will tell you how it ends. Slowly.'),
  ],
  act: (t, a, b, who) {
    final (me, book) = _inHands(
      _sits(
        b,
        -4.0,
        -2.3,
        0,
        t,
        talk: who == 'b',
        nod: .24 * _pulse(5, 19, t),
        turn: -.75 * _ease(18, 19.4, t),
        seed: 2,
      ),
      'left_book',
      k: 1.5,
      r: 0,
    );
    final (pim, notes) = _inHands(
      _stands(_leftPim, 2.6, -1.2, -1.2, t, seed: 4, nod: .2),
      'left_notebook',
      k: 1.3,
    );
    return _cut(
      actors: [
        _sits(
          a,
          -5.8,
          -2.3,
          0,
          t,
          talk: who == 'a',
          turn: .75 - .5 * _pulse(8, 12, t),
        ),
        me,
        pim,
      ],
      bodies: [book, notes, _leftTrainBy(t + 1, -11.8)],
    );
  },
);

/// What Pim has on the record so far.
const _leftCards = [
  (2.4, 'left_brollyshut', .85),
  (4.2, 'left_glove', 1.7),
  (7.6, 'left_scarf', .8),
  (8.8, 'left_book', 1.5),
  (10.6, 'left_face', 1.15),
];

final FilmShot _leftRecord = _taleShot(
  light: _leftPimLight,
  seconds: 24,
  set: const [
    On('left_desk', 4.9, -1.9, k: .7),
    On('left_type', 4.7, -1.9, y: .66),
  ],
  from: const Shot(-1.2, -2.8, .3, .04, 4.6, y: 2.8),
  to: const Shot(.4, -2.0, -.16, .1, 8.4, y: 2.4),
  lines: const [
    FilmLine(1.2, 'Pim', 'My record. One umbrella. One glove.'),
    FilmLine(7, 'Pim', 'One scarf, one book, and one very silly face.'),
    FilmLine(13.5, 'b', 'You cannot write that down, Pim.'),
    FilmLine(19, 'Pim', 'Too late. It is in ink.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, -4.6, -.9, 1.25, t, talk: who == 'a', turn: -.2),
      _walks(
        b,
        const Offset(-3.0, -.5),
        const Offset(.4, -.7),
        12.4,
        15,
        t,
        then: 1.35,
        talk: who == 'b',
      ),
      _stands(
        _leftPim,
        3.0,
        -1.2,
        turnToward(-2.0, -1.2, _ease(12, 13, t)),
        t,
        talk: who == 'Pim',
        seed: 4,
        reach: 1.5 * _ease(1, 2, t) * (1 - _ease(12, 13, t)),
        left: 0,
      ),
    ],
    bodies: [
      _leftWritten(
        'RECORD',
        4.52,
        -3.06,
        dot: .085,
        color: const Color(0xFFFFE2A0),
        at: .6,
      ),
      for (final (i, (at, id, k)) in _leftCards.indexed)
        if (t > at) ...[
          _prop(On('left_card', -2.1 + i * 1.35, -3.08, y: 2.1)),
          _prop(
            On(
              id,
              -2.1 + i * 1.35,
              -2.92,
              y: id == 'left_scarf'
                  ? 2.86
                  : (id == 'left_brollyshut' ? 2.18 : 2.4),
              k: k * _ease(at, at + .4, t),
            ),
          ),
        ],
    ],
  ),
);

final FilmShot _leftShoeDay = _taleShot(
  light: _leftOfficeDay,
  seconds: 24,
  set: const [
    ..._leftSide,
    On('left_shelf', 4.4, -3.0),
    On('left_day4', 1.65, -3.4),
  ],
  from: const Shot(-1.8, .2, -.46, .06, 6.4, y: 1.9),
  to: const Shot(.4, .3, .26, .1, 4.8, y: 1.8),
  lines: const [
    FilmLine(2, '', 'Day nine.'),
    FilmLine(8, 'a', 'I seem to have lost one shoe.'),
    FilmLine(13, 'b', 'You are wearing two shoes.'),
    FilmLine(18, 'a', 'A third one, then. It was a spare.'),
  ],
  act: (t, a, b, who) {
    var me = _stands(
      b,
      1.3,
      .4,
      -1.25,
      t,
      talk: who == 'b',
      seed: 2,
      nod: .3 * _pulse(11.6, 14, t),
    );
    final bodies = <Body>[];
    if (t > 15) {
      final (held, shoe) = _inHands(
        me,
        'left_shoe',
        k: 2.3,
        r: .6,
        take: _ease(15, 16.4, t),
        up: .16,
        from: const On('left_shoe', 1.5, .2, y: .6, r: .6),
      );
      me = held;
      bodies.add(shoe);
    }
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-6.6, 1.0),
          const Offset(-1.3, .4),
          1.2,
          6.6,
          t,
          then: 1.25,
          talk: who == 'a',
        ).copyWith(nod: .3 * _pulse(13, 16, t)),
        me,
      ],
      bodies: bodies,
    );
  },
);

final FilmShot _leftLunch = _taleShot(
  light: _leftNoon,
  seconds: 26,
  set: const [..._leftPlatform, On('left_bench', 0, 0, k: 1.15)],
  from: const Shot(-1.0, -1.0, -.44, .14, 11.0, y: 2.4),
  to: const Shot(0, 0, .22, .1, 5.0, y: 1.7),
  lines: const [
    FilmLine(1.2, '', 'Soon they were sharing lunch on platform one.'),
    FilmLine(7.5, 'b', 'You are not very careful with your things.'),
    FilmLine(13.5, 'a', 'I am careful. I am careful where I lose them.'),
    FilmLine(20, 'b', 'Eat your half.'),
  ],
  act: (t, a, b, who) {
    final (first, mine) = _inHands(
      _sits(
        a,
        -.95,
        0,
        0,
        t,
        reach: .2,
        talk: who == 'a',
        turn: .7 * _ease(6, 8, t),
      ),
      'left_lunch',
      k: 1.5,
      up: .2 * _pulse(21, 24.6, t),
    );
    final (second, yours) = _inHands(
      _sits(
        b,
        .95,
        0,
        0,
        t,
        talk: who == 'b',
        turn: -.7 * _ease(6, 7.4, t),
        seed: 2,
      ),
      'left_lunch',
      k: 1.5,
      up: .2 * _pulse(3, 6, t),
    );
    // A train goes through without a stop.
    final x = -34 + 8.0 * (t - 6);
    return _cut(
      actors: [first, second],
      bodies: [
        mine,
        yours,
        ..._leftPigeons(t),
        if (x > -34 && x < 44) ..._leftTrain(x),
      ],
    );
  },
);

final FilmShot _leftTalk = _taleShot(
  light: _leftStore,
  seconds: 24,
  set: [..._leftAisle('left_shelf'), const On('crate', 1.7, -4.4, k: .9)],
  from: const Shot(1.6, -3.4, -.5, .1, 5.0, y: 2.3),
  to: const Shot(0, -1.7, .24, .12, 5.2, y: 1.85),
  lines: const [
    FilmLine(1.2, 'a', 'Do you ever wonder who never comes back?'),
    FilmLine(7, 'b', 'Every day. Some things wait for years.'),
    FilmLine(13, 'a', 'That is sad.'),
    FilmLine(18, 'b', 'Not if somebody keeps them safe.'),
  ],
  act: (t, a, b, who) {
    final (me, bear) = _inHands(
      _walks(
        b,
        const Offset(1.4, -3.4),
        const Offset(.95, -1.7),
        2.6,
        5.2,
        t,
        then: -.7,
        talk: who == 'b',
      ).copyWith(nod: .22 * _pulse(14, 19, t)),
      'left_bear',
      k: 1.25,
      r: 0,
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-1.0, -4.4),
          const Offset(-.95, -1.7),
          1.0,
          4.6,
          t,
          then: .75,
          talk: who == 'a',
        ),
        me,
      ],
      bodies: [bear],
    );
  },
);

final FilmShot _leftWalk = _taleShot(
  light: _leftEvening,
  seconds: 24,
  set: const [On('left_street', 0, -.9)],
  from: const Shot(-5.4, -.8, .36, .1, 9.4, y: 2.3),
  to: const Shot(4.6, -.2, -.24, .08, 5.8, y: 1.9),
  lines: const [
    FilmLine(1.2, '', 'After work they walked, the long way round.'),
    FilmLine(7.5, 'b', 'Your train left ten minutes ago.'),
    FilmLine(13, 'a', 'There will be another one.'),
    FilmLine(18.5, 'b', 'That was the last one.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-6.6, 1.5),
        const Offset(3.9, 1.5),
        .4,
        15.4,
        t,
        then: .85,
        talk: who == 'a',
      ).copyWith(turn: t < 15 ? .4 : 0),
      _walks(
        b,
        const Offset(-6.6, -.1),
        const Offset(5.4, .8),
        .4,
        15.4,
        t,
        then: -.75,
        talk: who == 'b',
      ).copyWith(turn: t < 15 ? -.5 : 0),
      // Others who have somewhere to be.
      _walks(
        _passer(3),
        const Offset(11, -6.4),
        const Offset(-9, -6.4),
        0,
        18,
        t,
      ),
      _walks(
        _passer(6),
        const Offset(-10, -6.9),
        const Offset(6, -6.9),
        5,
        20,
        t,
      ),
    ],
  ),
);

final FilmShot _leftGift = _taleShot(
  light: _leftEvening,
  seconds: 24,
  set: const [On('left_rail', 0, -2.4)],
  from: const Shot(.4, -.6, -.4, .14, 9.0, y: 2.2),
  to: const Shot(0, .1, .16, .08, 3.9, y: 1.85),
  lines: const [
    FilmLine(1.2, 'b', 'I made you something. It is very small.'),
    FilmLine(7.5, 'a', 'A little umbrella, made of wood.'),
    FilmLine(13.5, 'b', 'So you have one. Until we find yours.'),
    FilmLine(19, 'a', 'I will try very hard not to lose it.'),
  ],
  act: (t, a, b, who) {
    final (second, first, charm) = _leftPasses(
      _stands(b, .95, 0, -.95, t, talk: who == 'b', seed: 2),
      _stands(a, -.95, 0, .95, t, talk: who == 'a'),
      'left_charm',
      _ease(6, 7.2, t),
      size: 1.9,
      gives: .1 + .15 * _ease(4, 6, t),
      takes: .1,
      up: .08 * _pulse(7.4, 13, t),
    );
    return _cut(
      actors: [first, second],
      bodies: [charm],
      air: t > 14 ? _sparkle(t, 0, 0, kind: 'heart') : const [],
    );
  },
);

final FilmShot _leftNotice = _taleShot(
  light: _leftHall,
  seconds: 23,
  set: const [..._leftInHall, On('left_bignotice', 3.3, -3.9)],
  soft: 1.2,
  from: const Shot(3.3, -4.0, .14, .0, 4.4, y: 3.0),
  to: const Shot(2.4, -3.0, -.34, .1, 8.6, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'Then a letter came from the railway.'),
    FilmLine(7, 'Pim', 'This office will close. For good.'),
    FilmLine(12.5, 'b', 'When?'),
    FilmLine(17, 'Pim', 'At the end of the month.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        _leftPim,
        const Offset(8.4, -1.0),
        const Offset(5.0, -1.6),
        3.4,
        6.4,
        t,
        then: -1.0,
        talk: who == 'Pim',
      ).copyWith(nod: .2 * _ease(16, 17, t)),
      _walks(
        b,
        const Offset(-1.0, -.6),
        const Offset(1.6, -2.0),
        4.4,
        7.4,
        t,
        then: 1.9,
        talk: who == 'b',
      ).copyWith(turn: .7 * _pulse(8, 12, t)),
      ..._leftTravels(t).take(2),
    ],
    bodies: [
      _leftWritten(
        'CLOSING',
        3.62,
        -3.76,
        dot: .11,
        shown: _ease(1, 4, t),
        color: const Color(0xFFB3262E),
        at: 3.3,
      ),
    ],
  ),
);

final FilmShot _leftPacking = _taleShot(
  light: _leftStoreDusk,
  seconds: 23,
  set: [
    ..._leftAisle('left_shelfbare'),
    const On('left_packed', -1.7, -4.6),
    const On('left_packed', 1.7, -1.4, r: .2),
  ],
  gloom: .15,
  from: const Shot(-.4, -4.0, -.24, .3, 7.4, y: 2.0),
  to: const Shot(.9, -1.2, .34, .1, 4.4, y: 1.7),
  lines: const [
    FilmLine(2, '', '{b} packed the shelves into boxes.'),
    FilmLine(8, 'b', 'No office. No forms. No reason to come back.'),
    FilmLine(15, 'b', 'And I never asked if you remember.'),
  ],
  act: (t, a, b, who) {
    final (me, carton) = _inHands(
      _walks(
        b,
        const Offset(-.2, -5.4),
        const Offset(.1, -1.5),
        .6,
        5.6,
        t,
        then: 1.5,
        talk: who == 'b',
      ).copyWith(nod: .26 * _ease(8, 9, t), turn: -.9 * _ease(13.6, 15, t)),
      'left_carton',
      k: 1.35,
      take: 1 - _ease(6, 7.2, t),
      from: const On('left_carton', 1.45, -1.4, y: 1.62, r: .2),
    );
    return _cut(actors: [me], bodies: [carton]);
  },
);

final FilmShot _leftLastDay = _taleShot(
  light: _leftDoorDay,
  seconds: 24,
  set: const [
    On('left_long', 0, 1.95),
    On('left_packed', -3.2, -1.4),
    On('left_packed', 3.4, -1.8, r: .3),
    On('left_packed', -5.6, -2.0, k: 1.2),
  ],
  from: const Shot(-.2, -3.0, -.14, .06, 5.6, y: 2.1),
  to: const Shot(.1, .4, -.42, .16, 8.2, y: 1.9),
  lines: const [
    FilmLine(2, '', 'On the very last day, {a} came once more.'),
    FilmLine(8.5, '', 'No glove. No scarf. Empty hands.'),
    FilmLine(15, 'b', 'So, what did you lose this time?'),
  ],
  act: (t, a, b, who) => _leftEnters(t, a, b, who, shows: _pulse(8.6, 14.4, t)),
);

final FilmShot _leftRunOut = _taleShot(
  light: _leftOfficeDay,
  seconds: 24,
  set: const [
    On('left_shelfbare', -3.0, -3.0),
    On('left_shelfbare', 0, -3.0),
    On('left_shelf', 3.0, -3.0),
    On('left_long', 0, 1.0),
    On('left_packed', -5.0, -1.8),
  ],
  from: const Shot(.2, 1.0, .9, .1, 6.4, y: 1.9),
  to: const Shot(.1, .9, .36, .08, 4.4, y: 1.95),
  lines: const [
    FilmLine(3, 'a', 'I think I have run out of things to lose.'),
    FilmLine(10, '', 'Neither of them laughed.'),
    FilmLine(16, 'a', 'I should tell you about the trains.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -1.1,
        2.4,
        _pi - .7,
        t,
        talk: who == 'a',
        nod: .24 * _pulse(8, 15, t),
        turn: .5 * _ease(15, 16, t),
        reach: .5 * _pulse(2.6, 8, t),
      ),
      _stands(
        b,
        .5,
        -.05,
        -.35,
        t,
        talk: who == 'b',
        seed: 2,
        reach: .55,
        wrap: .3,
        nod: .1 * _pulse(9, 14, t),
      ),
    ],
  ),
);

/// Sitting in the train, leaving [thing] on the seat and getting off.
final FilmShot _leftTrainGlove = _taleShot(
  light: _leftCar,
  seconds: 24,
  set: _leftSeats,
  from: const Shot(-1.8, -1.2, -.4, .08, 7.8, y: 2.1),
  to: const Shot(.7, -1.0, .24, .24, 3.8, y: 1.25),
  lines: const [
    FilmLine(1.2, '', '{a} never lost most of those things.'),
    FilmLine(7.5, '', 'A glove, put down on a seat. With care.'),
    FilmLine(14, '', 'Then off at the next stop, without it.'),
    FilmLine(19, '', 'So there would be something to ask for.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(12.6, 13.8, t);
    final Actor one;
    if (t < 14) {
      one = _stands(
        a,
        -.7,
        -.9 + .6 * up,
        0,
        t,
        y: .74 * (1 - up),
        sit: 1 - up,
        knee: 1 - up,
        reach: .2 * (1 - up),
        turn: .5 * _pulse(5, 11, t),
      );
    } else {
      one = _roams(a, const [
        (14, Offset(-.7, -.3)),
        (15.2, Offset(-1.2, 1.0)),
        (19.4, Offset(-6.8, 1.2)),
      ], t);
    }
    final (me, held) = _inHands(
      one,
      'left_glove',
      k: 1.8,
      drop: .25,
      take: 1 - _ease(8, 9.6, t),
      from: const On('', .7, -.9, y: .76),
    );
    return _cut(
      actors: [
        me,
        _sits(_passer(5), 4.9, -1.0, 0, t, turn: .6, seed: 3),
        _sits(
          _passer(9),
          -4.9,
          -1.0,
          0,
          t,
          nod: .3,
          seed: 1,
        ).copyWith(asleep: true),
      ],
      bodies: [held],
    );
  },
);

/// The evening train from outside, and what stays at its window.
final FilmShot _leftTrainBook = _taleShot(
  light: _leftSunset,
  seconds: 23,
  set: const [On('left_track', 0, -2.7)],
  from: const Shot(-2.0, -3, .36, .08, 14.5, y: 2.8),
  to: const Shot(2.6, -2.8, -.12, .06, 4.6, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'A scarf on Wednesday. A book on Thursday.'),
    FilmLine(8, '', 'Every night the train carried them to {b}.'),
    FilmLine(15.5, '', 'And every day {a} followed.'),
  ],
  act: (t, a, b, who) {
    const z = -2.7;
    final sway = .03 * math.sin(t * 6);
    return _cut(
      actors: [
        _leftRides(
          a,
          0,
          3.6,
          t,
          z: z,
          turn: -.6 * _pulse(3, 9, t) + .5 * _pulse(14, 21, t),
          nod: .1,
        ),
        _leftRides(_passer(4), 0, -3.6, t, z: z, nod: .3, seed: 3),
        _leftRides(_passer(7), -13.4, 3.6, t, z: z, seed: 5),
      ],
      bodies: [
        ..._leftTrain(0, z),
        // On the little table at the window.
        _prop(On('left_book', 2.35, z + .6, y: 1.74 + sway, k: 1.25)),
        _prop(On('left_scarf', 5.4, z + .55, y: 2.7 + sway, k: .75)),
      ],
    );
  },
);

/// The bottom drawer, all the way open at last.
final FilmShot _leftDrawer = _taleShot(
  light: _leftOfficeDay,
  seconds: 26,
  set: _leftByChest,
  from: const Shot(0, -1.0, -.36, .14, 7.6, y: 1.9),
  to: const Shot(.1, -.7, .1, .62, 4.2, y: .7),
  lines: const [
    FilmLine(2, 'b', 'I have something to tell you too.'),
    FilmLine(9, '', '{b} opened the bottom drawer all the way.'),
    FilmLine(15, '', 'A dark blue umbrella, with a wooden handle.'),
    FilmLine(20.5, '', 'And every form, in a neat pile beside it.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-3.4, 1.4),
        const Offset(-2.1, .1),
        1,
        3.4,
        t,
        then: 1.7,
      ).copyWith(nod: .3 * _ease(12, 13.4, t), bend: .16 * _ease(12, 14, t)),
      _walks(
        b,
        const Offset(3.4, 1.0),
        const Offset(1.95, -.15),
        4.6,
        7,
        t,
        then: -1.9,
        talk: who == 'b',
      ).copyWith(
        bend: .62 * _ease(7.4, 8.6, t) * (1 - _ease(12, 13.2, t)),
        nod: .3 * _ease(12, 13, t),
      ),
    ],
    bodies: [_leftSlides(.2 + .8 * _ease(9, 12, t))],
  ),
);

/// They read the first of the forms together.
final FilmShot _leftKnew = _taleShot(
  light: _leftDoorDusk,
  seconds: 24,
  set: const [
    On('left_packed', -3.0, -2.0),
    On('left_packed', 3.2, -2.2, r: .3),
    On('left_long', 0, -5.4, k: .01),
  ],
  from: const Shot(.6, -.6, .4, .1, 4.4, y: 2.0),
  to: const Shot(0, -.8, -.2, .1, 6.8, y: 2.0),
  lines: const [
    FilmLine(2, 'a', 'You knew?'),
    FilmLine(7.5, 'b', 'From the beginning.'),
    FilmLine(13, 'b', 'I knew your face the moment you came in.'),
    FilmLine(19, 'a', 'The first form. I asked for that very one.'),
  ],
  act: (t, a, b, who) {
    final (two, one, form) = _leftPasses(
      _stands(
        b,
        1.05,
        -.6,
        -.95,
        t,
        talk: who == 'b',
        nod: .24 * _pulse(5, 9, t),
        seed: 2,
      ),
      _stands(
        a,
        -1.05,
        -.6,
        .95,
        t,
        talk: who == 'a',
        nod: .26 * _ease(15.4, 16.4, t),
      ),
      'left_slip',
      _ease(15.2, 16.4, t),
      size: 1.35,
      gives: .2 * _ease(13.6, 15.2, t),
      takes: .2 * (1 - _ease(16.4, 17.6, t)),
    );
    return _cut(actors: [one, two], bodies: [form, _leftSwings(0)]);
  },
);

final FilmShot _leftRain = _taleShot(
  light: _leftStorm,
  seconds: 26,
  set: _leftPlatform,
  rain: true,
  soft: 1.2,
  from: const Shot(-2.6, -2.6, .42, .14, 13.0, y: 2.8),
  to: const Shot(0, .2, -.14, .06, 5.8, y: 2.1),
  lines: const [
    FilmLine(1.2, '', 'Years ago. A bad year, for both of them.'),
    FilmLine(8, '', 'They got off the same train, into the rain.'),
    FilmLine(14.5, 'a', 'Here. There is room for two.'),
    FilmLine(20, '', 'They never asked each other for a name.'),
  ],
  act: (t, a, b, who) {
    final x = -26 + 26 * _ease(-4, 4.4, t);
    final under = _leftUnder(
      open: t > 12.6,
      _leftGetsOff(
        a,
        x,
        2.0,
        6.0,
        const [(9.4, Offset(-.6, -1.8)), (11.6, Offset(-.85, .7))],
        t,
        then: .5 - .5 * _ease(17, 19, t),
        talk: who == 'a',
      ),
      _leftGetsOff(
        b,
        x,
        -2.0,
        4.4,
        const [(7.6, Offset(.5, -1.8)), (9.4, Offset(.85, .7))],
        t,
        then: -.5 + .5 * _ease(17, 19, t),
        seed: 2,
      ),
    );
    return _cut(
      actors: [
        ...under.actors,
        // Nobody else stops.
        _walks(
          _passer(4),
          const Offset(7.4, -.9),
          const Offset(-9.8, -.8),
          9,
          19,
          t,
        ),
      ],
      bodies: [...under.bodies, ..._leftTrain(x)],
    );
  },
);

final FilmShot _leftParting = _taleShot(
  light: _leftStorm,
  seconds: 23,
  set: const [..._leftPlatform, On('left_bench', 4.4, .4, r: -.4)],
  rain: true,
  from: const Shot(.1, .3, .34, .08, 4.6, y: 2.0),
  to: const Shot(.6, -1.4, -.22, .16, 10.6, y: 2.4),
  lines: const [
    FilmLine(1.2, 'a', 'My train. Keep it. You need it more.'),
    FilmLine(8, 'b', 'I will give it back.'),
    FilmLine(13.5, '', 'But {a} was already running for the door.'),
    FilmLine(18.5, '', '{b} kept the one kind thing from that year.'),
  ],
  act: (t, a, b, who) {
    final x = 46 * math.pow(_ease(16.6, 28, t), 1.5).toDouble();
    // Along to the door, up into the train and down on a seat by the window.
    final Actor off;
    if (t < 17.1) {
      const by = Offset(-.85, .7), edge = Offset(-.1, -2.4);
      off =
          _leftGetsOn(
            a,
            const [
              (0, by),
              (11.6, by),
              (13.8, edge),
              (15.6, Offset(0, -4.9)),
              (16, Offset(0, -4.9)),
              (17.1, Offset(2.0, -4.9)),
            ],
            14.5,
            t,
            talk: who == 'a',
          ).copyWith(
            facing: t < 11.6
                ? turnToward(.9, headingOf(by, edge), _ease(10.9, 11.6, t))
                : null,
            reach: .4 * _pulse(2.4, 7.4, t),
            leftArm: 0,
          );
    } else {
      final k = _ease(17.1, 18, t);
      final rides = _leftRides(a, x, 2.0, t, turn: -.3 * _ease(18, 19, t));
      off = rides.copyWith(
        pos: rides.pos - V3(0, (rides.pos.y - _leftFloor) * (1 - k), 0),
        sit: k,
        knee: k,
        reach: .2 * k,
        facing: turnToward(_pi / 2, 0, k),
      );
    }
    final under = _leftUnder(
      given: _ease(3.8, 4.6, t),
      off,
      _stands(
        b,
        .85,
        .7,
        turnToward(-.9, -2.6, _ease(12.4, 13.6, t)),
        t,
        talk: who == 'b',
        seed: 2,
      ),
    );
    return _cut(
      actors: under.actors,
      bodies: [...under.bodies, ..._leftTrain(x)],
    );
  },
);

final FilmShot _leftWhy = _taleShot(
  light: _leftOfficeDusk,
  seconds: 27,
  set: _leftByChest,
  from: const Shot(-.1, -.4, -.3, .1, 5.0, y: 1.9),
  to: const Shot(0, -.8, .16, .14, 7.4, y: 1.8),
  lines: const [
    FilmLine(2, 'a', 'Then why did you keep making me come back?'),
    FilmLine(10, '', '{b} looked at the umbrella for a long time.'),
    FilmLine(16.5, 'b', 'Because I wasn\u2019t ready to give it back.'),
    FilmLine(22.5, 'a', 'Then do not. Hold it over us.'),
  ],
  act: (t, a, b, who) {
    final (me, brolly) = _inHands(
      _stands(
        b,
        1.5,
        .5,
        -1.0,
        t,
        talk: who == 'b',
        nod: .28 * _pulse(9, 16, t),
        seed: 2,
      ),
      'left_brollyshut',
      drop: .5,
      k: 1.25,
    );
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-2.4, .5),
          const Offset(-.95, .5),
          19,
          21,
          t,
          then: 1.0,
          talk: who == 'a',
        ).copyWith(facing: t < 19 ? 1.1 : null),
        me,
      ],
      bodies: [brolly, _leftSlides(1, brolly: false)],
      air: t > 22 ? _sparkle(t, 0, .5, kind: 'heart') : const [],
    );
  },
);

final FilmShot _leftOut = _taleShot(
  light: _leftNight,
  seconds: 28,
  set: const [
    On('left_front', 0, -3.8),
    On('left_lamp', -4.6, -1.6),
    On('left_lamp', 4.6, -1.6),
  ],
  rain: true,
  from: const Shot(.8, -2.0, .36, .1, 12.0, y: 2.8),
  to: const Shot(0, .4, -.1, .06, 6.6, y: 2.2),
  lines: const [
    FilmLine(2, '', 'They left the station together.'),
    FilmLine(8, 'a', 'It is raining again.'),
    FilmLine(13.5, 'b', 'Good. There is room for two.'),
    FilmLine(20, '', 'Behind them, the station doors closed.'),
  ],
  act: (t, a, b, who) {
    final under = _leftUnder(
      given: 1,
      _walks(
        a,
        const Offset(-.8, -2.6),
        const Offset(-.8, 1.4),
        3,
        15,
        t,
        then: .25,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(.8, -2.6),
        const Offset(.8, 1.4),
        3,
        15,
        t,
        then: -.25,
        talk: who == 'b',
      ),
    );
    final apart = 1.65 - 1.1 * _ease(19.4, 23, t);
    return _cut(
      actors: under.actors,
      bodies: [
        ...under.bodies,
        _prop(On('left_door', -apart, -3.82)),
        _prop(On('left_door', apart, -3.82)),
      ],
    );
  },
);

/// The form on the desk, and behind the window two who go home.
final FilmShot _leftFound = _taleShot(
  light: _leftDeskLight,
  seconds: 25,
  set: const [On('left_desk', -1.4, -.9), On('left_shelfbare', -4.0, -3.0)],
  soft: 1.4,
  from: const Shot(1.4, -2.0, -.34, .12, 8.4, y: 2.3),
  to: const Shot(-.2, -1.0, .16, .06, 5.8, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'The office is empty now. One new form is left.'),
    FilmLine(9, '', 'Item: two people.'),
    FilmLine(16, '', 'Status: found.'),
  ],
  act: (t, a, b, who) {
    final walk = _leftUnder(
      given: 1,
      _walks(a, const Offset(-1.6, -7.2), const Offset(7.4, -7.2), 0, 24, t),
      _walks(b, const Offset(-1.6, -8.8), const Offset(7.4, -8.8), 0, 24, t),
    );
    return _cut(
      actors: walk.actors,
      bodies: [...walk.bodies, ..._leftLastForm(t, -1.4)],
    );
  },
);

final _leftFilm = Film(
  'left',
  'The Things We Left Behind',
  'Love',
  'Somebody keeps coming back to a lost-property office for one more lost '
      'thing. The one behind the counter has a secret in the bottom drawer.',
  const Color(0xFF2F4F7F),
  [
    _leftStation,
    _leftWork,
    _leftFirst,
    _leftSearch,
    _leftForm,
    _leftAfter,
    _leftSecond,
    _leftScarfDay,
    _leftBookDay,
    _leftRecord,
    _leftShoeDay,
    _leftLunch,
    _leftTalk,
    _leftWalk,
    _leftGift,
    _leftNotice,
    _leftPacking,
    _leftLastDay,
    _leftRunOut,
    _leftTrainGlove,
    _leftTrainBook,
    _leftDrawer,
    _leftKnew,
    _leftRain,
    _leftParting,
    _leftWhy,
    _leftOut,
    _leftFound,
    _credits('The Things We Left Behind', const [
      'Pim: the keeper of the record',
      'One umbrella, returned at last',
    ]),
  ],
  parts: [
    (_leftStation, 'Lost Property'),
    (_leftFirst, 'A Blue Umbrella'),
    (_leftAfter, 'The Bottom Drawer'),
    (_leftSecond, 'One Thing at a Time'),
    (_leftRecord, 'Pim\u2019s Record'),
    (_leftLunch, 'Platform One'),
    (_leftNotice, 'Closing'),
    (_leftLastDay, 'Nothing Left to Lose'),
    (_leftTrainGlove, 'Left on Purpose'),
    (_leftDrawer, 'You Knew?'),
    (_leftRain, 'The First Rain'),
    (_leftOut, 'Room for Two'),
  ],
);

const _leftFaces = <String>[
  // The station and the work.
  'calm calm calm',
  'calm think tired shock',
  // The first day, and the evening after it.
  '/shock hope/shock hope/shock',
  'calm/think worry/think worry/sad calm/hope',
  'calm/think calm/soft doubt/shy glad/hope',
  'soft think sad',
  // The other days.
  'calm glad/calm sly/doubt sly/glad',
  'worry/calm/doubt glad/sly/doubt happy/glad/think glad/shy/sly',
  'glad/glad/calm glad/happy/think sly/shy/sly soft/glad/sly',
  'calm/calm/sly shy/shy/laugh shy/shock/sly laugh/glad/happy',
  'calm/calm worry/calm sly/doubt laugh/laugh',
  // Getting to know each other.
  'happy sly/glad happy/laugh laugh',
  'think/calm think/soft sad/soft soft/love',
  'calm glad/sly glad/happy happy/laugh',
  'shy moved/shy glad/love love',
  // The end of the office.
  '/worry/sad /sad/sad /shock/sad /sad/sad',
  'sad sad cry',
  '/sad hope/shock soft/sly',
  'shy/sad sad/sad worry/hope',
  // The truth.
  'calm sly think hope',
  'soft glad love',
  'worry/hope shy/worry shock/soft shock/soft',
  'shock/shy soft/soft glad/moved moved/love',
  // Years ago.
  'sad/sad tired/tired soft/sad soft/soft',
  'soft/sad sad/hope sad/sad calm/moved',
  // Home.
  'soft/think soft/sad moved/moved love/happy',
  'glad/glad happy/glad love/laugh bliss/love',
  'calm soft glad',
  'happy',
];

final double _leftPoster = _leftFilm.startOf(_leftOut) + 16;
