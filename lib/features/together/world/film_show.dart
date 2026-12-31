part of 'films.dart';

// --- The Last Show -------------------------------------------------------------------
//
// A quiet horror in an old cinema on its last night. No blood and no jumps. The
// clue is there from the first picture of them: the two on the screen are always
// one second ahead of the real ones.

// --- the people ----------------------------------------------------------------------

const _showSeller = AvatarConfig(
  skin: 3,
  hair: 2,
  hairColor: 5,
  shirt: 4,
  pants: 3,
);

/// The projectionist, who never left the picture.
const _showMan = AvatarConfig(skin: 1, hairColor: 5, shirt: 9, pants: 13);

// --- the light -----------------------------------------------------------------------

const _showNight = _Light(
  0x141838,
  0x6A4468,
  0x4A4660,
  0x44405A,
  dark: true,
  stars: .2,
);
const _showLobby = _Light(
  0x2A1420,
  0x4A2434,
  0x6A3040,
  0x5E2A38,
  wall: 'show_lobbywall',
  dark: true,
);
const _showHall = _Light(
  0x120A14,
  0x2A1624,
  0x3A1A28,
  0x351825,
  wall: 'show_backwall',
  wallZ: -6.2,
  dark: true,
);
const _showDim = _Light(
  0x0C0812,
  0x20142A,
  0x3A1A28,
  0x351825,
  wall: 'show_screenwall',
  wallZ: -6.2,
  dark: true,
);
const _showBright = _Light(
  0x3A2A3A,
  0x6A4A5A,
  0x7A3A4A,
  0x703444,
  wall: 'show_screenwall',
  wallZ: -6.2,
);
const _showExit = _Light(
  0x160C16,
  0x301A2A,
  0x3A1A28,
  0x351825,
  wall: 'show_exitwall',
  dark: true,
);

const _showDawn = _Light(0x8E9CD0, 0xFFC9B0, 0x9A94A8, 0x928CA0);
const _showDoors = _Light(
  0x2A1420,
  0x4A2434,
  0x6A3040,
  0x5E2A38,
  wall: 'show_doorwall',
  wallZ: -5.2,
  dark: true,
);
const _showSide = _Light(
  0x0C0812,
  0x20142A,
  0x3A1A28,
  0x351825,
  wall: 'show_sidewall',
  wallZ: -5.4,
  dark: true,
);

/// The light in the film: old, green and cold.
const _showOnFilm = _Light(
  0x10181C,
  0x24343A,
  0x33484E,
  0x2F4349,
  wall: 'show_filmwall',
  wallZ: -6.2,
  dark: true,
);

/// The light in the room behind the little window: a warm bulb.
const _showBooth = _Light(
  0x1A1812,
  0x3A3426,
  0x7A6E5A,
  0x6A5F4E,
  wall: 'show_boothwall',
  wallZ: -3.4,
  dark: true,
);

// --- letters -------------------------------------------------------------------------

/// The letters [_dots] has not got.
const _showDots = {
  'C': ['111', '100', '100', '100', '111'],
  'G': ['111', '100', '101', '101', '111'],
  'H': ['101', '101', '111', '101', '101'],
  'L': ['100', '100', '100', '100', '111'],
  'W': ['10001', '10001', '10101', '11011', '10001'],
};

/// [rows] in dots on a board that faces us at [z], the middle at [x].
Body _showWords(
  List<String> rows,
  double x,
  double y,
  double z, {
  double dot = .08,
  Color color = const Color(0xFF5A1624),
}) {
  final polys = <Poly>[];
  for (final (r, row) in rows.indexed) {
    final letters = [
      for (var i = 0; i < row.length; i++) _showDots[row[i]] ?? _dots[row[i]]!,
    ];
    var left = x - letters.fold(-1, (n, l) => n + l.first.length + 1) * dot / 2;
    for (final letter in letters) {
      for (final (down, line) in letter.indexed) {
        for (var n = 0; n < line.length; n++) {
          if (line[n] != '1') continue;
          final px = left + n * dot, py = y - (r * 7 + down) * dot;
          addBox(
            polys,
            V3(px, py, z),
            V3(px + dot, py + dot, z + .03),
            color,
            finish: Finish.glow,
          );
        }
      }
      left += (letter.first.length + 1) * dot;
    }
  }
  return Body(polys);
}

// --- what the screen shows -------------------------------------------------------------

/// The picture on the screen: a cinema like this one, seen from the front, so
/// that whoever sits in it looks out at us.
///
/// [zoom] goes in on the height [at]. [two] puts the pair in the last row,
/// [stand] up out of their seats, turned round if [back], [wave] with a hand
/// up. [man] is the old man behind them, nearer the higher it is. [face] is
/// his face alone, talking if [says]. [hand] is a hand on an armrest, [corn]
/// a box of popcorn on its way down, [pair] two standing in the aisle,
/// [shadows] two dark shapes, [credits] how far the names have rolled. [put]
/// hangs it up somewhere else.
Body _showScreen(
  AvatarConfig a,
  AvatarConfig b,
  double t, {
  double zoom = 1,
  double at = 2.2,
  bool two = false,
  double stand = 0,
  bool back = false,
  double wave = 0,
  double man = -1,
  bool face = false,
  bool says = false,
  bool clear = false,
  double hand = -1,
  double corn = -1,
  bool pair = false,
  bool shadows = false,
  double credits = -1,
  V3 Function(V3)? put,
}) {
  final polys = <Poly>[];
  void box(double x, double y, double w, double h, int c, int layer) {
    final x0 = math.max(-4.5, (x - w / 2) * zoom);
    final x1 = math.min(4.5, (x + w / 2) * zoom);
    final y0 = math.max(0.0, (y - at) * zoom + 2.2);
    final y1 = math.min(4.4, (y + h - at) * zoom + 2.2);
    if (x1 - x0 < .01 || y1 - y0 < .01) return;
    final z = -6.0 + layer * .012;
    addBox(
      polys,
      V3(x0, y0 + 1.6, z),
      V3(x1, y1 + 1.6, z + .012),
      Color(0xFF000000 | c),
      finish: Finish.glow,
      place: put,
    );
  }

  int of(Color c) => c.toARGB32() & 0xFFFFFF;

  void person(
    double x,
    double y,
    double k,
    AvatarConfig c, {
    bool turned = false,
    bool raise = false,
    int layer = 4,
  }) {
    box(x, y, .62 * k, .66 * k, of(c.shirtColor), layer);
    box(x, y + .66 * k, .46 * k, .46 * k, of(c.skinColor), layer + 1);
    box(x, y + 1.0 * k, .52 * k, .18 * k, of(c.hairColorValue), layer + 2);
    if (turned) {
      box(x, y + .72 * k, .48 * k, .34 * k, of(c.hairColorValue), layer + 2);
    } else {
      for (final s in [-1.0, 1.0]) {
        box(x + s * .1 * k, y + .86 * k, .07 * k, .08 * k, 0x1A1018, layer + 2);
      }
    }
    if (raise) {
      box(x - .42 * k, y + .4 * k, .14 * k, .5 * k, of(c.shirtColor), layer);
      box(x - .42 * k, y + .9 * k, .18 * k, .2 * k, of(c.skinColor), layer + 1);
    }
  }

  if (face) {
    box(0, 0, 9, 4.4, clear ? 0x6A5A7A : 0x2A2234, 0);
    box(0, -.2, 3.4, 1.4, 0x34405A, 1);
    box(0, 1.0, 2.1, 2.5, clear ? 0xF2C8A8 : 0xB9A6A0, 2);
    box(0, 3.3, 2.3, .5, 0xD8D8DC, 3);
    for (final s in [-1.0, 1.0]) {
      box(s * 1.14, 2.1, .3, 1.4, 0xD8D8DC, 3);
      box(s * .46, 2.42, .46, .3, 0xF4F4F4, 3);
      box(s * .46, 2.46, .2, .22, 0x14101A, 4);
      box(s * .46, 2.84, .66, .14, 0xC8C8CC, 3);
    }
    box(0, 1.92, .3, .46, clear ? 0xE0AE8E : 0x9A8682, 3);
    final open = says ? .1 + .28 * math.sin(t * 9).abs() : .08;
    box(0, 1.56 - open, .86, open + .04, 0x4A2028, 3);
  } else if (hand >= 0) {
    box(0, 0, 9, 4.4, 0x1E1424, 0);
    box(-2.6, .2, 2.6, 3.6, 0x8A1C30, 1);
    box(2.6, .2, 2.6, 3.6, 0x8A1C30, 1);
    box(0, 0, 1.6, 1.7, 0x2C2A34, 2);
    final y = 1.7 + 1.6 * (1 - hand);
    box(0, y, 1.1, .6, 0xD6C2BA, 4);
    box(0, y + .55, .9, 2.2, 0x34405A, 3);
    for (var i = 0; i < 4; i++) {
      box(-.41 + i * .27, y - .55, .2, .6, 0xD6C2BA, 4);
    }
  } else {
    box(0, 0, 9, 4.4, 0x3A2440, 0);
    box(0, 3.95, .9, .3, 0xFFF3C4, 1);
    box(0, 2.0, 9, .16, 0x241628, 1);
    for (var i = 0; i < 8; i++) {
      box(-3.5 + i, 2.0, .8, .85, 0x9C2032, 2);
    }
    if (shadows) {
      for (final s in [-1.0, 1.0]) {
        box(s * .5, 2.45, .72, .75, 0x08060C, 4);
        box(s * .5, 3.2, .5, .5, 0x08060C, 4);
      }
    }
    if (man >= 0) {
      final k = .85 + .65 * man, y = 3.0 - .75 * man;
      box(0, y, .8 * k, .75 * k, 0x34405A, 3);
      box(0, y + .75 * k, .52 * k, .52 * k, 0xC9B6AE, 3);
      box(0, y + 1.2 * k, .6 * k, .18 * k, 0xE4E4E8, 4);
      for (final s in [-1.0, 1.0]) {
        box(s * .11 * k, y + .98 * k, .09 * k, .09 * k, 0x14101A, 4);
      }
    }
    if (two) {
      for (final (s, c) in [(-.62, a), (.62, b)]) {
        person(
          s,
          2.45 + .42 * stand,
          1,
          c,
          turned: back,
          raise: wave > .5 && s < 0,
          layer: 5,
        );
        // The seat of the row before hides no more than their legs.
        if (stand > .05) {
          box(s, 2.45, .4, .46 * stand, of(c.pantsColor), 5);
        }
      }
    }
    for (var i = 0; i < 7; i++) {
      box(-3.75 + i * 1.25, .95, 1.02, .95, 0x8C1C2E, 8);
    }
    for (var i = 0; i < 6; i++) {
      box(-3.75 + i * 1.5, -.1, 1.24, .95, 0x7A1828, 9);
    }
    if (pair) {
      for (final (s, c) in [(-.75, a), (.75, b)]) {
        box(s, .25, .46, .7, of(c.pantsColor), 10);
        person(s, .95, 1.1, c, turned: true, layer: 10);
      }
    }
    if (corn >= 0) {
      final y = 2.9 - 2.6 * corn, x = 1.5 + .5 * corn;
      box(x, y, .5, .6, 0xF4F1EA, 13);
      box(x, y, .14, .6, 0xE5484D, 14);
      for (var i = 0; i < 5; i++) {
        box(
          x - .3 + i * .16 + corn * (i - 2) * .25,
          y + .62 + corn * (i % 3) * .3,
          .16,
          .14,
          0xFFE9A8,
          14,
        );
      }
    }
  }
  if (credits >= 0) {
    box(0, 0, 9, 4.4, 0x0A0810, 15);
    for (var i = 0; i < 14; i++) {
      final y = (credits * 4.4 + i * .42) % 5.6 - .6;
      box(0, y, 1.6 + (i * 7 % 5) * .5, .14, 0xE8E4F0, 16);
    }
  }
  // An old film: thin lines that wander over it.
  if (!clear && credits < 0) {
    for (var i = 0; i < 2; i++) {
      box(0, (t * (.7 + i * .45) + i * 2.3) % 4.4, 9, .03, 0x8A80A0, 18);
    }
  }
  return Body(polys);
}

