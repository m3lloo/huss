part of 'films.dart';

// --- The Letters Between Sleep ----------------------------------------------------
//
// Two sleepers, never awake together, and a table where they write to each
// other. The clues are there early: ink on the small robot's hand, and lips
// that move behind the glass of pod two. b is never seen awake before landing.

// --- the light --------------------------------------------------------------------

const _lettersVoid = _Light(
  0x05071A,
  0x1B2050,
  null,
  null,
  dark: true,
  stars: 1,
);
const _lettersBayLit = _Light(
  0x1E2A3A,
  0x35485E,
  0x5F7184,
  0x56687A,
  wall: 'letters_podwall',
);
const _lettersBaySleep = _Light(
  0x10182A,
  0x22304A,
  0x5F7184,
  0x56687A,
  wall: 'letters_podwall',
  dark: true,
);
const _lettersBayAlarm = _Light(
  0x2A1018,
  0x4A2028,
  0x6A525A,
  0x604A52,
  wall: 'letters_podwall',
  dark: true,
);
const _lettersGardenLit = _Light(
  0x1C2E2A,
  0x3A5048,
  0x8A7258,
  0x7F6850,
  wall: 'letters_gardenwall',
);
const _lettersGardenNight = _Light(
  0x0E1A22,
  0x1E3038,
  0x8A7258,
  0x7F6850,
  wall: 'letters_gardenwall',
  dark: true,
);
const _lettersHallLit = _Light(
  0x2A2438,
  0x4A3E58,
  0x7A6E88,
  0x70647E,
  wall: 'letters_hallwall',
  wallZ: -3,
);
const _lettersDeckLit = _Light(
  0x141A34,
  0x2A3460,
  0x4A5480,
  0x434C76,
  wall: 'letters_deckwall',
  dark: true,
);
const _lettersCoreLit = _Light(
  0x0C1A2C,
  0x1C3A50,
  0x3E5A70,
  0x385266,
  wall: 'letters_corewall',
);
const _lettersEngineLit = _Light(
  0x2A1210,
  0x4A2218,
  0x5E4A46,
  0x54423E,
  wall: 'letters_enginewall',
  dark: true,
);
const _lettersHomeLit = _Light(
  0x6A4A34,
  0xC98F5E,
  0xB07E54,
  0xA6744C,
  wall: 'letters_homewall',
);
const _lettersDreamLit = _Light(
  0x1E2238,
  0x6E7690,
  0x8A90A4,
  0x80869A,
  stars: .5,
  dark: true,
);
const _lettersDawn = _Light(0x3E3280, 0xF2A88C, 0x5E9A78, 0x559070, stars: .25);

// --- the sets ---------------------------------------------------------------------

const _lettersPods = [
  On('letters_pod', -2.6, -2.4),
  On('letters_pod2', 2.6, -2.4),
  On('letters_screen', 0, -3.3),
  On('porthole', -5.9, -3.4, k: 2, y: -2),
  On('letters_rimwindow', -5.9, -3.4, k: 2, y: -2),
  On('porthole', 5.9, -3.4, k: 2, y: -2),
  On('letters_rimwindow', 5.9, -3.4, k: 2, y: -2),
];

/// The garden room with the table where the letters lie.
List<On> _lettersRoom(
  String plant, {
  String chess = '',
  bool note = false,
  bool stack = false,
  bool chair = true,
  String picture = '',
}) => [
  const On('porthole', 0, -3.4, k: 3, y: -4),
  const On('letters_rimwindow', 0, -3.4, k: 3, y: -4),
  const On('letters_table', 0, -.6),
  if (chair) const On('chair', 0, -1.75),
  const On('letters_bed', -5.6, -2.8),
  On(plant, 3.6, -2.2),
  if (chess.isNotEmpty) On(chess, .25, -.45, y: .92),
  if (note) const On('letters_note', -.9, -.3, y: .92),
  if (stack) const On('letters_stack', -.7, -.4, y: .92),
  if (picture.isNotEmpty) On(picture, -4.4, -3.3),
];

const _lettersHall = [
  On('porthole', -9.0, -2.8, k: 2, y: -2),
  On('letters_rimwindow', -9.0, -2.8, k: 2, y: -2),
  On('porthole', -3.0, -2.8, k: 2, y: -2),
  On('letters_rimwindow', -3.0, -2.8, k: 2, y: -2),
  On('porthole', 3.0, -2.8, k: 2, y: -2),
  On('letters_rimwindow', 3.0, -2.8, k: 2, y: -2),
  On('porthole', 9.0, -2.8, k: 2, y: -2),
  On('letters_rimwindow', 9.0, -2.8, k: 2, y: -2),
  On('letters_door', -6.0, -2.78),
  On('letters_door', 6.0, -2.78),
  On('letters_sign', 0, -2.78),
];

const _lettersDeck = [
  On('porthole', -5.3, -3.4, k: 3, y: -4),
  On('letters_rimwindow', -5.3, -3.4, k: 3, y: -4),
  On('porthole', 0, -3.4, k: 3, y: -4),
  On('letters_rimwindow', 0, -3.4, k: 3, y: -4),
  On('porthole', 5.3, -3.4, k: 3, y: -4),
  On('letters_rimwindow', 5.3, -3.4, k: 3, y: -4),
  On('console', -4.0, -2.4),
  On('console', 4.0, -2.4),
  On('letters_pilot', -5.0, -.6, r: 2.5),
  On('letters_pilot', 5.0, -.6, r: -2.5),
];

/// Where the ship thinks. With [holo] a light table stands before it.
List<On> _lettersCoreSet({bool holo = false}) => [
  const On('letters_core', 1.2, -2.2),
  const On('letters_shelf', -5.4, -3.1),
  const On('letters_shelf', 6.0, -3.1),
  if (holo) const On('letters_holo', -2.2, -1.2),
];

const _lettersEngineSet = [
  On('letters_reactor', -1.0, -2.2),
  On('letters_panel', 3.0, -3.2),
  On('pipes', -4.4, -3.2),
  On('barrel', -5.4, -1.8),
  On('letters_locker', 6.4, -2.8),
];

const _lettersHomeSet = [
  On('stove', -3.6, -2.7),
  On('letters_shelfware', -3.6, -3.35),
  On('sinkunit', -1.2, -2.8),
  On('window', -1.0, -3.4),
  On('letters_steps', 5.0, -2.8),
  On('photos', 3.2, -3.35),
];

const _lettersOut = [
  On('letters_hull', -9.4, -7.0),
  On('letters_greattree', -3.6, -4.2),
  On('letters_shine', 5.4, -3.6),
  On('letters_shine', 2.0, -6.0, r: .8, k: 1.4),
];

// --- what moves -------------------------------------------------------------------

/// One stretch of a way: when it begins and ends, where to, and which way to
/// look there.
typedef _LettersLeg = (double from, double to, Offset at, double? then);

/// [c] at [start], looking [face], and then going along [legs]: turning before
/// setting off, and standing still between them.
Actor _lettersGo(
  AvatarConfig c,
  Offset start,
  double face,
  List<_LettersLeg> legs,
  double t, {
  bool talk = false,
  double nod = 0,
  double turn = 0,
  double seed = 0,
}) {
  // Until when the stretch before is still turning at its end.
  var at = start, way = face, free = double.negativeInfinity;
  for (final (t0, t1, to, then) in legs) {
    if (t < t0) {
      final from = math.min(math.max(t0 - .5, free), t0 - .05);
      way = turnToward(way, headingOf(at, to), _ease(from, t0, t));
      break;
    }
    // Without a side to look at the end, there is nothing left to turn to.
    final done = t1 + (then == null ? 0 : .45);
    if (t < done) {
      return _walks(c, at, to, t0, t1, t, then: then, talk: talk);
    }
    way = then ?? headingOf(at, to);
    at = to;
    free = done;
  }
  return _stands(
    c,
    at.dx,
    at.dy,
    way,
    t,
    talk: talk,
    nod: nod,
    turn: turn,
    seed: seed,
  );
}

/// What goes by out there: clouds of light and worlds nobody has a name for.
/// [at] moves them along, for every ten years another sky.
Body _lettersSky(double at) => _lettersSkies[at] ??= () {
  final polys = <Poly>[];
  void box(double x, double y, double w, double h, int c, double z) => addBox(
    polys,
    V3(x - w, y - h, z),
    V3(x + w, y + h, z + .02),
    Color(0xFF000000 | c),
    finish: Finish.flat,
  );
  for (var i = 0; i < 34; i++) {
    final x = -32.0 + i * 1.95;
    final y = 4 + 4.5 * math.sin(i * .33 + at) + 1.6 * _rnd(i, 3.7 + at);
    box(
      x,
      y,
      2.0 + 1.6 * _rnd(i, 5.1),
      .7 + 1.1 * _rnd(i, 7.3),
      const [0x2A2460, 0x3A2E78, 0x54347E, 0x24386E][i % 4],
      -30 + (i % 4) * .1,
    );
    box(
      x + 1,
      y + .3,
      .9 + _rnd(i, 2.9),
      .3 + .4 * _rnd(i, 8.3),
      const [0x7A4A9C, 0x4A5AB0, 0x9A5A98][i % 3],
      -29.4 + (i % 3) * .1,
    );
  }
  for (var i = 0; i < 5; i++) {
    final x = -26.0 + i * 13 + 7 * math.sin(at * 2.3), y = 2.4 + (i % 2) * 2.4;
    final r = 1.5 + .8 * _rnd(i, 1.9 + at);
    final c = const [0x4FB0A8, 0xE0A25A, 0x6F8CE0, 0xD06A7A, 0x9ACB7A][i];
    for (final b in _lettersDisc(x, y, -28, r, c)) {
      addBox(
        polys,
        V3(b.x0, b.y0, b.z0),
        V3(b.x1, b.y1, b.z1),
        b.color,
        finish: Finish.flat,
      );
    }
    box(x - r * .2, y + r * .4, r * .5, r * .12, 0xFFF1D8, -27.9);
    if (i.isEven) box(x, y - r * .1, r * 1.8, r * .1, 0xF2DDB4, -27.8);
  }
  return Body(polys);
}();

/// Morning on the new planet, behind the same windows.
final _lettersMorning = () {
  final polys = <Poly>[];
  void box(double x, double y, double w, double h, int c, double z) => addBox(
    polys,
    V3(x - w, y - h, z),
    V3(x + w, y + h, z + .02),
    Color(0xFF000000 | c),
    finish: Finish.flat,
  );
  for (final (i, c) in const [
    0x5E9A78,
    0xF2A88C,
    0xE08F92,
    0xB4749E,
    0x7A5AA0,
    0x4E3E8C,
  ].indexed) {
    box(0, i == 0 ? -10 : -1.0 + i * 3.4, 60, i == 0 ? 11 : 1.71, c, -32);
  }
  for (var i = 0; i < 26; i++) {
    final x = -36.0 + i * 2.9, h = 1.0 + 1.6 * _rnd(i, 4.3);
    box(x, h, 1.7, h, i.isEven ? 0x6FBF9A : 0x8A7AD8, -30 + (i % 2) * .1);
  }
  for (final b in [
    ..._lettersDisc(-13, 8.6, -31, 2.2, 0xF4EEDC),
    ..._lettersDisc(15, 7.4, -31, 1.4, 0xC9B8F0),
  ]) {
    addBox(
      polys,
      V3(b.x0, b.y0, b.z0),
      V3(b.x1, b.y1, b.z1),
      b.color,
      finish: Finish.flat,
    );
  }
  return Body(polys);
}();
final _lettersSkies = <double, Body>{};

/// The glass before the pod at [x], slid up by [lift].
Body _lettersGlass(double x, [double lift = 0]) =>
    _prop(On('letters_glass', x, -1.8, y: lift));

/// Cold air rolling out over the floor when a pod opens, at [k] from 0 to 1.
Body _lettersCold(double x, double k) {
  final polys = <Poly>[];
  if (k > 0 && k < 1) {
    for (var i = 0; i < 9; i++) {
      final a = -.9 + i * .225, far = (.4 + 2.0 * _rnd(i, 3.3)) * k;
      final w = .3 * math.sin(k * _pi) * (.6 + .6 * _rnd(i, 5.1));
      final px = x + far * math.sin(a), pz = -1.6 + far * math.cos(a);
      addBox(
        polys,
        V3(px - w, .02, pz - w),
        V3(px + w, .02 + w * 1.1, pz + w),
        const Color(0xFFDDEEF8),
        finish: Finish.flat,
      );
    }
  }
  return Body(polys);
}

/// Somebody asleep, standing in a pod. [talk] moves the lips.
Actor _lettersSleeper(
  AvatarConfig c,
  double x,
  double t, {
  bool talk = false,
  double open = 0,
  double seed = 0,
}) => _stands(
  c,
  x,
  -2.35,
  0,
  t,
  blink: 1 - open,
  nod: .14 * (1 - open),
  mouth: talk ? .45 * math.sin(t * 6).abs() : 0,
  seed: seed,
);

/// The small repair robot: [lift] raises the hand with the ink on it, with
/// [paper] it holds a letter, and with [water] it pours.
Body _lettersRobot(
  double x,
  double z,
  double face,
  double t, {
  double lift = 0,
  bool paper = false,
  bool water = false,
  bool rolling = false,
}) {
  final polys = <Poly>[];
  final cf = math.cos(face), sf = math.sin(face);
  final bob = rolling ? .03 * math.sin(t * 9).abs() : .015 * math.sin(t * 2);
  V3 put(V3 p) =>
      V3(x + p.x * cf + p.z * sf, p.y + bob, z - p.x * sf + p.z * cf);
  void box(
    double cx,
    double cy,
    double cz,
    double w,
    double h,
    double d,
    int c, [
    Finish f = Finish.lit,
  ]) => addBox(
    polys,
    V3(cx - w / 2, cy - h / 2, cz - d / 2),
    V3(cx + w / 2, cy + h / 2, cz + d / 2),
    Color(0xFF000000 | c),
    finish: f,
    place: put,
  );
  for (final s in [-1.0, 1.0]) {
    box(s * .32, .14, 0, .24, .28, .8, 0x3A404C);
  }
  box(0, .66, 0, .72, .72, .56, 0xE9E4DA);
  box(0, .66, .29, .44, .34, .04, 0xF2A03D);
  box(0, 1.08, 0, .18, .12, .18, 0x7D8896);
  box(0, 1.36, 0, .68, .46, .48, 0xD5DCE4);
  box(0, 1.36, .25, .54, .3, .02, 0x1B1E25);
  for (final s in [-1.0, 1.0]) {
    box(s * .13, 1.38, .27, .11, .12, .02, 0x7CF3FF, Finish.glow);
  }
  box(0, 1.68, 0, .05, .18, .05, 0x7D8896);
  box(0, 1.8, 0, .12, .1, .12, 0x7CF3FF, Finish.glow);
  // The arm with nothing on it.
  box(.46, .72, .05, .14, .46, .14, 0x7D8896);
  box(.46, .44, .08, .18, .16, .18, 0xB9C2CC);
  // The other: its hand is blue with ink.
  double mix(double a, double b) => a + (b - a) * lift;
  final hx = mix(-.6, -.34), hy = mix(.5, 1.0), hz = mix(.16, .68);
  for (var i = 1; i <= 3; i++) {
    final k = i / 4;
    box(
      -.46 + (hx + .46) * k,
      .92 + (hy - .92) * k,
      .02 + (hz - .02) * k,
      .15,
      .17,
      .15,
      0x7D8896,
    );
  }
  box(hx, hy, hz, .36, .32, .36, 0x2F52FF, Finish.flat);
  box(hx, hy + .2, hz - .08, .2, .12, .2, 0x1B2FB8, Finish.flat);
  if (lift > .3 && !paper && !water) {
    box(hx, hy + .26, hz + .14, .07, .4, .07, 0x1B1E25);
  }
  if (paper) {
    box(0, 1.0, .7, .6, .44, .03, 0xFFF9EC, Finish.flat);
    for (var i = 0; i < 4; i++) {
      box(-.03, 1.13 - i * .09, .72, .44, .03, .01, 0x2438C8, Finish.flat);
    }
  }
  if (water) {
    box(hx, hy + .12, hz + .1, .3, .24, .34, 0x3F8FD8);
    box(hx, hy + .14, hz + .38, .08, .08, .26, 0x3F8FD8);
    for (var i = 0; i < 4; i++) {
      final k = (t * 1.3 + i / 4) % 1.0;
      box(
        hx,
        hy + .1 - k * .55,
        hz + .54 + k * .16,
        .07,
        .12,
        .07,
        0x8FD3FF,
        Finish.glow,
      );
    }
  }
  return _Machine(polys);
}

/// [p] with a sheet of paper in the hands, the writing turned to us.
(Actor, Body) _lettersHeld(Actor p, [String id = 'letters_sheet']) =>
    _inHands(p, id, up: .08, r: 0);

/// The robot rolling along [legs], as [_lettersGo] does for people.
Body _lettersRolls(
  Offset start,
  double face,
  List<_LettersLeg> legs,
  double t, {
  double lift = 0,
  bool paper = false,
  bool water = false,
}) {
  var at = start, way = face;
  for (final (t0, t1, to, then) in legs) {
    final going = headingOf(at, to);
    if (t < t0) {
      way = turnToward(way, going, _ease(t0 - .7, t0, t));
      break;
    }
    if (t < t1) {
      final p = Offset.lerp(at, to, _ease(t0, t1, t))!;
      return _lettersRobot(
        p.dx,
        p.dy,
        going,
        t,
        lift: lift,
        paper: paper,
        water: water,
        rolling: true,
      );
    }
    at = to;
    way = then == null ? going : turnToward(going, then, _ease(t1, t1 + .8, t));
  }
  return _lettersRobot(
    at.dx,
    at.dy,
    way,
    t,
    lift: lift,
    paper: paper,
    water: water,
  );
}

/// {a} on the chair behind the table.
Actor _lettersSeat(
  AvatarConfig a,
  double t, {
  bool talk = false,
  double nod = 0,
  double turn = 0,
}) => _sits(a, 0, -1.75, 0, t, talk: talk, nod: nod, turn: turn);

/// The ship at [at], its nose turned by [r].
Body _lettersCraft(V3 at, double r, double t, [double k = 1]) => _prop(
  On('letters_ship', at.x, at.z, y: at.y + .1 * math.sin(t * .5), r: r, k: k),
);