// --- the film in the film ----------------------------------------------------------------

/// The edges of the old film round the picture, with its holes running past,
/// and a scratch that wanders. It hangs right before the camera [c].
Body _showStrip(RoomCamera c, double t) {
  final polys = <Poly>[];
  final eye = c.eye, ahead = (c.target - eye).unit;
  final right = V3(-ahead.z, 0, ahead.x).unit, up = right.cross(ahead);
  const deep = 2.2;
  void box(double x0, double x1, double y0, double y1, double z, int c) =>
      addBox(
        polys,
        V3(x0, y0, z),
        V3(x1, y1, z + .01),
        Color(0xFF000000 | c),
        finish: Finish.glow,
        place: (p) =>
            eye + ahead * (deep - p.z) + right * p.x * deep + up * p.y * deep,
      );
  final run = (t * .5) % .16;
  for (final s in [-1.0, 1.0]) {
    box(
      math.min(s * .62, s * 1.4),
      math.max(s * .62, s * 1.4),
      -.6,
      .6,
      0,
      0x07060A,
    );
    for (var i = -3; i <= 3; i++) {
      final y = i * .16 + run - .08;
      box(s * .71 - .032, s * .71 + .032, y - .042, y + .042, .02, 0xB9C6C4);
    }
  }
  final n = (t * 3).floor();
  if (_rnd(n, 1.7) > .55) {
    final x = -.5 + _rnd(n, 7.7), wide = .0012 + .0014 * _rnd(n, 3.1);
    box(x - wide, x + wide, -.6, .6, .02, 0x9DB0AE);
  }
  if (_rnd(n, 5.3) > .5) {
    final y = -.3 + .6 * _rnd(n, 9.1), at = -.5 + _rnd(n, 2.9);
    box(at - .006, at + .006, y - .005, y + .005, .02, 0xD8E4E0);
  }
  return Body(polys);
}

/// A shot of what is on the screen: the same cinema, the same two, but in the
/// cold colours of the film. Nobody in it speaks.
FilmShot _showReel({
  required double seconds,
  required Shot from,
  required Shot to,
  required List<FilmLine> lines,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b) act,
  double gloom = .35,
  double nerves = .08,
  double Function(double t)? shade,
}) {
  late final FilmShot shot;
  shot = _taleShot(
    light: _showOnFilm,
    seconds: seconds,
    set: _showFilmed,
    from: from,
    to: to,
    lines: lines,
    gloom: gloom,
    nerves: nerves,
    // The lamp of the projector is never quite steady.
    shade: (t) =>
        .05 +
        .05 * math.sin(t * 13) * math.sin(t * 7.3) +
        (shade?.call(t) ?? 0),
    act: (t, a, b, who) {
      final m = act(t, a, b);
      return _cut(
        actors: m.actors,
        bodies: [...m.bodies, _showStrip(shot.camera(t), t)],
        air: m.air,
      );
    },
  );
  return shot;
}

// --- the sets --------------------------------------------------------------------------

/// The seats of the row the two look from, with an aisle on either side.
const _showSeats = [-6.84, -5.32, -3.8, -.76, .76, 3.8, 5.32, 6.84];

/// Every other row stands between the seats of the one before.
const _showBetween = [-6.08, -4.56, -3.04, -1.52, 0.0, 1.52, 3.04, 4.56, 6.08];

/// Behind the two, who have their backs to us: they watch the screen.
final _showWatching = <On>[
  const On('show_stage', 0, -5.3),
  for (final z in [0.0, -2.2])
    for (final x in _showSeats) On('cineseat', x, z, r: _pi),
];

/// The same from the very last row, over all the empty seats in between.
final _showFromBack = <On>[
  const On('show_stage', 0, -5.3),
  const On('show_exitlight', -7.3, -6),
  for (final z in [0.0, 2.0, 4.0])
    for (final x in _showSeats) On('cineseat', x, z, r: _pi),
];

/// From the screen: the two face us, and the rows behind them go up.
final _showFacing = <On>[
  const On('cinefloor', 0, 0),
  const On('show_port', 0, -6),
  for (final (row, xs) in [_filmSeats, _showBetween, _filmSeats].indexed)
    for (final x in xs) On('cineseat', x, -row * 1.9, y: row * .55),
];

/// The same, as the film has it.
final _showFilmed = <On>[
  const On('show_filmfloor', 0, 0),
  const On('show_port', 0, -6),
  for (final (row, xs) in [_filmSeats, _showBetween, _filmSeats].indexed)
    for (final x in xs) On('show_filmseat', x, -row * 1.9, y: row * .55),
];

/// Before the first row, at the foot of the screen, which is where we are.
final _showAtScreen = <On>[
  const On('show_port', 0, -6),
  const On('show_steps', 0, 0),
  for (final (row, xs) in [_showSeats, _showSeats].indexed)
    for (final x in xs) On('cineseat', x, -2.6 - row * 1.9, y: row * .55),
];

/// Across the rows: the screen is on the left, and they look at it.
final _showAcross = <On>[
  const On('show_sidescreen', _showSideX, _showSideZ, r: _pi / 2),
  for (final x in [-1.4, .8, 3.0, 5.2])
    for (final z in [-3.8, -2.28, -.76, .76])
      if (x != -1.4 || z < 0) On('cineseat', x, z, r: -_pi / 2),
];
const _showSideX = -6.2, _showSideZ = -1.4;

const _showStreet = [
  On('show_front', 0, -4.8),
  On('lamppost', -6.4, -2.4),
  On('lamppost', 7.4, -2.4),
];

const _showCounter = [
  On('show_booth', 0, -1.9),
  On('popcorn', -4.4, -2.7),
  On('show_portrait', 2.9, -3.34),
  On('posterstar', 5.0, -3.3),
  On('rope', -2.6, .3, r: _pi / 2),
  On('rope', 2.6, .3, r: _pi / 2),
];

// --- the acting ------------------------------------------------------------------------

/// The two in their seats, [front] to us or with their backs to us, [b] with
/// the popcorn while [corn].
Moment _showSat(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  bool front = false,
  bool corn = true,
  double turn = 0,
  double wave = 0,
  double near = 0,
  List<Body> bodies = const [],
}) {
  final face = front ? 0.0 : _pi, x = front ? -.76 : .76;
  final z = front ? -.05 : .05;
  var one = _sits(
    a,
    x,
    z,
    face,
    t,
    talk: who == 'a',
    turn: turn,
    roll: -.14 * near,
  );
  if (wave > 0) {
    one = one.copyWith(arms: .8 * wave, rightArm: 0, busy: wave);
  }
  var two = _sits(
    b,
    -x,
    z,
    face,
    t,
    talk: who == 'b',
    turn: -turn,
    roll: .14 * near,
    seed: 2,
  );
  Body? bucket;
  if (corn) (two, bucket) = _showCorn(two);
  return _cut(actors: [one, two], bodies: [...bodies, ?bucket]);
}

/// The popcorn, in the hand on the far side.
(Actor, Body) _showCorn(Actor p) =>
    _inHands(p, 'cornbucket', up: -.05, drop: .25, side: 1, k: 1.25);

/// Between sitting on the seat at ([x], [z]) and standing before it, [up] from
/// 0 to 1. [face] is where they look when they are up, the seat looks to us or
/// with [away] to the screen.
Actor _showRise(
  AvatarConfig c,
  double x,
  double z,
  double t,
  double up, {
  bool away = false,
  double? face,
  bool talk = false,
  double turn = 0,
  double seed = 0,
}) {
  final way = away ? _pi : 0.0, dir = away ? -1.0 : 1.0;
  final down = 1 - up;
  return _stands(
    c,
    x,
    z + dir * (.1 + .75 * up),
    turnToward(way, face ?? way, _ease(.75, 1, up)),
    t,
    y: .74 * down,
    sit: down,
    knee: down,
    reach: .3 * down,
    wrap: .4 * down,
    talk: talk,
    turn: turn,
    seed: seed,
  );
}

/// Along the front of a row to [x] and down on the seat there.
Actor _showTake(AvatarConfig c, double from, double x, double t, bool talk) {
  final up = _walks(
    c,
    Offset(from, .75),
    Offset(x, .75),
    1,
    9,
    t,
    then: 0,
    talk: talk,
  );
  final down = _ease(9.8, 11.2, t);
  if (down <= 0) return up;
  final sat = _sits(c, x, -.05, 0, t, talk: talk, seed: x > 0 ? 2 : 0);
  double mix(double p, double q) => p + (q - p) * down;
  return up.copyWith(
    pos: V3(x, mix(up.pos.y, sat.pos.y), mix(up.pos.z, sat.pos.z)),
    sit: down,
    knee: down,
    reach: mix(up.reach, sat.reach),
    wrap: .4 * down,
  );
}

/// Lying on the stones outside, [up] from lying (0) to sitting (1).
Actor _showLies(
  AvatarConfig c,
  double x,
  double t, {
  required double up,
  bool talk = false,
}) {
  final back = -_pi / 2 * (1 - up);
  return _stands(
    c,
    x,
    .9 - 1.1 * up - math.sin(back),
    0,
    up >= 1 ? t : 0,
    y: .45 - .135 * up - math.cos(back) + .775 * up,
    sit: up,
    lean: back,
    tuck: 1,
    talk: talk && up >= 1,
    blink: up > .2 ? 0 : 1,
    nod: .3 * (1 - up),
  );
}

/// The old man in the row behind the two, in the film only. [near] is how far
/// he has come: 0 in his seat, 1 with his head between theirs.
Actor _showGuest(double t, double near, {double mouth = 0}) => near <= 0
    ? _sits(
        _showMan,
        0,
        -1.9,
        0,
        0,
        y: .55 + .74,
      ).copyWith(blink: 0, mouth: mouth)
    : _stands(
        _showMan,
        0,
        -1.62 + .3 * near,
        0,
        0,
        y: .55 - .1 * near,
        bend: .3 + .42 * near,
        nod: -.2 - .25 * near,
        tuck: 1,
        mouth: mouth,
      ).copyWith(blink: 0);

/// Dust that floats in the light between the projector and the screen.
List<Body> _showDust(double t, V3 from, V3 to, {int n = 26, int c = 0x9FB2D8}) {
  final polys = <Poly>[];
  final way = to - from;
  for (var i = 0; i < n; i++) {
    final k = (_rnd(i, 4.7) + t * .008 * (1 + _rnd(i, 2.1))) % 1.0;
    final wide = .1 + 1.3 * k;
    final at =
        from +
        way * k +
        V3(
          wide * (_rnd(i, 8.3) - .5) + .1 * math.sin(t * .5 + i),
          wide * (_rnd(i, 3.9) - .5) + .1 * math.sin(t * .4 + i * 2),
          wide * (_rnd(i, 6.1) - .5),
        );
    final r = .014 + .016 * _ease(-.5, .8, math.sin(t * .9 + i * 1.9));
    addBox(
      polys,
      at - V3(r, r, r),
      at + V3(r, r, r),
      Color(0xFF000000 | c),
      finish: Finish.glow,
    );
  }
  return [Body(polys)];
}