/// A comet with its tail, going to the left.
Body _lettersComet(double x, double y, double z, [double k = 1]) {
  final polys = <Poly>[];
  for (var i = 0; i < 9; i++) {
    final w = (.34 - i * .032) * k;
    final px = x + i * .5 * k, py = y + i * .16 * k;
    addBox(
      polys,
      V3(px - w, py - w, z - w),
      V3(px + w * 1.6, py + w, z + w),
      Color(i == 0 ? 0xFFFFFFFF : (i < 4 ? 0xFFBFE8FF : 0xFF6F9CD8)),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// Where they are going, out there behind the glass, [r] big.
Body _lettersOutThere(double x, double y, double r) {
  final polys = <Poly>[];
  void add(List<Box> of) {
    for (final b in of) {
      addBox(
        polys,
        V3(b.x0, b.y0, b.z0),
        V3(b.x1, b.y1, b.z1),
        b.color,
        finish: Finish.flat,
      );
    }
  }

  add(_lettersDisc(x, y, -26, r));
  add(_lettersDisc(x + r * 1.7, y + r * 1.0, -26, r * .4, 0xF4EEDC));
  add(_lettersDisc(x - r * 1.6, y + r * .7, -26, r * .26, 0xC9B8F0));
  return Body(polys);
}

/// Sparks out of something broken at ([x], [y], [z]).
Body _lettersSparks(double x, double y, double z, double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 9; i++) {
    final k = (t * 1.7 + i / 9) % 1.0, a = i * 2.4 + (t * 1.7).floor();
    final px = x + 1.1 * k * math.sin(a), pz = z + .5 * k;
    final py = y + .7 * k * math.cos(a * 1.7) - 1.5 * k * k;
    final w = .06 * (1.2 - k);
    addBox(
      polys,
      V3(px - w, py - w, pz - w),
      V3(px + w, py + w, pz + w),
      Color(i.isEven ? 0xFFFFE066 : 0xFFFFFFFF),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// Bars of light that move while the ship speaks: at [x], [y] and [z], each
/// as [wide] as a hand.
Body _lettersVoice(
  double t,
  bool on, {
  double x = 0,
  double y = 2.4,
  double z = -3.14,
  double wide = .12,
}) {
  final polys = <Poly>[];
  for (var i = 0; i < 7; i++) {
    final h = on ? wide + .5 * math.sin(t * 7 + i * 1.9).abs() : .08;
    final px = x + (i - 3) * wide * 1.67;
    addBox(
      polys,
      V3(px - wide / 2, y - h / 2, z),
      V3(px + wide / 2, y + h / 2, z + .03),
      Color(on ? 0xFFB8FBFF : 0xFF4FA8C0),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// Every letter of two hundred years, going round the core. [near] is how far
/// they have come out of it.
Body _lettersRing(double t, double near) {
  final polys = <Poly>[];
  for (var i = 0; i < 18; i++) {
    final a = i * _pi / 9 + t * .32, r = (1.0 + 1.0 * near) + .3 * (i % 3);
    final x = 1.2 + r * math.sin(a), z = -1.6 + .55 * r * math.cos(a);
    final y = 1.5 + .75 * (i % 4) + .12 * math.sin(t + i);
    final w = .28 * (.4 + .6 * near), h = .2 * (.4 + .6 * near);
    addBox(
      polys,
      V3(x - w, y - h, z),
      V3(x + w, y + h, z + .02),
      Color(i.isEven ? 0xFFFFF9EC : 0xFFF2E6CC),
      finish: Finish.flat,
    );
    for (var j = 0; j < 3; j++) {
      addBox(
        polys,
        V3(x - w * .7, y + h * (.45 - j * .45), z + .021),
        V3(x + w * .7, y + h * (.6 - j * .45), z + .03),
        const Color(0xFF2438C8),
        finish: Finish.flat,
      );
    }
  }
  return Body(polys);
}

/// Words out of a sleeper's mouth, small and golden, over to the screen.
Body _lettersWords(double t, double on) {
  final polys = <Poly>[];
  for (var i = 0; i < 16; i++) {
    final k = (t * .2 + i / 16) % 1.0;
    final x = 2.5 - 2.4 * k, z = -1.55 - 1.45 * k;
    final y = 2.25 + .9 * math.sin(k * _pi) + .1 * math.sin(t * 2 + i);
    final w = (.05 + .05 * (i % 3)) * on, h = .04 * on;
    addBox(
      polys,
      V3(x - w, y - h, z - .02),
      V3(x + w, y + h, z + .02),
      const Color(0xFFFFD866),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// The first [n] lines of the list on the wall, written one by one.
Body _lettersWritten(double n) {
  final polys = <Poly>[];
  void bar(double x0, double x1, double y, double h, int c, double z) => addBox(
    polys,
    V3(-4.4 + x0, y, -3.3 + z),
    V3(-4.4 + x1, y + h, -3.29 + z),
    Color(0xFF000000 | c),
    finish: Finish.flat,
  );
  for (var i = 0; i < 4; i++) {
    final k = (n - i).clamp(0.0, 1.0), y = 4.05 - i * .38;
    if (k <= 0) break;
    bar(-1.05, -.83, y, .22, 0x2438C8, .07);
    bar(-1.0, -.88, y + .05, .12, 0xFFF9EC, .085);
    bar(-.62, -.62 + (i.isEven ? 1.5 : 1.2) * k, y + .07, .08, 0x2438C8, .07);
  }
  return Body(polys);
}

/// A door that stands alone, its leaf open by [k].
Body _lettersLeaf(double x, double z, double k) {
  final a = 1.5 * k, polys = <Poly>[];
  V3 put(V3 p) => V3(
    x - .6 + p.x * math.cos(a) - p.z * math.sin(a),
    p.y,
    z + p.x * math.sin(a) + p.z * math.cos(a),
  );
  addBox(
    polys,
    const V3(0, .05, -.05),
    const V3(1.2, 2.95, .05),
    const Color(0xFF8C3F4E),
    place: put,
  );
  for (final y in [.35, 1.7]) {
    addBox(
      polys,
      V3(.2, y, .05),
      V3(1.0, y + 1.0, .08),
      const Color(0xFFA85264),
      place: put,
    );
  }
  addBox(
    polys,
    const V3(1.02, 1.4, .05),
    const V3(1.12, 1.52, .16),
    const Color(0xFFF2C14E),
    place: put,
  );
  return Body(polys);
}

/// Steam and notes over the kettle.
Body _lettersSteam(double x, double y, double z, double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 6; i++) {
    final k = (t * .4 + i / 6) % 1.0, w = .05 + .12 * k * (1.4 - k);
    final px = x + .2 + .4 * k + .12 * math.sin(k * 6 + i);
    addBox(
      polys,
      V3(px - w, y + 1.2 * k - w, z - w),
      V3(px + w, y + 1.2 * k + w, z + w),
      const Color(0xFFFFF6E8),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

/// Notes of a song, going up from ([x], [y], [z]).
Body _lettersSong(double x, double y, double z, double t, double on) {
  final polys = <Poly>[];
  for (var i = 0; i < 5; i++) {
    final k = (t * .28 + i / 5) % 1.0, s = on * math.sin(k * _pi);
    if (s < .05) continue;
    final px = x + .9 * k + .2 * math.sin(k * 7 + i), py = y + 1.5 * k;
    final c = Color(const [0xFFE5484D, 0xFF3F8FD8, 0xFFF2A03D][i % 3]);
    addBox(
      polys,
      V3(px - .13 * s, py - .09 * s, z - .03),
      V3(px + .09 * s, py + .09 * s, z + .03),
      c,
      finish: Finish.flat,
    );
    addBox(
      polys,
      V3(px + .05 * s, py, z - .03),
      V3(px + .1 * s, py + .5 * s, z + .03),
      c,
      finish: Finish.flat,
    );
    addBox(
      polys,
      V3(px + .05 * s, py + .4 * s, z - .03),
      V3(px + .28 * s, py + .5 * s, z + .03),
      c,
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

// --- the shots --------------------------------------------------------------------

final FilmShot _lettersLaunch = _taleShot(
  light: _lettersVoid,
  seconds: 26,
  set: const [
    On('earth', -9.5, -15, y: 1.4),
    On('letters_farworld', 13, -30, y: 5.4, k: .7),
    On('satellite', -4.2, -11, y: 6.2, r: .5),
  ],
  title: 'The Letters Between Sleep',
  kicker: 'A love story among the stars',
  from: const Shot(-5.0, -5, .7, .1, 6.4, y: 2.4),
  to: const Shot(2.0, -6, -.3, .1, 16, y: 2.8),
  lines: const [
    FilmLine(6.8, '', 'A ship set out for a far planet.'),
    FilmLine(13, '', 'The trip would take two hundred years.'),
    FilmLine(19.2, '', 'Two people slept on board.'),
  ],
  act: (t, a, b, who) => _cut(
    bodies: [
      _lettersCraft(V3(-7 + 9.5 * _ease(0, 34, t) * 1.4, 2.1, -5), 0, t),
    ],
  ),
);

final FilmShot _lettersAsleep = _taleShot(
  light: _lettersBaySleep,
  seconds: 25,
  set: _lettersPods,
  from: const Shot(-2.5, -2.2, .4, .02, 3.3, y: 2.2),
  to: const Shot(.2, -1.8, -.4, .16, 9.8, y: 2),
  lines: const [
    FilmLine(1.5, '', '{a} slept in pod one. {b} slept in pod two.'),
    FilmLine(7.6, '', 'They had never met.'),
    FilmLine(13, '', 'The ship would wake them to check on things.'),
    FilmLine(19, '', 'One at a time. Never both.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(0)],
    actors: [_lettersSleeper(a, -2.6, t), _lettersSleeper(b, 2.6, t, seed: 2)],
    bodies: [
      _lettersGlass(-2.6),
      _lettersGlass(2.6),
      _lettersVoice(t, t > 13 && t < 18),
      _lettersRolls(const Offset(7.4, 1.8), -1.6, const [
        (9, 23, Offset(-6.4, 1.2), null),
      ], t),
    ],
  ),
);

final FilmShot _lettersKeeper = _taleShot(
  light: _lettersBaySleep,
  seconds: 25,
  set: _lettersPods,
  from: const Shot(-4.8, -.2, -.5, .1, 4.6, y: 1.1),
  to: const Shot(2.1, -1.6, .4, .06, 4.4, y: 1.7),
  lines: const [
    FilmLine(1.5, '', 'One small robot kept the ship in order.'),
    FilmLine(9, 'The ship', 'Pod one, good. Pod two, leave closed.'),
    FilmLine(17, '', 'The robot stayed by pod two a long while.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(0)],
    actors: [
      _lettersSleeper(a, -2.6, t),
      _lettersSleeper(b, 2.6, t, seed: 2, talk: t > 20.5),
    ],
    bodies: [
      _lettersGlass(-2.6),
      _lettersGlass(2.6),
      _lettersVoice(t, who == 'The ship'),
      // Pod one gets a look. Pod two gets a hand on the glass.
      _lettersRolls(
        const Offset(-6.4, .6),
        1.8,
        const [
          (1, 6, Offset(-3.4, -.6), 2.6),
          (10.5, 15.5, Offset(1.4, -.9), 1.9),
        ],
        t,
        lift: _ease(17, 18.4, t),
      ),
    ],
  ),
);

final FilmShot _lettersWake = _taleShot(
  light: _lettersBayLit,
  seconds: 27,
  set: _lettersPods,
  from: const Shot(.4, -1.6, -.55, .16, 9.6, y: 2),
  to: const Shot(-.1, -1.0, .2, .06, 5.0, y: 2.1),
  lines: const [
    FilmLine(1.5, '', 'Ten years passed.'),
    FilmLine(5.6, 'The ship', 'Wake up, {a}. One day of work, then sleep.'),
    FilmLine(14, 'a', 'Is anybody else up?'),
    FilmLine(19.6, 'The ship', 'Never two at the same time.'),
  ],
  shade: (t) => .55 * (1 - _ease(2, 5.6, t)),
  act: (t, a, b, who) {
    final stretch = _pulse(13.4, 15.6, t);
    return _cut(
      out: [_lettersSky(0)],
      actors: [
        t < 10
            ? _lettersSleeper(a, -2.6, t, open: _ease(5, 6, t))
            : _lettersGo(
                a,
                const Offset(-2.6, -2.35),
                0,
                const [(10, 13, Offset(-1.5, .1), .35)],
                t,
                talk: who == 'a',
                turn: .7 * _pulse(15.6, 19, t) + .5 * _ease(19.6, 20.6, t),
              ).copyWith(arms: .6 * stretch),
        _lettersSleeper(b, 2.6, t, seed: 2, talk: t > 21),
      ],
      bodies: [
        if (t < 9.6) _lettersGlass(-2.6, 3 * _ease(7, 9.5, t)),
        _lettersGlass(2.6),
        _lettersCold(-2.6, (t - 7) / 6),
        _lettersVoice(t, who == 'The ship'),
      ],
    );
  },
);

final FilmShot _lettersFound = _taleShot(
  light: _lettersGardenLit,
  seconds: 25,
  set: _lettersRoom('letters_plant1', note: true),
  from: const Shot(.4, -1.2, .7, .16, 9, y: 1.9),
  to: const Shot(-.9, -.5, -.2, .36, 3.9, y: 1.3),
  lines: const [
    FilmLine(1.5, '', 'The ship had a little garden, and a table.'),
    FilmLine(9, 'a', 'A plant. At least something here is awake.'),
    FilmLine(15.6, 'a', 'Wait. There is a note on the table.'),
    FilmLine(20.5, '', 'It was written by hand.'),
  ],
  act: (t, a, b, who) {
    final me = _lettersGo(
      a,
      const Offset(-7.4, .8),
      _pi / 2,
      const [
        (.8, 7.6, Offset(-2.6, 1.0), 2.0),
        (14.4, 16, Offset(-2.0, -.3), 1.3),
      ],
      t,
      talk: who == 'a',
      nod: .3 * _ease(17, 18.4, t),
      turn: t > 16 ? .25 : 0,
    );
    return _cut(
      out: [_lettersSky(0)],
      actors: [
        // Points at the plant, then down at the paper.
        me.copyWith(
          reach:
              me.reach + 1.2 * _pulse(8.6, 13.4, t) + .7 * _ease(17, 18.6, t),
          rightArm: 0,
        ),
      ],
    );
  },
);

final FilmShot _lettersFirstNote = _taleShot(
  light: _lettersGardenLit,
  seconds: 27,
  set: _lettersRoom('letters_plant1'),
  from: const Shot(-1.8, .4, .5, .04, 3.4, y: 2.0),
  to: const Shot(1.8, -.8, -.4, .12, 8, y: 2),
  lines: const [
    FilmLine(1.5, 'b', 'Hello. I\u2019m {b}. I hope you\u2019re doing okay.'),
    FilmLine(9, 'b', 'I watered the plant.'),
    FilmLine(14.5, 'a', 'So pod two does get up.'),
    FilmLine(20.5, 'a', 'Ten years ago, maybe. At this very table.'),
  ],
  act: (t, a, b, who) {
    final (me, paper) = _lettersHeld(
      _lettersGo(
        a,
        const Offset(-2.0, .7),
        .35,
        const [(9.4, 13, Offset(2.6, .8), .3)],
        t,
        talk: who == 'a',
        nod: t < 9 ? .1 : 0,
        turn: 1.1 * _pulse(13.4, 15.4, t) - .8 * _pulse(20.6, 26.4, t),
      ),
    );
    return _cut(out: [_lettersSky(0)], actors: [me], bodies: [paper]);
  },
);

final FilmShot _lettersInk = _taleShot(
  light: _lettersGardenLit,
  seconds: 27,
  set: _lettersRoom('letters_plant1', note: true),
  from: const Shot(3.4, -1.0, .5, .2, 7.2, y: 1.6),
  to: const Shot(3.3, -1.1, -.15, .05, 4.0, y: 1.4),
  lines: const [
    FilmLine(1.5, '', 'The little robot came to water the pot.'),
    FilmLine(9, 'a', 'Hello, little one. You have ink on your hand.'),
    FilmLine(15.6, '', 'The robot blinked, and went on working.'),
    FilmLine(21, 'a', 'Messy sort of robot.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(0)],
    actors: [
      _stands(
        a,
        1.95,
        -2.0,
        .7,
        t,
        talk: who == 'a',
        turn: .3 * _ease(17, 18, t),
        nod: .22 * _ease(7, 8, t),
      ),
    ],
    bodies: [
      _lettersRolls(
        const Offset(7.4, 1.2),
        -1.4,
        const [
          (.6, 7, Offset(3.6, -.4), -.35),
          (16.6, 18.4, Offset(4.75, -1.25), -2.23),
        ],
        t,
        lift: _ease(8.6, 9.8, t),
        water: t > 19.4,
      ),
    ],
  ),
);

final FilmShot _lettersReply = _taleShot(
  light: _lettersGardenLit,
  seconds: 26,
  set: _lettersRoom('letters_plant1', chess: 'letters_chess1', note: true),
  from: const Shot(0, -.6, .3, .8, 3.4, y: 1.0),
  to: const Shot(-.4, -1.2, -.45, .1, 7.6, y: 2),
  lines: const [
    FilmLine(1.5, 'a', 'Hello, {b}. I\u2019m {a}. Thank you for the plant.'),
    FilmLine(8, 'a', 'Do you play chess? I made the first move.'),
    FilmLine(14.6, 'a', 'Answer when you can. I am in no hurry.'),
    FilmLine(20.4, '', 'The next answer would be ten years away.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(0)],
    actors: [
      _atDesk(
        _lettersSeat(
          a,
          t,
          talk: who == 'a',
          nod: .26 * (1 - _ease(14, 15, t)),
          turn: -.5 * _ease(17, 19, t),
        ),
        t,
        busy: t < 13 ? 1 : 0,
      ),
    ],
    bodies: [
      // To the flowers now.
      _lettersRolls(
        const Offset(-7.4, 1.4),
        1.9,
        const [(7, 13, Offset(-4.9, -1.2), -2.8)],
        t,
        lift: _ease(13, 14, t),
        water: t > 14.4,
      ),
    ],
  ),
);

final FilmShot _lettersBackToSleep = _taleShot(
  light: _lettersBayLit,
  seconds: 23,
  set: _lettersPods,
  from: const Shot(.6, -1.4, -.45, .04, 5.6, y: 2.0),
  to: const Shot(-.8, -1.8, .4, .18, 10, y: 2),
  lines: const [
    FilmLine(1.5, '', 'At night {a} went back to pod one.'),
    FilmLine(8.4, 'a', 'Goodnight, pod two.'),
    FilmLine(15, '', 'The glass came down. The lights went low.'),
  ],
  shade: (t) => .5 * _ease(16, 22, t),
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(0)],
    actors: [
      t < 14.3
          ? _lettersGo(
              a,
              const Offset(-2.3, -.5),
              1.6,
              const [
                (.8, 5, Offset(.4, -.2), 2.3),
                (10.6, 13.8, Offset(-2.6, -2.35), 0),
              ],
              t,
              talk: who == 'a',
            )
          : _lettersSleeper(a, -2.6, t, open: 1 - _ease(17, 19, t)),
      _lettersSleeper(b, 2.6, t, seed: 2),
    ],
    bodies: [
      if (t > 14.4) _lettersGlass(-2.6, 3 * (1 - _ease(14.5, 17, t))),
      _lettersGlass(2.6),
      _lettersCold(-2.6, (t - 15) / 6),
    ],
  ),
);

final FilmShot _lettersDecade = _taleShot(
  light: _lettersVoid,
  seconds: 22,
  set: const [On('letters_farworld', 1, -36, y: 6, k: 1.25)],
  from: const Shot(.6, -2, -.75, .06, 9, y: 2.2),
  to: const Shot(.6, -8, .15, .02, 14, y: 3.6),
  lines: const [
    FilmLine(1.5, '', 'Ten years went by like one long night.'),
    FilmLine(8.4, '', 'Then ten more. Then ten more.'),
    FilmLine(15, '', 'And every time, an answer was waiting.'),
  ],
  act: (t, a, b, who) => _cut(
    bodies: [
      _lettersCraft(V3(0, 2.1, -1.5 - 13 * t / 22), _pi / 2, t),
      _lettersComet(16 - t * 1.6, 11 - t * .3, -26),
    ],
  ),
);

final FilmShot _lettersAnswer = _taleShot(
  light: _lettersHallLit,
  seconds: 25,
  set: _lettersHall,
  from: const Shot(-7.4, -.2, .65, .08, 5.2, y: 2.0),
  to: const Shot(4.6, -.8, -.35, .12, 7.4, y: 2),
  lines: const [
    FilmLine(1.5, 'b', 'Dear {a}. I moved my knight. Your turn.'),
    FilmLine(8, 'b', 'What does a sleeper say at breakfast?'),
    FilmLine(14, 'b', 'Nothing. Not for ten years.'),
    FilmLine(19.6, 'a', 'That is a terrible joke. Tell me another.'),
  ],
  act: (t, a, b, who) {
    final walk = _lettersGo(
      a,
      const Offset(-8.6, .4),
      _pi / 2,
      const [(.5, 17.6, Offset(5.2, .4), .2)],
      t,
      talk: who == 'a',
      nod: -.14 * _pulse(18, 21, t),
      turn: -.7 * _pulse(20, 24.6, t),
    );
    final (me, paper) = _lettersHeld(
      walk.copyWith(
        jump: walk.jump + .09 * _pulse(18, 18.8, t) + .09 * _pulse(19, 19.8, t),
      ),
    );
    return _cut(
      out: [_lettersSky(1)],
      actors: [me],
      bodies: [
        paper,
        // Always a little way behind.
        _lettersRolls(const Offset(-11.4, .2), _pi / 2, const [
          (1, 19.6, Offset(2.6, .2), 1.2),
        ], t),
      ],
    );
  },
);

final FilmShot _lettersChess = _taleShot(
  light: _lettersGardenLit,
  seconds: 25,
  set: _lettersRoom('letters_plant2', note: true),
  from: const Shot(.3, -.7, .55, .16, 3.4, y: 1.5),
  to: const Shot(.4, -1.0, -.35, .36, 8.6, y: 1.5),
  lines: const [
    FilmLine(1.5, 'a', 'Your knight is in my way.'),
    FilmLine(7.8, 'a', 'There. Think about that for ten years.'),
    FilmLine(14.5, '', 'This was a game that would take decades.'),
    FilmLine(20, '', 'Neither of them wanted it to end.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(1)],
    actors: [
      _atDesk(
        _lettersSeat(
          a,
          t,
          talk: who == 'a',
          nod: .26 * (1 - _pulse(8.4, 12.6, t)),
          turn: .8 * _ease(16.4, 17.8, t),
        ),
        t,
        busy: t > 4.6 && t < 7.6 ? 1 : 0,
      ),
    ],
    bodies: [
      _prop(
        On(t < 6.6 ? 'letters_chess2' : 'letters_chess3', .25, -.45, y: .92),
      ),
      // Rolls up, and has a long look at the board.
      _lettersRolls(const Offset(7.4, 1.6), -1.6, const [
        (10, 16, Offset(2.3, .3), -1.9),
      ], t),
    ],
  ),
);

final FilmShot _lettersDrawing = _taleShot(
  light: _lettersDeckLit,
  seconds: 26,
  set: _lettersDeck,
  from: const Shot(-1.6, .2, .6, .06, 4.2, y: 2.2),
  to: const Shot(.6, -2.4, -.3, .1, 10, y: 2.6),
  lines: const [
    FilmLine(1.5, '', 'Once there was a drawing on the table.'),
    FilmLine(7.8, 'b', 'This is where we are going.'),
    FilmLine(13.6, 'b', 'Nobody knows, so I gave it two moons.'),
    FilmLine(19.8, 'a', 'Then two moons it is.'),
  ],
  act: (t, a, b, who) {
    // Shown to the window for a moment, and to us again.
    final (me, sketch) = _lettersHeld(
      _lettersGo(
        a,
        const Offset(-1.7, .4),
        .35,
        const [
          (8.0, 11, Offset(.4, -1.2), _pi - .3),
          (18.2, 19.2, Offset(.0, -.5), .1),
        ],
        t,
        talk: who == 'a',
        nod: t < 7.6 ? .1 : -.12 * _pulse(11.4, 18, t),
      ),
      'letters_sketch',
    );
    return _cut(
      actors: [me],
      bodies: [sketch],
      out: [_lettersSky(1), _lettersOutThere(6.2, 2.4, 1.6)],
    );
  },
);

/// Somebody small: {b}, who was not on a ship yet.
Actor _lettersSmall(AvatarConfig b, double t) => _stands(
  b,
  -5.1,
  -1.2,
  1.9,
  t,
  nod: -.16 + .1 * math.sin(t * 2.6),
  jump: .1 * math.sin(t * 2.6).abs(),
  seed: 2,
).copyWith(size: _childSize);

final FilmShot _lettersMemory = _taleShot(
  light: _lettersHomeLit,
  seconds: 27,
  set: _lettersHomeSet,
  from: const Shot(-4.0, -2.0, .4, .08, 4.8, y: 1.9),
  to: const Shot(1.4, -1.2, -.3, .14, 10, y: 2.1),
  lines: const [
    FilmLine(1.5, 'b', 'When I was small, my mother sang to the kettle.'),
    FilmLine(8.6, 'b', 'She said water boils faster if it is happy.'),
    FilmLine(15.6, 'a', 'Nobody could make that up.'),
    FilmLine(20.8, 'a', 'My father said goodnight to the stairs.'),
  ],
  act: (t, a, b, who) {
    final (me, paper) = _lettersHeld(
      _stands(
        a,
        .1,
        .3,
        -.1,
        t,
        talk: who == 'a',
        turn: t < 19 ? -.35 : .7 * _ease(19.4, 20.6, t),
      ),
    );
    final father = _lettersGo(_passer(6), const Offset(8.0, 1.2), -1.7, const [
      (15.6, 19.6, Offset(3.6, -.7), 2.4),
    ], t);
    return _cut(
      actors: [
        me,
        _lettersSmall(b, t),
        _stands(
          _passer(5),
          -2.4,
          -1.4,
          -1.7,
          t,
          roll: .1 * math.sin(t * 2.6),
          nod: .06 * math.sin(t * 5.2),
          mouth: t < 16 ? .5 * math.sin(t * 5).abs() : 0,
          seed: 3,
        ),
        father.copyWith(
          reach: father.reach + 1.9 * _ease(20.2, 21, t),
          leftArm: t > 20 ? 0 : 1,
          roll: .06 * math.sin(t * 6) * _ease(20.2, 21, t),
        ),
      ],
      bodies: [
        paper,
        _prop(const On('letters_kettle', -3.6, -2.45, y: 1.46)),
        _lettersSteam(-3.3, 2.1, -2.45, t),
        _lettersSong(-3.6, 2.5, -2.2, t, 1 - _ease(16, 18, t)),
      ],
    );
  },
);

final FilmShot _lettersFear = _taleShot(
  light: _lettersDreamLit,
  seconds: 27,
  set: const [
    On('letters_lonedoor', 2.0, -3.0),
    On('craters', -4.6, -2.6),
    On('craters', 5.6, .8),
    On('rocks', -7.6, -5.0),
    On('rocks', 8.4, -6.0, k: 1.3),
  ],
  gloom: .3,
  from: const Shot(-1.0, -1.4, -.55, .3, 14, y: 1.6),
  to: const Shot(1.2, -1.6, .35, .04, 5.4, y: 1.9),
  lines: const [
    FilmLine(1.5, 'a', 'Can I tell you something I never say?'),
    FilmLine(7.6, 'a', 'I am afraid of landing, and being alone.'),
    FilmLine(14.6, 'b', 'Me too. I dream of a door with nobody there.'),
    FilmLine(21.2, '', '{a} read that one again and again.'),
  ],
  act: (t, a, b, who) {
    final (me, paper) = _lettersHeld(
      _lettersGo(
        a,
        const Offset(-5.6, 2.2),
        1.9,
        const [
          (1, 12, Offset(.4, -1.2), 2.4),
          (19.4, 20, Offset(.3, -.9), .35),
        ],
        t,
        talk: who == 'a',
        nod: .22 * _ease(20.6, 21.6, t),
      ),
    );
    final open = _ease(14.6, 18, t);
    final glow = <Poly>[];
    addBox(
      glow,
      const V3(1.4, .05, -3.12),
      V3(2.6, .05 + 2.9 * math.min(1, open * 4), -3.1),
      const Color(0xFFFFF2CC),
      finish: Finish.glow,
    );
    return _cut(
      actors: [me],
      bodies: [paper, _lettersLeaf(2.0, -3.0, open), if (open > 0) Body(glow)],
    );
  },
);

final FilmShot _lettersList = _taleShot(
  light: _lettersGardenLit,
  seconds: 27,
  set: _lettersRoom(
    'letters_plant3',
    chess: 'letters_chess3',
    picture: 'letters_list',
  ),
  from: const Shot(-4.0, -2.8, .5, -.02, 4.0, y: 3.2),
  to: const Shot(-.8, -1.4, -.35, .12, 9.4, y: 2.2),
  lines: const [
    FilmLine(1.5, '', 'On the wall grew a list of things to do there.'),
    FilmLine(8, 'b', 'One. Walk until our feet hurt.'),
    FilmLine(14, 'a', 'Two. Cook one very bad soup.'),
    FilmLine(20, 'b', 'Three. Finish this game, face to face.'),
  ],
  act: (t, a, b, who) {
    final me = _lettersGo(
      a,
      const Offset(-2.9, -1.6),
      -2.2,
      const [(19.2, 21.4, Offset(-1.8, .5), 1.4)],
      t,
      talk: who == 'a',
      turn: t < 19 ? .9 * _pulse(13.6, 18.4, t) : 0,
    );
    // Writing the next one, high on the paper.
    final up = t < 13 ? _pulse(1, 13, t) : _pulse(14.4, 18.6, t);
    return _cut(
      out: [_lettersSky(2)],
      actors: [
        me.copyWith(
          reach: me.reach + 1.7 * math.min(1, up * 2),
          leftArm: up > 0 ? 0 : 1,
        ),
      ],
      bodies: [
        _lettersWritten(
          1 + _ease(8.4, 10.6, t) + _ease(14.6, 16.8, t) + _ease(20.4, 22.6, t),
        ),
        _lettersRolls(
          const Offset(7.4, .8),
          -1.6,
          const [(3, 8, Offset(4.0, -.6), 2.9)],
          t,
          lift: _ease(8, 9, t),
          water: t > 9.4,
        ),
      ],
    );
  },
);

final FilmShot _lettersLove = _taleShot(
  light: _lettersDeckLit,
  seconds: 26,
  set: _lettersDeck,
  from: const Shot(1.4, -1.8, .5, .12, 9.6, y: 2.4),
  to: const Shot(.1, -.6, -.35, .03, 3.6, y: 2.2),
  lines: const [
    FilmLine(1.5, 'a', 'I think I love somebody I have never seen.'),
    FilmLine(8.4, '', 'The answer took ten years.'),
    FilmLine(14, 'b', 'Then that makes two of us.'),
    FilmLine(20, 'a', 'Oh. {b}.'),
  ],
  // One night of ten years goes by.
  shade: (t) => .6 * _pulse(8.2, 13.2, t),
  act: (t, a, b, who) {
    final me = _lettersGo(
      a,
      const Offset(-.6, -1.6),
      _pi + .3,
      const [(6.0, 7.4, Offset(0, -.5), .1)],
      t,
      talk: who == 'a',
      nod: t < 6 ? -.1 : .1 * (1 - _ease(20, 21, t)),
    );
    final (one, letter) = _lettersHeld(
      me,
      t < 10.7 ? 'letters_sheet' : 'letters_heart',
    );
    return _cut(
      actors: [one],
      bodies: [letter],
      out: [
        _lettersSky(t < 10.7 ? 2 : 3),
        if (t < 10.7) _lettersComet(-4 - t * 1.7, 5.4 - t * .3, -25, 1.6),
        t < 10.7
            ? _lettersOutThere(-13.0, 1.4, 1.9)
            : _lettersOutThere(.4, 4.4, 2.0),
      ],
      air: t > 15 ? _sparkle(t, 0, -.9, kind: 'heart') : const [],
    );
  },
);

final FilmShot _lettersGlassGoodnight = _taleShot(
  light: _lettersBayLit,
  seconds: 26,
  set: _lettersPods,
  from: const Shot(-.6, -1.0, -.45, .14, 9.4, y: 2),
  to: const Shot(2.5, -1.9, .3, .02, 3.6, y: 2.2),
  lines: const [
    FilmLine(1.5, '', 'Before sleeping, {a} stopped at pod two.'),
    FilmLine(8.4, 'a', 'Are you in there, {b}? Sleep well.'),
    FilmLine(16.5, '', 'And {a} turned away to go to bed.'),
  ],
  shade: (t) => .3 * _ease(20, 25, t),
  act: (t, a, b, who) {
    final me = _lettersGo(
      a,
      const Offset(-4.4, .6),
      1.6,
      const [
        (.6, 6.6, Offset(1.35, -.75), 2.3),
        (16, 20.4, Offset(-2.6, -.6), null),
      ],
      t,
      talk: who == 'a',
    );
    return _cut(
      out: [_lettersSky(2)],
      actors: [
        // One hand on the glass.
        me.copyWith(
          reach: me.reach + 1.4 * _pulse(8, 15.4, t),
          leftArm: t > 7 && t < 15.4 ? 0 : 1,
        ),
        _lettersSleeper(b, 2.6, t, seed: 2, talk: t > 18),
      ],
      bodies: [_lettersGlass(2.6), _lettersVoice(t, false)],
    );
  },
);

final FilmShot _lettersFault = _taleShot(
  light: _lettersEngineLit,
  seconds: 22,
  set: _lettersEngineSet,
  nerves: .5,
  from: const Shot(-.4, -1.8, -.5, .12, 10, y: 2.3),
  to: const Shot(2.4, -2.2, .35, .06, 5.2, y: 1.9),
  lines: const [
    FilmLine(1.5, '', 'One night, far from anywhere, something broke.'),
    FilmLine(8.4, 'The ship', 'Power line failing. Waking pod one.'),
    FilmLine(15.4, '', 'It was years too early.'),
  ],
  flash: (t) => .7 * (_bolted(t, 5) + _bolted(t, 13)),
  shade: (t) => .45 * _flicker(t, 2) * _ease(4, 5, t),
  act: (t, a, b, who) => _cut(
    bodies: [
      _lettersRolls(
        const Offset(-7.6, 1.4),
        1.6,
        const [(6, 10.4, Offset(2.0, -1.2), 2.6)],
        t,
        lift: _ease(10.8, 11.8, t),
      ),
      if (t > 5) _lettersSparks(3.0, 2.6, -2.9, t),
      if (t > 5) _smoke(t, 3.2, 3.1, -3.0, 0x3A3236),
    ],
  ),
);

final FilmShot _lettersEarly = _taleShot(
  light: _lettersBayAlarm,
  seconds: 24,
  set: _lettersPods,
  nerves: .35,
  from: const Shot(-2.6, -2.0, -.45, .03, 3.4, y: 2.2),
  to: const Shot(-.2, -1.4, .4, .14, 9, y: 2),
  shade: (t) => .5 * _flicker(t, 1),
  lines: const [
    FilmLine(1.5, 'The ship', 'Wake up, {a}. There is a fault.'),
    FilmLine(9, 'a', 'It has not been ten years!'),
    FilmLine(15, 'a', 'Is {b} all right? Show me pod two.'),
  ],
  act: (t, a, b, who) {
    final me = t < 7
        ? _lettersSleeper(a, -2.6, t, open: _ease(3, 3.6, t))
        : _lettersGo(
            a,
            const Offset(-2.6, -2.35),
            0,
            const [(7, 8.8, Offset(-2.4, -.3), .5)],
            t,
            talk: who == 'a',
            turn: .8 * _ease(14.4, 15.4, t),
          );
    return _cut(
      out: [_lettersSky(3)],
      actors: [
        me.copyWith(
          reach: me.reach + 1.3 * _ease(15.4, 16.4, t),
          rightArm: t > 15 ? 0 : 1,
        ),
        _lettersSleeper(b, 2.6, t, seed: 2),
      ],
      bodies: [
        if (t < 6.6) _lettersGlass(-2.6, 3 * _ease(4, 6.5, t)),
        _lettersGlass(2.6),
        _lettersCold(-2.6, (t - 4) / 5),
        _lettersVoice(t, who == 'The ship'),
        _lettersRolls(const Offset(7.4, 1.6), -1.7, const [
          (10, 14, Offset(4.4, .2), -1.8),
        ], t),
      ],
    );
  },
);

final FilmShot _lettersNeverOpened = _taleShot(
  light: _lettersBayAlarm,
  seconds: 27,
  set: _lettersPods,
  gloom: .3,
  from: const Shot(2.8, -2, -.5, -.1, 3.4, y: 3.0),
  to: const Shot(.9, -1.6, .25, .1, 7.4, y: 2.1),
  lines: const [
    FilmLine(1.5, '', 'The seal on pod two was old and unbroken.'),
    FilmLine(8, 'The ship', 'Pod two. Times opened: zero.'),
    FilmLine(14.6, 'a', 'Zero? {b} has never woken up?'),
    FilmLine(20.6, '', 'Not once. Not for a single day.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(3)],
    actors: [
      _lettersGo(
        a,
        const Offset(-2.4, -.3),
        .5,
        const [
          (1, 6, Offset(.5, -.5), 2.3),
          // Back from the number on the screen.
          (18.8, 19.8, Offset(.1, .3), .6),
        ],
        t,
        talk: who == 'a',
        turn: t < 18 ? .5 * _pulse(8, 14, t) : .7 * _ease(20.4, 21.4, t),
      ),
      _lettersSleeper(b, 2.6, t, seed: 2),
    ],
    bodies: [
      _lettersGlass(2.6),
      if (t < 8) _lettersVoice(t, false),
      if (t > 8)
        _painted(
          const ['O'],
          2.72,
          -3.12,
          dot: .2,
          color: const Color(0xFFFF5C5C),
        ),
    ],
  ),
);

final FilmShot _lettersWhose = _taleShot(
  light: _lettersGardenLit,
  seconds: 26,
  set: [
    ..._lettersRoom(
      'letters_plant3',
      chess: 'letters_chess3',
      stack: true,
      picture: 'letters_drawing',
    ),
    for (final (x, z, r) in const [
      (-3.2, 2.2, .4),
      (-1.7, 2.6, -.3),
      (-.3, 2.1, .2),
      (1.2, 2.6, -.5),
      (2.6, 2.1, .3),
      (-3.6, .6, .9),
      (3.6, .6, -.8),
      (-2.4, -1.6, .2),
    ])
      On('letters_note', x, z, r: r),
  ],
  gloom: .3,
  from: const Shot(0, .3, .3, 1.0, 7.6, y: .6),
  to: const Shot(-.1, .2, -.35, .08, 4.8, y: 2.0),
  lines: const [
    FilmLine(1.5, 'a', 'Then what are all these?'),
    FilmLine(7.6, '', 'The handwriting was real.'),
    FilmLine(13.6, '', 'The kettle, the song. Too true to invent.'),
    FilmLine(20, 'a', 'Somebody sat here and wrote to me.'),
  ],
  act: (t, a, b, who) {
    final (me, paper) = _lettersHeld(
      _lettersGo(
        a,
        const Offset(-2.2, .95),
        1.0,
        const [
          (5.6, 9.4, Offset(2.0, .95), 0),
          (12.4, 15.6, Offset(-.5, .95), -.2),
        ],
        t,
        talk: who == 'a',
        nod: t < 5 || t > 9.6 && t < 12 ? .2 : 0,
        turn: .5 * _pulse(16.4, 19.6, t),
      ),
    );
    return _cut(out: [_lettersSky(3)], actors: [me], bodies: [paper]);
  },
);

final FilmShot _lettersAsk = _taleShot(
  light: _lettersCoreLit,
  seconds: 27,
  set: _lettersCoreSet(),
  from: const Shot(.4, -1.6, -.4, .06, 10.6, y: 2.8),
  to: const Shot(-.4, -1.0, .4, .06, 5.2, y: 2.2),
  lines: const [
    FilmLine(2, 'a', 'Who has been writing to me?'),
    FilmLine(9.6, 'The ship', 'I have.'),
    FilmLine(15, 'a', 'You made {b} up?'),
    FilmLine(20.6, 'The ship', 'No. I made nothing up.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _lettersGo(
        a,
        const Offset(-6.4, 1.2),
        1.7,
        const [
          (.4, 4.6, Offset(-1.8, .2), 1.5),
          (10, 11, Offset(-2.1, .4), 1.4),
        ],
        t,
        talk: who == 'a',
        turn: -.3 * _ease(12, 13, t),
        nod: -.14 * _ease(4.6, 6, t),
      ),
    ],
    bodies: [
      _lettersVoice(t, who == 'The ship', x: 1.2, y: 2.7, z: -1.24, wide: .15),
    ],
  ),
);

final FilmShot _lettersSleepTalk = _taleShot(
  light: _lettersBaySleep,
  seconds: 28,
  set: _lettersPods,
  from: const Shot(2.5, -2.0, .5, .02, 3.4, y: 2.3),
  to: const Shot(.8, -1.4, -.4, .14, 9, y: 2),
  lines: const [
    FilmLine(1.5, 'The ship', 'You both talk in your sleep. For years.'),
    FilmLine(8.6, 'The ship', 'I heard {b}, and laid the words on the table.'),
    FilmLine(15.8, 'The ship', 'Your words I read to {b}, very softly.'),
    FilmLine(22.6, 'a', 'Beside pod two?'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(3)],
    actors: [
      _stands(a, -1.1, -.7, 1.1, t, talk: who == 'a', turn: -.3),
      _lettersSleeper(b, 2.6, t, seed: 2, talk: t > 2),
    ],
    bodies: [
      _lettersGlass(2.6),
      _lettersVoice(t, who == 'The ship'),
      _lettersWords(t, 1 - _ease(15, 17, t)),
      _lettersRolls(
        const Offset(7.4, 1.0),
        -1.6,
        const [(10, 15, Offset(1.3, -.5), 1.0)],
        t,
        paper: true,
      ),
    ],
  ),
);

final FilmShot _lettersHearing = _taleShot(
  light: _lettersBaySleep,
  seconds: 27,
  set: _lettersPods,
  from: const Shot(.4, -1.0, -.75, .1, 5.6, y: 2.1),
  to: const Shot(2.4, -2.0, .25, .02, 3.5, y: 2.2),
  lines: const [
    FilmLine(2.5, 'b', 'Mmm... did you water the plant?'),
    FilmLine(9.4, 'a', 'That is {b}. Those are {b}\u2019s words.'),
    FilmLine(15.6, 'b', '...two moons... your turn...'),
    FilmLine(21.4, 'The ship', 'The words are yours. Only the paper is mine.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(3)],
    actors: [
      _lettersGo(
        a,
        const Offset(-1.1, -.7),
        1.1,
        const [(4, 6.4, Offset(-.1, -.2), 1.5)],
        t,
        talk: who == 'a',
      ),
      _lettersSleeper(b, 2.6, t, seed: 2, talk: who == 'b'),
    ],
    bodies: [
      _lettersGlass(2.6),
      _lettersRobot(1.3, -.5, 1.0, t, paper: true),
      _lettersVoice(t, who == 'The ship'),
      if (who == 'b') _lettersWords(t, _pulse(2, 9, t) + _pulse(15, 21, t)),
    ],
  ),
);

final FilmShot _lettersHand = _taleShot(
  light: _lettersGardenNight,
  seconds: 26,
  set: _lettersRoom(
    'letters_plant3',
    chess: 'letters_chess3',
    note: true,
    chair: false,
    picture: 'letters_drawing',
  ),
  from: const Shot(-.6, -1.0, -.45, .2, 3.3, y: 1.3),
  to: const Shot(-.9, -1.0, .3, .1, 6.2, y: 1.9),
  lines: const [
    FilmLine(1.5, '', 'And who had held the pen all those years?'),
    FilmLine(8, 'The ship', 'A hand to write, to move pieces, to water.'),
    FilmLine(14.8, 'a', 'The ink. It was on your hand all along.'),
    FilmLine(20.8, 'a', 'Thank you, little one.'),
  ],
  act: (t, a, b, who) {
    final me = _lettersGo(
      a,
      const Offset(-7.2, .6),
      1.6,
      const [(8.6, 13.4, Offset(-2.3, -1.5), 1.5)],
      t,
      talk: who == 'a',
      turn: -.35 * _ease(14, 15, t),
      nod: .24 * _ease(14, 15, t),
    );
    return _cut(
      out: [_lettersSky(3)],
      actors: [
        // A hand for the hand with the ink on it.
        me.copyWith(reach: me.reach + .9 * _ease(20.4, 21.6, t), rightArm: 0),
      ],
      bodies: [
        // Writing, where somebody sat and wrote.
        _lettersRobot(
          -.45 + .1 * math.sin(t * 2.2) * (1 - _ease(12, 13, t)),
          -1.85,
          turnToward(0, -1.2, _ease(13.6, 15, t)),
          t,
          lift: 1 - .25 * _pulse(12, 14, t),
        ),
      ],
    );
  },
);

final FilmShot _lettersDamage = _taleShot(
  light: _lettersCoreLit,
  seconds: 27,
  set: _lettersCoreSet(holo: true),
  from: const Shot(-2.2, -1.2, -.45, .12, 4.4, y: 2.2),
  to: const Shot(-.8, -1.4, .35, .14, 9, y: 2.3),
  lines: const [
    FilmLine(1.5, 'The ship', 'Pod two was struck in the first week.'),
    FilmLine(7.8, 'The ship', 'Open it once, and it can never close again.'),
    FilmLine(14.8, 'a', 'So {b} had to stay asleep.'),
    FilmLine(20.6, 'The ship', 'So I let {b} sleep, and did the work.'),
  ],
  act: (t, a, b, who) {
    // The ship, small and made of light, and a stone that hits it.
    final k = (t % 3.6) / 3.6, stone = <Poly>[];
    if (t < 7.4 && k < .6) {
      final x = -.9 - 1.4 * k / .6, y = 3.3 - 1.1 * k / .6;
      addBox(
        stone,
        V3(x - .09, y - .09, -1.29),
        V3(x + .09, y + .09, -1.11),
        const Color(0xFFFF9F1C),
        finish: Finish.glow,
      );
    }
    return _cut(
      actors: [
        _stands(
          a,
          -4.2,
          -.4,
          1.7,
          t,
          talk: who == 'a',
          turn: -.35,
          nod: .16 * _ease(14, 16, t),
        ),
      ],
      bodies: [
        if (t < 7.4) ...[
          _prop(
            On('letters_ship', -2.2, -1.2, y: 2.1, r: .3 * math.sin(t), k: .22),
          ),
          Body(stone),
          if (k > .55) _lettersSparks(-2.3, 2.2, -1.1, t),
        ] else
          _prop(
            On(
              'letters_podlight',
              -2.2,
              -1.2,
              y: 1.3 + .05 * math.sin(t),
              r: .5 * math.sin(t * .5),
              k: .46,
            ),
          ),
        _lettersVoice(
          t,
          who == 'The ship',
          x: 1.2,
          y: 2.7,
          z: -1.24,
          wide: .15,
        ),
      ],
    );
  },
);

final FilmShot _lettersWhy = _taleShot(
  light: _lettersCoreLit,
  seconds: 27,
  set: _lettersCoreSet(),
  from: const Shot(1.0, -1.8, -.5, -.04, 7.4, y: 3.0),
  to: const Shot(-.7, -.4, .3, .04, 4.6, y: 2.2),
  lines: const [
    FilmLine(1.5, 'The ship', 'You were both afraid of arriving alone.'),
    FilmLine(8.4, 'The ship', 'Your words were all that joined you.'),
    FilmLine(14.6, 'The ship', 'So I kept every one of them.'),
    FilmLine(20.8, 'a', 'You kept us together.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _lettersGo(
        a,
        const Offset(-3.6, .6),
        1.7,
        const [(8, 10.4, Offset(-1.5, .4), 1.2)],
        t,
        talk: who == 'a',
        turn: -.6 * _ease(19.6, 21, t),
        nod: -.2 * _pulse(11, 19, t),
      ),
    ],
    bodies: [
      _lettersRing(t, _ease(3, 13, t)),
      _lettersVoice(t, who == 'The ship', x: 1.2, y: 2.7, z: -1.24, wide: .15),
    ],
  ),
);

final FilmShot _lettersLastLetter = _taleShot(
  light: _lettersBayLit,
  seconds: 28,
  set: _lettersPods,
  from: const Shot(.4, -.8, .55, .08, 5.2, y: 2.0),
  to: const Shot(0, -2, -.35, .16, 10.6, y: 2),
  lines: const [
    FilmLine(1.5, 'a', 'Then read {b} one more.'),
    FilmLine(7, 'a', 'You will not arrive alone. I will be there.'),
    FilmLine(15, '', 'And {a} went back to sleep, for the last time.'),
    FilmLine(22, 'b', '...good...'),
  ],
  shade: (t) => .4 * _ease(23, 27.5, t),
  act: (t, a, b, who) => _cut(
    out: [_lettersSky(3)],
    actors: [
      t < 22
          ? _lettersGo(
              a,
              const Offset(-.4, -.2),
              .5,
              const [
                (15, 18, Offset(-2.6, -.4), null),
                (18.6, 21.4, Offset(-2.6, -2.35), 0),
              ],
              t,
              talk: who == 'a',
              turn: .9 * _pulse(6.4, 13.6, t),
            )
          : _lettersSleeper(a, -2.6, t, open: 1 - _ease(24, 25, t)),
      _lettersSleeper(b, 2.6, t, seed: 2, talk: who == 'b'),
    ],
    bodies: [
      if (t > 22.2) _lettersGlass(-2.6, 3 * (1 - _ease(22.3, 24, t))),
      _lettersGlass(2.6),
      _lettersCold(-2.6, (t - 22.4) / 5),
      _lettersRobot(1.4, -.5, .9, t, paper: true),
      if (who == 'b') _lettersWords(t, _ease(22, 23, t)),
    ],
  ),
);

final FilmShot _lettersArrive = _taleShot(
  light: _lettersVoid,
  seconds: 23,
  set: const [
    On('letters_newworld', 2.4, -24, y: 1.2, k: 2.2),
    On('letters_bigmoon', -9.0, -24, y: 8.4),
    On('letters_smallmoon', 13.0, -22, y: 8.6),
  ],
  from: const Shot(-4.6, -1, .6, .08, 9, y: 2.4),
  to: const Shot(1.6, -8, -.12, .06, 15, y: 3.4),
  lines: const [
    FilmLine(1.5, '', 'Two hundred years after it left, it arrived.'),
    FilmLine(8.6, 'The ship', 'Landing. Waking pod one. Waking pod two.'),
    FilmLine(16, 'The ship', 'This time, both.'),
  ],
  act: (t, a, b, who) {
    final k = _ease(-6, 26, t) * 1.05 - .08;
    return _cut(
      bodies: [
        _lettersCraft(
          V3(-7.4 + 9.2 * k, 2.6 - .8 * k, 1.4 - 14.6 * k),
          1.0,
          t,
          1 - .3 * k,
        ),
      ],
    );
  },
);

final FilmShot _lettersBothWake = _taleShot(
  light: _lettersBayLit,
  seconds: 28,
  set: _lettersPods,
  from: const Shot(0, -2.0, -.5, .2, 10.4, y: 1.9),
  to: const Shot(0, .1, 0, .06, 4.4, y: 2.0),
  lines: const [
    FilmLine(2, '', '{a} woke first. Then {b}.'),
    FilmLine(10.5, '', 'Neither of them knew what to say.'),
    FilmLine(18, 'b', 'You still owe me a chess match.'),
    FilmLine(23.4, 'a', 'I have been thinking about my move.'),
  ],
  act: (t, a, b, who) => _cut(
    out: [_lettersMorning],
    actors: [
      t < 6
          ? _lettersSleeper(a, -2.6, t, open: _ease(3, 4, t))
          : _lettersGo(
              a,
              const Offset(-2.6, -2.35),
              0,
              const [(6.6, 9.5, Offset(-.9, .2), 1.05)],
              t,
              talk: who == 'a',
            ),
      t < 11
          ? _lettersSleeper(b, 2.6, t, open: _ease(8, 9, t), seed: 2)
          : _lettersGo(
              b,
              const Offset(2.6, -2.35),
              0,
              const [(11.6, 14.5, Offset(.9, .2), -1.05)],
              t,
              talk: who == 'b',
              seed: 2,
            ),
    ],
    bodies: [
      if (t < 5.8) _lettersGlass(-2.6, 3 * _ease(3.5, 5.6, t)),
      if (t < 10.8) _lettersGlass(2.6, 3 * _ease(8.5, 10.6, t)),
      _lettersCold(-2.6, (t - 3.6) / 5),
      _lettersCold(2.6, (t - 8.6) / 5),
      // Looks from the one to the other.
      _lettersRobot(
        0,
        -2.3,
        t < 8 ? -.7 : -.7 + 1.4 * _ease(9, 10, t) - .7 * _ease(15, 16, t),
        t,
        lift: _ease(16, 17, t) * (.85 + .15 * math.sin(t * 7)),
      ),
    ],
  ),
);

final FilmShot _lettersOutside = _taleShot(
  light: _lettersDawn,
  seconds: 26,
  set: _lettersOut,
  from: const Shot(-6.4, -4.0, .6, .1, 7.4, y: 2.1),
  to: const Shot(1.8, -1.6, -.2, -.02, 13, y: 3.8),
  lines: const [
    FilmLine(2, '', 'They opened the doors and stepped outside.'),
    FilmLine(10, '', 'The planet was beautiful.'),
    FilmLine(15.6, 'b', 'Look up. Two moons.'),
    FilmLine(20.8, 'a', 'You drew it right.'),
  ],
  act: (t, a, b, who) {
    final up = -.3 * _ease(15.4, 16.6, t);
    return _cut(
      actors: [
        _lettersGo(
          a,
          const Offset(-8.6, -4.6),
          .4,
          const [(1.6, 11, Offset(-.7, .9), 1.9)],
          t,
          talk: who == 'a',
          nod: up,
          turn: .0,
        ),
        _lettersGo(
          b,
          const Offset(-7.9, -5.7),
          .4,
          const [(1.6, 11, Offset(.0, -.2), 1.9)],
          t,
          talk: who == 'b',
          nod: up,
          seed: 2,
        ),
      ],
    );
  },
);

final FilmShot _lettersTree = _taleShot(
  light: _lettersDawn,
  seconds: 27,
  set: const [..._lettersOut, On('letters_oldpot', -2.4, -2.4)],
  from: const Shot(-6.0, -5.0, -.3, .0, 7, y: 3.8),
  to: const Shot(-.6, -2.6, .3, .06, 14, y: 3.5),
  lines: const [
    FilmLine(1.5, '', 'Out of the open doors came great branches.'),
    FilmLine(8, '', 'The little plant had grown into a tree.'),
    FilmLine(14.6, 'a', 'All that, from one small pot.'),
    FilmLine(20.6, 'b', 'You kept asking how it was.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _lettersGo(
        a,
        const Offset(1.6, 1.6),
        -2.0,
        const [
          (1, 6.6, Offset(-1.0, -1.7), -2.3),
          (13, 13.8, Offset(-1.1, -1.4), -.9),
        ],
        t,
        talk: who == 'a',
        nod: -.3 * _pulse(7.4, 12.6, t),
      ),
      _lettersGo(
        b,
        const Offset(.6, 2.6),
        -2.0,
        const [
          (1, 6.6, Offset(-2.4, -.6), -2.5),
          (13.4, 14.2, Offset(-2.3, -.4), 2.2),
        ],
        t,
        talk: who == 'b',
        nod: -.3 * _pulse(7.8, 13, t),
        seed: 2,
      ),
    ],
  ),
);

final FilmShot _lettersLive = _taleShot(
  light: _lettersDawn,
  seconds: 28,
  set: const [..._lettersOut, On('letters_chess3', -3.6, -1.1, k: .95)],
  from: const Shot(-3.6, -1.5, .55, .62, 4.4, y: .9),
  to: const Shot(-.9, -3.0, -.12, .05, 13.4, y: 3.9),
  lines: const [
    FilmLine(1.5, '', 'For the first time, they needed no letters.'),
    FilmLine(9, 'b', 'What do we write now?'),
    FilmLine(15, 'a', 'Nothing. Let\u2019s just live it.'),
    FilmLine(21.4, '', 'So they did.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -4.5,
        -2.6,
        .1,
        t,
        y: .16,
        sit: 1,
        talk: who == 'a',
        reach: 1.1 * _pulse(1.4, 6, t),
        left: 0,
        nod: .3 * (1 - _ease(7, 9, t)),
        turn: .6 * _ease(9, 10, t),
      ),
      _stands(
        b,
        -2.7,
        -2.6,
        -.1,
        t,
        y: .16,
        sit: 1,
        talk: who == 'b',
        nod: .3 * (1 - _ease(6, 8, t)),
        turn: -.6 * _ease(7.4, 8.6, t),
        seed: 2,
      ),
    ],
    bodies: [
      // Another small pot, for next time.
      _prop(const On('letters_plant1', 2.2, -2.6)),
      _lettersRolls(
        const Offset(7.6, 1.2),
        -1.8,
        const [(4, 11, Offset(2.0, -1.2), 3.1)],
        t,
        lift: _ease(11.4, 12.4, t),
        water: t > 12.8,
      ),
    ],
    air: t > 21 ? _sparkle(t, -3.6, -2.8, kind: 'heart') : const [],
  ),
);

// --- the film ---------------------------------------------------------------------

final _lettersFilm = Film(
  'letters',
  'The Letters Between Sleep',
  'Sci-fi',
  'Two sleepers on a two hundred year voyage, never awake together, and '
      'the notes that wait on the table. A love story with a mystery in it.',
  const Color(0xFF3F6FA8),
  [
    _lettersLaunch,
    _lettersAsleep,
    _lettersKeeper,
    _lettersWake,
    _lettersFound,
    _lettersFirstNote,
    _lettersInk,
    _lettersReply,
    _lettersBackToSleep,
    _lettersDecade,
    _lettersAnswer,
    _lettersChess,
    _lettersDrawing,
    _lettersMemory,
    _lettersFear,
    _lettersList,
    _lettersLove,
    _lettersGlassGoodnight,
    _lettersFault,
    _lettersEarly,
    _lettersNeverOpened,
    _lettersWhose,
    _lettersAsk,
    _lettersSleepTalk,
    _lettersHearing,
    _lettersHand,
    _lettersDamage,
    _lettersWhy,
    _lettersLastLetter,
    _lettersArrive,
    _lettersBothWake,
    _lettersOutside,
    _lettersTree,
    _lettersLive,
    _credits('The Letters Between Sleep', const [
      'The robot: with ink on its hand',
      'The plant: now a tree',
    ]),
  ],
  parts: [
    (_lettersLaunch, 'Two Hundred Years'),
    (_lettersWake, 'The First Waking'),
    (_lettersFound, 'A Note on the Table'),
    (_lettersInk, 'Ink'),
    (_lettersBackToSleep, 'Ten Years Later'),
    (_lettersChess, 'Moves and Drawings'),
    (_lettersList, 'Things to Do There'),
    (_lettersFault, 'Too Early'),
    (_lettersAsk, 'Who Is Writing'),
    (_lettersSleepTalk, 'Talking in Sleep'),
    (_lettersDamage, 'Pod Two'),
    (_lettersArrive, 'Arrival'),
    (_lettersTree, 'Under the Tree'),
  ],
);

final double _lettersPoster = _lettersFilm.startOf(_lettersLive) + 18;

// --- the faces --------------------------------------------------------------------

const _lettersFaces = <String>[
  'calm calm calm',
  'asleep asleep asleep asleep',
  'asleep asleep asleep',
  'asleep tired/asleep think/asleep think/asleep',
  'calm glad/asleep think/asleep think/asleep',
  'think glad hope/asleep think/asleep',
  'calm glad think doubt',
  'glad hope soft think',
  'tired soft/asleep soft/asleep',
  'calm calm calm',
  'glad glad laugh laugh',
  'think sly glad happy',
  'glad moved glad happy',
  'soft laugh moved soft',
  'worry sad moved moved',
  'glad happy laugh love',
  'shy hope love moved',
  'soft love/asleep soft/asleep',
  'calm calm calm',
  'shock/asleep shock/asleep worry/asleep',
  'worry/asleep shock/asleep shock/asleep sad/asleep',
  'doubt think think worry',
  'doubt/asleep shock/asleep doubt/asleep think/asleep',
  'think/asleep think/asleep soft/asleep shock/asleep',
  'shock/asleep moved/asleep moved/dream soft/asleep',
  'think think moved love',
  'think/asleep worry/asleep sad/asleep think/asleep',
  'sad/asleep soft/asleep moved/asleep moved/asleep',
  'soft/asleep love/asleep soft/asleep soft/asleep',
  'calm calm calm',
  'asleep shock shy/glad laugh/happy',
  'glad/glad bliss glad/happy moved/glad',
  'moved moved moved/laugh soft/love',
  'soft/soft love/soft love/love bliss',
  'happy',
];

// --- the things -------------------------------------------------------------------

/// A round thing of three crossed blocks, radius [r], its middle at [y].
List<Box> _lettersBall(double x, double y, double z, double r, int c) => [
  _b(x, z, r * 1.6, r * 1.6, y - r * .8, r * 1.6, c),
  _b(x, z, r * 2, r * 1.1, y - r * .55, r * 1.1, c),
  _b(x, z, r * 1.1, r * 2, y - r * .55, r * 1.1, c),
  _b(x, z, r * 1.1, r * 1.1, y - r, r * 2, c),
];

/// A round planet painted flat at ([x], [y]), [r] wide each way, or a moon of
/// one [colour].
List<Box> _lettersDisc(double x, double y, double z, double r, [int? colour]) =>
    [
      for (final (i, w) in const [.5, .8, .95, 1.0, .95, .8, .5].indexed)
        _b(
          x,
          z,
          w * r * 2,
          .02,
          y + (i - 3.5) * r * 2 / 7,
          r * 2 / 7,
          colour ?? 0xE08A5A,
        ),
      if (colour == null) ...[
        _b(x - r * .35, z + .012, r * .5, .01, y + r * .15, r * .4, 0x4FA36B),
        _b(x - r * .1, z + .012, r * .35, .01, y - r * .05, r * .25, 0x4FA36B),
        _b(x + r * .35, z + .012, r * .4, .01, y - r * .5, r * .3, 0x4FA36B),
      ],
    ];

/// Lands and a white cap for a world 2.6 big.
List<Box> _lettersLands() => [
  for (final (x, y, w, h) in const [
    (-.8, .5, 1.1, .8),
    (-.2, .2, .8, .6),
    (.7, -1.2, .9, .7),
    (.5, -.7, .5, .6),
    (.6, 1.3, .6, .4),
  ])
    _b(x, 2.62, w, .04, y, h, 0x4FA36B),
  _b(0, 2.62, 1.4, .06, 2.0, .4, 0xF4F6FF),
];

/// A pod, open to the front, with [marks] lights over it.
List<Box> _lettersCapsule(int marks) => [
  _b(0, -.55, 1.9, .16, 0, 3.4, 0x31465C),
  _b(0, -.46, 1.4, .04, .3, 2.7, 0x4A6A88),
  for (final x in [-.92, .92]) _b(x, 0, .18, 1.2, 0, 3.4, 0xC9D6E2),
  _b(0, 0, 2.1, 1.3, 3.4, .5, 0xC9D6E2),
  _b(0, 0, 2.1, 1.3, 0, .05, 0x8CA0B4),
  for (var i = 0; i < marks; i++)
    _b((i - (marks - 1) / 2) * .42, .66, .26, .06, 3.52, .26, 0x7CF3FF, true),
];

/// A board of squares with its pieces where they have got to.
List<Box> _lettersBoard(List<(int, int, bool, bool)> pieces) => [
  _b(0, 0, 1.24, 1.04, 0, .05, 0x5A3E2B),
  for (var i = 0; i < 4; i++)
    for (var j = 0; j < 4; j++)
      _b(
        (i - 1.5) * .28,
        (j - 1.5) * .23,
        .28,
        .23,
        .05,
        .02,
        (i + j).isEven ? 0xF2E6CC : 0x8A5A3A,
      ),
  for (final (i, j, white, tall) in pieces) ...[
    _b(
      (i - 1.5) * .28,
      (j - 1.5) * .23,
      .15,
      .13,
      .07,
      tall ? .3 : .17,
      white ? 0xFFFFFF : 0xB0303A,
    ),
    _b(
      (i - 1.5) * .28,
      (j - 1.5) * .23,
      .09,
      .09,
      tall ? .37 : .24,
      .09,
      white ? 0xF2C14E : 0x6A1A22,
    ),
  ],
];

/// A sheet with lines of writing on its front.
List<Box> _lettersPage() => [
  _b(0, 0, .74, .02, 0, .58, 0xFFF9EC),
  for (var i = 0; i < 4; i++)
    _b(
      i == 3 ? -.12 : 0,
      .02,
      i == 3 ? .32 : .58,
      .01,
      .45 - i * .11,
      .045,
      0x2438C8,
    ),
];

/// A pot with soil in it.
List<Box> _lettersPot() => [
  _b(0, 0, 1.0, 1.0, 0, .6, 0xC2673A),
  _b(0, 0, 1.14, 1.14, .6, .14, 0xA8542C),
  _b(0, 0, .9, .9, .72, .04, 0x4A3326),
];

final _lettersProps = <String, List<Box>>{
  'letters_chess1': _lettersBoard(const [
    (0, 0, false, true),
    (1, 0, false, false),
    (2, 0, false, false),
    (1, 3, true, false),
    (2, 2, true, false),
    (3, 3, true, true),
  ]),
  'letters_chess2': _lettersBoard(const [
    (0, 0, false, true),
    (1, 0, false, false),
    (3, 1, false, false),
    (1, 3, true, false),
    (2, 2, true, false),
    (3, 3, true, true),
  ]),
  'letters_chess3': _lettersBoard(const [
    (0, 1, false, true),
    (3, 1, false, false),
    (2, 2, true, false),
    (0, 3, true, false),
    (3, 2, true, true),
  ]),
  'letters_podwall': [
    _b(0, 0, 24, .3, 0, 6, 0x56708A),
    _b(0, .2, 24, .1, 0, 1.0, 0x3A4E64),
    for (var i = 0; i < 9; i++)
      _b(-10 + i * 2.5, .17, .08, .04, 1.0, 4.4, 0x6C8AA6),
    // Cables from the pods up into the ship.
    for (final x in [-2.6, 2.6])
      for (final (dx, c) in const [
        (-.4, 0x2E3E52),
        (0.0, 0x7CA0C0),
        (.4, 0x2E3E52),
      ])
        _b(x + dx, .34, .2, .2, 3.8, 2.2, c),
    _b(0, .3, 24, .2, 5.0, .2, 0x7CA0C0),
  ],
  'letters_gardenwall': [
    _b(0, 0, 24, .3, 0, 6, 0x6E9484),
    _b(0, .2, 24, .1, 0, 1.0, 0x4E6E60),
    // Lamps for what grows, and vines that found the pipe.
    for (final x in [-4.4, 4.4]) _b(x, .3, 2.6, .2, 5.3, .14, 0xF7C6FF, true),
    _b(0, .26, 24, .14, 5.6, .14, 0x9AC0A8),
    for (var i = 0; i < 12; i++)
      _b(
        (i < 6 ? -8.0 : 3.0) + (i % 6) * .95,
        .3,
        .22,
        .1,
        5.6 - .5 - .9 * _rnd(i, 4.7),
        .5 + .9 * _rnd(i, 4.7),
        i.isEven ? 0x4FA870 : 0x3E8E5A,
      ),
  ],
  'letters_hallwall': [
    _b(0, 0, 36, .3, 0, 5.4, 0x8A7CA0),
    _b(0, .2, 36, .1, 0, 1.0, 0x5C5074),
    _b(0, .24, 36, .06, 1.0, .1, 0xFFC857, true),
    _b(0, .2, 36, .1, 4.7, .16, 0x5C5074),
    for (var i = 0; i < 7; i++) ...[
      _b(-18 + i * 6, .2, .5, .3, 0, 5.4, 0x6E6088),
      _b(-18 + i * 6, .37, .14, .04, 1.4, 2.6, 0xFFE9C0, true),
    ],
  ],
  'letters_deckwall': [
    _b(0, 0, 24, .3, 0, 6, 0x3A4470),
    _b(0, .2, 24, .1, 0, .6, 0x2A3254),
    for (final x in [-7.95, -2.65, 2.65, 7.95])
      _b(x, .2, .3, .3, 0, 6, 0x59659C),
    _b(0, .24, 24, .1, 5.4, .08, 0x7CF3FF, true),
  ],
  'letters_corewall': [
    _b(0, 0, 24, .3, 0, 7, 0x2C4660),
    _b(0, .2, 24, .1, 0, .8, 0x203448),
    for (var i = 0; i < 12; i++) ...[
      _b(-9.9 + i * 1.8, .18, .9, .06, 1.2, 5.0, 0x365672),
      for (var j = 0; j < 6; j++)
        _b(
          -10.2 + i * 1.8 + .3 * ((i + j) % 3),
          .23,
          .16,
          .03,
          1.6 + j * .74,
          .1,
          const [0x5CE8C0, 0x7CF3FF, 0xFFC857][(i * 2 + j) % 3],
          true,
        ),
    ],
  ],
  'letters_enginewall': [
    _b(0, 0, 24, .3, 0, 6.4, 0x6A4A42),
    _b(0, .2, 24, .1, 0, 1.0, 0x4A322E),
    for (var i = 0; i < 9; i++)
      _b(-10 + i * 2.5, .18, .3, .1, 1.0, 5.4, 0x7E5A50),
    for (var i = 0; i < 24; i++)
      _b(-11.5 + i, .26, 1.0, .02, .8, .2, i.isEven ? 0xF2C14E : 0x2B2D33),
  ],
  'letters_homewall': [
    _b(0, 0, 24, .3, 0, 5.4, 0xE8C08A),
    _b(0, .2, 24, .1, 0, 1.0, 0xF7E2BE),
    _b(0, .22, 24, .1, 1.0, .1, 0xC98F5E),
  ],
  // A bright rim on the frame of a round window.
  'letters_rimwindow': [
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .62, .09, .08, .04, 1.96, .68, 0xAEBCCB),
      _b(s * .52, .09, .14, .04, 1.86, .1, 0xAEBCCB),
      _b(s * .52, .09, .14, .04, 2.64, .1, 0xAEBCCB),
      _b(s * .74, .08, .05, .03, 2.1, .4, 0x7CF3FF, true),
    ],
    _b(0, .09, .96, .04, 1.8, .1, 0xAEBCCB),
    _b(0, .09, .96, .04, 2.7, .1, 0xAEBCCB),
  ],
  // Doors along the hall.
  'letters_door': [
    _b(0, 0, 1.9, .16, 0, 3.4, 0x5C5074),
    _b(0, .08, 1.5, .06, .06, 3.1, 0xC9BEDC),
    _b(0, .12, .05, .02, .06, 3.1, 0x5C5074),
    _b(0, .1, 1.5, .04, 2.2, .16, 0xFFC857),
    _b(.95, .1, .16, .06, 1.4, .3, 0x5CE8C0, true),
  ],
  'letters_sign': [
    _b(0, 0, 2.2, .1, 2.4, 1.0, 0x2A2438),
    _b(-.6, .06, .4, .03, 2.7, .4, 0x5CBF7A, true),
    _b(-.6, .06, .1, .03, 2.5, .3, 0x5CBF7A, true),
    _b(.2, .06, .8, .03, 2.86, .1, 0xFFE9C0, true),
    _b(.35, .06, 1.1, .03, 2.62, .1, 0xFFE9C0, true),
  ],
  // A seat for a pilot who is not there.
  'letters_pilot': [
    _b(0, 0, .5, .5, 0, .5, 0x2A3254),
    _b(0, 0, 1.3, 1.2, .5, .24, 0xC9D6E2),
    _b(0, .04, 1.0, 1.0, .74, .1, 0xE07A5F),
    _b(0, -.52, 1.3, .24, .6, 1.8, 0xC9D6E2),
    _b(0, -.4, 1.0, .1, .84, 1.4, 0xE07A5F),
    for (final x in [-.62, .62]) _b(x, .1, .16, .8, .74, .4, 0x8CA0B4),
  ],
  // What thinks for the ship: a column of light in rings.
  'letters_core': [
    _b(0, 0, 2.4, 2.0, 0, .4, 0x203448),
    _b(0, 0, 2.0, 1.7, .4, .3, 0x365672),
    _b(0, 0, 1.2, 1.2, .7, 5.0, 0x5CD8F0, true),
    for (var i = 0; i < 5; i++) _b(0, 0, 1.8, 1.7, .9 + i * 1.1, .16, 0xC9D6E2),
    // The face it has: a dark glass.
    _b(0, .82, 2.5, .1, 2.0, 1.4, 0xC9D6E2),
    _b(0, .88, 2.3, .06, 2.1, 1.2, 0x0C1A2C),
  ],
  // All the paper, in rows.
  'letters_shelf': [
    _b(0, -.3, 3.4, .1, 0, 4.2, 0x203448),
    for (final x in [-1.7, 0.0, 1.7]) _b(x, 0, .12, .7, 0, 4.2, 0x59789A),
    for (var i = 0; i < 5; i++) ...[
      _b(0, 0, 3.4, .7, i * 1.0, .12, 0x59789A),
      if (i < 4)
        for (var j = 0; j < 12; j++)
          _b(
            -1.5 + j * .27 + (j > 5 ? .06 : 0),
            .06,
            .17,
            .44,
            i * 1.0 + .12,
            .5 + .26 * _rnd(i * 12 + j, 3.7),
            const [0xFFF9EC, 0xF2E6CC, 0xFFFFFF, 0xC9D8F4][(i + j * 3) % 4],
          ),
    ],
  ],
  'letters_holo': [
    _b(0, 0, 1.3, 1.1, 0, .9, 0x2C4660),
    _b(0, 0, 1.5, 1.3, .9, .12, 0xC9D6E2),
    _b(0, 0, 1.1, .9, 1.02, .04, 0x7CF3FF, true),
  ],
  // Pod two, made of light, with the hole in its side.
  'letters_podlight': [
    for (final x in [-.92, .92]) _b(x, 0, .14, 1.0, 0, 3.4, 0x7CF3FF, true),
    for (final y in [0.0, 3.4]) _b(0, 0, 2.0, 1.1, y, .16, 0x7CF3FF, true),
    _b(0, 0, .7, .4, .4, 1.4, 0xBFF4FF, true),
    _b(0, 0, .6, .5, 1.9, .6, 0xBFF4FF, true),
    _b(.92, .3, .3, .6, 1.2, .9, 0xFF4C40, true),
  ],
  // The heart of the engines.
  'letters_reactor': [
    _b(0, 0, 3.0, 1.9, 0, .5, 0x3A2A28),
    _b(0, 0, 2.2, 1.6, .5, 3.4, 0x8A5A48),
    _b(0, .82, 1.5, .08, 1.0, 2.2, 0x2A1D1A),
    _b(0, .87, 1.1, .06, 1.2, 1.8, 0xFF9A3C, true),
    for (var i = 0; i < 4; i++)
      _b(0, .92, 1.5, .06, 1.1 + i * .6, .1, 0x3A2A28),
    _b(0, 0, 2.6, 1.8, 3.9, .3, 0x3A2A28),
    _b(0, 0, .8, .8, 4.2, 2.6, 0x6A4238),
    for (final x in [-1.4, 1.4]) _b(x, .3, .34, .34, .5, 3.6, 0xB9743C),
  ],
  // The line that broke: its door hangs open and a wire hangs out.
  'letters_panel': [
    _b(0, 0, 2.0, .3, 1.1, 2.4, 0x8B929C),
    _b(0, .14, 1.7, .06, 1.25, 2.1, 0x1B1E25),
    for (var i = 0; i < 4; i++)
      _b(
        -.6 + i * .4,
        .18,
        .1,
        .06,
        1.4,
        1.8,
        const [0xE5484D, 0x3F8FD8, 0xF2C14E, 0x5CBF7A][i],
      ),
    _b(1.15, .5, .08, 1.0, 1.2, 2.2, 0xAEBCCB),
    _b(.1, .4, .1, .1, .9, 1.3, 0xE5484D),
    _b(0, .24, .5, .06, 3.0, .2, 0xFF3B30, true),
  ],
  // Up to bed.
  'letters_steps': [
    for (var i = 0; i < 7; i++) ...[
      _b(-1.8 + i * .62, 0, .64, 1.5, 0, .42 * (i + 1), 0xF2DDB4),
      _b(-1.8 + i * .62, 0, .7, 1.56, .42 * (i + 1) - .07, .08, 0x9A6A43),
      _b(-1.8 + i * .62, .7, .1, .1, .42 * (i + 1), 1.2, 0xFFFFFF),
    ],
  ],
  'letters_kettle': [
    _b(0, 0, .56, .5, 0, .42, 0xE5484D),
    _b(0, 0, .4, .36, .42, .1, 0xC03A3E),
    _b(0, 0, .1, .1, .52, .1, 0x2B2D33),
    _b(.36, 0, .22, .12, .22, .12, 0xE5484D),
    _b(-.34, 0, .08, .1, .12, .5, 0x2B2D33),
  ],
  // Cups and pans over the stove.
  'letters_shelfware': [
    _b(0, .1, 2.6, .5, 3.7, .1, 0x9A6A43),
    for (final (x, c) in const [
      (-1.0, 0x3F8FD8),
      (-.6, 0xFFFFFF),
      (-.2, 0xF2A03D),
      (.3, 0x5CBF7A),
      (.8, 0xE5484D),
    ])
      _b(x, .1, .28, .28, 3.8, .34, c),
  ],
  'letters_lonedoor': [
    for (final x in [-.74, .74]) _b(x, 0, .28, .4, 0, 3.0, 0xF2E6CC),
    _b(0, 0, 1.76, .4, 3.0, .3, 0xF2E6CC),
    _b(0, .3, 1.8, 1.0, 0, .05, 0xC9B79C),
  ],
  // What grows here: tall, soft and full of light.
  'letters_shine': [
    for (final (x, z, h, c) in const [
      (-.7, .1, 1.5, 0x7CF3FF),
      (0.0, -.3, 2.4, 0xC48BFF),
      (.7, .2, 1.1, 0xFF9AD0),
      (.2, .6, .7, 0x7CF3FF),
    ]) ...[
      _b(x, z, .14, .14, 0, h, 0x3E7A8A),
      _b(x, z, .74, .74, h, .2, c, true),
      _b(x, z, .46, .46, h + .2, .16, c, true),
    ],
  ],
  // The pot was too small a long time ago.
  'letters_oldpot': [
    _b(-.3, 0, .5, .8, 0, .6, 0xC2673A),
    _b(.5, .3, .4, .3, 0, .24, 0xA8542C),
    _b(.2, -.4, .3, .4, 0, .16, 0xC2673A),
    _b(-.3, .1, .6, .9, .56, .1, 0xA8542C),
  ],
  // The list of things to do.
  'letters_list': [
    _b(0, 0, 2.6, .06, 2.7, 2.0, 0x5A3E2B),
    _b(0, .04, 2.4, .04, 2.8, 1.8, 0xFFF9EC),
    _b(0, .07, 1.2, .02, 4.42, .1, 0xE5484D),
  ],
  'letters_greattree': [
    _b(0, 0, 1.1, 1.1, 0, 4.6, 0x6B4A33),
    _b(0, .1, 1.7, 1.4, 0, .3, 0x5E4030),
    for (final (x, z) in [(-.9, .5), (.9, .4), (.2, .9)])
      _b(x, z, .5, .5, 0, .2, 0x5E4030),
    // A great limb back to the doors it came out of.
    _b(-1.8, -.8, 3.0, .5, 3.0, .4, 0x6B4A33),
    _b(-4.0, -1.6, 1.8, .46, 2.7, .4, 0x6B4A33),
    _b(-5.4, -2.0, 1.4, .4, 2.3, .4, 0x6B4A33),
    _b(1.4, 0, 2.2, .4, 3.8, .34, 0x6B4A33),
    ..._lettersBall(0, 6.2, -.2, 2.0, 0x4FA870),
    ..._lettersBall(-2.4, 5.0, -.5, 1.3, 0x5CBF7A),
    ..._lettersBall(2.4, 5.0, -.1, 1.3, 0x6ED79D),
    ..._lettersBall(-4.4, 4.1, -1.4, .9, 0x4FA870),
    ..._lettersBall(-5.8, 3.4, -2.0, .7, 0x5CBF7A),
    ..._lettersBall(1.2, 7.4, -.4, 1.1, 0x6ED79D),
    for (final (x, y, z) in [
      (-1.6, 4.0, .9),
      (.9, 4.3, 1.2),
      (2.6, 3.8, .9),
      (-.6, 4.6, 1.5),
      (-3.2, 4.2, .5),
      (1.8, 5.2, 1.2),
    ])
      _b(x, z, .22, .22, y, .22, 0xFFB6D5, true),
  ],
  // The ship in flight, nose to the right.
  'letters_ship': [
    _b(0, 0, 6.4, 1.9, -.8, 1.6, 0xC9D6E2),
    _b(3.6, 0, .9, 1.5, -.6, 1.2, 0xAEBCCB),
    _b(4.3, 0, .6, .9, -.35, .7, 0x8CA0B4),
    _b(3.4, 0, .7, 1.1, .6, .3, 0x7CF3FF, true),
    _b(-.6, 0, 3.2, 1.4, .8, .7, 0xAEBCCB),
    // The garden, under its glass.
    _b(-.4, 0, 1.8, 1.0, 1.5, .5, 0x7FE0A8, true),
    _b(-.4, 0, 1.0, .8, 2.0, .2, 0xC9D6E2),
    for (final s in [-1.0, 1.0]) ...[
      _b(-1.8, s * 1.7, 2.4, 1.6, -.3, .3, 0x56708A),
      _b(-1.6, s * 2.5, 3.2, .7, -.5, .7, 0xAEBCCB),
      _b(-3.35, s * 2.5, .4, .5, -.4, .5, 0x7CF3FF, true),
      _b(.1, s * 2.5, .3, .5, -.4, .5, 0xE07A5F),
    ],
    for (final z in [-.5, .5]) ...[
      _b(-3.55, z, .7, .8, -.5, .9, 0x56708A),
      _b(-4.0, z, .3, .6, -.4, .7, 0x7CF3FF, true),
      _b(-4.5, z, .8, .34, -.22, .34, 0xBFF4FF, true),
    ],
    _b(0, .97, 6.4, .04, -.5, .14, 0xE07A5F),
    for (var i = 0; i < 7; i++)
      _b(-2.1 + i * .75, .98, .32, .05, .1, .32, 0xFFD890, true),
  ],
  // Where they are going, and its two moons.
  'letters_farworld': [
    ..._lettersBall(0, 0, 0, 2.6, 0xE08A5A),
    ..._lettersLands(),
    ..._lettersBall(-4.4, 2.6, 1.0, 1.1, 0xF4EEDC),
    ..._lettersBall(4.2, 1.6, 1.4, .72, 0xC9B8F0),
  ],
  'letters_newworld': [
    ..._lettersBall(0, 0, 0, 2.6, 0xE08A5A),
    ..._lettersLands(),
  ],
  'letters_bigmoon': [
    ..._lettersBall(0, 0, 0, 3.0, 0xF4EEDC),
    for (final (x, y, w) in const [(-.9, .5, .9), (.6, -.9, .7), (.4, 1.2, .5)])
      _b(x, 3.02, w, .04, y, w * .8, 0xD6CEB8),
  ],
  'letters_smallmoon': [
    ..._lettersBall(0, 0, 0, 1.9, 0xC9B8F0),
    for (final (x, y, w) in const [(-.5, .3, .6), (.4, -.6, .5)])
      _b(x, 1.92, w, .04, y, w * .8, 0xA894DA),
  ],
  'letters_pod': _lettersCapsule(1),
  // Struck once: a patch of plates and a red light that never goes out.
  'letters_pod2': [
    ..._lettersCapsule(2),
    _b(.55, .67, .6, .05, 3.42, .18, 0x7A8290),
    _b(.92, .63, .16, .05, 1.1, .6, 0x7A8290),
    for (final y in [1.16, 1.6]) _b(.92, .67, .07, .03, y, .07, 0x2E313C),
    _b(.92, .67, .12, .04, 2.6, .12, 0xFF3B30, true),
  ],
  'letters_glass': [
    for (final x in [-.7, .7]) _b(x, 0, .06, .04, .1, 3.2, 0xBFE8F5),
    _b(0, 0, 1.46, .04, 3.24, .1, 0xBFE8F5),
    _b(-.55, 0, .08, .03, .7, .8, 0xE6F8FF),
  ],
  'letters_screen': [
    _b(0, 0, 1.8, .14, 1.5, 1.7, 0xC9D6E2),
    _b(0, .08, 1.6, .04, 1.65, 1.4, 0x10202E),
    _b(0, .11, 1.2, .01, 1.8, .06, 0x3F8FD8, true),
    _b(0, .11, .8, .01, 1.95, .06, 0x3F8FD8, true),
    _b(.55, .11, .12, .01, 2.85, .12, 0x5CE8C0, true),
  ],
  'letters_table': [
    _b(0, 0, 2.6, 1.6, .78, .14, 0xB98A5E),
    for (final x in [-1.15, 1.15])
      for (final z in [-.65, .65]) _b(x, z, .14, .14, 0, .78, 0x7A4F2E),
  ],
  'letters_note': [
    _b(0, 0, .6, .46, 0, .015, 0xFFF9EC),
    for (var i = 0; i < 4; i++)
      _b(0, -.14 + i * .09, .44, .025, .016, .004, 0x2438C8),
  ],
  'letters_stack': [
    for (final (i, x, z) in [
      (0, -.3, 0.0),
      (1, .2, -.2),
      (2, -.1, .25),
      (3, .3, .2),
      (4, -.4, -.3),
    ]) ...[
      _b(x, z, .56, .42, i * .012, .012, i.isEven ? 0xFFF9EC : 0xF2E6CC),
      _b(x, z - .06, .4, .025, i * .012 + .013, .004, 0x2438C8),
      _b(x, z + .06, .4, .025, i * .012 + .013, .004, 0x2438C8),
    ],
  ],
  'letters_sheet': _lettersPage(),
  'letters_sketch': [
    _b(0, 0, .84, .02, 0, .66, 0x1B2458),
    ..._lettersDisc(-.14, .42, .02, .2),
    ..._lettersDisc(.2, .53, .02, .09, 0xF4EEDC),
    ..._lettersDisc(.31, .34, .02, .06, 0xC9B8F0),
  ],
  'letters_heart': [
    ..._lettersPage(),
    _b(.17, .03, .08, .01, .14, .08, 0xE5484D),
    for (final x in [.12, .22]) _b(x, .03, .1, .01, .2, .08, 0xE5484D),
  ],
  // The planet as {b} drew it, framed, with its two moons.
  'letters_drawing': [
    _b(0, 0, 2.6, .06, 2.7, 1.8, 0x5A3E2B),
    _b(0, .04, 2.4, .04, 2.8, 1.6, 0x1B2458),
    ..._lettersDisc(-.35, 3.45, .08, .56),
    ..._lettersDisc(.55, 3.98, .08, .22, 0xF4EEDC),
    ..._lettersDisc(.88, 3.4, .08, .14, 0xC9B8F0),
  ],
  'letters_bed': [
    _b(0, 0, 2.4, 1.2, 0, .6, 0x7A5A3C),
    _b(0, 0, 2.2, 1.0, .6, .04, 0x4A3326),
    for (var i = 0; i < 6; i++) ...[
      _b(-.9 + i * .36, i.isEven ? -.2 : .2, .1, .1, .6, .5, 0x3E8E5A),
      _b(
        -.9 + i * .36,
        i.isEven ? -.2 : .2,
        .36,
        .36,
        1.0,
        .3,
        i % 3 == 0 ? 0xFF8FC8 : 0x5CBF7A,
      ),
    ],
  ],
  'letters_plant1': [
    ..._lettersPot(),
    _b(0, 0, .12, .12, .74, .5, 0x3E8E5A),
    _b(-.22, 0, .4, .22, 1.05, .12, 0x6ED79D),
    _b(.22, 0, .4, .22, 1.2, .12, 0x5CBF7A),
  ],
  'letters_plant2': [
    ..._lettersPot(),
    _b(0, 0, .16, .16, .74, 1.0, 0x3E8E5A),
    ..._lettersBall(0, 2.0, 0, .55, 0x5CBF7A),
    _b(-.5, 0, .5, .3, 1.3, .14, 0x6ED79D),
    _b(.5, 0, .5, .3, 1.5, .14, 0x6ED79D),
  ],
  'letters_plant3': [
    ..._lettersPot(),
    _b(0, 0, .28, .28, .74, 2.0, 0x6B4A33),
    ..._lettersBall(0, 3.3, 0, .95, 0x4FA870),
    ..._lettersBall(-.6, 2.5, .2, .45, 0x5CBF7A),
    ..._lettersBall(.65, 2.8, .1, .45, 0x6ED79D),
  ],
  // The ship set down, its doors wide open.
  'letters_hull': [
    _b(0, 0, 8.4, 2.6, 0, 4.4, 0xC9D6E2),
    _b(0, 0, 7.2, 2.4, 4.4, .7, 0xAEBCCB),
    _b(0, 0, 5.0, 2.0, 5.1, .6, 0x8CA0B4),
    _b(0, 1.34, 3.0, .08, 0, 3.6, 0x14261E),
    for (final x in [-1.75, 1.75]) _b(x, 1.45, .5, .2, 0, 3.7, 0x56708A),
    _b(0, 1.45, 4.0, .2, 3.6, .3, 0x56708A),
    for (final x in [-3.2, 3.2]) _b(x, 1.34, .8, .08, 2.4, .8, 0xFFD890, true),
    for (final x in [-3.6, 3.6]) _b(x, .9, 1.0, 1.6, 0, .5, 0x56708A),
  ],
  // What stands along the sides of the ship.
  'letters_tank': [
    _b(0, 0, 1.0, 1.0, 0, .3, 0x3A4E64),
    _b(0, 0, .8, .8, .3, 2.2, 0x5CB6D9),
    _b(0, 0, 1.0, 1.0, 2.5, .3, 0x3A4E64),
  ],
  'letters_locker': [
    _b(0, 0, 1.4, .8, 0, 2.6, 0xAEBCCB),
    _b(0, .42, .06, .04, .2, 2.2, 0x56708A),
    for (final x in [-.2, .2]) _b(x, .43, .08, .04, 1.3, .3, 0x2E313C),
  ],
};

// --- the places -------------------------------------------------------------------

final _lettersSpacePlace = _Place('lettersSpace', moves: (t, s) => _drift(t));

final _lettersBayPlace = _Place(
  'lettersBay',
  walls: const _Walls(
    8.6,
    -3.6,
    6,
    0x4A6076,
    0x34465A,
    0x2E3E52,
    0x7CA0C0,
    stripe: 0x52697F,
    stripes: 1.8,
  ),
  things: const [
    On('letters_tank', -8.0, -1.0),
    On('letters_tank', 8.0, -1.0),
    On('letters_locker', -8.1, 1.6, r: 1.57),
    On('letters_locker', 8.1, 1.6, r: -1.57),
    On('striplight', -2.6, -.4, y: .3),
    On('striplight', 2.6, -.4, y: .3),
    On('crate', 6.0, -2.6),
    On('crate', -6.2, -2.6),
  ],
  patches: [
    for (var i = -4; i < 5; i++) (i * 1.8, -3.6, i * 1.8 + .06, 8.0, 0x8CA6BE),
    for (var i = 0; i < 6; i++)
      (-8.6, -1.0 + i * 1.8, 8.6, -.94 + i * 1.8, 0x50627A),
    (-3.8, -2.9, -1.4, -1.6, 0x3A4E64),
    (1.4, -2.9, 3.8, -1.6, 0x3A4E64),
    (-3.6, -1.6, -1.6, -1.48, 0x7CF3FF),
    (1.6, -1.6, 3.6, -1.48, 0x7CF3FF),
    // A way of light from the pods to the door.
    (-1.0, -.1, -.9, 9, 0xFFC857),
    (.9, -.1, 1.0, 9, 0xFFC857),
  ],
);

final _lettersGardenPlace = _Place(
  'lettersGarden',
  walls: const _Walls(
    8.6,
    -3.6,
    6,
    0x5E8474,
    0x46665A,
    0x3A5A4C,
    0x9AC0A8,
    stripe: 0x668C7C,
    stripes: 1.6,
  ),
  things: const [
    On('letters_bed', -7.8, .4, r: 1.57),
    On('letters_bed', 7.8, .4, r: -1.57),
    On('letters_bed', 6.6, -2.8),
    On('letters_tank', 8.0, -2.0),
    On('hangplants', -7.4, -3.3, y: 1.6),
    On('hangplants', 6.4, -3.3, y: 1.6),
    On('letters_locker', -8.1, 2.6, r: 1.57),
    On('pendant', 0, -.6, y: 1.4),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0x8A7258, 0x7F6850, 0x5E4E3C),
    ..._carpet(0, -.6, 2.6, 1.8, 0x4E8A6A, 0xD9C79C),
    (2.6, -3.4, 8.6, -1.2, 0x4A3326),
    (-8.6, -3.6, -3.6, -2.0, 0x4A3326),
    for (var i = 0; i < 12; i++)
      (
        2.8 + 5.4 * _rnd(i, 3.1),
        -3.2 + 1.7 * _rnd(i, 5.3),
        3.0 + 5.4 * _rnd(i, 3.1),
        -3.0 + 1.7 * _rnd(i, 5.3),
        0x5CBF7A,
      ),
  ],
  moves: (t, s) => s.dark ? _fireflies(t, n: 10, wide: 6) : const [],
);

final _lettersHallPlace = _Place(
  'lettersHall',
  walls: const _Walls(
    15,
    -3,
    5.4,
    0x7C6E94,
    0x5C5074,
    0x4A4060,
    0xC9BEDC,
    stripe: 0x86789E,
    stripes: 2,
  ),
  things: const [
    On('striplight', -10, .2),
    On('striplight', -4, .2),
    On('striplight', 2, .2),
    On('striplight', 8, .2),
    On('crate', -10.8, -2.0),
    On('crate', 10.8, -2.0),
    On('letters_bed', 0, -2.2),
    On('barrel', 7.9, -2.2),
  ],
  patches: [
    for (var i = 0; i < 16; i++)
      (-15.0 + i * 2, -3, -14.94 + i * 2, 9, 0x5C5074),
    (-15, -1.2, 15, -1.1, 0xFFC857),
    (-15, 1.9, 15, 2.0, 0xFFC857),
  ],
);

final _lettersDeckPlace = _Place(
  'lettersDeck',
  walls: const _Walls(
    8.6,
    -3.6,
    6,
    0x3A4470,
    0x2A3254,
    0x20284A,
    0x59659C,
    stripe: 0x414C7C,
    stripes: 1.8,
  ),
  things: const [
    On('letters_locker', -8.1, 1.8, r: 1.57),
    On('letters_locker', 8.1, 1.8, r: -1.57),
    On('lightstrip', -8.4, -2.8),
    On('lightstrip', 8.4, -2.8),
  ],
  patches: [
    for (var i = 0; i < 8; i++)
      (-8.6, -3.6 + i * 1.6, 8.6, -3.54 + i * 1.6, 0x5C6AA8),
    ..._carpet(0, .2, 2.6, 1.7, 0x3A4A8C, 0x7CF3FF),
  ],
);

final _lettersCorePlace = _Place(
  'lettersCore',
  walls: const _Walls(
    9,
    -3.6,
    7,
    0x2C4660,
    0x203448,
    0x1A2A3C,
    0x59789A,
    stripe: 0x34506C,
    stripes: 1.8,
  ),
  things: const [
    On('letters_shelf', -8.6, .8, r: 1.57),
    On('letters_shelf', 8.6, .8, r: -1.57),
  ],
  patches: [
    for (var i = 1; i < 5; i++) ...[
      (1.2 - i * 1.4, -3.0, 1.26 - i * 1.4, -2.2 + i * 1.1, 0x7CF3FF),
      (1.14 + i * 1.4, -3.0, 1.2 + i * 1.4, -2.2 + i * 1.1, 0x7CF3FF),
      (1.2 - i * 1.4, -2.26 + i * 1.1, 1.2 + i * 1.4, -2.2 + i * 1.1, 0x7CF3FF),
    ],
  ],
);

final _lettersEnginePlace = _Place(
  'lettersEngine',
  walls: const _Walls(
    8.6,
    -3.6,
    6.4,
    0x5E423A,
    0x4A322E,
    0x3A2826,
    0x8A5A48,
    stripe: 0x664A42,
    stripes: 1.6,
  ),
  things: const [
    On('boiler', -7.4, -1.2),
    On('barrel', 7.6, -.4),
    On('barrel', 7.8, .8),
    On('partsbox', 5.0, -.8, r: .3),
    On('factorylamp', -4.4, .2, y: .4),
    On('factorylamp', 4.4, .2, y: .4),
  ],
  patches: [
    ..._tiles(8.6, -3.6, 1.4, 0x5E4A46, 0x54423E),
    (-2.8, -3.2, .8, -.9, 0x3A2A28),
    (-2.8, -.9, .8, -.76, 0xF2C14E),
  ],
);

final _lettersHomePlace = _Place(
  'lettersHome',
  walls: const _Walls(
    8.6,
    -3.6,
    5.4,
    0xE8C08A,
    0xF7E2BE,
    0xF6E4C4,
    0xC98F5E,
    stripe: 0xEFCB98,
  ),
  things: const [
    On('floorplant', 1.2, -2.9),
    On('coats', -8.2, .2, r: 1.57),
    On('fridge', -6.4, -2.8),
    On('stool', -6.4, .2),
    On('clock', 1.4, -3.4),
    On('cornerlamp', 2.2, -2.9),
    On('pendant', -2.4, -.4, y: .8),
  ],
  patches: [
    ..._boards(8.6, -3.6, 0xC08E60, 0xB68458, 0x9A6A43),
    ..._carpet(.6, .4, 2.2, 1.3, 0xC9604E, 0xFFF1DE),
  ],
);

/// Nothing, as far as anybody can see.
final _lettersDreamPlace = _Place(
  'lettersDream',
  patches: [
    for (var i = 0; i < 26; i++)
      (
        -22.0 + 44 * _rnd(i, 3.7),
        -20.0 + i * 1.0,
        -20.4 + 44 * _rnd(i, 3.7),
        -19.7 + i * 1.0,
        i.isEven ? 0x767C92 : 0x9AA0B2,
      ),
  ],
  far: (s) => _hills(s, 0x5E6580, at: 32, high: 1.6),
);

final _lettersPlanetPlace = _Place(
  'lettersPlanet',
  patches: [
    (-5.6, -6.0, -.6, -1.8, 0x6FAE88),
    // The way from the doors.
    (-11.0, -5.6, -7.6, -3.4, 0xC9B79C),
    (-8.4, -4.4, -5.2, -1.6, 0xC9B79C),
    (-6.2, -2.4, -2.2, .4, 0xC9B79C),
    (-3.2, -.6, 1.4, 2.0, 0xC9B79C),
    // Water, with the light of the moons on it.
    (3.4, -9.0, 14.0, -5.2, 0x4DA8C8),
    (4.4, -5.2, 12.0, -4.4, 0x4DA8C8),
    for (var i = 0; i < 6; i++)
      (5.4 + i * .3, -8.6 + i * .64, 8.6 - i * .3, -8.4 + i * .64, 0xE8DCF4),
    for (var i = 0; i < 26; i++)
      (
        -12.0 + 24 * _rnd(i, 3.1),
        -8.0 + 12 * _rnd(i, 5.7),
        -11.8 + 24 * _rnd(i, 3.1),
        -7.8 + 12 * _rnd(i, 5.7),
        const [0xFFB6D5, 0xC9B8F0, 0xFFF3A0][i % 3],
      ),
  ],
  things: const [
    On('letters_shine', -12.4, -2.4),
    On('letters_shine', 9.0, -1.2, r: 1.1),
    On('crystals', 3.4, -1.6),
    On('crystals', -9.4, -1.2, k: 1.2),
    On('crystals', 12.4, -3.6, k: 1.6),
    On('wildflowers', 1.4, -3.4, k: 1.5),
    On('wildflowers', -7.4, .8, k: 1.4),
    On('tufts', 4.2, .8),
    On('tufts', -5.0, 1.8),
    On('reeds', 4.4, -5.6, k: 1.2),
  ],
  far: (s) {
    final out = <Poly>[];
    void moon(double x, double y, double z, double r, int c, int spot) {
      for (final box in _lettersBall(x, y, z, r, c)) {
        addBox(
          out,
          V3(box.x0, box.y0, box.z0),
          V3(box.x1, box.y1, box.z1),
          box.color,
          finish: Finish.flat,
        );
      }
      for (final (dx, dy, w) in const [
        (-.4, .2, .4),
        (.3, -.4, .3),
        (.1, .5, .2),
      ]) {
        addBox(
          out,
          V3(x + dx * r, y + dy * r, z + r),
          V3(x + (dx + w) * r, y + (dy + w * .8) * r, z + r + .05),
          Color(0xFF000000 | spot),
          finish: Finish.flat,
        );
      }
    }

    moon(6.0, 13.0, -34, 4.4, 0xF4EEDC, 0xD6CEB8);
    moon(16.5, 15.5, -36, 2.5, 0xC9B8F0, 0xA894DA);
    out.addAll(_hills(s, 0x5A7A9A, at: 34, high: 3));
    out.addAll(
      _wood(s, const [0x4FA870, 0x6FBF9A, 0x8A7AD8], at: 18, haze: .25),
    );
    return out;
  },
  moves: (t, s) => [..._clouds(t, c: 0xF7C9C0, n: 4), ..._fireflies(t, n: 12)],
);

_Place? _lettersPlace(FilmShot s) {
  bool has(String id) => s.set.any((o) => o.id == id);
  if (has('letters_greattree')) return _lettersPlanetPlace;
  if (has('letters_podwall')) return _lettersBayPlace;
  if (has('letters_gardenwall')) return _lettersGardenPlace;
  if (has('letters_hallwall')) return _lettersHallPlace;
  if (has('letters_deckwall')) return _lettersDeckPlace;
  if (has('letters_corewall')) return _lettersCorePlace;
  if (has('letters_enginewall')) return _lettersEnginePlace;
  if (has('letters_homewall')) return _lettersHomePlace;
  if (has('letters_lonedoor')) return _lettersDreamPlace;
  if (has('letters_farworld') || has('letters_newworld')) {
    return _lettersSpacePlace;
  }
  return null;
}