/// The little lamps along the canopy, one running after the other.
Body _showBulbs(double t) {
  final polys = <Poly>[];
  final step = (t * 2.4).floor();
  for (var i = 0; i < 15; i++) {
    final x = -2.94 + i * .42, on = (i + step) % 3 != 0;
    addBox(
      polys,
      V3(x - .08, 3.32, -3.52),
      V3(x + .08, 3.48, -3.44),
      Color(on ? 0xFFFFE08A : 0xFF8A6A3A),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// The front of the cinema: the words on the canopy, its lamps and the sign.
List<Body> _showLights(double t, {bool on = true}) => [
  _showWords(const ['THE LAST SHOW'], 0, 4.28, -3.5),
  if (on) _showBulbs(t),
  // It has been old for a while: one letter does not always want to.
  _showWords(
    const ['C', 'I', 'N', 'E', 'M', 'A'],
    5.24,
    5.5,
    -3.88,
    dot: .088,
    color: on && (t % 5.3 > .16 || t % 1 > .5)
        ? const Color(0xFFFF6A7E)
        : const Color(0xFF6A3040),
  ),
];

// --- the film --------------------------------------------------------------------------

final FilmShot _showOutside = _taleShot(
  light: _showNight,
  seconds: 28,
  set: _showStreet,
  rain: true,
  title: 'The Last Show',
  kicker: 'A scary film. No blood, no sudden frights.',
  from: const Shot(1, -2, .55, .13, 19, y: 3.6),
  to: const Shot(0, -.6, .02, .06, 8.6, y: 2.3),
  lines: const [
    FilmLine(6.8, '', 'A warning. This story is quietly frightening.'),
    FilmLine(13, '', '{a} and {b} came to the old cinema.'),
    FilmLine(19, '', 'Tonight was its very last show.'),
    FilmLine(23.6, 'b', 'One more, before it is gone.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-8.4, 1),
        const Offset(-1.0, .6),
        3,
        15,
        t,
        then: .25,
      ),
      _walks(
        b,
        const Offset(-6.6, 1),
        const Offset(.8, .6),
        3,
        15,
        t,
        then: -.25,
        talk: who == 'b',
      ),
      // Somebody who only wants to get home, past the lit doors.
      if (t < 13)
        _walks(
          _passer(4),
          const Offset(3.4, -1.6),
          const Offset(14, -1.6),
          .5,
          12.8,
          t,
        ),
    ],
    bodies: _showLights(t),
  ),
);

final FilmShot _showEnter = _taleShot(
  light: _showLobby,
  seconds: 24,
  set: _showCounter,
  from: const Shot(-1.4, -1, .5, .34, 13, y: 1.6),
  to: const Shot(.4, -1.8, -.12, .13, 7.4, y: 2.0),
  lines: const [
    FilmLine(1.2, '', 'An old man sold the tickets.'),
    FilmLine(7.5, 'Ticket man', 'Good evening. Just the two of you?'),
    FilmLine(13.5, 'a', 'Is nobody else coming?'),
    FilmLine(18.6, 'Ticket man', 'Nobody else. Not tonight.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-4.6, 2.4),
        const Offset(1.3, .1),
        .5,
        7,
        t,
        then: _pi + .3,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-6.4, 1.4),
        const Offset(-1.3, .1),
        .5,
        7,
        t,
        then: _pi - .3,
        talk: who == 'b',
      ),
      _stands(
        _showSeller,
        0,
        -2.75,
        0,
        t,
        talk: who == 'Ticket man',
        nod: .16 * (1 - _ease(5.4, 7, t)),
        seed: 3,
      ),
    ],
  ),
);

/// From behind his counter: the two, the doors, and the street they came from.
final FilmShot _showTickets = _taleShot(
  light: _showDoors,
  seconds: 26,
  set: const [
    On('show_glassdoor', 0, -5.0),
    On('nightwindow', -3.9, -5.1),
    On('nightwindow', 3.9, -5.1),
    On('show_desk', 0, .45),
    On('floorplant', -6.6, -4.2),
    On('umbrellas', 2.2, -4.4),
  ],
  from: const Shot(0, -1, .5, .14, 9.4, y: 1.9),
  to: const Shot(.3, -1, -.1, .1, 6.6, y: 2.0),
  lines: const [
    FilmLine(1.2, 'Ticket man', 'Two tickets for the last show.'),
    FilmLine(7.2, 'Ticket man', 'Are you sure you want to watch this one?'),
    FilmLine(14, 'b', 'Why? Is it that bad?'),
    FilmLine(19.6, 'a', 'We will take our chances.'),
  ],
  act: (t, a, b, who) {
    // He holds on to them a little longer than he should.
    final given = t > 18.4;
    final him = _stands(
      _showSeller,
      1.9,
      1.5,
      _pi + .75,
      t,
      talk: who == 'Ticket man',
      seed: 3,
      bend: .12 * _ease(6.6, 8, t) * (1 - _ease(13, 14, t)),
    );
    final me = _stands(a, -.9, -.7, .35, t, talk: who == 'a');
    const there = On('show_ticket', -.35, .2, y: 1.2, k: 1.5);
    final (one, held) = given
        ? _inHands(
            me,
            'show_ticket',
            k: 1.5,
            take: _ease(18.6, 19.6, t),
            from: there,
          )
        : (me, null);
    final (seller, tickets) = given
        ? (him, null)
        : _inHands(
            him,
            'show_ticket',
            k: 1.5,
            out: .1,
            take: _ease(.4, 1.6, t) * (1 - _ease(16.8, 18.2, t)),
            // Out of the drawer, and at last across the desk.
            from: t < 10
                ? const On('show_ticket', 1.5, .5, y: 1.2, k: 1.5)
                : there,
          );
    return _cut(
      actors: [
        one,
        _stands(
          b,
          .75,
          -.8,
          .15,
          t,
          talk: who == 'b',
          seed: 2,
          roll: .12 * _pulse(13.6, 18, t),
        ),
        seller,
      ],
      bodies: [?held, ?tickets],
    );
  },
);

final FilmShot _showSeated = _taleShot(
  light: _showHall,
  seconds: 26,
  set: _showFacing,
  from: const Shot(-2, -1.6, .5, .42, 14, y: 1.4),
  to: const Shot(.1, -.8, -.14, .13, 6.4, y: 1.8),
  lines: const [
    FilmLine(1.2, '', 'No adverts. No music. Only red seats.'),
    FilmLine(7.6, 'b', 'We have the whole place to ourselves.'),
    FilmLine(14, 'a', 'Then we take the very best seats.'),
    FilmLine(19.6, 'b', 'It is so quiet in here.'),
  ],
  act: (t, a, b, who) {
    final one = _showTake(a, -7.2, -.76, t, who == 'a');
    final (two, bucket) = _showCorn(
      _showTake(
        b,
        -5.6,
        .76,
        t,
        who == 'b',
      ).copyWith(turn: .7 * _pulse(18.6, 21.6, t) - .7 * _pulse(21.6, 25, t)),
    );
    return _cut(actors: [one, two], bodies: [bucket]);
  },
);

/// Starts with nothing but the picture, and goes back over their heads.
final FilmShot _showBegins = _taleShot(
  light: _showDim,
  seconds: 25,
  set: _showWatching,
  gloom: .4,
  from: const Shot(0, -5.6, .06, .03, 6.2, y: 3.8),
  to: const Shot(0, -2.8, .34, .16, 13, y: 2.6),
  lines: const [
    FilmLine(1.2, '', 'The lights went down and the film began.'),
    FilmLine(7.4, '', 'It showed an empty cinema.'),
    FilmLine(13, 'b', 'Is that this one?'),
    FilmLine(18, 'a', 'Same red seats. Same little lamp.'),
  ],
  shade: (t) => .85 * (1 - _ease(1, 4.5, t)),
  act: (t, a, b, who) => _showSat(
    t,
    a,
    b,
    who,
    near: _ease(17, 19, t),
    bodies: [
      _showScreen(a, b, t, zoom: 1 + .25 * _ease(14, 24, t), at: 2.3),
      ..._showDust(t, const V3(0, 6.4, 8), const V3(0, 3.8, -5.6)),
    ],
  ),
);

/// On the screen a hand goes up a second before it does in the seats.
final FilmShot _showLastRow = _taleShot(
  light: _showDim,
  seconds: 26,
  set: _showWatching,
  gloom: .5,
  from: const Shot(1.2, -2.4, -.55, .1, 9, y: 2.5),
  to: const Shot(.2, -3.8, -.12, .05, 10.8, y: 3.0),
  lines: const [
    FilmLine(1.2, '', 'Slowly it moved toward the last row.'),
    FilmLine(7, 'b', '{a}, that is you. And me.'),
    FilmLine(13, 'a', 'Watch. I will wave at them.'),
    FilmLine(20, 'b', 'They waved before you did.'),
  ],
  act: (t, a, b, who) => _showSat(
    t,
    a,
    b,
    who,
    wave: _ease(16, 16.6, t) * (1 - _ease(18.6, 19.2, t)),
    near: _ease(20.4, 21.6, t),
    bodies: [
      _showScreen(
        a,
        b,
        t,
        zoom: 1.25 + .55 * _ease(0, 7, t),
        at: 2.3 + .7 * _ease(0, 7, t),
        two: t > 4,
        wave: _ease(15, 15.6, t) * (1 - _ease(17.6, 18.2, t)),
      ),
      ..._showDust(t, const V3(0, 6.4, 8), const V3(0, 3.8, -5.6)),
    ],
  ),
);

final FilmShot _showTurn = _showReel(
  seconds: 25,
  from: const Shot(0, -1.4, .42, .34, 11.5, y: 1.6),
  to: const Shot(0, -1.2, -.12, .1, 5.0, y: 2.3),
  lines: const [
    FilmLine(1.2, '', 'Then the two on the screen turned round.'),
    FilmLine(7.4, 'b', 'What are they looking for?'),
    FilmLine(13, 'a', 'Something behind them.'),
    FilmLine(18.4, 'b', 'Behind us.'),
  ],
  act: (t, a, b) {
    // They look over the shoulder, and it takes them a long time.
    final back = _ease(2.4, 4.4, t);
    Actor one(AvatarConfig c, double x) => _sits(
      c,
      x,
      -.05,
      0,
      t,
      turn: x.sign * 1.35 * back,
      seed: x > 0 ? 2 : 0,
    );
    return _cut(actors: [one(a, -.76), one(b, .76)]);
  },
);

/// From their faces up to the last row, which is as empty as all the others.
final FilmShot _showNobody = _taleShot(
  light: _showHall,
  seconds: 24,
  set: _showFacing,
  gloom: .5,
  from: const Shot(-.2, -.4, -.4, .08, 5.4, y: 2.0),
  to: const Shot(0, -2.8, .3, .4, 12.4, y: 1.8),
  lines: const [
    FilmLine(1.2, '', 'The real last row was empty.'),
    FilmLine(7, 'a', 'Nobody. Every seat is empty.'),
    FilmLine(13, 'b', 'Then who did they film?'),
    FilmLine(18.4, 'a', 'It is a trick of the picture.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(2.6, 5, t) * (1 - _ease(15.4, 17.6, t));
    final (two, bucket) = _showCorn(
      _sits(
        b,
        .76,
        -.05,
        0,
        t,
        talk: who == 'b',
        turn: -1.2 * _pulse(.2, 12, t) - .6 * _ease(12, 13.4, t),
        seed: 2,
      ),
    );
    return _cut(
      actors: [
        _showRise(
          a,
          -.76,
          -.05,
          t,
          up,
          face: _pi - .5,
          talk: who == 'a',
          turn: .9 * (1 - _ease(2, 3.4, t)),
        ),
        two,
      ],
      bodies: [bucket],
    );
  },
);

/// The two of the film are on their feet: then we see who is not.
final FilmShot _showStandUp = _taleShot(
  light: _showDim,
  seconds: 25,
  set: _showWatching,
  gloom: .55,
  from: const Shot(0, -5.6, -.24, .0, 5.8, y: 4),
  to: const Shot(.4, -2.4, -.5, .15, 12.4, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'On the screen, the two of them stood up.'),
    FilmLine(7.6, 'b', 'We did not stand up.'),
    FilmLine(13, 'a', 'We are sitting right here.'),
    FilmLine(18.4, 'b', 'They do not wait for us anymore.'),
  ],
  act: (t, a, b, who) => _showSat(
    t,
    a,
    b,
    who,
    turn: -.7 * _pulse(12.4, 18, t),
    near: _ease(18, 20, t),
    bodies: [
      _showScreen(
        a,
        b,
        t,
        zoom: 1.7,
        at: 3.1,
        two: true,
        stand: _ease(2, 4, t),
      ),
      ..._showDust(t, const V3(0, 6.4, 8), const V3(0, 3.8, -5.6)),
    ],
  ),
);

/// Slower than anything falls.
final FilmShot _showAhead = _showReel(
  seconds: 24,
  from: const Shot(.2, -.6, -.45, .2, 8.8, y: 1.9),
  to: const Shot(1.5, .3, .12, .24, 4.6, y: 1.0),
  lines: const [
    FilmLine(1.2, '', 'Next it showed a box of popcorn falling.'),
    FilmLine(8, 'a', 'Hold yours tight.'),
    FilmLine(13, 'b', 'I am holding it. With both hands.'),
    FilmLine(18.6, 'a', 'Then the film is wrong.'),
  ],
  act: (t, a, b) {
    final k = _ease(2.2, 15, t);
    final m = _showSat(t, a, b, '', front: true, corn: t < 2.2);
    if (t < 2.2) return m;
    return _cut(actors: m.actors, bodies: _showFalls(k, t));
  },
);

/// The popcorn on its way to the floor, [k] from 0 in the hand to 1 down there.
List<Body> _showFalls(double k, double t) => [
  _prop(
    On(
      'cornbucket',
      1.5 + .25 * k,
      .5 + .75 * k,
      y: 1.18 * (1 - k * k),
      r: 1.6 * k,
      k: 1.25,
    ),
  ),
  Body([
    for (var i = 0; i < 18; i++)
      ..._stand(
        On(
          'show_kernel',
          1.5 + .25 * k + (.2 + 1.5 * _rnd(i, 3.7) * k) * math.sin(i * 2.4),
          .5 + .75 * k + (.1 + 1.1 * _rnd(i, 5.9) * k) * math.cos(i * 2.4),
          y: math.max(
            0,
            1.9 + .5 * math.sin(k * _pi) * _rnd(i, 8.1) - 2.6 * k * k * k,
          ),
          r: i * 1.0 + k * 3,
          k: 1.1,
        ),
      ),
  ]),
];

final FilmShot _showSpill = _taleShot(
  light: _showHall,
  seconds: 25,
  set: _showFacing,
  gloom: .55,
  nerves: .15,
  from: const Shot(0, -.8, .42, .1, 8.8, y: 2.3),
  to: const Shot(1.0, .2, -.1, .26, 5.4, y: 1.2),
  lines: const [
    FilmLine(1.2, 'b', 'See? It is safe in my hands.'),
    FilmLine(8, '', 'Then the little lamp began to flicker.'),
    FilmLine(14.6, '', 'And the popcorn slipped to the floor.'),
    FilmLine(19.6, 'b', 'I did not let go. Did I?'),
  ],
  shade: (t) => _flicker(t, 10) + .6 * _flicker(t, 12),
  act: (t, a, b, who) {
    final held = t < 14;
    final m = _showSat(
      t,
      a,
      b,
      who,
      front: true,
      corn: held,
      turn: -.6 * _ease(14.6, 15.6, t),
    );
    if (held) return m;
    return _cut(actors: m.actors, bodies: _showFalls(_ease(14, 15, t), t));
  },
);

/// Across the rows: the great hand on the left, and how close they sit.
final FilmShot _showHand = _taleShot(
  light: _showSide,
  seconds: 24,
  set: _showAcross,
  gloom: .5,
  nerves: .15,
  from: const Shot(-1.8, -1.4, .3, .2, 13.4, y: 2.6),
  to: const Shot(-1.5, -.6, .78, .13, 8.0, y: 2.4),
  lines: const [
    FilmLine(1.2, '', 'Then it showed a hand on an armrest.'),
    FilmLine(7.4, 'b', 'Whose hand is that?'),
    FilmLine(12.8, 'a', 'Not yours. And not mine.'),
    FilmLine(18, 'b', 'Keep your arm close to me.'),
  ],
  act: (t, a, b, who) {
    final near = _ease(18, 20, t);
    return _cut(
      actors: [
        _sits(
          a,
          .75,
          -.76,
          -_pi / 2,
          t,
          talk: who == 'a',
          turn: .5 * _pulse(12, 17, t) + .3 * near,
          roll: .14 * near,
        ),
        _sits(
          b,
          .75,
          .76,
          -_pi / 2,
          t,
          talk: who == 'b',
          turn: -.5 * _pulse(7, 12, t) - .3 * near,
          roll: -.14 * near,
          seed: 2,
        ),
      ],
      bodies: [
        _showScreen(
          a,
          b,
          t,
          hand: _ease(1.5, 9, t),
          put: (p) =>
              V3(_showSideX + .2 + (p.z + 6), p.y, _showSideZ - p.x * .92),
        ),
        ..._showDust(t, const V3(8, 6, -1), const V3(-6, 3.8, -1.4)),
      ],
    );
  },
);

final FilmShot _showThree = _showReel(
  seconds: 25,
  gloom: .45,
  from: const Shot(0, -1.6, -.5, .36, 11.6, y: 1.8),
  to: const Shot(0, -1.4, .06, .08, 5.4, y: 2.6),
  lines: const [
    FilmLine(1.2, '', 'The picture went back to the last row.'),
    FilmLine(8, '', 'Now there were three of them.'),
    FilmLine(13.6, '', 'An old man sat right behind the two.'),
    FilmLine(19.4, 'a', 'Behind us. Right now.'),
  ],
  shade: (t) => .7 * _pulse(7.2, 8.4, t),
  act: (t, a, b) => _cut(
    actors: [
      _sits(a, -.76, -.05, 0, t),
      _sits(b, .76, -.05, 0, t, seed: 2),
      if (t > 7.8) _showGuest(t, 0),
    ],
  ),
);

/// Seen from the seats behind them, where nobody is. Somebody comes closer all
/// the same: us. And over their heads the film has him.
final FilmShot _showBehind = _taleShot(
  light: _showDim,
  seconds: 24,
  set: _showFromBack,
  gloom: .6,
  nerves: .2,
  from: const Shot(.6, -1.8, .4, .16, 11.4, y: 2.7),
  to: const Shot(0, -1.4, -.04, .05, 6.6, y: 2.7),
  lines: const [
    FilmLine(1.2, 'b', 'There is nobody behind us.'),
    FilmLine(7, '', 'They looked again and again.'),
    FilmLine(12.8, 'a', 'Only empty seats.'),
    FilmLine(18, 'b', 'Then why do I feel him there?'),
  ],
  act: (t, a, b, who) {
    final round = 1 - _ease(5.6, 7, t) + _ease(9, 10.4, t);
    return _cut(
      actors: [
        _stands(
          a,
          .8,
          -.95,
          turnToward(_pi, -.62, round),
          t,
          talk: who == 'a',
          turn: .5 * math.sin(t * .8) * round,
        ),
        _stands(
          b,
          -.8,
          -.95,
          turnToward(_pi, .62, round),
          t,
          talk: who == 'b',
          turn: -.5 * math.sin(t * .8 + 1) * round,
          seed: 2,
        ),
      ],
      bodies: [_showScreen(a, b, t, zoom: 1.6, at: 2.95, two: true, man: .35)],
    );
  },
);

/// He comes nearer whenever the lamp of the projector winks.
final FilmShot _showNearer = _showReel(
  seconds: 25,
  gloom: .5,
  nerves: .15,
  from: const Shot(0, -1, .4, .12, 8.4, y: 2.2),
  to: const Shot(0, -.9, -.02, .06, 4.2, y: 2.6),
  lines: const [
    FilmLine(1.2, '', 'But on the screen, he came closer.'),
    FilmLine(7.4, 'b', 'Each time we look away, he leans in.'),
    FilmLine(14, 'a', 'Do not look away from him.'),
    FilmLine(19.4, '', 'He opened his mouth to speak.'),
  ],
  shade: (t) =>
      .8 * (_pulse(2.2, 3.4, t) + _pulse(9.4, 10.6, t) + _pulse(16.4, 17.6, t)),
  act: (t, a, b) => _cut(
    actors: [
      _sits(a, -.8, -.05, 0, t),
      _sits(b, .8, -.05, 0, t, seed: 2),
      _showGuest(
        t,
        t < 2.8
            ? 0
            : t < 10
            ? .2
            : t < 17
            ? .6
            : 1,
        mouth: .7 * _ease(19.4, 21.4, t),
      ),
    ],
  ),
);

final FilmShot _showWarning = _taleShot(
  light: _showDim,
  seconds: 26,
  set: _showWatching,
  gloom: .7,
  nerves: .25,
  from: const Shot(0, -4.4, .3, -.03, 6.4, y: 3.7),
  to: const Shot(0, -2.2, -.24, .16, 12, y: 2.6),
  lines: const [
    FilmLine(2, 'Old man', 'If you can hear me, listen.'),
    FilmLine(8, 'Old man', 'Leave before the credits.'),
    FilmLine(14.6, 'b', 'He is looking at us.'),
    FilmLine(20, 'a', 'Get up. We are going.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _showRise(
        a,
        .76,
        .05,
        t,
        _ease(19.6, 21.4, t),
        away: true,
        face: _pi / 2,
        talk: who == 'a',
      ),
      _showRise(
        b,
        -.76,
        .05,
        t,
        _ease(20.6, 22.4, t),
        away: true,
        face: _pi / 2,
        talk: who == 'b',
        seed: 2,
      ),
    ],
    bodies: [
      _showScreen(a, b, t, face: true, says: who == 'Old man'),
      ..._showDust(t, const V3(0, 6.4, 8), const V3(0, 3.8, -5.6)),
    ],
  ),
);

final FilmShot _showDoor = _taleShot(
  light: _showExit,
  seconds: 24,
  set: const [
    On('doorframe', 0, -3.4),
    On('show_exitsign', 0, -3.35),
    On('postersea', -3.4, -3.3),
    On('posterrobot', 3.4, -3.3),
    On('hydrant', 5.4, -2.7),
  ],
  gloom: .5,
  nerves: .2,
  from: const Shot(1.6, -.4, -.5, .3, 11, y: 1.6),
  to: const Shot(0, -2.6, .04, .06, 5.8, y: 2.2),
  lines: const [
    FilmLine(1.2, 'a', 'The way out. There.'),
    FilmLine(6.4, 'b', 'Do not look back at the screen.'),
    FilmLine(12.4, 'a', 'Together.'),
    FilmLine(17, '', 'The door opened easily.'),
  ],
  shade: (t) => _ease(20.5, 23, t),
  act: (t, a, b, who) => _cut(
    actors: [
      _roams(
        a,
        const [
          (0, Offset(7.4, .5)),
          (4.6, Offset(.75, .2)),
          (13.4, Offset(.75, .2)),
          (21, Offset(.62, -2.4)),
        ],
        t,
        talk: who == 'a',
      ),
      _roams(
        b,
        const [
          (0, Offset(5.8, 1.7)),
          (4.8, Offset(-.75, 1.0)),
          (13, Offset(-.75, 1.0)),
          (21.4, Offset(-.62, -2.4)),
        ],
        t,
        talk: who == 'b',
      ),
    ],
    bodies: [_door(0, _ease(14, 17, t), z: -3.35)],
  ),
);

final FilmShot _showSame = _taleShot(
  light: _showDim,
  seconds: 25,
  set: _showWatching,
  gloom: .55,
  nerves: .2,
  from: const Shot(-1.6, -1.6, .5, .24, 14.4, y: 2.2),
  to: const Shot(0, -2.6, -.12, .12, 9.8, y: 2.8),
  lines: const [
    FilmLine(1.2, '', 'Behind the door was the same cinema.'),
    FilmLine(7.4, 'b', 'The same seats. The same lamp.'),
    FilmLine(13.4, 'a', 'And the screen shows this room.'),
    FilmLine(19, 'b', 'That is us, standing right here.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(6.6, 1.6),
        const Offset(.76, 1.5),
        .4,
        6.4,
        t,
        then: _pi,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(5.0, 1.6),
        const Offset(-.76, 1.5),
        .4,
        6.4,
        t,
        then: _pi,
        talk: who == 'b',
      ),
    ],
    bodies: [
      _showScreen(a, b, t, zoom: 1.5, at: 1.4, pair: t > 5.4),
      ..._showDust(t, const V3(0, 6.4, 8), const V3(0, 3.8, -5.6)),
    ],
  ),
);

/// Three who smile at us out of the picture, and more and more empty seats.
final FilmShot _showTaken = _showReel(
  seconds: 25,
  gloom: .45,
  from: const Shot(0, -.7, .05, .06, 4.4, y: 2.4),
  to: const Shot(0, -1.8, -.5, .36, 12.4, y: 1.6),
  lines: const [
    FilmLine(1.2, '', 'Yet on the screen, three sat in the seats.'),
    FilmLine(8, 'a', 'You, me and him.'),
    FilmLine(13, 'b', 'The film is not filming us.'),
    FilmLine(18.6, 'b', 'It is making us.'),
  ],
  act: (t, a, b) {
    // All three of them turn their heads, at exactly the same time.
    final turn = .7 * _ease(9, 10.6, t) * (1 - _ease(15, 17, t));
    return _cut(
      actors: [
        _sits(a, -.8, -.05, 0, 0, turn: turn).copyWith(blink: 0),
        _sits(b, .8, -.05, 0, 0, turn: turn).copyWith(blink: 0),
        _showGuest(t, 0).copyWith(turn: turn),
      ],
    );
  },
);

/// A reel of film, turning by [spin], round from the front.
Body _showWheel(double x, double y, double z, double r, double spin) {
  final polys = <Poly>[];
  void bar(double a, double from, double to, double w, double d, int c) {
    final s = math.sin(a), k = math.cos(a);
    addBox(
      polys,
      V3(from, -w, -d),
      V3(to, w, d),
      Color(0xFF000000 | c),
      place: (p) => V3(x + p.x * k - p.y * s, y + p.x * s + p.y * k, z + p.z),
    );
  }

  const n = 10;
  for (var i = 0; i < n; i++) {
    final a = i / n * 2 * _pi + spin;
    bar(a, r * .86, r, r * .34, .07, 0xAEB7C4);
    if (i.isEven) bar(a, 0, r * .9, r * .09, .05, 0x8B95A5);
  }
  for (var i = 0; i < 4; i++) {
    bar(i * _pi / 4 + spin, -r * .42, r * .42, r * .2, .04, 0x2A1D22);
  }
  return Body(polys);
}

/// How it was: his room behind the little window, his last evening in it, and
/// the stool that is empty afterwards.
final FilmShot _showStory = _taleShot(
  light: _showBooth,
  seconds: 27,
  set: const [
    On('show_projector', 1.6, -1.2),
    On('show_cans', -3.6, -2.7),
    On('stool', -1.3, -.5, k: .82),
    On('wallclock', 3.4, -3.2, y: .6),
    On('posterstar', -.6, -3.24, y: .5),
  ],
  gloom: .35,
  from: const Shot(-1, -1, -.45, .2, 9.6, y: 1.7),
  to: const Shot(.2, -.8, .32, .08, 6.0, y: 2.1),
  lines: const [
    FilmLine(1.2, 'Old man', 'I ran the films here, long ago.'),
    FilmLine(7.4, 'Old man', 'One night I stayed until the very end.'),
    FilmLine(14, 'Old man', 'Who sits when the names end, stays.'),
    FilmLine(20.6, 'a', 'So stay on your feet.'),
  ],
  shade: (t) =>
      t < 14.6 ? 0 : .9 * _pulse(14.8, 16.6, t) + .3 * _ease(15.6, 17, t),
  act: (t, a, b, who) {
    const put = V3(1.0, 3.3, -1.2);
    final on = _ease(5.4, 7, t), sat = _ease(9, 10.4, t);
    final gone = t > 15.7;
    final spin = 2.2 * math.max(0.0, t - 7.4);
    Actor? him;
    Body? reel;
    if (!gone) {
      final walks = _walks(
        _showMan,
        const Offset(-3.6, -.9),
        const Offset(-.3, -.35),
        .6,
        4.6,
        t,
        then: _pi / 2 + .4,
        talk: who == 'Old man',
      );
      final (carries, wheel) = _holdsUp(
        walks,
        (at, _) => _showWheel(
          at.x + (put.x - at.x) * on,
          at.y - .1 + (put.y - at.y + .1) * on,
          at.z + .1 + (put.z - at.z - .1) * on,
          .72,
          spin,
        ),
        take: 1 - on,
        out: .1,
      );
      reel = wheel;
      him = t < 9
          ? carries.copyWith(
              arms: 0,
              reach: math.max(carries.reach, 1.1 * _pulse(5.2, 8, t)),
            )
          // Down on the stool, to watch how it ends.
          : _stands(
              _showMan,
              -.3 - .95 * sat,
              -.35 - .1 * sat,
              _pi / 2 + .4,
              t,
              y: .74 * sat,
              sit: sat,
              knee: sat,
              reach: .3 * sat,
              wrap: .4 * sat,
              talk: who == 'Old man',
              seed: 1,
            );
    }
    return _cut(
      actors: [?him],
      bodies: [
        if (reel != null && t < 7.4)
          reel
        else
          _showWheel(put.x, put.y, put.z, .72, spin),
        _showWheel(2.5, 1.1, -.62, .5, spin * 1.4),
        if (t > 6.8) ..._showBeam(t),
      ],
    );
  },
);

/// The light of the projector on its way out through the little window.
List<Body> _showBeam(double t) => [
  Body([
    for (var i = 0; i < 2; i++)
      ..._stand(On('show_ray', 4.6, -1.2, y: 2.08 + .12 * i)),
  ]),
  ..._showDust(
    t,
    const V3(2.8, 2.2, -1.1),
    const V3(6.6, 2.3, -1.1),
    n: 16,
    c: 0xFFE9B0,
  ),
];

/// We are the screen now: the two look up at us, and find the way out.
final FilmShot _showTruth = _taleShot(
  light: _showHall,
  seconds: 26,
  set: _showAtScreen,
  gloom: .5,
  from: const Shot(.8, -1.6, .5, .32, 11.4, y: 1.7),
  to: const Shot(0, .2, -.08, .03, 5.2, y: 2.2),
  lines: const [
    FilmLine(1.2, 'Old man', 'The film does not copy the world.'),
    FilmLine(7.2, 'Old man', 'When it ends, it takes its place.'),
    FilmLine(13.6, 'b', 'Then how do we get out?'),
    FilmLine(19.6, 'a', 'Through it. Into the film.'),
  ],
  act: (t, a, b, who) {
    final ask = _pulse(13, 19, t), sure = _ease(19.4, 20.4, t);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-4.4, -.9),
          const Offset(-.85, .5),
          .3,
          4.6,
          t,
          then: .1,
          talk: who == 'a',
        ).copyWith(
          nod: -.22 * (1 - ask),
          turn: .7 * ask,
          reach: t > 5 ? 1.2 * sure : null,
          rightArm: t > 5 ? 0 : null,
          busy: sure,
        ),
        _walks(
          b,
          const Offset(-2.6, -.9),
          const Offset(.85, .5),
          .3,
          4.6,
          t,
          then: -.1,
          talk: who == 'b',
        ).copyWith(nod: -.22 * (1 - ask), turn: -.7 * ask - .4 * sure),
      ],
    );
  },
);

/// Round the end of the row, up the aisle and through the screen.
Actor? _showLeap(AvatarConfig c, double side, double t, {required bool talk}) {
  final x = side * .76, out = side * 2.28;
  if (t < 8) {
    // Turned to the side already when it is time to run.
    final way = turnToward(_pi, side * _pi / 2, _ease(7.2, 8, t));
    return _stands(c, x, 1.5, way, t, talk: talk, seed: side + 1);
  }
  if (t < 17) {
    return _roams(
      c,
      [(8, Offset(x, 1.5)), (10.6, Offset(out, 1.5)), (17, Offset(out, -4.2))],
      t,
      talk: talk,
    );
  }
  if (t >= 17.6) return null;
  final k = (t - 17) / .6;
  return _stands(
    c,
    out - side * .5 * k,
    -4.2 - 1.5 * k,
    _pi,
    t,
    arms: .8,
    talk: talk,
  ).copyWith(jump: 2.2 * math.sin(k * _pi / 2), busy: 1);
}

final FilmShot _showJump = _taleShot(
  light: _showDim,
  seconds: 24,
  set: _showWatching,
  gloom: .45,
  nerves: .25,
  from: const Shot(0, -1.8, -.4, .22, 13, y: 2.4),
  to: const Shot(0, -5.0, .02, .1, 8.2, y: 3.0),
  lines: const [
    FilmLine(1.2, '', 'The names began to roll.'),
    FilmLine(6, 'a', 'Now, {b}! Run!'),
    FilmLine(13, 'b', 'Jump when I jump!'),
    FilmLine(19, '', 'After that, there was only silence.'),
  ],
  shade: (t) => .8 * _ease(18.2, 19.4, t) * (1 - _ease(21.6, 23, t)),
  act: (t, a, b, who) => _cut(
    actors: [
      ?_showLeap(a, 1, t, talk: who == 'a'),
      ?_showLeap(b, -1, t, talk: who == 'b'),
    ],
    bodies: [
      _showScreen(a, b, t, credits: t * .12),
      // The picture closes over them like water.
      if (t > 17.5 && t < 20) _showRipple((t - 17.5) / 2.5),
    ],
    air: t > 17.3 && t < 20 ? _sparkle(t, 0, -5) : const [],
  ),
);

/// Rings of light on the screen where they went in.
Body _showRipple(double k) {
  final polys = <Poly>[];
  for (final s in [-1.0, 1.0]) {
    for (final d in [0.0, .25]) {
      final r = 2.6 * (k - d);
      if (r <= .05) continue;
      for (var i = 0; i < 16; i++) {
        final a = i / 16 * 2 * _pi, w = .05 + .06 * (1 - k);
        final x = s * 1.8 + r * math.cos(a), y = 3.8 + r * .8 * math.sin(a);
        if (x.abs() > 4.4 || y < 1.7 || y > 5.9) continue;
        addBox(
          polys,
          V3(x - w, y - w, -5.76),
          V3(x + w, y + w, -5.72),
          const Color(0xFFBFD8FF),
          finish: Finish.glow,
        );
      }
    }
  }
  return Body(polys);
}

final FilmShot _showClear = _taleShot(
  light: _showBright,
  seconds: 26,
  set: _showWatching,
  from: const Shot(0, -5.8, .16, .0, 5.4, y: 3.9),
  to: const Shot(0, -2.2, -.42, .3, 14, y: 2.0),
  lines: const [
    FilmLine(1.6, '', 'For the first time, his picture was clear.'),
    FilmLine(8.4, 'Old man', 'Finally.'),
    FilmLine(13.4, '', 'He looked out at the cinema.'),
    FilmLine(19, '', 'The lights came on. Every seat was empty.'),
  ],
  shade: (t) => .5 * (1 - _ease(16, 19, t)),
  act: (t, a, b, who) => _cut(
    bodies: [
      _showScreen(a, b, t, face: true, clear: true, says: who == 'Old man'),
    ],
  ),
);

final FilmShot _showWake = _taleShot(
  light: _showDawn,
  seconds: 25,
  set: _showStreet,
  from: const Shot(.4, .6, -.45, .66, 9.6, y: .6),
  to: const Shot(0, -.3, .12, .1, 5.2, y: 1.5),
  lines: const [
    FilmLine(2, '', 'They woke on the pavement outside.'),
    FilmLine(9, 'b', '{a}? Are we real?'),
    FilmLine(14, 'a', 'These stones are cold. I think so.'),
    FilmLine(19.6, 'b', 'We got out.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(5, 8, t);
    return _cut(
      actors: [
        _showLies(a, -.85, t, up: up, talk: who == 'a').copyWith(
          turn: .6 * _pulse(8.6, 14, t),
          nod: up < 1 ? null : .25 * _pulse(13.6, 18, t),
        ),
        _showLies(
          b,
          .85,
          t,
          up: up,
          talk: who == 'b',
        ).copyWith(turn: -.6 * _pulse(8.6, 14, t) - .5 * _ease(19, 20, t)),
      ],
      bodies: _showLights(t, on: false),
    );
  },
);

/// The new poster: the two of them, and the words over them.
List<Body> _showBill(AvatarConfig a, AvatarConfig b) {
  final polys = <Poly>[];
  void box(double x, double y, double w, double h, Color c, double z) => addBox(
    polys,
    V3(x - w / 2, y, z),
    V3(x + w / 2, y + h, z + .03),
    c,
    finish: Finish.glow,
  );
  // The empty seats behind them.
  for (var i = 0; i < 4; i++) {
    box(2.4 + i * .6, .74, .5, .62, const Color(0xFF9C2032), -3.82);
  }
  for (final (s, c) in [(-.45, a), (.45, b)]) {
    box(3.3 + s, .74, .62, .66, c.shirtColor, -3.78);
    box(3.3 + s, 1.4, .46, .46, c.skinColor, -3.76);
    box(3.3 + s, 1.76, .52, .18, c.hairColorValue, -3.72);
    for (final e in [-.1, .1]) {
      box(3.3 + s + e, 1.58, .06, .09, const Color(0xFF1A1018), -3.72);
    }
  }
  return [
    Body(polys),
    _showWords(const ['NOW', 'SHOWING'], 3.3, 2.95, -3.8, dot: .07),
  ];
}

/// First their phones, and then what hangs beside the door.
final FilmShot _showPosterShot = _taleShot(
  light: _showDawn,
  seconds: 26,
  set: const [..._showStreet, On('show_board', 3.3, -3.9)],
  gloom: .3,
  from: const Shot(.4, .4, .4, .1, 5.4, y: 2.0),
  to: const Shot(3.3, -3, -.04, .05, 4.7, y: 2.2),
  lines: const [
    FilmLine(1.2, 'b', 'My phone. There is a new film.'),
    FilmLine(7.4, '', 'And the same poster hung by the door.'),
    FilmLine(13.6, 'a', 'Now showing: The Last Show. With us.'),
    FilmLine(20, 'b', 'It opens tomorrow.'),
  ],
  act: (t, a, b, who) {
    final (one, mine) = _inHands(
      _walks(
        a,
        const Offset(1.4, .7),
        const Offset(5.5, -1.6),
        6.8,
        12,
        t,
        then: _pi + .5,
        talk: who == 'a',
      ).copyWith(
        nod: .2 * (1 - _ease(5.6, 6.6, t)),
        facing: t < 6.8
            ? turnToward(
                -1,
                headingOf(const Offset(1.4, .7), const Offset(5.5, -1.6)),
                _ease(5.6, 6.8, t),
              )
            : null,
      ),
      'show_phone',
      drop: .2,
      side: 1,
      k: 1.3,
    );
    final (two, theirs) = _inHands(
      _walks(
        b,
        const Offset(-.4, .6),
        const Offset(1.1, -1.6),
        6.6,
        10.4,
        t,
        then: _pi - .5,
        talk: who == 'b',
      ).copyWith(
        nod: .2 * (1 - _ease(5.6, 6.6, t)),
        facing: t < 6.6 ? turnToward(1, _pi - .6, _ease(5.4, 6.6, t)) : null,
      ),
      'show_phone',
      drop: .2,
      side: 1,
      k: 1.3,
    );
    return _cut(
      actors: [one, two],
      bodies: [mine, theirs, ..._showBill(a, b), ..._showLights(t, on: false)],
    );
  },
);

/// The door first, the key, and then the screen.
final FilmShot _showLocking = _taleShot(
  light: _showDim,
  seconds: 24,
  set: [
    ..._showWatching,
    const On('doorframe', -8.2, 1.4, r: _pi / 2),
    const On('doorleaf', -8.1, 2.28, r: _pi / 2),
  ],
  gloom: .65,
  from: const Shot(-6.6, 1.2, .5, .1, 6.6, y: 2.0),
  to: const Shot(-.2, -3.4, -.08, .1, 10.0, y: 2.9),
  lines: const [
    FilmLine(1.2, '', 'Inside, the old man locked the doors.'),
    FilmLine(7.6, '', 'Then he looked up at the screen.'),
    FilmLine(14, '', 'Two new shadows sat in the last row.'),
    FilmLine(19.4, '', 'Waiting for the film to start.'),
  ],
  shade: (t) => _ease(21.5, 23.8, t),
  act: (t, a, b, who) {
    final (him, key) = _inHands(
      _walks(
        _showMan,
        const Offset(-7.0, 1.4),
        const Offset(-2.3, 1.8),
        5.4,
        10,
        t,
        then: _pi - .25,
      ).copyWith(
        facing: t < 5.4
            ? turnToward(-_pi / 2, _pi / 2 - .08, _ease(4.4, 5.4, t))
            : null,
      ),
      'show_key',
      side: 1,
      out: .1,
      k: 1.4,
    );
    return _cut(
      actors: [him],
      bodies: [
        key,
        _showScreen(
          a,
          b,
          t,
          zoom: 1 + .8 * _ease(12, 17, t),
          at: 2.2 + .9 * _ease(12, 17, t),
          shadows: t > 10,
        ),
      ],
    );
  },
);

// --- what is new in it ----------------------------------------------------------------

final _showProps = <String, List<Box>>{
  'show_lobbywall': [
    _b(0, 0, 22, .3, 0, 7, 0x6B2A40),
    _b(0, .2, 22, .1, 0, 1.2, 0x3A1A26),
    _b(0, .2, 22, .1, 1.2, .1, 0xC9A24A),
  ],
  'show_doorwall': [
    _b(0, 0, 22, .3, 0, 7, 0x6B2A40),
    _b(0, .2, 22, .1, 0, 1.2, 0x3A1A26),
    _b(0, .2, 22, .1, 1.2, .1, 0xC9A24A),
  ],
  // The way they came in: two doors with the lamps of the street behind.
  'show_glassdoor': [
    _b(0, 0, 3.7, .3, 0, 3.7, 0xC9A24A),
    for (final x in [-.85, .85]) ...[
      _b(x, .12, 1.56, .12, .1, 3.4, 0x2A1820),
      _b(x, .18, 1.24, .06, .7, 2.6, 0x26305C, true),
      _b(x - .3, .22, .34, .03, 1.9, .5, 0xFFD98A, true),
      _b(x + .28, .22, .26, .03, 2.5, .4, 0xE8B870, true),
      _b(x * .24, .26, .1, .1, 1.3, 1.0, 0xE8C45A),
    ],
    _b(0, .16, 2.6, .1, 3.85, .6, 0x8E1C2D),
  ],
  // The counter from his side, with a small lamp and the roll of tickets.
  'show_desk': [
    _b(0, 0, 5.4, .7, 0, 1.1, 0x8E1C2D),
    _b(0, 0, 5.6, .86, 1.1, .1, 0xE8C45A),
    _b(-1.9, 0, .4, .4, 1.2, .3, 0xFFF3C4),
    _b(-1.9, 0, .16, .44, 1.3, .1, 0xE5484D),
  ],
  'show_backwall': [
    _b(0, 0, 22, .3, 0, 8, 0x3E1A30),
    _b(0, .2, 22, .1, 0, 2.2, 0x2C1222),
    for (final x in [-7.2, -4.4, 4.4, 7.2]) ...[
      _b(x, .2, .5, .2, 0, 7, 0x5C2A3E),
      _b(x, .24, .66, .24, 6.0, .3, 0xC9A24A),
      _b(x, .24, .66, .24, 2.2, .16, 0xC9A24A),
    ],
    for (final x in [-5.8, 5.8]) ...[
      _b(x, .18, 1.7, .06, 3.0, 2.6, 0xC9A24A),
      _b(x, .22, 1.5, .06, 3.1, 2.4, 0x561E38),
    ],
  ],
  // The little window he looked through, with its light.
  'show_port': [
    _b(0, 0, 1.9, .16, 4.0, 1.0, 0x7A5A2E),
    _b(0, .06, 1.6, .12, 4.12, .76, 0xFFF3C4, true),
    _b(0, .14, .06, .06, 4.12, .76, 0x7A5A2E),
  ],
  'show_screenwall': [
    _b(0, 0, 22, .3, 0, 8, 0x2A1224),
    _b(0, .17, 9.4, .04, 1.4, 4.8, 0x07060A),
    for (final s in [-1.0, 1.0]) ...[
      for (var i = 0; i < 4; i++)
        _b(
          s * (5.1 + i * .5),
          .4,
          .5,
          i.isEven ? .5 : .36,
          0,
          7.0,
          i.isEven ? 0x8E1C2D : 0x701624,
        ),
      _b(s * 7.3, .3, .5, .4, 0, 8, 0x8A6A34),
      _b(s * 5.9, .7, 2.0, .06, 2.4, .16, 0xE8C45A),
    ],
    // What hangs over it all, with a golden hem.
    for (var i = 0; i < 9; i++)
      _b(
        -5.6 + i * 1.4,
        .56,
        1.4,
        i.isEven ? .5 : .36,
        i.isEven ? 6.3 : 6.5,
        1.7,
        i.isEven ? 0x8E1C2D : 0x701624,
      ),
    for (var i = 0; i < 9; i++)
      _b(-5.6 + i * 1.4, .84, 1.4, .06, i.isEven ? 6.24 : 6.44, .1, 0xE8C45A),
  ],
  // The edge of the stage, and the lamps along it.
  'show_stage': [
    _b(0, 0, 13.4, .9, 0, .7, 0x4A1E30),
    _b(0, .02, 13.6, .96, .7, .1, 0xC9A24A),
    for (var i = 0; i < 9; i++)
      _b(-4.8 + i * 1.2, .4, .3, .1, .3, .14, 0xFFD98A, true),
  ],
  'show_steps': [
    _b(0, -3.55, 24, 3.7, 0, .02, 0x4E1D36),
    _b(0, -4.5, 24, 1.9, 0, .55, 0x56223C),
  ],
  'show_exitlight': [
    _b(0, .3, 1.0, .1, 3.9, .4, 0x1E3A2A),
    _b(0, .36, .8, .03, 4.0, .2, 0x7CFFB0, true),
  ],
  'show_exitwall': [
    _b(0, 0, 22, .3, 0, 7, 0x3E1A30),
    _b(0, .2, 22, .1, 0, 1.2, 0x2C1222),
  ],
  'show_exitsign': [
    _b(0, .12, 1.7, .1, 3.9, .6, 0x1E3A2A),
    // Somebody who runs, as on every sign of that kind.
    _b(-.45, .19, .16, .03, 4.3, .14, 0x7CFFB0, true),
    _b(-.45, .19, .2, .03, 4.1, .18, 0x7CFFB0, true),
    _b(-.58, .19, .12, .03, 3.98, .14, 0x7CFFB0, true),
    _b(-.32, .19, .12, .03, 3.98, .14, 0x7CFFB0, true),
    _b(.2, .19, .6, .03, 4.16, .08, 0x7CFFB0, true),
    _b(.46, .19, .1, .03, 4.08, .24, 0x7CFFB0, true),
  ],
  // The side of the hall, and the screen that stands at its left end.
  'show_sidewall': [
    _b(0, 0, 26, .3, 0, 8, 0x4A1C34),
    _b(0, .2, 26, .1, 0, 2.0, 0x2C1222),
    _b(0, .24, 26, .1, 2.0, .12, 0xC9A24A),
    for (var i = 0; i < 5; i++) ...[
      _b(-7.6 + i * 4, .2, .5, .2, 0, 8, 0x5C2A3E),
      _b(-5.6 + i * 4, .18, 1.9, .06, 2.7, 2.7, 0xC9A24A),
      _b(-5.6 + i * 4, .22, 1.7, .06, 2.8, 2.5, 0x6A2440),
      _b(-5.6 + i * 4, .3, .36, .2, 3.8, .44, 0xFFD98A, true),
    ],
  ],
  'show_sidescreen': [
    _b(0, 0, 8.9, .2, 1.3, 5.0, 0x07060A),
    _b(0, .1, 9.4, .8, 0, .7, 0x4A1E30),
    _b(0, .12, 9.5, .84, .7, .1, 0xC9A24A),
    for (final s in [-1.0, 1.0])
      for (var i = 0; i < 2; i++)
        _b(
          s * (4.6 + i * .5),
          .2,
          .5,
          i.isEven ? .6 : .46,
          0,
          7.6,
          i.isEven ? 0x8E1C2D : 0x701624,
        ),
    _b(0, .2, 10, .5, 6.4, 1.2, 0x8E1C2D),
  ],
  // The same hall in the cold colours of the film.
  'show_filmwall': [
    _b(0, 0, 22, .3, 0, 8, 0x33474E),
    _b(0, .2, 22, .1, 0, 2.2, 0x24343A),
    for (final x in [-7.2, -4.4, 4.4, 7.2]) ...[
      _b(x, .2, .5, .2, 0, 7, 0x42585E),
      _b(x, .24, .66, .24, 6.0, .3, 0x8FA39A),
    ],
  ],
  'show_filmfloor': [
    _b(0, -2.05, 24, 1.9, 0, .55, 0x2C4046),
    _b(0, -4.6, 24, 3.2, 0, 1.1, 0x283A40),
  ],
  'show_filmseat': [
    _b(0, 0, .96, .8, 0, .5, 0x22363C),
    _b(0, .05, .84, .8, .5, .24, 0x5E8088),
    _b(0, -.4, .9, .2, .5, 1.25, 0x4C6C74),
    for (final x in [-.5, .5]) _b(x, 0, .12, .8, .5, .5, 0x1A2226),
  ],
  // His room: steel, cans of film, and the machine.
  'show_boothwall': [
    _b(0, 0, 16, .3, 0, 6, 0x4A4A3E),
    _b(0, .2, 16, .1, 0, 1.2, 0x33342C),
    _b(0, .22, 16, .08, 1.2, .1, 0x6B6A54),
    for (var i = 0; i < 6; i++)
      _b(-6 + i * 2.4, .17, .1, .06, 1.3, 4.7, 0x3E3F34),
  ],
  'show_projector': [
    _b(0, 0, .9, .7, 0, .16, 0x23262E),
    _b(0, 0, .4, .4, .16, 1.3, 0x3A3F4A),
    _b(0, 0, 2.0, .8, 1.4, 1.3, 0x6E7F78),
    _b(-.5, .42, .7, .06, 1.6, .8, 0x55645E),
    _b(-.5, .46, .3, .04, 1.9, .3, 0xFFC25A, true),
    _b(.5, .42, .5, .06, 1.6, .9, 0x2A2E3C),
    _b(1.15, 0, .4, .44, 1.95, .44, 0x23262E),
    _b(1.38, 0, .08, .34, 2.0, .34, 0xFFF3C4, true),
    _b(-.6, 0, .16, .16, 2.7, .7, 0x3A3F4A),
    _b(.8, .5, .16, .3, 1.0, .4, 0x3A3F4A),
    // The chimney of the lamp.
    _b(-.1, -.2, .34, .34, 2.7, .3, 0x4A5550),
    _b(-.1, -.2, .26, .26, 3.0, 2.4, 0x5A6660),
  ],
  // Where the light goes out into the hall.
  'show_wallport': [
    _b(0, 0, 1.7, .16, 1.6, 1.3, 0x2A2A24),
    _b(0, .06, 1.4, .12, 1.75, 1.0, 0xFFE9B0, true),
  ],
  'show_ray': [_b(0, 0, 3.6, .1, 0, .04, 0xFFF0C0, true)],
  'show_cans': [
    for (final x in [-1.6, 1.6]) _b(x, 0, .12, .8, 0, 3.7, 0x2A2A24),
    for (final (r, y) in [.3, 1.4, 2.5].indexed) ...[
      _b(0, 0, 3.3, .8, y, .1, 0x5A5444),
      for (var i = 0; i < 4; i++)
        for (var n = 0; n < 2 + (i + r) % 3; n++)
          _b(
            -1.14 + i * .76,
            .04,
            .64,
            .6,
            y + .1 + n * .18,
            .15,
            const [0xB8A878, 0x9AA3AE, 0xA8584A, 0x7E8C98][(i * 2 + n + r) % 4],
          ),
    ],
  ],
  // An old photograph in a golden frame: he hangs there from the beginning.
  'show_portrait': [
    _b(0, 0, 1.6, .1, 1.7, 2.0, 0xC9A24A),
    _b(0, .06, 1.36, .04, 1.82, 1.76, 0xD9C8A4),
    _b(0, .1, .9, .03, 1.86, .6, 0x34405A),
    _b(0, .1, .5, .04, 2.46, .56, 0xC9B098),
    _b(0, .12, .56, .04, 2.94, .16, 0xE4E4E8),
    for (final s in [-.12, .12]) _b(s, .13, .08, .02, 2.72, .08, 0x1A1018),
    _b(0, .06, .8, .06, 1.5, .14, 0xE8C45A),
  ],
  // Velvet, crystal and far too many arms.
  'show_chandelier': [
    _b(0, 0, .08, .08, 5.6, 1.4, 0xC9A24A),
    _b(0, 0, 2.2, .1, 5.3, .1, 0xE8C45A),
    _b(0, 0, .1, 2.2, 5.3, .1, 0xE8C45A),
    _b(0, 0, .5, .5, 5.0, .6, 0xE8C45A),
    for (final (x, z) in [(-1.0, 0.0), (1.0, 0.0), (0.0, -1.0), (0.0, 1.0)])
      _b(x, z, .24, .24, 5.4, .36, 0xFFF0C0, true),
  ],
  // The ticket booth: a counter, two posts and a little roof.
  'show_booth': [
    _b(0, 0, 2.8, 1.0, 0, 1.1, 0x8E1C2D),
    _b(0, .05, 2.9, 1.15, 1.1, .1, 0xE8C45A),
    for (final x in [-1.3, 1.3]) _b(x, 0, .14, .14, 1.2, 2.1, 0xE8C45A),
    _b(0, 0, 3.0, 1.1, 3.3, .5, 0x8E1C2D),
    for (var i = 0; i < 7; i++)
      _b(-1.2 + i * .4, .58, .14, .08, 3.48, .14, 0xFFF3B0, true),
  ],
  'show_ticket': [
    _b(-.11, 0, .2, .04, 0, .32, 0xFFF3C4, true),
    _b(.11, 0, .2, .04, 0, .32, 0xFFE27A, true),
  ],
  'show_key': [
    _b(0, 0, .08, .06, -.3, .4, 0xFFD36A),
    _b(0, 0, .26, .06, .08, .24, 0xFFD36A),
    _b(.1, 0, .14, .06, -.3, .07, 0xFFD36A),
    _b(.1, 0, .14, .06, -.17, .07, 0xFFD36A),
  ],
  'show_phone': [
    _b(0, 0, .26, .06, 0, .42, 0x23262E),
    _b(0, -.035, .2, .01, .05, .32, 0xBFD8FF, true),
  ],
  'show_kernel': [_b(0, 0, .16, .14, 0, .1, 0xFFE9A8)],
  // The old cinema from the street: brick, a lit canopy and two doors.
  'show_front': [
    _b(0, 0, 11.6, 1.6, 0, 6, 0x7A4448),
    _b(0, 0, 12.2, 1.9, 6, .4, 0x4E2A34),
    _b(0, 0, 6, 1.7, 6.4, .7, 0x6A3A42),
    for (final x in [-2.2, 0.0, 2.2]) _b(x, .3, .3, 1.7, 4.5, 3.0, 0x8E5254),
    _b(0, .95, 6.2, .7, 3.5, 1.0, 0xFFF1C2),
    for (final x in [-.75, .75]) ...[
      _b(x, .84, 1.4, .1, 0, 2.9, 0x2A1820),
      _b(x, .9, 1.0, .05, 1.1, 1.4, 0xD9A86A, true),
    ],
    for (final x in [-4.2, -1.1, 1.1, 3.6])
      _b(x, .84, .9, .08, 4.8, .8, 0x2C3252),
    // Cases for what is on, and for what was.
    _b(-3.4, .86, 1.9, .08, .8, 2.2, 0xC9A24A),
    _b(-3.4, .92, 1.7, .03, .9, 2.0, 0x2E3A6A),
    _b(-3.7, .95, .5, .03, 1.2, 1.0, 0xFF8FC8),
    _b(-3.1, .95, .5, .03, 1.1, 1.2, 0xFFE27A),
    // The sign that stands up over the pavement.
    _b(5.24, .86, .74, .1, 1.7, 4.4, 0x2A1824),
    for (final x in [4.84, 5.64]) _b(x, .9, .08, .1, 1.6, 4.6, 0xE8C45A),
  ],
  'show_board': [
    _b(0, 0, 2.9, .08, .4, 2.9, 0xC9A24A),
    _b(0, .05, 2.64, .03, .5, 2.7, 0xF3E3C3),
  ],
};

// --- where it happens -------------------------------------------------------------------

_Place? _showPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  const sconces = [
    On('sconce', -8.2, -2, y: 1.6, r: _pi / 2),
    On('sconce', 8.2, -2, y: 1.6, r: -_pi / 2),
    On('sconce', -8.2, 2, y: 1.6, r: _pi / 2),
    On('sconce', 8.2, 2, y: 1.6, r: -_pi / 2),
  ];
  if (has('show_front')) {
    final wet = s.dark;
    return _Place(
      wet ? 'showstreet' : 'showdawn',
      patches: [
        (-60, -4.2, 60, 2.6, wet ? 0x6A6478 : 0x9A94A8),
        for (var i = -8; i < 9; i++)
          (i * 1.8, -4.2, i * 1.8 + .05, 2.6, wet ? 0x5C566A : 0x8A8498),
        (-60, 2.6, 60, 2.9, wet ? 0x8A849A : 0xB8B2C4),
        (-60, 2.9, 60, 12, wet ? 0x2E2C3C : 0x5A586C),
        (-1.6, -4.2, 1.6, 2.6, 0x8C2F52),
        // Puddles, with the lamps in them.
        for (final (x, z, w) in const [
          (-4.6, .9, 1.1),
          (3.6, 1.5, .9),
          (-7.8, -.6, .8),
          (6.0, .2, 1.2),
          (1.0, 4.6, 1.8),
          (-5.2, 5.4, 1.5),
        ]) ...[
          (x - w, z - .3, x + w, z + .3, wet ? 0x7A7CA4 : 0xC8C4DC),
          (x - w * .5, z - .14, x + w * .3, z + .1, wet ? 0xB89A78 : 0xE8D8DC),
        ],
      ],
      glows: [
        (0, -2.6, 5, 0xFFD890, wet ? .3 : .1),
        (5.2, -3, 3, 0xFF5A74, wet ? .3 : .1),
      ],
      things: const [
        On('hedge', -9.2, -4.4),
        On('hedge', 9.6, -4.4),
        On('trash', -8.0, -1.2),
        On('hydrant', -5.2, -2.2),
        On('bike', 8.4, -2.6),
        On('parkbench', -8.2, -2.8),
        On('car1', -12, 5.2),
      ],
      far: (s) => _town(s, at: 16, tall: 10),
    );
  }
  if (has('show_lobbywall') || has('show_doorwall')) {
    final doors = has('show_doorwall');
    final z = doors ? -5.2 : -3.6;
    return _Place(
      doors ? 'showdoors' : 'showlobby',
      walls: _Walls(
        8.4,
        z,
        7,
        0x6B2A40,
        0x3A1A26,
        0x2A1018,
        0x4A1E2C,
        stripe: 0x76324A,
      ),
      patches: [
        ..._tiles(8.4, z, 1.2, 0x8A4050, 0x6E3040),
        (-1.7, z, 1.7, 9, 0xC9A24A),
        (-1.5, z, 1.5, 9, 0x9C2032),
      ],
      glows: const [
        (0, -1.2, 4, 0xFFE2A8, .3),
        (-4.4, -1.4, 3, 0xFFE2A8, .26),
        (4.6, -1.8, 2.4, 0x8FB4FF, .2),
      ],
      things: [
        ...sconces,
        On('sconce', -2.0, z + .24, y: 1.6),
        On('sconce', 2.0, z + .24, y: 1.6),
        const On('show_chandelier', 0, 1.2),
        On('claw', 7.6, z + 1.2, r: -.3),
        On('floorplant', -7.7, z + .9),
        On('floorplant', 6.4, z + .9),
        const On('arcade2', -7.7, .2, r: _pi / 2),
        const On('sofa', 7.6, 1.2, r: -_pi / 2),
        const On('postersea', 8.3, 1.2, r: -_pi / 2, y: 1.0),
        const On('posterrobot', -8.3, 2.4, r: _pi / 2, y: .8),
      ],
    );
  }
  if (has('show_backwall') || has('show_screenwall')) {
    final screen = has('show_screenwall');
    final light = !s.dark;
    return _Place(
      screen ? 'showscreen$light' : 'showhall${has('show_steps')}',
      walls: const _Walls(
        8.4,
        -6.2,
        8,
        0x4A1C34,
        0x341226,
        0x1E0C18,
        0x2A1020,
        stripe: 0x521F3A,
        stripes: 2.2,
      ),
      patches: [
        ..._boards(8.4, -6.2, 0x4A1B33, 0x451930, 0x3A1428),
        for (final x in screen ? const [-2.28, 2.28] : const <double>[]) ...[
          (x - .8, -6.0, x + .8, 9.0, 0x8C2F52),
          (x - .8, -6.0, x - .72, 9.0, 0xC9A24A),
          (x + .72, -6.0, x + .8, 9.0, 0xC9A24A),
        ],
      ],
      glows: [
        if (screen) (0, -4.0, 6.4, 0xBFD8FF, .3),
        if (has('show_steps')) (0, .6, 5.4, 0xBFD8FF, .4),
        if (!screen && !has('show_steps')) (0, 1.2, 5, 0xBFD8FF, .22),
      ],
      things: [
        ...sconces,
        for (final s in [-1.0, 1.0]) ...[
          On('sconce', s * 8.2, -4.2, y: 1.6, r: -s * _pi / 2),
          On('sconce', s * 8.2, 4.4, y: 1.6, r: -s * _pi / 2),
        ],
        const On('show_chandelier', 0, .4, y: 1),
      ],
    );
  }
  if (has('show_sidewall')) {
    return _Place(
      'showside',
      walls: const _Walls(11, -5.4, 8, 0x4A1C34, 0x341226, 0x1E0C18, 0x2A1020),
      patches: [
        ..._boards(11, -5.4, 0x4A1B33, 0x451930, 0x3A1428),
        (-6, 1.6, 11, 3.0, 0x8C2F52),
        (-6, 1.6, 11, 1.68, 0xC9A24A),
        (-6, 2.92, 11, 3.0, 0xC9A24A),
      ],
      glows: const [(-4.0, -1.2, 5, 0xBFD8FF, .4), (.8, 1.6, 3, 0xBFD8FF, .2)],
    );
  }
  if (has('show_filmwall')) {
    return _Place(
      'showfilm',
      walls: const _Walls(8.4, -6.2, 8, 0x3A5058, 0x283A40, 0x18242A, 0x223238),
      patches: _boards(8.4, -6.2, 0x33484E, 0x2F4349, 0x26373C),
      glows: const [(0, 1.2, 5, 0xCFE8E0, .3)],
    );
  }
  if (has('show_boothwall')) {
    return _Place(
      'showbooth',
      walls: const _Walls(6.6, -3.4, 6, 0x4A4A3E, 0x33342C, 0x2A2A24, 0x23231E),
      patches: [
        ..._tiles(6.6, -3.4, 1.1, 0x7A6E5A, 0x6A5F4E),
        ..._carpet(-1.2, .3, 1.7, 1.1, 0x7A3040, 0xC9A26A),
      ],
      glows: const [
        (-.4, -.2, 4.4, 0xFFC97A, .4),
        (3.6, -1.0, 3, 0xFFE9B0, .3),
      ],
      things: const [
        On('show_wallport', 6.5, -1.2, r: -_pi / 2),
        On('factorylamp', -1.6, .3, y: -1.2),
        On('partsbox', 4.6, -2.6, r: .2),
        On('coats', -5.6, -3.2),
        On('barrel', 5.8, .8),
        On('crate', -5.6, .6, r: .3),
        On('records', 5.4, -3.2, y: .4),
      ],
    );
  }
  if (has('show_exitwall')) {
    return _Place(
      'showexit',
      walls: const _Walls(
        8.4,
        -3.6,
        7,
        0x3E1A30,
        0x2C1222,
        0x1E0C18,
        0x2A1020,
        stripe: 0x46203A,
      ),
      patches: [
        ..._boards(8.4, -3.6, 0x4A1B33, 0x451930, 0x3A1428),
        (-1.4, -3.6, 1.4, 9, 0x8C2F52),
      ],
      glows: const [(0, -2.4, 4.4, 0x7CFFB0, .34)],
      things: [
        ...sconces,
        const On('radiator', -5.8, -3.2),
        const On('trash', -7.6, -2.6),
        const On('floorplant', 7.4, -2.8),
        const On('rope', 3.4, -1.9),
        const On('rope', -3.4, -1.9),
      ],
    );
  }
  return null;
}

// --- the faces -------------------------------------------------------------------------

const _showFaces = <String>[
  'calm glad glad glad',
  'calm//calm calm//soft doubt//calm calm//think',
  '//soft //think doubt/worry/think glad/laugh/calm',
  'calm happy glad doubt',
  'calm calm doubt think',
  'think shock sly/worry shock',
  'worry worry/doubt worry scared',
  'worry/think doubt worry brave/worry',
  'shock doubt worry/doubt worry/scared',
  'worry think/worry doubt/brave sly/doubt',
  'glad/happy worry shock scared/shock',
  'worry scared worry/scared worry/scared',
  'worry worry scared shock',
  'doubt/worry worry worry/doubt worry/scared',
  'worry worry/scared brave/scared scared',
  'scared//soft scared//worry shock/scared/worry brave/scared/worry',
  'brave/scared brave/worry brave/hope hope',
  'shock shock worry shock/scared',
  'calm calm calm calm',
  '//sad //sad //sad brave/scared/sad',
  '//sad //sad worry/scared/sad brave/worry/hope',
  'worry brave/scared brave/strain calm',
  '//moved //moved //soft //calm',
  'asleep worry/scared soft/hope moved/glad',
  'shock/scared worry shock/scared scared',
  '//calm //think //sly //calm',
  'happy',
];

// --- the film --------------------------------------------------------------------------

final _showFilm = Film(
  'show',
  'The Last Show',
  'Scary',
  'The last night of an old cinema, two tickets, and a film that already '
      'shows you in your seats. Scary, without blood.',
  const Color(0xFF8E1C2D),
  [
    _showOutside,
    _showEnter,
    _showTickets,
    _showSeated,
    _showBegins,
    _showLastRow,
    _showTurn,
    _showNobody,
    _showStandUp,
    _showAhead,
    _showSpill,
    _showHand,
    _showThree,
    _showBehind,
    _showNearer,
    _showWarning,
    _showDoor,
    _showSame,
    _showTaken,
    _showStory,
    _showTruth,
    _showJump,
    _showClear,
    _showWake,
    _showPosterShot,
    _showLocking,
    _credits('The Last Show', const [
      'The projectionist: gone home at last',
      'Please do not stay in your seats',
    ]),
  ],
  parts: [
    (_showOutside, 'The Last Night'),
    (_showEnter, 'Two Tickets'),
    (_showSeated, 'The Best Seats'),
    (_showLastRow, 'The Last Row'),
    (_showNobody, 'Nobody There'),
    (_showAhead, 'Before It Happens'),
    (_showThree, 'Three'),
    (_showWarning, 'Before The Credits'),
    (_showSame, 'The Same Room'),
    (_showStory, 'The Projectionist'),
    (_showJump, 'Into The Film'),
    (_showWake, 'The Pavement'),
    (_showLocking, 'Locking Up'),
  ],
);

final double _showPoster = _showFilm.startOf(_showThree) + 18;
