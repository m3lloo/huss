part of 'films.dart';

// --- Jump Then Fall, the first movie ---------------------------------------------------
//
// A love story told by `a` to `b`, like a letter: the storyteller says "I" and
// "you". Every scene is a few lines of a poem; how long it lasts follows from
// how long they take to read.

typedef _MoonPlay = Moment Function(
  double t,

  /// How far into the scene, 0 to 1.
  double k,
  AvatarConfig a,
  AvatarConfig b,
  String who,
);

typedef _Sky = ({
  int top,
  int low,
  int ground,
  int ground2,
  bool dark,
  double stars,
});

const _Sky _pinkDay = (
  top: 0xFF9FC6,
  low: 0xFFF1F5,
  ground: 0xF6D3DD,
  ground2: 0xF2C8D5,
  dark: false,
  stars: 0,
);
const _Sky _pinkDusk = (
  top: 0xC4568F,
  low: 0xFFC7A6,
  ground: 0xECB6C2,
  ground2: 0xE6ABBA,
  dark: false,
  stars: 0,
);
const _Sky _pinkNight = (
  top: 0x24123C,
  low: 0xA14C86,
  ground: 0xD09ABB,
  ground2: 0xC78FB2,
  dark: true,
  stars: .5,
);
const _Sky _pinkRoom = (
  top: 0xE7A9C0,
  low: 0xFBE3EA,
  ground: 0xE9C3C6,
  ground2: 0xE3B9BE,
  dark: false,
  stars: 0,
);
const _Sky _lateRoom = (
  top: 0x2C1838,
  low: 0x6B3C66,
  ground: 0xD3A5B8,
  ground2: 0xCB9BB0,
  dark: true,
  stars: 0,
);
const _Sky _filmDark = (
  top: 0x1A0E1E,
  low: 0x3A1E38,
  ground: 0x5A2440,
  ground2: 0x542039,
  dark: true,
  stars: 0,
);

/// How the light of a film plays over whoever watches it.
double _screenLight(double t) =>
    .05 +
    .035 * math.sin(t * 2.3) * math.sin(t * 1.1) +
    .02 * math.sin(t * 5.1).abs();

const _Sky _greyNight = (
  top: 0x1C1A30,
  low: 0x5A4A6C,
  ground: 0x9A8AA4,
  ground2: 0x92829D,
  dark: true,
  stars: 0,
);

/// Lines one after another, each with time to be read and then to be felt.
/// `a: ` and `b: ` in front say who speaks.
List<FilmLine> _verses(List<String> said, double from) {
  final out = <FilmLine>[];
  var at = from;
  for (final s in said) {
    final who = s.startsWith('a: ')
        ? 'a'
        : s.startsWith('b: ')
        ? 'b'
        : '';
    final text = who.isEmpty ? s : s.substring(3);
    out.add(FilmLine(at, who, text));
    at += 2.8 + text.length * .078;
  }
  return out;
}

FilmShot _verse(
  List<String> said, {
  required _MoonPlay act,
  required Shot from,
  required Shot to,
  _Sky sky = _pinkDay,
  List<On> set = const [],
  String chapter = '',
  String title = '',
  double? begin,
  double rest = 1.6,
  List<(int, String, String)> chat = const [],
  bool photo = false,
  double pink = .8,
  double petals = 0,
  double? stars,
  double gloom = 0,
  double nerves = 0,
  bool rain = false,
  bool cut = false,
  double soft = 1.2,
  double Function(double t)? flash,
  _Road? road,
  bool later = false,
}) {
  final lines = _verses(said, begin ?? (title.isEmpty ? 1.4 : 5.6));
  final last = lines.last;
  final seconds = last.at + 2.8 + last.text.length * .078 + rest;
  return FilmShot(
    seconds: (seconds * 10).ceil() / 10,
    top: sky.top,
    low: sky.low,
    ground: sky.ground,
    ground2: sky.ground2,
    dark: sky.dark,
    stars: stars ?? sky.stars,
    set: set,
    from: from,
    to: to,
    lines: lines,
    kicker: chapter,
    title: title,
    chat: [
      for (final (i, who, text) in chat) FilmLine(lines[i].at + .8, who, text),
    ],
    photo: photo,
    pink: pink,
    petals: petals,
    gloom: gloom,
    nerves: nerves,
    rain: rain,
    cut: cut,
    soft: soft,
    flash: flash,
    road: road,
    later: later,
    play: (t, a, b) => act(
      t,
      (t / seconds).clamp(0.0, 1.0),
      a,
      b,
      _lineAt(lines, t)?.who ?? '',
    ),
  );
}

// --- the props -----------------------------------------------------------------------------

final _moonProps = <String, List<Box>>{
  'school': [
    _b(0, 0, 22, 3, 0, 6.2, 0xFBD9E2),
    _b(0, .1, 22.6, 3.2, 6.2, .4, 0xE58AAE),
    _b(0, 1.2, 5, 1.4, 0, 7.4, 0xFFEDEF),
    _b(0, 1.3, 5.4, 1.6, 7.4, .4, 0xE58AAE),
    _b(0, 1.94, 2.2, .06, 0, 2.9, 0x9C5C74),
    _b(0, 1.98, .08, .06, 0, 2.9, 0xFFEDEF),
    _b(0, 1.94, 1.1, .06, 5.0, 1.1, 0xFFFFFF),
    _b(0, 1.99, .07, .04, 5.5, .42, 0x6B3A4E),
    _b(.14, 1.99, .3, .04, 5.5, .07, 0x6B3A4E),
    for (final x in [-9.2, -7.0, -4.8, 4.8, 7.0, 9.2])
      for (final y in [1.1, 3.9]) ...[
        _b(x, 1.5, 1.5, .08, y, 1.5, 0xFFFFFF),
        _b(x, 1.56, 1.26, .06, y + .12, 1.26, 0xA9D3EA),
        _b(x, 1.6, .08, .06, y + .12, 1.26, 0xFFFFFF),
      ],
  ],
  // The hall: windows, and a long row of lockers.
  'hallwall': [
    _b(0, 0, 30, .3, 0, 5.4, 0xFCE3EA),
    _b(0, .2, 30, .1, 4.6, .2, 0xF2A9C1),
    for (var i = 0; i < 18; i++) ...[
      _b(-9.6 + i * .78, .34, .72, .4, .1, 2.2, i.isEven ? 0xF7A8C4 : 0xF9BCD1),
      _b(-9.36 + i * .78, .56, .07, .05, 1.2, .2, 0xFFF4F7),
    ],
  ],
  'rosewall': [
    _b(0, 0, 26, .3, 0, 6, 0xF9CBD9),
    _b(0, .2, 26, .1, 0, 1.0, 0xFFEAF0),
  ],
  'blackboard': [
    _b(0, 0, 5.8, .12, 1.3, 2.7, 0xD9A06E),
    _b(0, .08, 5.5, .06, 1.43, 2.44, 0x3F6F63),
    _b(0, .16, 5.2, .2, 1.24, .08, 0xD9A06E),
    for (final (x, y, w) in [
      (-1.6, 3.3, 1.7),
      (-1.3, 2.95, 2.3),
      (-1.7, 2.6, 1.5),
      (-1.4, 2.25, 2.1),
    ])
      _b(x, .12, w, .02, y, .07, 0xF4F7F2),
    for (final (x, y, w) in [
      (1.35, 2.95, .34),
      (1.85, 2.95, .34),
      (1.6, 2.7, .96),
      (1.6, 2.5, .6),
      (1.6, 2.32, .28),
    ])
      _b(x, .12, w, .02, y, .22, 0xFFB3CF),
  ],
  // Wide enough for two next to each other, with all four legs under it.
  'lowtable': [
    _b(0, 0, 3.7, 1.6, .77, .12, 0x8A4B2E),
    _b(0, 0, 3.4, 1.3, .68, .09, 0x6E3B24),
    for (final x in [-1.7, 1.7])
      for (final z in [-.66, .66]) _b(x, z, .18, .18, 0, .77, 0x6E3B24),
  ],
  'hillbench': [
    for (final y in [.62]) _b(0, 0, 2.4, .7, y, .12, 0xB9785A),
    for (final y in [.95, 1.22]) _b(0, .36, 2.4, .08, y, .18, 0xB9785A),
    for (final x in [-1.0, 1.0]) ...[
      _b(x, 0, .12, .6, 0, .62, 0x5A3A4E),
      _b(x, .4, .12, .08, 0, 1.4, 0x5A3A4E),
    ],
  ],
  'schooldesk': [
    _b(0, 0, 1.3, .8, .9, .1, 0xF0C79B),
    for (final x in [-.56, .56])
      for (final z in [-.32, .32]) _b(x, z, .08, .08, 0, .9, 0xE58AAE),
    _b(.2, 0, .5, .4, 1.0, .05, 0xFFFFFF),
  ],
  'laptop': [
    _b(0, 0, .9, .6, 0, .05, 0xE9E3EA),
    _b(0, -.3, .9, .05, .05, .62, 0xE9E3EA),
    _b(0, -.27, .8, .03, .1, .52, 0xFFD3E4, true),
    _b(-.14, -.25, .4, .02, .44, .05, 0xE0508E, true),
    _b(-.06, -.25, .56, .02, .32, .05, 0x8A6FD0, true),
    _b(-.18, -.25, .32, .02, .2, .05, 0xE0508E, true),
  ],
  'worktable': [
    _b(0, 0, 3, 1.1, .9, .1, 0xF3D2B0),
    for (final x in [-1.4, 1.4])
      for (final z in [-.45, .45]) _b(x, z, .1, .1, 0, .9, 0xC98AA0),
  ],
  'papers': [
    for (var i = 0; i < 9; i++)
      _b(
        .04 * (i % 3 - 1),
        .03 * (i % 2),
        .62,
        .8,
        i * .06,
        .05,
        i.isEven ? 0xFFFFFF : 0xFBE3EA,
      ),
  ],
  'stage': [
    _b(0, 0, 18, 6, 0, .5, 0xD98FA8),
    _b(0, 2.9, 18, .3, 0, .56, 0xF7C6D6),
    _b(0, -2.8, 26, .3, 0, 9, 0xE0699A),
    for (var i = 0; i < 12; i++)
      _b(
        -9.2 + i * 1.67,
        -2.6,
        .7,
        .2,
        0,
        10.5,
        i.isEven ? 0xEC83AE : 0xD75C8E,
      ),
    _b(0, -2.4, 9, .1, 5, 1.3, 0xFFF6F9),
    _b(0, -2.32, 7.4, .06, 5.55, .2, 0xE8B84A),
  ],
  'mortarboard': [
    _b(0, 0, .74, .7, 0, .16, 0x2B2433),
    _b(0, 0, 1.2, 1.2, .16, .07, 0x352C40),
    _b(0, 0, .12, .12, .23, .05, 0xFFC94D),
    _b(.56, .3, .06, .06, -.24, .42, 0xFFC94D),
    _b(.3, .15, .56, .05, .23, .03, 0xFFC94D),
  ],
  'scroll': [
    _b(0, 0, .5, .14, 0, .14, 0xFFF9EC),
    _b(0, 0, .1, .17, -.01, .17, 0xFF5C93),
  ],
  // Where rides stop: a roof, a bench and a sign.
  'shed': [
    for (final x in [-2.0, 2.0])
      for (final z in [-.8, .7]) _b(x, z, .14, .14, 0, 3.4, 0xFFF1F5),
    _b(0, 0, 4.8, 2.4, 3.4, .22, 0xF07FAA),
    _b(0, 0, 4.2, 2.0, 3.62, .14, 0xF9BCD1),
    _b(0, -.86, 3.9, .08, .9, 1.6, 0xFBD9E2),
    _b(0, -.4, 3.2, .7, .62, .12, 0xE9B38A),
    for (final x in [-1.3, 1.3]) _b(x, -.4, .14, .6, 0, .62, 0xC98AA0),
    _b(3.0, .7, .1, .1, 0, 2.8, 0xFFF1F5),
    _b(3.0, .72, .9, .08, 2.4, .8, 0xF07FAA),
    _b(0, 0, 2.6, .2, 3.3, .08, 0xFFF3C9, true),
  ],
  // What takes you home: a long little bus with its lights on.
  'ride': [
    _b(0, 0, 5.0, 1.9, .45, 1.0, 0xF59BBC),
    _b(-.3, 0, 4.2, 1.8, 1.45, 1.0, 0xFFE3EC),
    _b(-.3, 0, 4.5, 2.0, 2.45, .16, 0xF07FAA),
    for (var i = 0; i < 4; i++)
      _b(-1.9 + i * 1.0, .92, .76, .05, 1.6, .66, 0xFFF1B8, true),
    _b(1.82, 0, .06, 1.5, 1.55, .75, 0xBFE0F0),
    for (final x in [-1.6, 1.5])
      for (final z in [-.85, .85]) _b(x, z, .86, .26, 0, .86, 0x3A2C3C),
    for (final z in [-.62, .62])
      _b(2.51, z, .06, .36, .75, .28, 0xFFF6D0, true),
    for (final z in [-.62, .62]) _b(-2.51, z, .06, .3, .8, .22, 0xFF5C6E, true),
  ],
  'sushiset': [
    _b(0, 0, 1.0, .5, 0, .06, 0x4A2C3A),
    for (var i = 0; i < 5; i++) ...[
      _b(-.38 + i * .19, 0, .14, .3, .06, .09, 0xFFFFFF),
      _b(
        -.38 + i * .19,
        0,
        .15,
        .32,
        .15,
        .05,
        const [0xFF8A6B, 0xF25C7A, 0xFFC94D][i % 3],
      ),
    ],
  ],
  'noodles': [
    _b(0, 0, .4, .4, 0, .06, 0x3A2430),
    _b(0, 0, .56, .56, .06, .18, 0xE0457B),
    _b(0, 0, .46, .46, .21, .05, 0xEDB566),
    _b(-.1, -.06, .16, .14, .25, .05, 0xFFF4DC),
    _b(.12, .08, .16, .14, .25, .05, 0xF59BBC),
  ],
  'teacup': [
    _b(0, 0, .2, .2, 0, .22, 0x7FB59A),
    _b(0, 0, .14, .14, .2, .03, 0xB9D37A),
  ],
  'phone': [
    _b(0, 0, .26, .05, 0, .46, 0xE0508E),
    _b(0, .035, .21, .02, .04, .38, 0xFFE9F2, true),
  ],
};

// --- the acting -----------------------------------------------------------------------------

/// The moon, big and round, [smile] from 0 (only waiting) to 1.
Body _moonFace(
  double x,
  double y,
  double z,
  double k,
  double smile,
  double t, {
  bool wink = false,
}) {
  final polys = <Poly>[];
  final up = .06 * math.sin(t * .8);
  void box(double w, double h, double dx, double dy, double dz, int c) =>
      addBox(
        polys,
        V3(x + (dx - w / 2) * k, y + (dy - h / 2 + up) * k, z + (dz - .2) * k),
        V3(x + (dx + w / 2) * k, y + (dy + h / 2 + up) * k, z + (dz + .2) * k),
        Color(0xFF000000 | c),
        finish: Finish.glow,
      );
  for (final (w, h) in const [
    (4.0, 1.6),
    (3.7, 2.4),
    (3.2, 3.1),
    (2.4, 3.7),
    (1.6, 4.0),
  ]) {
    box(w, h, 0, 0, 0, 0xFFF3DA);
  }
  box(.5, .5, 1.1, 1.0, .05, 0xF6E2C2);
  box(.34, .34, -.9, -1.25, .05, 0xF6E2C2);
  const ink = 0x7A4A5E;
  final shut = (t % 5.2) < .16;
  for (final s in [-1.0, 1.0]) {
    final closed = shut || (wink && s > 0);
    box(.24, closed ? .07 : .4, s * .72, .36, .1, ink);
    box(.62, .3, s * 1.18, -.26, .1, 0xFFB3CB);
  }
  // The corners of the mouth go up.
  box(.8, .11, 0, -.5 - .16 * smile, .1, ink);
  for (final s in [-1.0, 1.0]) {
    box(.24, .11, s * .5, -.5 - .05 * smile, .1, ink);
    if (smile > .3) box(.13, .2, s * .66, -.5 + .1 * smile, .1, ink);
  }
  return Body(polys);
}

/// [p] with a heart of size [k] in both hands.
(Actor, Body) _heartOf(Actor p, double k, double t, {double take = 1}) =>
    _holdsUp(p, (at, _) => _heartIn(at.x, at.y + .12, at.z, k, t), take: take);

/// A heart one can hold, beating.
Body _heartIn(double x, double y, double z, double k, double t) {
  final polys = <Poly>[];
  final beat = 1 + .12 * math.pow(math.sin(t * 3.6).abs(), 6);
  for (final (w, h, dx, dy) in const [
    (.36, .36, -.22, .2),
    (.36, .36, .22, .2),
    (.8, .26, 0, .06),
    (.56, .2, 0, -.14),
    (.28, .18, 0, -.3),
  ]) {
    final s = k * beat;
    addBox(
      polys,
      V3(x + (dx - w / 2) * s, y + (dy - h / 2) * s, z - .12 * s),
      V3(x + (dx + w / 2) * s, y + (dy + h / 2) * s, z + .12 * s),
      const Color(0xFFFF5C93),
      finish: Finish.glow,
    );
  }
  return Body(polys);
}

/// Hearts going up on both sides of ([x], [z]), at least [side] away so that
/// they stay off the faces.
List<Particle> _hearts(
  double t,
  double x,
  double z, {
  double wide = 1,
  double? side,
}) {
  final off = side ?? (wide < 1 ? .85 : 1.7);
  return [
    for (final (i, p) in _sparkle(t, 0, 0, kind: 'heart').indexed)
      Particle(
        p.kind,
        V3(
          x + (i.isEven ? 1 : -1) * (off + p.pos.x.abs() * wide),
          p.pos.y + .3,
          z - .6 + p.pos.z * .3,
        ),
        p.life,
      ),
  ];
}

/// Cap and gown.
AvatarConfig _gowned(AvatarConfig c) =>
    c.copyWith(top: 11, shirt: 15, accessories: 0);

Body _capOn(double x, double z, double face, {double y = 0, double lift = 0}) =>
    _prop(On('mortarboard', x, z, y: 2.62 + y + lift, r: face));

/// Dressed for work.
AvatarConfig _teacher(AvatarConfig c) =>
    c.copyWith(top: 13, shirt: 12, bottom: 8, pants: 6);
AvatarConfig _coder(AvatarConfig c) =>
    c.copyWith(top: 25, shirt: 6, bottom: 8, pants: 0);

/// Somebody in the street, in quiet colours.
AvatarConfig _passer(int i) => AvatarConfig(
  skin: i * 5 % 7,
  hair: i * 7 % 22,
  hairColor: i % 4,
  shirt: const [7, 21, 19, 17, 14, 25][i % 6],
  pants: const [3, 9, 16, 0][i % 4],
  body: i % 2,
  top: const [0, 1, 2, 8, 11][i % 5],
);

/// Reading a phone, standing or on a seat of height [y].
(Actor, Body) _texts(
  AvatarConfig c,
  double x,
  double z,
  double face,
  double t, {
  double? y,
  double lift = 0,
  double seed = 0,
}) {
  final nod = .2 - .3 * lift;
  return _inHands(
    y == null
        ? _stands(c, x, z, face, t, nod: nod, seed: seed)
        : _sits(c, x, z, face, t, y: y, nod: nod, seed: seed),
    'phone',
  );
}

/// The two standing at [pa] and [pb], turned to each other or as told.
_MoonPlay _both(
  Offset pa,
  Offset pb, {
  double? fa,
  double? fb,
  double hands = 0,
  double Function(double k)? nodA,
  double Function(double k)? nodB,
  double Function(double k)? shake,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  List<Body> Function(double t, double k)? props,
  List<Particle> Function(double t, double k)? air,
  List<Actor> Function(double t)? extra,
}) =>
    (t, k, a, b, who) => _cut(
      actors: [
        _stands(
          wearA?.call(a) ?? a,
          pa.dx,
          pa.dy,
          fa ?? headingOf(pa, pb),
          t,
          talk: who == 'a',
          reach: hands,
          nod: nodA?.call(k) ?? 0,
          jump: shake?.call(t) ?? 0,
        ),
        _stands(
          wearB?.call(b) ?? b,
          pb.dx,
          pb.dy,
          fb ?? headingOf(pb, pa),
          t,
          seed: 2,
          talk: who == 'b',
          reach: hands,
          nod: nodB?.call(k) ?? 0,
          jump: shake?.call(t + 1.3) ?? 0,
        ),
        ...?extra?.call(t),
      ],
      bodies: props?.call(t, k) ?? const [],
      air: air?.call(t, k) ?? const [],
    );

/// Passing each other in the hall. With [smile] they slow down just before they
/// meet, each looking at the other, so that both faces can be seen.
_MoonPlay _passBy({
  bool smile = true,
  double wide = 5.6,
  List<Actor> Function(double t)? extra,
}) => (t, k, a, b, who) {
  final x = !smile
      ? wide * (2 * k - 1)
      : k < .3
      ? -wide + (wide - 1.9) * _ease(0, .3, k)
      : k < .74
      ? -1.9 + .8 * (k - .3) / .44
      : -1.1 + (wide + 1.1) * math.pow((k - .74) / .26, 1.4);
  final near = smile ? _pulse(.22, .8, k) : 0.0;
  // Straight at each other, and a step to the side just before they meet.
  final aside = smile ? .4 + .62 * _ease(-1.5, -.7, x) : 1.02;
  Actor goes(AvatarConfig c, double way, double z, double other) {
    final stride = strideAt(x + 40);
    // The way to the other's eyes.
    final to = headingOf(Offset(way * x, z), Offset(-way * x, other));
    var look = to - way * _pi / 2;
    if (look > _pi) look -= 2 * _pi;
    if (look < -_pi) look += 2 * _pi;
    return Actor(
      config: c,
      // With others at their lockers, they keep to the middle of the hall.
      pos: V3(way * x, 0, z + (extra == null ? 0 : .5)),
      facing: way * _pi / 2,
      swing: stride,
      jump: stride.abs() * .05,
      turn: look.clamp(-1.1, 1.1) * near,
      roll: way * .08 * near,
      blink: _stands(c, 0, 0, 0, t, seed: way).blink,
    );
  }

  return _cut(
    // Far enough apart for two pairs of shoulders.
    actors: [
      goes(a, 1, aside, -aside),
      goes(b, -1, -aside, aside),
      ...?extra?.call(t),
    ],
    air: near > .4 ? _hearts(t, 0, 0, wide: .4, side: 0) : const [],
  );
};

/// From the middle of somebody to the outside of a hand that hangs down.
double _halfOf(AvatarConfig c) => switch (c.body) {
  0 => 1.06,
  1 => .88,
  _ => .96,
};

/// Side by side toward whoever is watching, with the street going by.
_MoonPlay _stroll({
  double glance = .5,
  double tired = 0,
  bool hearts = false,
  bool alone = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  List<Body> Function(double t, double k)? props,
}) => (t, k, a, b, who) {
  // They take the steps that bring them along the road, no more and no less.
  final pace = _onRoad!.pace;
  Actor goes(AvatarConfig c, double x, double way, String me, double seed) {
    // Hand in hand they step as one, like a mirror.
    final stride =
        strideAt(t * pace + (alone ? seed : 0)) *
        (1 - .3 * tired) *
        (alone ? 1 : way);
    final base = _stands(c, x, 0, 0, t, talk: who == me, seed: seed);
    // Now one looks over, now the other.
    final look = alone
        ? 0.0
        : way * glance * _ease(.2, .8, math.sin(t * .55 + seed));
    return Actor(
      config: c,
      pos: V3(x, 0, 0),
      swing: stride * (alone ? 1 : .75),
      jump: stride.abs() * .06,
      turn: look,
      mouth: base.mouth,
      blink: base.blink,
      busy: 1,
      nod: base.nod + .3 * tired,
      bend: .12 * tired,
      roll: way * .12 * (1 - tired) * _ease(.2, .8, math.sin(t * .55 + seed)),
    );
  }

  return _cut(
    actors: [
      // As close as it takes for the hands to meet.
      goes(wearA?.call(a) ?? a, alone ? 0 : -_halfOf(a), 1, 'a', 0),
      if (!alone) goes(wearB?.call(b) ?? b, _halfOf(b), -1, 'b', .45),
    ],
    bodies: [...?props?.call(t, k)],
    air: hearts ? _hearts(t, 0, .4) : const [],
  );
};

/// At the low table in Hiromitsu, side by side: {b} always sits on his left.
_MoonPlay _dine({
  bool cheers = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
}) => (t, k, a, b, who) {
  final up = cheers ? _pulse(.5, .95, k) : 0.0;
  double eats(double s) => _ease(.3, .9, math.sin(t * 1.1 + s));
  // Now one looks at the other, now both do.
  double looks(double s, bool talk) => talk || up > .3
      ? 1
      : _ease(-.2, .5, math.sin(t * .42 + s)) * (1 - .8 * eats(s));
  return _cut(
    actors: [
      for (final (i, c) in [wearA?.call(a) ?? a, wearB?.call(b) ?? b].indexed)
        _stands(
          c,
          i == 0 ? -1.0 : 1.0,
          -1.12,
          0,
          t,
          y: .16,
          sit: 1,
          reach: .6 + .3 * math.max(up, eats(i * 2.0)),
          // The hands that are not next to each other.
          left: i == 0 ? 1 - .7 * up : 1,
          right: i == 0 ? 1 : 1 - .7 * up,
          wrap: .45,
          talk: who == (i == 0 ? 'a' : 'b'),
          turn:
              (i == 0 ? .85 : -.85) * looks(i * 1.6, who == 'a' || who == 'b'),
          roll: (i == 0 ? -.08 : .08) * looks(i * 1.6, false),
          nod: up > 0 ? 0 : .16 * eats(i * 2.0),
          seed: i * 2.0,
        ),
      ..._guests(t),
    ],
    bodies: [
      _prop(On('teacup', -.26 + .14 * up, -.12, y: .88 + .5 * up)),
      _prop(On('teacup', .26 - .14 * up, -.12, y: .88 + .5 * up)),
      _prop(const On('sushiset', 3.42, -1.55, y: 1.5, k: .5, r: -.55)),
      for (final (x, s) in const [(-.92, 0.0), (.92, 1.7)])
        _steam(x, 1.16, -.34, t + s),
    ],
    air: [if (!cheers || k > .7) ..._hearts(t, 0, -.9, wide: .8, side: 0)],
  );
};

/// What rises from a hot bowl.
Body _steam(double x, double y, double z, double t) {
  final polys = <Poly>[];
  for (var i = 0; i < 4; i++) {
    final k = (t * .28 + i / 4) % 1;
    final r = .07 * math.sin(k * _pi) + .005;
    final at = V3(x + .08 * math.sin(k * 7 + i * 2), y + k * .75, z);
    addBox(
      polys,
      V3(at.x - r, at.y - r * 1.5, at.z - r * .4),
      V3(at.x + r, at.y + r * 1.5, at.z + r * .4),
      const Color(0x66FFFFFF),
      finish: Finish.flat,
    );
  }
  return Body(polys);
}

/// In the cinema, side by side, seen from the screen or, with [back], from the
/// row behind. {b} sits on his left, whichever way we look.
_MoonPlay _atFilm({bool back = false, double Function(double k)? rest}) =>
    (t, k, a, b, who) {
      final f = back ? _pi : 0.0, s = back ? -1.0 : 1.0;
      final r = rest?.call(k) ?? 0, talk = who == 'a' || who == 'b';
      // A laugh at the same time, from everybody.
      final fun = _ease(.75, .95, math.sin(t * .37 + 1));
      return _cut(
        actors: [
          _sits(
            a,
            -.76 * s,
            0,
            f,
            t,
            // One hand goes to the popcorn, the other one stays near hers.
            reach: .35 + .55 * _ease(.6, .95, math.sin(t * .8)) * (1 - r),
            right:
                .35 / (.35 + .55 * _ease(.6, .95, math.sin(t * .8)) * (1 - r)),
            // He should be looking at the screen.
            turn: talk
                ? .85
                : .8 * _ease(-.1, .4, math.sin(t * .5 - .6)) * (1 - .4 * r),
            roll: -.18 * r,
            nod: -.06,
            talk: who == 'a',
            mouth: .3 * fun,
          ),
          _sits(
            b,
            .76 * s,
            0,
            f,
            t,
            seed: 2,
            reach: .35,
            turn: talk ? -.8 : 0,
            roll: .32 * r,
            nod: -.1,
            talk: who == 'b',
            mouth: .4 * fun,
          ),
          for (final (i, (x, row, who)) in _filmgoers.indexed)
            // From behind, nobody sits in our way.
            if (!back || row < 2 && x.abs() > 2)
              _sits(
                _passer(who),
                x,
                -row * 1.9 * s,
                f,
                t,
                // They rise toward the back, wherever that is.
                y: .74 + (back ? 0 : row * .55),
                seed: i * 1.7,
                reach: .3 + .3 * _ease(.6, .9, math.sin(t * .7 + i * 2)),
                tuck: .5,
                nod: -.08,
                mouth: .4 * fun,
                roll: .06 * math.sin(t * .4 + i),
              ),
        ],
        bodies: [
          _prop(On('cornbucket', -.5 * s, .56 * s, y: .92)),
          if (back) ...[
            _moonFace(-2.6, 4.5, -10.1, .5, 1, t),
            _star(2.4, 4.3 + .2 * math.sin(t), -10.1, 1, t),
            _heartIn(0, 4.1, -10.1, 1.1, t),
          ],
        ],
        air: r > .8 && !back ? _hearts(t, 0, -.2, wide: .6) : const [],
      );
    };

/// Everybody else in the cinema: which seat, which row behind, who.
const _filmgoers = [
  (-3.8, 0.0, 1),
  (3.8, 0.0, 4),
  (-2.28, 1.0, 5),
  (-3.8, 1.0, 8),
  (2.28, 1.0, 2),
  (.76, 2.0, 7),
  (3.8, 2.0, 0),
  (-5.32, 2.0, 3),
];

/// Wide enough for shoulders side by side.
const _filmSeats = [-5.32, -3.8, -2.28, -.76, .76, 2.28, 3.8, 5.32];

final _filmRows = [
  const On('velvetwall', 0, -6.2),
  const On('cinefloor', 0, 0),
  for (final row in [0, 1, 2])
    for (final x in _filmSeats) On('cineseat', x, -row * 1.9, y: row * .55),
];

/// The same seats from behind, and the screen.
final _filmScreen = [
  const On('cinescreen', 0, -10.6, k: .72),
  for (final row in [0, -1])
    for (final x in _filmSeats) On('cineseat', x, row * 1.9, r: _pi),
];

/// On a park bench, close together; [rest] puts b's head on a's shoulder.
_MoonPlay _onBench({
  double Function(double k)? rest,
  double tired = 0,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  bool hearts = true,
}) => (t, k, a, b, who) {
  final r = rest?.call(k) ?? 0;
  return _cut(
    actors: [
      _sits(
        wearA?.call(a) ?? a,
        -.76,
        -.05,
        0,
        t,
        talk: who == 'a',
        nod: .16 * tired * (1 - r),
        turn: .3 * _ease(.2, .8, math.sin(t * .5)) * (1 - r),
        roll: -.2 * r,
      ),
      _sits(
        wearB?.call(b) ?? b,
        .76,
        -.05,
        0,
        t,
        seed: 2,
        talk: who == 'b',
        nod: .2 * tired,
        turn: -.3 * _ease(.2, .8, math.sin(t * .5 + 2)) * (1 - r),
        roll: .34 * r,
        blink: r > .8 && who != 'b' ? 1 : 0,
      ),
    ],
    bodies: [_prop(const On('parkbench', 0, -.1))],
    air: hearts ? _hearts(t, 0, 0) : const [],
  );
};

/// Along to the bench, she on his left all the way, and down on it.
List<Actor> _takeSeats(AvatarConfig a, AvatarConfig b, double t, String who) {
  final down = _ease(0, 1.1, t - _seated);
  return [
    for (final (i, c) in [a, b].indexed)
      () {
        final x = i == 0 ? -.76 : .76, me = who == (i == 0 ? 'a' : 'b');
        final up = _walks(
          c,
          Offset(i == 0 ? -7.6 : -6.6, i == 0 ? 2.1 : .5),
          Offset(x, .75),
          .3,
          i == 0 ? 9.6 : 9.2,
          t,
          then: 0,
          talk: me,
        );
        // She is the one who points.
        final points = i == 1 ? _pulse(_seated - 5, _seated - 1, t) : 0.0;
        final sat = _sits(c, x, -.05, 0, t, seed: i * 2.0, talk: me);
        double mix(double p, double q) => p + (q - p) * down;
        return up.copyWith(
          pos: V3(
            x == up.pos.x ? x : up.pos.x,
            mix(up.pos.y, sat.pos.y),
            mix(up.pos.z, sat.pos.z),
          ),
          sit: down,
          knee: down,
          reach: mix(math.max(up.reach, 1.3 * points), sat.reach),
          leftArm: 1,
          rightArm: 1 - points,
          wrap: .4 * down,
          tuckLeft: .6 * _ease(7.4, 9.4, t) * (1 - down),
          tuckRight: .6 * _ease(7.4, 9.4, t) * (1 - down) * (1 - points),
          bend: .3 * math.sin(down * _pi),
          turn: (i == 0 ? .7 : -.7) * _pulse(_seated - 2.4, _seated + 4, t),
          nod: -.2 * points,
        );
      }(),
  ];
}

/// When they sit down, in the scene at the fair.
double get _seated => _dateFair.seconds - 5.2;

/// One of the couple's own moves, held for as long as the scene lasts.
_MoonPlay _holds(
  Interaction move, {
  double y = 0,
  bool spin = false,
  Offset pa = const Offset(-1.6, 0),
  Offset pb = const Offset(1.6, 0),
  // Already together, from the scene before.
  bool near = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  List<Body> Function(double t, double k)? props,
  List<Actor> Function(double t)? extra,
}) => (t, k, a, b, who) {
  final a1 = wearA?.call(a) ?? a, b1 = wearB?.call(b) ?? b;
  final long = move.seconds - 3.0;
  final (actors, air) = move == Interaction.hug
      ? _hug(t, a1, b1, pa, pb, spin: spin)
      : _together(
          move,
          t < 1.5 && !near ? t : 1.5 + (t - 1.5) % long,
          a1,
          b1,
          pa,
          pb,
          y: y,
        );
  return _cut(
    actors: [...actors, ...?extra?.call(t)],
    bodies: props?.call(t, k) ?? const [],
    air: [...air, if (move != Interaction.hug) ..._hearts(t, 0, 0, wide: 1.3)],
  );
};

/// Only one of them, `a` unless [her]; [act] gets the time and the progress.
_MoonPlay _alone(
  Actor Function(AvatarConfig c, double t, double k, bool talk) act, {
  bool other = false,
  List<Body> Function(double t, double k)? props,
  List<Particle> Function(double t, double k)? air,
  List<Body> Function(double t, double k)? out,
}) =>
    (t, k, a, b, who) => _cut(
      actors: [act(other ? b : a, t, k, who == (other ? 'b' : 'a'))],
      bodies: props?.call(t, k) ?? const [],
      air: air?.call(t, k) ?? const [],
      out: out?.call(t, k) ?? const [],
    );

/// Whoever goes by, in lanes behind the two and one before them; everybody in a
/// lane goes the same way and just as fast, so nobody ever walks through
/// anybody. [u] is how long they have been walking, and [still] slows the steps.
/// [from] 7 leaves out who would walk between us and somebody seen from behind.
List<Actor> _crowd(double u, {double still = 0, int from = 0, int n = 9}) => [
  for (var i = from; i < n; i++)
    () {
      final (z, speed, first) =
          const [
            (-2.6, .92, 0.0),
            (-4.8, -.7, 3.1),
            (-7.0, 1.14, 5.2),
            (3.9, -.86, 1.4),
            (6.2, .78, 2.6),
          ][i < 7
              ? i % 3
              : i < 9 || i > 11
              ? 3
              : 4];
      final x =
          (first +
                  (i < 7
                          ? i ~/ 3
                          : i < 9
                          ? i - 7
                          : i == 12
                          ? 2
                          : i - 9) *
                      7.4 +
                  u * speed) %
              22.2 -
          11;
      final stride = strideAt(u * speed.abs() + i) * (1 - still * .5);
      return Actor(
        config: _passer(i),
        pos: V3(x, 0, z),
        facing: speed.sign * _pi / 2,
        swing: stride,
        jump: stride.abs() * .05,
      );
    }(),
];

/// The same people when somebody comes through the middle of them: they stand
/// on both sides, look, and make room.
List<Actor> _parted(double u) => [
  for (var i = 0; i < 7; i++)
    () {
      final side = i.isEven ? 1.0 : -1.0;
      final (x, z) = const [
        (2.7, -2.6),
        (3.1, -3.4),
        (3.5, -5.2),
        (2.6, -6.2),
        (5.4, -3.6),
        (5.2, -5.0),
        (2.9, -7.8),
      ][i];
      final base = _stands(
        _passer(i),
        side * (x + .06 * u),
        z,
        -side * 1.1,
        u * .5,
        seed: i * 1.7,
      );
      final stride = strideAt(.06 * u + i);
      return base.copyWith(
        facing: side * _pi / 2,
        turn: -side * .7,
        swing: stride * .6,
      );
    }(),
];

/// The scenes in the square, one after the other, and how slowly the crowd
/// goes in each. Its walk goes on from scene to scene.
final List<(FilmShot, double)> _yearWalk = [
  (_yearCard, 0),
  (_yearEarly, 0),
  (_yearFaces, 0),
  (_yearToes, 0),
  (_yearSaw, .6),
  (_yearColor, .8),
  (_yearHeart, .85),
  (_yearBeauty, .85),
  (_yearSteps, .8),
  (_yearHi, .8),
  (_yearNow, .85),
  (_yearCut, .9),
];

/// How long the crowd has walked, [t] into the scene [i] of [_yearWalk].
double _walked(int i, double t) {
  var u = t * (1 - _yearWalk[i].$2);
  for (final (shot, still) in _yearWalk.take(i)) {
    u += shot.seconds * (1 - still);
  }
  return u;
}

// --- the sets ---------------------------------------------------------------------------------

const _campus = [
  On('school', 0, -9),
  On('cherry', -6.4, -4.4),
  On('cherry', 6.4, -4.4),
  On('cherry', -9.4, -2),
  On('cherry', 9.4, -2),
  On('hedge', -4.4, -6.6),
  On('hedge', 4.4, -6.6),
  On('flowertub', -2.2, -6),
  On('flowertub', 2.2, -6),
];
const _lockers = [
  On('hallwall', 0, -2.6),
  On('hallwindow', 6.4, -2.38),
  On('hallwindow', 9.6, -2.38),
];
const _classroom = [
  On('rosewall', 0, -3.4),
  On('blackboard', 0, -3.1),
  On('globe', 4.2, -2.6),
  On('tallbooks', -5, -2.8),
];
const _myRoom = [
  On('rosewall', 0, -3.4),
  On('fancywindow', -3.4, -3.2),
  On('bed', 3.4, -1.7),
  On('nightstand', 1.7, -2.7),
  On('photos', 3.4, -3.2),
  On('monstera', -6, -2.4),
];
const _yourRoom = [
  On('rosewall', 0, -3.4),
  On('fancywindow', 3.4, -3.2),
  On('bed', -3.4, -1.7),
  On('nightstand', -1.7, -2.7),
  On('heartframe', -3.4, -3.2),
  On('plushpile', -5.4, -2.2),
  On('flowertable', 6, -3),
];
const _blossoms = [
  On('cherry', -4.6, -3.2),
  On('cherry', 4.8, -2.8),
  On('cherry', -1.4, -6.4),
  On('cherry', 7.6, -6),
  On('cherry', -8, -6),
  On('tulips', 2.4, -2.2),
  On('tulips', -2.8, -2.0),
  On('hedge', 1.6, -7.6),
  On('hedge', -5, -7.8),
];
const _hiroFront = [
  On('fhiro', 0, -4.6),
  On('stonelamp', -3.4, -1.6),
  On('stonelamp', 3.4, -1.6),
  On('cherry', -6.8, -2.4),
  On('cherry', 6.8, -2.4),
];
const _hiroRoom = [
  On('rosewall', 0, -3.6),
  On('shoji', -4.6, -3.2),
  On('shoji', 4.6, -3.2),
  On('tokonoma', 0, -3.0),
  On('lantern', -2.6, -2.2),
  On('lantern', 2.6, -2.2),
  On('bonsai', 5.2, -2.4),
  // Their table, and what is on it.
  On('lowtable', 0, 0),
  On('zabuton', -1.0, -1.12),
  On('zabuton', 1.0, -1.12),
  On('noodles', -.92, -.34, y: .88),
  On('noodles', .92, -.34, y: .88),
  On('sushiset', 0, .34, y: .88, k: .8),
  // The others'.
  On('chabudai', -6.6, .2),
  On('zabuton', -6.6, 1.6),
  On('zabuton', -6.6, -1.2),
  On('sushiset', -6.6, .2, y: .88, k: .8),
  On('teacup', -6.0, .5, y: .88),
  On('teacup', -7.2, -.1, y: .88),
  On('chabudai', 6.6, .4),
  On('zabuton', 6.6, -1.0),
  On('noodles', 6.6, -.1, y: .88),
  On('teacup', 7.2, .1, y: .88),
];
const _parkLights = [
  On('stringlights', -2.7, -2.6),
  On('stringlights', 2.7, -2.6),
  On('cherry', -6, -3.4),
  On('cherry', 6, -3.4),
  On('gazebo', 0, -7.6),
  On('lamppost', -4.4, -1.6),
  On('lamppost', 4.4, -1.6),
];
const _hallOfCaps = [
  On('stage', 0, -2),
  On('balloons', -5.6, 1.6),
  On('balloons', 5.6, 1.6),
  On('flowertub', -3.4, 1.8),
  On('flowertub', 3.4, 1.8),
];
const _lampStreet = [
  On('lamppost', -2.7, -1.4),
  On('lamppost', 5.4, -1.6),
  On('fhouse1', -6.6, -7),
  On('fhouse2', 5.6, -7.4),
  On('fcafe', -.4, -8.4),
  On('hedge', 2.4, -4.6),
  On('cherry', -4.8, -3.2),
];

/// The same street with the sky open above it.
const _moonStreet = [
  On('fhouse1', -8.4, -6),
  On('fhouse2', 8.4, -6.4),
  On('lamppost', -3.6, -1.6),
  On('lamppost', 3.8, -1.6),
  On('cherry', -5.4, -3.4),
  On('cherry', 5.8, -3.6),
];
const _office = [
  On('rosewall', 0, -3.4),
  On('daywindow', 3.6, -3.2),
  On('tallbooks', -4.8, -2.8),
  On('watercooler', 6, -2.6),
  On('wallclock', 0, -3.2),
];
const _rideStop = [
  On('shed', -1, -1.6),
  On('lamppost', 4.2, -1.6),
  On('fhouse1', -7.4, -8),
  On('fhouse2', 5.4, -8.4),
  On('hedge', -6, -3.6),
  On('hedge', 6, -3.8),
];
const _square = [
  On('fountain', 0, -12.4),
  On('fcafe', -8.6, -11),
  On('fhiro', 8.8, -11.4),
  On('cherry', -6.6, -5.8),
  On('cherry', 6.6, -5.8),
  On('stringlights', -4.6, -6.6),
  On('stringlights', 4.6, -6.6),
  On('lamppost', -4.4, -5.4),
  On('lamppost', 4.4, -5.4),
  // What {a} sees while looking the other way.
  On('fhouse1', -8, 14, r: _pi),
  On('fcafe', 1, 15, r: _pi),
  On('fhouse2', 9, 14, r: _pi),
  On('cherry', -4, 10),
  On('cherry', 5, 10.4),
];

const _fairLights = [
  On('candystall', -5.6, -5.0),
  On('balloonstall', 6.0, -5.0),
  On('stringlights', -2.7, -2.8),
  On('stringlights', 2.7, -2.8),
  On('parkbench', 0, -.1),
];

/// On the meadow behind the fair, looking up.
const _skyMeadow = [
  On('hillbench', 0, .1),
  On('parkbench', -5.0, -.6, r: _pi - .1),
  On('parkbench', 5.0, -.6, r: _pi + .1),
];

// --- the letter ---------------------------------------------------------------------------------

final _moonOpening = _verse(
  [
    'This is a true story.',
    'It belongs to {a} and {b}.',
    'I am {a}, and I will tell it like a letter.',
  ],
  title: 'Jump Then Fall',
  sky: _pinkNight,
  stars: 1,
  petals: .5,
  set: const [
    On('fhouse1', -7, -5),
    On('fhouse2', 7, -5.4),
    On('cherry', -3.6, -3),
    On('cherry', 3.8, -2.6),
    On('hedge', 0, -5),
  ],
  from: const Shot(0, 0, -.2, .02, 15, y: 6),
  to: const Shot(0, 0, .12, .04, 12, y: 4.4),
  act: (t, k, a, b, who) =>
      _cut(bodies: [_moonFace(0, 12.6, -16, 1.3, .35, t)]),
);

final _moonDear = _verse(
  [
    'Dear {b},',
    'I am not good at keeping poems inside.',
    'So I took our days, one by one,',
    'and I put them here, where the lights go down and the screen goes up.',
    'If you find yourself in every line,',
    'it is because you were there.',
  ],
  sky: _lateRoom,
  gloom: .4,
  set: [..._myRoom, const On('worktable', -.6, 0)],
  from: const Shot(-.6, 0, .6, .24, 8.5),
  to: const Shot(-.6, 0, .15, .16, 5.6, y: 1.5),
  act: _alone(
    (c, t, k, talk) => _sits(
      c,
      -.6,
      -1.0,
      0,
      t,
      reach: .8 + .06 * math.sin(t * 6),
      left: .8,
      nod: .26 - .3 * _pulse(.55, .8, k),
    ),
    props: (t, k) => [
      _prop(const On('chair', -.6, -1.0)),
      _prop(const On('letter', -.6, .1, y: 1.01, k: .1)),
      _prop(const On('papers', .5, .1, y: 1.0, k: .5)),
    ],
  ),
);

final _moonQuiet = _verse(
  [
    'Some love stories begin with thunder.',
    'Ours began with a school, and two people who did not know.',
    'No music played. No clock stopped.',
    'Life just put us under the same roof, and waited.',
  ],
  petals: 1,
  set: _campus,
  from: const Shot(0, -4, -.5, .16, 24, y: 4),
  to: const Shot(0, -4, 0, .06, 15, y: 3),
  act: (t, k, a, b, who) => _cut(),
);

// --- one: schoolmates ----------------------------------------------------------------------------

final _schoolGate = _verse(
  [
    'We met in school.',
    'Not in the same room. Not in the same class.',
    'We were not classmates. We were only schoolmates.',
    'Such a small word,',
    'for someone who would become so big in my life.',
  ],
  chapter: 'Chapter One',
  title: 'Schoolmates',
  petals: .7,
  set: _campus,
  from: const Shot(0, -2, .4, .14, 15, y: 2.4),
  to: const Shot(0, -1, 0, .1, 9.5, y: 1.8),
  act: (t, k, a, b, who) => _cut(
    // In at the door, one after the other.
    actors: [
      _roams(a, const [
        (1, Offset(-8, .6)),
        (17.4, Offset(-.7, -4.6)),
        (23, Offset(-.5, -7)),
      ], t),
      _roams(b, const [
        (4, Offset(8, 1.4)),
        (24, Offset(.9, -4.4)),
        (30, Offset(.5, -7)),
      ], t),
      _roams(_passer(2), const [
        (0, Offset(3, 2)),
        (9, Offset(.7, -4.6)),
        (12.4, Offset(.5, -7)),
      ], t),
      _roams(_passer(5), const [
        (2, Offset(-3, 3)),
        (12, Offset(-.7, -4.6)),
        (15.4, Offset(-.5, -7)),
      ], t),
      ..._atGate(t),
    ].where((p) => p.pos.z > -6.95).toList(),
  ),
);

final _schoolHall = _verse(
  [
    'The same gate opened for us every morning.',
    'The same bell told us when to go.',
    'We walked on the same floor, under the same old lights,',
    'like two songs playing in two different rooms.',
  ],
  sky: _pinkRoom,
  set: _lockers,
  from: const Shot(-1.4, 0, .3, .12, 9),
  to: const Shot(1.4, 0, -.3, .12, 9),
  act: _passBy(smile: false, extra: _atLockers),
);

final _schoolCode = _verse(
  [
    'I was learning to talk to computers.',
    'Line by line, I told them what to do.',
    'But nobody had taught me yet',
    'how to write one simple line to you.',
  ],
  sky: _pinkRoom,
  set: [
    const On('rosewall', 0, -3.4),
    const On('daywindow', -4, -3.2),
    const On('tallbooks', 4.6, -2.8),
    const On('worktable', 0, 0),
    const On('laptop', 0, .1, y: 1, r: _pi),
    const On('chair', 0, -1),
  ],
  from: const Shot(0, 0, -.7, .2, 8),
  to: const Shot(0, -.4, -.25, .14, 5.4, y: 1.5),
  act: _alone(
    (c, t, k, talk) => _atDesk(
      _sits(
        c,
        0,
        -1,
        0,
        t,
        nod: .2 - .3 * _ease(.6, .72, k),
        turn: -.5 * _ease(.66, .8, k),
      ),
      t,
      busy: 1 - _ease(.6, .66, k),
    ),
  ),
);

final _schoolTeach = _verse(
  [
    'And you were learning how to teach.',
    'To stand in front of a room, and turn it into light.',
    'I did not know it then,',
    'but the first thing you would teach me was how to feel.',
  ],
  sky: _pinkRoom,
  petals: .3,
  set: _littleClass,
  from: const Shot(0, -1, .5, .16, 8.5),
  to: const Shot(.4, -1.4, .1, .1, 5.6, y: 1.7),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _stands(
        b,
        -.4,
        -1.9,
        turnToward(_pi - .4, .1, _ease(.35, .45, k)),
        t,
        reach: k < .4 ? 1.1 + .1 * math.sin(t * 5) : .5 * _pulse(.5, .8, k),
        left: 0,
        mouth: k > .45 ? .25 * math.sin(t * 6).abs() : 0,
        // From one face to the next.
        turn: .5 * math.sin(t * .7) * _ease(.45, .55, k),
      ),
      ..._children(t),
    ],
  ),
);

final _schoolMorning = _verse(
  [
    'Some people walk into your life with a loud hello.',
    'You walked in like the morning.',
    'Quiet. Warm.',
    'And when I finally noticed, everything was already bright.',
  ],
  petals: 1,
  set: _blossoms,
  from: const Shot(-1.4, 0, -.3, .1, 6.5, y: 1.5),
  to: const Shot(.4, -1, .15, .1, 9.5, y: 1.8),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _sits(
        a,
        -2.4,
        .6,
        .5,
        t,
        nod: .2 * (1 - _ease(.5, .6, k)),
        turn: .5 * _ease(.5, .62, k),
      ),
      _walks(b, const Offset(8, -2.2), const Offset(1.4, -2.6), 3, 26, t),
    ],
    bodies: [_prop(const On('parkbench', -2.4, .55, r: .5))],
  ),
);

// --- two: good luck --------------------------------------------------------------------------------

final _luckDemo = _verse(
  [
    'Then came the day of your demo teaching.',
    'You, in front of a class, with so many eyes on you.',
    'I was not in that room.',
    'But I was thinking of you, with a phone in my hand.',
  ],
  chapter: 'Chapter Two',
  title: 'Good Luck',
  sky: _pinkRoom,
  set: _littleClass,
  from: const Shot(0, 0, -.35, .2, 10.5),
  to: const Shot(0, -1, .1, .16, 8, y: 1.6),
  act: (t, k, a, b, who) {
    final (her, notes) = _inHands(
      _stands(
        b,
        0,
        -1.8,
        .3 * math.sin(t * .5),
        t,
        seed: 2,
        nod: .24,
        mouth: .3 * math.sin(t * 5).abs(),
      ),
      'letter',
    );
    // The teacher who watches has a list.
    final (guide, list) = _inHands(
      _stands(
        _teacher(_passer(9)),
        4.9,
        -.5,
        -1.1,
        t,
        seed: 5,
        nod: .2 * _ease(0, .6, math.sin(t * .6)),
      ),
      'letter',
    );
    return _cut(actors: [her, ..._children(t), guide], bodies: [notes, list]);
  },
);

final _luckTyping = _verse(
  [
    'I typed. I deleted. I typed again.',
    'Who knew that two words could be so heavy?',
    'Good luck. Only that. Good luck.',
    'My thumb stood over the button',
    'like someone standing at the edge of the sea.',
  ],
  sky: _lateRoom,
  gloom: .35,
  set: _myRoom,
  from: const Shot(1.6, 0, -.5, .2, 8),
  to: const Shot(2.0, -.6, -.1, .14, 4.8, y: 1.5),
  chat: const [(0, 'a', '. . .')],
  act: (t, k, a, b, who) {
    final (me, phone) = _texts(a, 2.2, -.9, -.1, t, y: .74);
    return _cut(actors: [me], bodies: [phone]);
  },
);

final _luckSent = _verse(
  [
    'And then I jumped.',
    'There it was. My first message to you.',
    'So small on the screen.',
    'So loud in my chest.',
  ],
  sky: _lateRoom,
  gloom: .35,
  set: _myRoom,
  from: const Shot(2.0, -.6, .1, .14, 5, y: 1.5),
  to: const Shot(1.8, -.6, .35, .16, 6),
  chat: const [(0, 'a', 'Good luck on your demo teaching!')],
  act: (t, k, a, b, who) {
    final (me, phone) = _texts(
      a,
      2.2,
      -.9,
      0,
      t,
      y: .74,
      lift: _ease(.3, .4, k),
    );
    return _cut(
      actors: [me],
      bodies: [phone],
      air: k > .6 ? _hearts(t, 2.2, -.5, wide: .5) : const [],
    );
  },
);

final _luckWaiting = _verse(
  [
    'I put the phone down.',
    'I picked it up.',
    'I told myself I was not waiting.',
    'I was waiting.',
  ],
  sky: _lateRoom,
  gloom: .45,
  set: _myRoom,
  chat: const [(0, 'a', 'Good luck on your demo teaching!')],
  from: const Shot(0, 0, .3, .24, 9.5),
  to: const Shot(-.4, 0, -.1, .2, 8),
  act: _alone((c, t, k, talk) {
    // From the bed, and then up and down the room.
    const p = Offset(-1.8, .5), q = Offset(1.6, .5);
    if (t < 2.6) {
      final up = _ease(1.2, 2.4, t);
      return _sits(
        c,
        2.2,
        -.9 + .65 * up,
        0,
        t,
        y: .74 * (1 - up),
        reach: .95 * (1 - _ease(.2, 1, t)),
        nod: .2 * (1 - _ease(.6, 1.2, t)),
      ).copyWith(sit: 1 - up, knee: 1 - up);
    }
    const by = Offset(2.2, -.15);
    return _roams(
      c,
      const [
        (3.2, by),
        (6.2, p),
        (6.8, p),
        (10.2, q),
        (10.8, q),
        (14.2, p),
        (14.8, p),
        (17.0, Offset(0, .2)),
      ],
      t,
      then: .15,
    ).copyWith(
      facing: t < 3.2
          ? turnToward(0, headingOf(by, p), _ease(2.6, 3.2, t))
          : null,
    );
  }),
);

final _luckThanks = _verse(
  [
    'And then, you answered.',
    'Thanks.',
    'One word. Six letters.',
    'I have read whole books that gave me less.',
  ],
  sky: _lateRoom,
  gloom: .3,
  set: _myRoom,
  chat: const [
    (0, 'a', 'Good luck on your demo teaching!'),
    (1, 'b', 'Thanks!'),
  ],
  from: const Shot(.2, 0, -.2, .16, 6.4, y: 1.5),
  to: const Shot(0, 0, .15, .12, 4.8, y: 1.6),
  act: (t, k, a, b, who) {
    final joy = _ease(.36, .46, k);
    final (me, phone) = _texts(a, 0, .2, .15, t, lift: joy * .6);
    return _cut(
      actors: [me],
      bodies: [phone],
      air: joy > .5 ? _hearts(t, 0, .4) : const [],
    );
  },
);

final _luckThere = _verse(
  [
    'I like to think my two words were there with you,',
    'in a pocket, in a corner, behind the chalk.',
    'Small enough not to bother you.',
    'Brave enough to stay.',
  ],
  sky: _pinkRoom,
  petals: .5,
  set: _littleClass,
  from: const Shot(0, 0, 0, .2, 11, y: 1.6),
  to: const Shot(0, -.6, .25, .14, 8, y: 1.6),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _stands(
        b,
        .2,
        -1.6,
        .1 * math.sin(t * .6),
        t,
        seed: 2,
        reach: .5 + .3 * math.sin(t * 1.4),
        left: .6,
        mouth: .3 * math.sin(t * 6).abs(),
      ),
      ..._children(t),
    ],
    air: k > .6 ? _hearts(t, .2, -1.4, wide: .5) : const [],
  ),
);

final _luckAwake = _verse(
  [
    'That night I learned something strange.',
    'A thank you can keep a person awake.',
    'It can sit at the end of the bed, and swing its little feet.',
    'And in the dark, it can sound almost like a beginning.',
  ],
  sky: _lateRoom,
  gloom: .5,
  set: _myRoom,
  from: const Shot(-2, 0, .5, .16, 8.4),
  to: const Shot(-2.8, -1, .2, .08, 5.6, y: 1.8),
  act: _alone(
    (c, t, k, talk) => _stands(
      c,
      -3.0,
      -1.5,
      turnToward(_pi - .3, .5, _ease(.62, .74, k)),
      t,
      nod: -.1,
    ),
    out: (t, k) => [
      _farMoon(
        const Shot(-2.8, -1, .2, .08, 5.6, y: 1.8),
        -3.8,
        3.2,
        .2,
        .3,
        t,
      ),
    ],
    air: (t, k) => k > .7 ? _hearts(t, -3, -1.4, wide: .5) : const [],
  ),
);

/// The moon through a window: far away in the sky, where somebody who looks
/// from [seen] through ([x], [y]) of the glass finds it. [k] is how big it
/// looks there.
Body _farMoon(Shot seen, double x, double y, double k, double smile, double t) {
  final eye = RoomCamera(
    yaw: seen.yaw,
    pitch: seen.pitch,
    dist: seen.dist,
    target: V3(seen.x, seen.y, seen.z),
  ).eye;
  final way = V3(x, y, -3.2) - eye;
  const far = 9.0;
  final at = eye + way * far;
  return _moonFace(at.x, at.y, at.z, k * far, smile, t);
}

// --- three: just a smile ------------------------------------------------------------------------------

final _smileEverywhere = _verse(
  [
    'After that, I saw you everywhere.',
    'By the stairs. By the gate. At the end of the hall.',
    'Maybe you had always been there.',
    'Maybe it was my eyes that had just arrived.',
  ],
  chapter: 'Chapter Three',
  title: 'Just a Smile',
  petals: .8,
  set: _campus,
  from: const Shot(-2, 0, -.3, .1, 8, y: 1.7),
  to: const Shot(0, -1, .1, .1, 11, y: 2),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _stands(a, -2.8, .8, 1.7, t, turn: .6 * _ease(.3, .9, k)),
      _walks(b, const Offset(9, -.9), const Offset(-1.2, -2.8), 6, 32, t),
      _walks(_passer(4), const Offset(-9, -5), const Offset(9, -5), 2, 24, t),
    ],
  ),
);

final _smileHall = _verse(
  [
    'We did not stop. We did not talk.',
    'We only smiled at each other.',
    'You smiled. I smiled.',
    'And then the hall carried us away, each to our own side.',
  ],
  sky: _pinkRoom,
  petals: .4,
  set: _lockers,
  // Over his shoulder at her smile, and round to his.
  from: const Shot(-.2, 0, -1.1, .1, 6.8, y: 1.7),
  to: const Shot(.2, 0, 1.1, .1, 6.8, y: 1.7),
  act: _passBy(extra: _atLockers),
);

final _smileHeart = _verse(
  [
    'And when you were gone, my heart began to run.',
    'So fast. So loud.',
    'I was standing still,',
    'and I had never been so out of breath.',
  ],
  sky: _pinkRoom,
  nerves: .5,
  set: _lockers,
  // Where the hall has carried him.
  from: const Shot(5.6, .9, .3, .12, 6.4, y: 1.5),
  to: const Shot(5.6, .9, 0, .06, 3.6, y: 1.9),
  act: _alone(
    (c, t, k, talk) => _stands(
      c,
      5.6,
      .98,
      turnToward(_pi / 2, .1, _ease(.4, 1.6, t)),
      t,
      reach: .8,
      left: 0,
      wrap: 1,
      mouth: .4 * (.5 + .5 * math.sin(t * 6)),
      jump: .05 * math.pow(math.sin(t * 4.4).abs(), 5),
      blink: k > .7 && k < .9 ? 1 : 0,
    ),
    props: (t, k) => [_heartIn(6.35, 2.9, 1.1, .5, t)],
    air: (t, k) => _hearts(t * 1.6, 5.6, 1.2),
  ),
);

final _smileHouse = _verse(
  [
    'Three seconds. That is how long a smile takes.',
    'I lived in those three seconds all day long.',
    'I built a little house in them.',
    'I painted it pink.',
  ],
  petals: 1,
  set: _blossoms,
  from: const Shot(0, 0, -1.05, .12, 7, y: 1.7),
  to: const Shot(0, 0, 1.05, .1, 6.8, y: 1.7),
  act: _passBy(wide: 4.6),
);

final _smileClass = _verse(
  [
    'In class, the numbers swam away from me.',
    'Every page I opened had your smile on it.',
    'Every clock was slow, until the hour I might see you.',
    'And then every clock was cruel, and ran.',
  ],
  sky: _pinkRoom,
  set: _lesson,
  from: const Shot(0, .4, -.5, .2, 7.6),
  to: const Shot(0, .3, -.1, .14, 5, y: 1.5),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _atDesk(
        _sits(
          a,
          0,
          .1,
          0,
          t,
          roll: .16 * math.sin(t * .5),
          nod: -.12,
          turn: .4 * math.sin(t * .4),
        ),
        t,
        busy: 0,
      ),
      ..._classmates(t),
    ],
    air: _hearts(t, 0, .2, wide: .7),
  ),
);

final _smileKind = _verse(
  [
    'I never knew what that smile was, to you.',
    'Maybe you were only being kind.',
    'But oh, what your kindness did to me.',
    'It opened a window in a house I thought was finished.',
  ],
  sky: _pinkDusk,
  petals: .8,
  set: _campus,
  from: const Shot(1, 0, .4, .1, 6.4, y: 1.7),
  to: const Shot(1, 0, -.1, .08, 4.8, y: 1.9),
  act: _alone(
    other: true,
    (c, t, k, talk) => _stands(
      c,
      1,
      0,
      turnToward(-.9, .1, _ease(.2, .36, k)),
      t,
      seed: 2,
      roll: .1 * _ease(.3, .5, k),
      reach: .7 * _pulse(.45, .75, k),
      left: 0,
    ),
  ),
);

// --- four: every night, a message ------------------------------------------------------------------------

/// Two rooms side by side, a phone lit in each.
final _twoRooms = [
  const On('rosewall', 0, -3.4),
  const On('fancywindow', -5.4, -3.2),
  const On('fancywindow', 5.4, -3.2),
  const On('bed', -2.6, -1.7),
  const On('bed', 2.6, -1.7),
  const On('photos', -2.6, -3.2),
  const On('heartframe', 2.6, -3.2),
  const On('plushpile', 5.4, -1.6),
];

_MoonPlay _bothTexting({bool hearts = true}) => (t, k, a, b, who) {
  final (me, one) = _texts(
    a,
    -2.4,
    .1,
    .2,
    t,
    y: .74,
    lift: _ease(.4, .9, math.sin(t * .6)),
  );
  final (you, two) = _texts(
    b,
    2.4,
    .1,
    -.2,
    t,
    y: .74,
    seed: 2,
    lift: _ease(.4, .9, math.sin(t * .6 + 3)),
  );
  // Hearts go from one phone to the other and back.
  final go = (t / 3.2) % 2, f = go < 1 ? go : 2 - go;
  return _cut(
    actors: [me, you],
    bodies: [
      one,
      two,
      if (hearts)
        _heartIn(-1.6 + 3.2 * f, 1.5 + 1.1 * math.sin(f * _pi), .6, .32, t),
    ],
  );
};

final _chatMore = _verse(
  [
    'And we kept on chatting.',
    'First a little. Then a little more.',
    'Then so much that the night had to wait for us to finish.',
    'And the night, I think, did not mind.',
  ],
  chapter: 'Chapter Four',
  title: 'Every Night, a Message',
  sky: _lateRoom,
  gloom: .3,
  set: _twoRooms,
  from: const Shot(0, 0, -.25, .22, 11.5),
  to: const Shot(0, 0, .15, .16, 9.4, y: 1.5),
  act: _bothTexting(),
);

final _chatLamp = _verse(
  [
    'My phone would light up, and so would I.',
    'Such a little lamp, your name.',
    'It did not light the whole room.',
    'Only the part of me that was waiting.',
  ],
  sky: _lateRoom,
  gloom: .65,
  set: _myRoom,
  chat: const [(0, 'b', '♥'), (1, 'a', '♥')],
  from: const Shot(2, -.4, .4, .16, 6.4, y: 1.5),
  to: const Shot(2, -.4, .1, .1, 4.4, y: 1.6),
  act: (t, k, a, b, who) {
    final (me, phone) = _texts(
      a,
      2.2,
      -.9,
      .1,
      t,
      y: .74,
      lift: _ease(.7, .8, k),
    );
    return _cut(actors: [me], bodies: [phone]);
  },
);

final _chatDots = _verse(
  [
    'Somewhere under the same moon, you were typing.',
    'Three little dots, dancing on my screen.',
    'I have seen fireworks.',
    'They were never as good as those three dots.',
  ],
  sky: _lateRoom,
  gloom: .5,
  set: _yourRoom,
  chat: const [(1, 'b', '. . .')],
  from: const Shot(-1.6, -.4, -.5, .18, 7.4),
  to: const Shot(-2, -.4, -.1, .12, 5, y: 1.5),
  act: (t, k, a, b, who) {
    final (you, phone) = _texts(b, -2.2, -.9, 0, t, y: .74, seed: 2);
    return _cut(
      actors: [you],
      bodies: [phone],
      out: [
        _farMoon(
          const Shot(-2, -.4, -.3, .15, 6.2, y: 1.5),
          3.4,
          3.2,
          .2,
          .4,
          t,
        ),
      ],
    );
  },
);

final _chatBridge = _verse(
  [
    'Day after day, word after word,',
    'we built a bridge out of nothing but good nights.',
    'And every morning I would test it with one foot,',
    'and find that it could hold me.',
  ],
  sky: _pinkDusk,
  petals: .5,
  set: _twoRooms,
  from: const Shot(0, 0, .3, .16, 9, y: 1.6),
  to: const Shot(0, 0, -.2, .2, 11),
  act: _bothTexting(),
);

final _chatCloud = _verse(
  [
    'I started saving things for you.',
    'A funny thought. A pretty cloud.',
    'I used to just live my days.',
    'Now I was collecting them, to give to you.',
  ],
  petals: .8,
  set: _blossoms,
  from: const Shot(0, 0, -.4, .02, 7, y: 2),
  to: const Shot(0, 0, 0, -.06, 9, y: 3),
  act: _alone(
    (c, t, k, talk) => _stands(
      c,
      -.4,
      .4,
      .4,
      t,
      nod: -.3 * _ease(.2, .3, k) * (1 - _ease(.8, .9, k)),
      reach: 1.4 * _pulse(.25, .6, k),
      left: 0,
    ),
    props: (t, k) => [
      for (var i = 0; i < 4; i++)
        _prop(On('cloud', -9 + i * 5.4 + t * .12, -12, y: 6 + (i % 2) * 1.6)),
    ],
  ),
);

final _chatLiar = _verse(
  [
    'I told myself, we are only talking.',
    'But the heart is a bad liar.',
    'It had already moved its things to your side.',
    'And it did not ask me for permission.',
  ],
  sky: _pinkNight,
  petals: .4,
  set: _lampStreet,
  from: const Shot(0, 0, .4, .12, 8, y: 1.7),
  to: const Shot(0, 0, 0, .08, 5.4, y: 1.8),
  act: (t, k, a, b, who) {
    final (me, phone) = _texts(a, -.3, .4, .2, t, lift: _ease(.4, .5, k));
    return _cut(
      actors: [me],
      bodies: [phone, _heartIn(.9 + 3.4 * _ease(.45, .8, k), 2.3, .2, .5, t)],
    );
  },
);

// --- five: I like you ----------------------------------------------------------------------------------

final _likeBrave = _verse(
  [
    'So one day, I decided to be brave.',
    'I practiced the words a hundred times.',
    'I carried them to you like a glass of water,',
    'so full, and so afraid to spill.',
  ],
  chapter: 'Chapter Five',
  title: 'I Like You',
  petals: 1,
  set: _blossoms,
  from: const Shot(-1, 0, -.5, .14, 9, y: 1.6),
  to: const Shot(-.4, 0, 0, .1, 6.6, y: 1.6),
  act: _alone(
    (c, t, k, talk) => _walks(
      c,
      const Offset(-7, .8),
      const Offset(-.8, .3),
      3,
      24,
      t,
      then: .3,
    ),
  ),
);

final _likeSay = _verse(
  [
    'And there you were. And there went all my words.',
    'All the poems, all the practice, gone.',
    'Only the smallest ones stayed.',
    'a: I like you.',
  ],
  petals: 1,
  set: _blossoms,
  rest: 2.4,
  from: const Shot(0, 0, .3, .12, 7.6, y: 1.6),
  to: const Shot(0, 0, 0, .08, 5.2, y: 1.8),
  act: _both(
    const Offset(-1.0, .2),
    const Offset(1.0, .2),
    nodA: (k) => .24 * (1 - _ease(.7, .78, k)),
    nodB: (k) => 0,
    air: (t, k) => k > .82 ? _hearts(t, 0, .3) : const [],
  ),
);

final _likeOpen = _verse(
  [
    'The world went very quiet.',
    'Even the leaves held their breath.',
    'a: I like you, {b}. I wanted you to hear it from me.',
    'There. My heart was out in the open, with no coat on.',
  ],
  petals: .6,
  set: _blossoms,
  from: const Shot(-.4, .2, -.6, .08, 4.8, y: 1.9),
  to: const Shot(.4, .2, -.25, .08, 4.4, y: 1.9),
  act: (t, k, a, b, who) {
    // He holds it out to her in both hands.
    final (me, heart) = _heartOf(
      _stands(a, -1, .2, _pi / 2 - .3, t, talk: who == 'a'),
      .46 * _ease(.3, .42, k),
      t,
      take: _ease(.24, .32, k),
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          1,
          .2,
          -_pi / 2,
          t,
          seed: 2,
          talk: who == 'b',
          nod: .12 * _ease(.6, .7, k),
        ),
      ],
      bodies: [if (k > .3) heart],
    );
  },
);

final _likeOne = _verse(
  [
    'I was not asking for the sky.',
    'I only wanted you to know',
    'that somewhere in this loud and busy world,',
    'there was one heart that went quiet when you came.',
  ],
  sky: _pinkDusk,
  petals: .8,
  set: _blossoms,
  from: const Shot(.8, .2, .5, .06, 4.2, y: 2),
  to: const Shot(.8, .2, .15, .06, 3.6, y: 2),
  act: _both(
    const Offset(-1.0, .2),
    const Offset(1.0, .2),
    fb: -.7,
    nodB: (k) => .16 * _pulse(.2, .8, k),
    air: (t, k) => _hearts(t, 1, .4, wide: .6),
  ),
);

final _likeGo = _verse(
  [
    'And then, after all that fear,',
    'the softest thing happened.',
    'We began to go out, you and I.',
    'Two schoolmates, on the same side of the road at last.',
  ],
  sky: _pinkDusk,
  petals: 1,
  from: const Shot(0, 0, .3, .12, 9, y: 1.7),
  to: const Shot(0, 0, 0, .1, 6.4, y: 1.7),
  road: _Road.toUs(),
  act: _stroll(hearts: true),
);

// --- six: our dates --------------------------------------------------------------------------------------

final _dateHours = _verse(
  [
    'Our dates. How do I put them in a poem?',
    'A poem has an end. Those days did not.',
    'We were always so happy.',
    'So happy that the hours tripped over each other.',
  ],
  chapter: 'Chapter Six',
  title: 'Our Dates',
  petals: 1,
  from: const Shot(0, 0, -.35, .12, 8.4, y: 1.7),
  to: const Shot(0, 0, .15, .1, 6.2, y: 1.7),
  road: _Road.toUs(pace: 1.7),
  act: _stroll(hearts: true),
);

final _dateLaugh = _verse(
  [
    'And the laughter. Oh, the laughter.',
    'b: Stop it! I can not breathe!',
    'a: I did not even say anything!',
    'We laughed at nothing, and nothing was so funny.',
    'I would say one word, and you would fall apart like petals.',
  ],
  petals: 1,
  set: _parkLights,
  from: const Shot(0, 0, .35, .12, 6.8, y: 1.6),
  to: const Shot(0, 0, -.15, .1, 5.2, y: 1.7),
  act: (t, k, a, b, who) => _cut(
    actors: [
      for (final (i, c) in [a, b].indexed)
        _stands(
          c,
          i == 0 ? -1.05 : 1.05,
          .2,
          i == 0 ? 1.1 : -1.1,
          t,
          seed: i * 2.0,
          bend: .3 * _ease(-.2, .9, math.sin(t * 1.1 + i * 1.6)),
          mouth: .55 + .35 * math.sin(t * 9 + i),
          jump: .06 * math.sin(t * 9 + i * 2).abs(),
          reach: .5,
          wrap: .9,
          blink: math.sin(t * 1.1 + i * 1.6) > .3 ? 1 : 0,
        ),
    ],
    air: _hearts(t, 0, .2),
  ),
);

final _dateDoor = _verse(
  [
    'And there was Hiromitsu.',
    'Our Japanese restaurant. Our little corner of the world.',
    'a: After you.',
    'b: Are you hungry?',
    'a: Always, when I am with you. I think it is the happiness.',
  ],
  sky: _pinkDusk,
  petals: .7,
  set: _hiroFront,
  from: const Shot(0, -2, -.35, .12, 15, y: 3),
  to: const Shot(0, -.6, .1, .1, 8, y: 2),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7, 2.2),
        const Offset(-1.2, .2),
        .4,
        11,
        t,
        then: 1.2,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-4.6, 1.0),
        const Offset(.7, .1),
        .4,
        10,
        t,
        then: -1.2,
        talk: who == 'b',
      ),
    ],
  ),
);

final _dateSoup = _verse(
  [
    'Warm soup. Warm lights. Warm you.',
    'The steam went up before us like a soft curtain,',
    'and there beside me, you were smiling.',
    'I forgot to eat. The noodles did not forgive me.',
  ],
  sky: _pinkRoom,
  set: _hiroRoom,
  from: const Shot(0, 0, .4, .26, 9, y: 1.2),
  to: const Shot(0, -.4, 0, .18, 5.6, y: 1.2),
  act: _dine(),
);

final _dateView = _verse(
  [
    'b: Why are you looking at me?',
    'a: I am looking at my favorite view.',
    'b: We are inside a restaurant.',
    'a: I know.',
    'And you hid your face, and the whole room turned pink.',
  ],
  sky: _pinkRoom,
  pink: 1,
  set: _hiroRoom,
  from: const Shot(0, -.6, -.35, .16, 5.4, y: 1.3),
  to: const Shot(.2, -.9, -.1, .12, 4.2, y: 1.4),
  act: _dine(),
);

final _dateHome = _verse(
  [
    'Some people travel far to find a place that feels like home.',
    'Mine had a small table, two cups of tea,',
    'and you, right beside me, on my left.',
    'I would order that evening again, and again, and again.',
  ],
  sky: _lateRoom,
  gloom: .25,
  set: _hiroRoom,
  from: const Shot(0, 0, .1, .2, 5.6, y: 1.2),
  to: const Shot(0, 0, -.4, .3, 8.6, y: 1.2),
  act: _dine(cheers: true),
);

final _dateCinema = _verse(
  [
    'And we loved the cinema, you and I.',
    'Two tickets, one popcorn, and the lights going down.',
    'You always sit on my left.',
    'I think it is because my heart is on that side.',
  ],
  sky: _filmDark,
  pink: .5,
  gloom: .35,
  set: _filmRows,
  flash: _screenLight,
  from: const Shot(0, -1, -.3, .14, 8.6, y: 1.8),
  to: const Shot(0, 0, .08, .08, 4.8, y: 1.6),
  act: _atFilm(rest: (k) => _ease(.8, .92, k)),
);

final _dateFilm = _verse(
  [
    'I could not tell you how the movies ended.',
    'b: You are not even watching!',
    'a: I am. I am watching you.',
    'Of all the stories in that room, ours was the one I followed.',
  ],
  sky: _filmDark,
  pink: .5,
  gloom: .3,
  set: _filmScreen,
  flash: _screenLight,
  from: const Shot(0, -3, .2, .1, 9.4, y: 2.6),
  to: const Shot(0, -1, -.1, .1, 6.2, y: 2.0),
  act: _atFilm(back: true, rest: (k) => _ease(.8, .92, k)),
);

final _dateSong = _verse(
  [
    'I learned you slowly, the way you learn a song.',
    'First the chorus: your laugh.',
    'Then the quiet parts, the ones you do not sing for everyone.',
    'Now I know it by heart, and still I ask you to start again.',
  ],
  sky: _pinkDusk,
  petals: 1,
  set: _blossoms,
  from: const Shot(0, 0, .4, .12, 7.6, y: 1.4),
  to: const Shot(0, 0, 0, .1, 5, y: 1.4),
  act: _onBench(),
);

final _dateDance = _verse(
  [
    'With you, even walking was a kind of dancing.',
    'Even silence had a melody.',
    'We were not going anywhere.',
    'We had already arrived.',
  ],
  sky: _pinkNight,
  petals: .6,
  set: _parkLights,
  from: const Shot(0, 0, -.4, .14, 9, y: 1.8),
  to: const Shot(0, 0, .3, .1, 6.6, y: 1.7),
  act: _holds(Interaction.dance),
);

final _dateFive = _verse(
  [
    'They say time flies when you are happy.',
    'I say it does worse. It disappears.',
    'a: Five more minutes?',
    'b: Five more minutes.',
    'It was never five minutes.',
  ],
  sky: _pinkDusk,
  petals: .5,
  set: _parkLights,
  from: const Shot(0, 0, .2, .1, 6.4, y: 1.5),
  to: const Shot(0, 0, -.1, .06, 5, y: 1.6),
  act: _onBench(rest: (k) => _ease(.7, .85, k)),
);

final FilmShot _dateFair = _verse(
  [
    'And some nights, there was the fair.',
    'The music, the lights, the sweet smell of sugar,',
    'and people everywhere, all of them looking up.',
    'b: Look! It is about to start!',
    'a: Come here. On my left, where you belong.',
  ],
  sky: _pinkNight,
  stars: .8,
  set: _fairLights,
  from: const Shot(-1.4, -1, -.3, .1, 12, y: 2.6),
  to: const Shot(0, 0, .1, .08, 6.4, y: 1.7),
  act: (t, k, a, b, who) => _cut(
    actors: [..._takeSeats(a, b, t, who), ..._crowd(t + 4, n: 6)],
    bodies: [_farWheel(7.6, 9.4, -15, 7.4, t)],
  ),
);

final FilmShot _dateSky = _verse(
  [
    'And then the whole sky opened,',
    'in pink, and gold, and blue.',
    'Everybody looked up. Everybody said: oh.',
    'And you took my hand, and held on.',
  ],
  sky: _pinkNight,
  stars: .5,
  pink: .5,
  rest: 3.4,
  set: _skyMeadow,
  flash: _displayLight,
  from: const Shot(0, -2, .12, .06, 9.4, y: 3.2),
  to: const Shot(0, -2, -.06, -.03, 7.4, y: 3.7),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _sits(a, .76, .1, _pi, t, nod: -.3, reach: .35, roll: -.1 * k),
      _sits(
        b,
        -.76,
        .1,
        _pi,
        t,
        seed: 2,
        nod: -.34,
        reach: .35,
        roll: .24 * _ease(.55, .7, k),
      ),
      for (final (i, (x, z, who)) in const [
        (-5.76, -.6, 1),
        (-4.24, -.6, 4),
        (4.24, -.6, 5),
        (5.76, -.6, 8),
      ].indexed)
        _sits(
          _passer(who),
          x,
          z,
          _pi + (x < 0 ? -.1 : .1),
          t,
          seed: i * 1.7,
          nod: -.3,
          mouth: .5 * _ease(.5, .9, math.sin(t * .9 + i)),
        ),
      for (final (i, (x, z)) in const [
        (-3.3, -3.2),
        (3.0, -3.4),
        (4.4, -3.8),
      ].indexed)
        _stands(
          i == 1 ? _kid(4) : _passer(i + 2),
          x,
          z,
          _pi,
          t,
          seed: i * 2.0,
          nod: -.34,
          arms: i == 1 ? .8 * _ease(.2, .7, math.sin(t * 1.2)) : 0,
          jump: i == 1 ? .1 * math.sin(t * 5).abs() : 0,
        ).copyWith(size: i == 1 ? _childSize : 1),
    ],
    bodies: _display(t, last: _dateSky.seconds - 4.2),
  ),
);

final _dateEyes = _verse(
  [
    'I looked to my left.',
    'And there it was, every single light,',
    'falling softly into your eyes.',
    'They all watched the sky that night. I watched you.',
  ],
  sky: _pinkNight,
  stars: .8,
  petals: .3,
  set: _fairLights,
  flash: _displayLight,
  from: const Shot(.1, 0, .3, .06, 5.6, y: 1.6),
  to: const Shot(.2, 0, -.12, .05, 3.9, y: 1.75),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _sits(
        a,
        -.76,
        -.05,
        0,
        t,
        nod: -.24 * (1 - _ease(.08, .16, k)),
        turn: .85 * _ease(.08, .16, k),
        roll: -.16 * _ease(.72, .82, k),
      ),
      _sits(
        b,
        .76,
        -.05,
        0,
        t,
        seed: 2,
        // Up at the sky, then into his eyes, then her head on his shoulder.
        nod: -.3 * (1 - _ease(.5, .58, k)),
        turn: -.85 * _pulse(.5, .8, k),
        roll: .3 * _ease(.74, .84, k),
        mouth: .3 * _pulse(.1, .3, k),
      ),
      for (final (i, (x, z)) in const [
        (-4.6, -2.0),
        (-3.2, -2.3),
        (3.4, -2.2),
        (4.8, -1.9),
      ].indexed)
        _stands(
          _passer(i * 3 + 1),
          x,
          z,
          0,
          t,
          seed: i * 1.9,
          nod: -.3,
          mouth: .4 * _ease(.5, .9, math.sin(t * .9 + i)),
        ),
    ],
    bodies: [_farWheel(7.6, 9.4, -15, 7.4, t + 60)],
    air: k > .5 ? _hearts(t, 0, 0, wide: .7) : const [],
  ),
);

final _dateHands = _verse(
  [
    'I used to think that happiness was a big thing.',
    'A mountain. A trophy. A crowd shouting my name.',
    'Then I walked beside you with nothing in my hands,',
    'and I had never carried so much.',
  ],
  sky: _pinkNight,
  petals: .4,
  from: const Shot(0, 0, .25, .1, 7.4, y: 1.7),
  to: const Shot(0, 0, -.1, .08, 5.4, y: 1.8),
  road: _Road.toUs(pace: 1.2, beside: const ['lamppost', 'cherry'], every: 8),
  act: _stroll(),
);

final _dateFell = _verse(
  [
    'If someone asks me what we did on those dates,',
    'I have no big story to tell them.',
    'We ate. We walked. We laughed.',
    'And somewhere in between, I fell,',
    'and I never hit the ground.',
  ],
  petals: 1,
  set: _blossoms,
  from: const Shot(0, 0, -.3, .1, 6, y: 1.7),
  to: const Shot(0, 0, .2, .02, 9, y: 2.6),
  act: _holds(Interaction.twirl),
);

// --- seven: caps in the air ---------------------------------------------------------------------------------

final _capsDay = _verse(
  [
    'Then came the day we had worked for, year after year.',
    'We graduated.',
    'All the late nights, all the tired mornings,',
    'folded into one paper, tied with one ribbon.',
  ],
  chapter: 'Chapter Seven',
  title: 'Caps in the Air',
  petals: .8,
  set: _campus,
  from: const Shot(0, -2, -.4, .14, 14, y: 2.6),
  to: const Shot(0, 0, 0, .1, 7.6, y: 1.8),
  act: _both(
    const Offset(-.8, .2),
    const Offset(.8, .2),
    fa: .15,
    fb: -.15,
    wearA: _gowned,
    wearB: _gowned,
    extra: _others,
    props: (t, k) => [
      _capOn(-.8, .2, .15),
      _capOn(.8, .2, -.15),
      ..._othersCaps(t),
    ],
  ),
);

/// A thing on its way from [a] to [b].
Body _between(Body a, Body b, double k) => Body([
  for (final (i, p) in a.polys.indexed)
    p.moved((_middle(b) - _middle(a)) * k)..of = b.polys[i].of,
]);

V3 _middle(Body o) {
  var m = const V3(0, 0, 0);
  for (final p in o.polys) {
    m = m + V3(p.pts[0] + p.pts[6], p.pts[1] + p.pts[7], p.pts[2] + p.pts[8]);
  }
  return m * (.5 / o.polys.length);
}

/// Across the stage for the scroll, out of the dean's hand and to the heart,
/// while the other one of the two looks on and claps.
_MoonPlay _crosses({required bool other}) => (t, k, a, b, who) {
  final c = _gowned(other ? b : a), rest = _gowned(other ? a : b);
  final p = _walks(
    c,
    const Offset(-6, -.9),
    const Offset(-.3, -.9),
    1,
    9,
    t,
    then: _pi / 2,
  );
  // Both hands out for it, then it comes to the chest and stays there.
  final asks = _ease(9.2, 10.2, t), got = _ease(10.4, 11, t);
  final mine = _ease(11.2, 12.2, t);
  final front = _ease(12, 12.8, t), glad = _ease(13, 13.8, t);
  final face = turnToward(p.facing, 0, front);
  final (own, scroll) = _inHands(
    t < 9.2
        ? p.copyWith(pos: V3(p.pos.x, .5 + p.pos.y, p.pos.z))
        : _stands(
            c,
            p.pos.x,
            p.pos.z,
            face,
            t,
            y: .5,
            mouth: .35 * glad,
            roll: .08 * math.sin(t * 1.4) * glad,
            turn: .5 * math.sin(t * .8) * glad,
          ),
    'scroll',
    take: asks,
    up: -.05 * (1 - mine) + .06 * glad,
    out: .06 * (1 - mine),
  );
  final (dean, given) = _inHands(
    _stands(
      _dean,
      1.45,
      -.9,
      turnToward(-_pi / 2, -.7, _ease(12, 13, t)),
      t,
      y: .5,
      seed: 3,
      // Afterwards he claps too.
      reach: .8 * _ease(12, 12.6, t),
      wrap: (.6 + .3 * math.sin(t * 9).abs()) * _ease(12, 12.6, t),
      nod: .16 * _pulse(9.6, 11.6, t),
    ),
    'scroll',
    take: _ease(8.4, 9.2, t) * (1 - _ease(11, 11.6, t)),
    out: .06,
    up: -.05,
  );
  final waits = _inHands(
    _stands(
      rest,
      4.3,
      -.9,
      -1.0,
      t,
      y: .5,
      seed: 2,
      roll: .12 * _ease(.5, .7, k),
      turn: -.4,
      mouth: .2 * _ease(.5, .7, k),
    ),
    'scroll',
  );
  return _cut(
    actors: [
      own,
      dean,
      if (other)
        // In the first row, on his feet as soon as she has it.
        _stands(
          rest,
          -2.2,
          3.4,
          _pi,
          t,
          y: .74 * (1 - _ease(12.4, 13.2, t)),
          sit: 1 - _ease(12.4, 13.2, t),
          knee: 1 - _ease(12.4, 13.2, t),
          reach: .35 + .55 * _ease(12.6, 13.4, t),
          wrap: .4 + _ease(12.6, 13.4, t) * (.2 + .3 * math.sin(t * 9).abs()),
          jump: .1 * math.sin(t * 5).abs() * _ease(13.4, 14, t),
        )
      else
        // Up there already, with hers, and with eyes for him only.
        waits.$1,
      ..._audience(t, 12.4, first: !other),
    ],
    bodies: [
      _capOn(p.pos.x, p.pos.z, face, y: .5),
      _capOn(1.45, -.9, turnToward(-_pi / 2, -.7, _ease(12, 13, t)), y: .5),
      if (other)
        _capOn(-2.2, 3.4, _pi, y: -.04 * (1 - _ease(12.4, 13.2, t)))
      else ...[
        _capOn(4.3, -.9, -1.0, y: .5),
        waits.$2,
      ],
      ..._audienceCaps(first: !other),
      // Out of his hands into the other two.
      if (t > 9.2 && got < 1) _between(given, scroll, got),
      if (got >= 1) scroll,
    ],
    air: t > 13.4 ? _sparkle(t, -.3, -1.4) : const [],
  );
};

final _capsTeacher = _verse(
  [
    'You, in Education. A teacher.',
    'I watched you cross that stage,',
    'and I thought of all the children who did not know it yet:',
    'the best part of their day was on its way.',
  ],
  sky: _pinkRoom,
  petals: .6,
  set: _capsSeats,
  from: const Shot(-1, 0, .3, .16, 11, y: 2.4),
  to: const Shot(.5, -.5, 0, .08, 4.3, y: 2.3),
  act: _crosses(other: true),
);

final _capsCoder = _verse(
  [
    'And I, in Computer Science.',
    'I had learned a hundred ways to make a machine say hello.',
    'But the only hello I ever wanted',
    'was there in a cap and gown, smiling at me.',
  ],
  sky: _pinkRoom,
  petals: .6,
  set: _capsSeats,
  later: true,
  from: const Shot(-.6, 0, -.3, .16, 11, y: 2.4),
  to: const Shot(1.5, -.6, -.12, .08, 4.0, y: 2.3),
  act: _crosses(other: false),
);

final _capsHug = _verse(
  [
    'a: We did it!',
    'b: We really did it!',
    'You would open minds, and I would open laptops.',
    'And on that day, we both just opened our arms.',
  ],
  petals: 1,
  set: _campus,
  from: const Shot(0, 0, .3, .12, 7.6, y: 1.7),
  to: const Shot(0, 0, -.1, .1, 5.6, y: 1.7),
  act: _holds(
    Interaction.hug,
    spin: true,
    wearA: _gowned,
    wearB: _gowned,
    extra: _others,
    props: (t, k) => _othersCaps(t),
  ),
);

final _capsPicture = _verse(
  [
    'We took a picture together.',
    'b: Come closer.',
    'a: Like this?',
    'b: Closer.',
    'And the whole world said: smile.',
  ],
  petals: .4,
  set: _campus,
  from: const Shot(0, 0, .1, .1, 7.4, y: 1.7),
  to: const Shot(0, 0, 0, .06, 4.6, y: 1.8),
  flash: _pictureFlash,
  act: (t, k, a, b, who) {
    // Out of each other's arms, and side by side for the picture.
    final near = .1 * _ease(.3, .4, k) + .1 * _ease(.62, .7, k);
    final xa = -.92 + near, xb = .92 - near;
    return _cut(
      actors: [
        _stands(
          _gowned(a),
          xa,
          .4,
          .1,
          t,
          talk: who == 'a',
          roll: -.14 * _ease(.62, .7, k),
          // At each other, as in the picture.
          turn: .8 * _ease(.8, .88, k),
        ),
        _stands(
          _gowned(b),
          xb,
          .4,
          -.1,
          t,
          seed: 2,
          talk: who == 'b',
          roll: .14 * _ease(.62, .7, k),
          turn: -.8 * _ease(.8, .88, k),
        ),
        ..._others(t),
      ],
      bodies: [_capOn(xa, .4, .1), _capOn(xb, .4, -.1), ..._othersCaps(t)],
      air: k > .85 ? _hearts(t, 0, .4) : const [],
    );
  },
);

/// The camera goes off on the last word.
double _pictureFlash(double t) {
  final k = t - (_capsPicture.seconds - 2.6);
  return k < 0 ? 0 : .6 * math.exp(-k * 3);
}

final _capsPhoto = _verse(
  [
    'Here it is.',
    'Look at us. Look at those two.',
    'They have no idea how much more is coming.',
    'But see how they look at each other. I think they knew.',
  ],
  photo: true,
  rest: 4,
  sky: _pinkDusk,
  petals: 1,
  pink: 1,
  set: _blossoms,
  from: const Shot(0, 0, .1, .02, 11, y: 3),
  to: const Shot(0, 0, -.1, .02, 10, y: 3),
  act: (t, k, a, b, who) => _cut(air: _hearts(t, 0, 0, wide: 3)),
);

final _capsPaper = _verse(
  [
    'A picture is a small thing. It is only paper and light.',
    'But I have kept whole years inside that one.',
    'When a day is hard, I open it,',
    'and there we are, still smiling, still holding on.',
  ],
  sky: _lateRoom,
  gloom: .35,
  set: _myRoom,
  from: const Shot(1.6, -.4, -.4, .16, 6.4, y: 1.5),
  to: const Shot(2, -.6, 0, .1, 4.4, y: 1.5),
  act: (t, k, a, b, who) {
    final (me, picture) = _inHands(
      _sits(a, 2.2, -.9, 0, t, nod: .22),
      'letter',
    );
    return _cut(
      actors: [me],
      bodies: [picture],
      air: k > .6 ? _hearts(t, 2.2, -.4, wide: .5) : const [],
    );
  },
);

final _capsSky = _verse(
  [
    'Up went our caps, into the sky.',
    'And up went my heart, right behind them.',
    'The caps came down again.',
    'My heart did not.',
  ],
  petals: 1,
  set: _campus,
  from: const Shot(0, 0, .2, .04, 8, y: 2.2),
  to: const Shot(0, 0, -.15, -.02, 13, y: 4),
  act: (t, k, a, b, who) {
    double fly(double from) {
      final s = t - from;
      return s < 0 ? 0 : math.max(0, 6.4 * s - 1.05 * s * s);
    }

    return _cut(
      actors: [
        for (final (i, c) in [a, b].indexed)
          _stands(
            _gowned(c),
            i == 0 ? -1.42 : 1.42,
            .2,
            i == 0 ? .15 : -.15,
            t,
            seed: i * 2.0,
            arms: .95 * _ease(1.6, 2.2, t),
            mouth: .6 * _ease(1.6, 2.2, t),
            nod: -.3,
            jump:
                .5 *
                math.sin(t * 4 + i).abs() *
                _ease(1.6, 2.2, t) *
                (1 - _ease(12, 14, t)),
          ),
        ..._others(t, cheer: 1.8),
      ],
      bodies: [
        for (final (i, x) in [-1.42, 1.42].indexed)
          _prop(
            On(
              'mortarboard',
              x +
                  (fly(2.0 + i * .2) > 0
                      ? .3 * (t - 2) * (i == 0 ? -.4 : .4)
                      : 0),
              .2,
              y: 2.62 + fly(2.0 + i * .2),
              r: t * (fly(2.0 + i * .2) > 0 ? 2 : 0),
            ),
          ),
        ..._othersCaps(t, cheer: 1.8),
        _heartIn(0, 2.4 + 5.6 * _ease(.3, .9, k), .4, .8, t),
      ],
      air: _sparkle(t, 0, .2),
    );
  },
);

// --- eight: the moon smiled ----------------------------------------------------------------------------------

final _nightKept = _verse(
  [
    'And now, the night I keep in the safest place.',
    'It was after our date.',
    'The streets were quiet. The lamps were soft.',
    'And it was time to go home.',
  ],
  chapter: 'Chapter Eight',
  title: 'The Moon Smiled',
  sky: _pinkNight,
  stars: .8,
  from: const Shot(0, 0, -.3, .06, 10, y: 2.6),
  to: const Shot(0, 0, .1, .08, 7, y: 1.9),
  road: _Road.toUs(pace: 1.1, beside: const ['lamppost', 'cherry'], every: 8),
  act: _stroll(props: (t, k) => [_moonFace(5, 9, -26, 1.1, .1, t)]),
);

final _nightSlower = _verse(
  [
    'I never liked those words. Time to go home.',
    'We walked slowly, like thieves,',
    'stealing one more minute, and one more, and one more.',
    'b: It is getting late.',
    'a: I know. Walk slower.',
  ],
  sky: _pinkNight,
  stars: .8,
  from: const Shot(0, 0, .3, .1, 6.6, y: 1.7),
  to: const Shot(0, 0, 0, .08, 5, y: 1.8),
  road: _Road.toUs(pace: .75, beside: const ['lamppost', 'cherry'], every: 8),
  act: _stroll(glance: .6),
);

final _nightWait = _verse(
  [
    'a: {b}, wait.',
    'b: What is it?',
    'My hands were cold. My heart was a drum.',
    'There was something in me that had grown too big to carry alone.',
  ],
  sky: _pinkNight,
  stars: .8,
  nerves: .25,
  set: _lampStreet,
  from: const Shot(0, 0, .35, .12, 8, y: 1.7),
  to: const Shot(-.2, 0, .1, .08, 5.4, y: 1.8),
  act: _both(
    const Offset(-1.0, .3),
    const Offset(1.0, .3),
    nodA: (k) => .2 * _pulse(.3, .9, k),
  ),
);

final _nightLove = _verse(
  [
    'a: I love you.',
    'a: I love you with all of my heart.',
    'a: Not a piece of it. Not the easy part. All of it.',
    'And then I stopped,',
    'because there was nothing left in me to say.',
  ],
  sky: _pinkNight,
  stars: .8,
  set: _lampStreet,
  begin: 2.4,
  from: const Shot(-.5, .3, .75, .06, 4.6, y: 1.9),
  to: const Shot(-.3, .3, .5, .06, 3.8, y: 2),
  act: _both(
    const Offset(-.85, .3),
    const Offset(.85, .3),
    hands: .5,
    air: (t, k) => k > .3 ? _hearts(t, 0, .3, wide: .8) : const [],
  ),
);

final _nightListen = _verse(
  [
    'One second. Two seconds.',
    'I could hear every lamp on that street.',
    'I could hear the whole sky lean in to listen.',
    'And then, you looked at me.',
  ],
  sky: _pinkNight,
  stars: .9,
  set: _lampStreet,
  from: const Shot(.4, .3, -.75, .06, 4.4, y: 1.9),
  to: const Shot(.5, .3, -.5, .06, 3.4, y: 2.05),
  act: _both(
    const Offset(-.85, .3),
    const Offset(.85, .3),
    hands: .5,
    nodB: (k) => .3 * (1 - _ease(.78, .88, k)),
  ),
);

final _nightToo = _verse(
  [
    'b: I love you too.',
    'You love me too.',
    'Four small words.',
    'I have been living inside them ever since.',
  ],
  sky: _pinkNight,
  stars: 1,
  petals: .8,
  set: _lampStreet,
  begin: 2.2,
  from: const Shot(.5, .3, -.5, .06, 3.6, y: 2),
  to: const Shot(0, .2, 0, .1, 6.6, y: 1.8),
  act: _both(
    const Offset(-.85, .3),
    const Offset(.85, .3),
    hands: .5,
    air: (t, k) => _hearts(t, 0, .3, wide: 1.2),
  ),
);

final _moonSmiles = _verse(
  [
    'And I promise you, that night,',
    'the moon smiled for us.',
    'Not for the city. Not for the sea.',
    'For us.',
  ],
  sky: _pinkNight,
  stars: 1,
  petals: .6,
  rest: 3.4,
  set: _moonStreet,
  from: const Shot(0, 0, 0, .02, 10, y: 3),
  to: const Shot(0, 0, 0, -.02, 13, y: 4.2),
  act: (t, k, a, b, who) {
    final m = _holds(Interaction.hug)(t + 3.4, k, a, b, who);
    return _cut(
      actors: m.actors,
      bodies: [_moonFace(0, 9.4, -20, 1.9, _ease(.26, .46, k), t)],
      air: m.air,
      out: m.out,
    );
  },
);

final _nightSilver = _verse(
  [
    'It had seen a million lovers, that old moon.',
    'It had heard a million promises.',
    'But it came a little closer for ours,',
    'and turned the whole street silver and pink.',
  ],
  sky: _pinkNight,
  stars: 1,
  petals: 1,
  pink: 1,
  set: _moonStreet,
  from: const Shot(0, 0, .3, .04, 10, y: 3),
  to: const Shot(0, 0, -.2, .02, 10, y: 3.6),
  act: _holds(
    Interaction.dance,
    near: true,
    props: (t, k) => [_moonFace(0, 9, -21 + 4 * k, 1.8, 1, t)],
  ),
);

final _nightThanks = _verse(
  [
    'I do not remember how I got home.',
    'I think my feet knew the way, and my heart had wings.',
    'I only remember looking up, and saying thank you.',
    'And the moon, like you once did, answered with a smile.',
  ],
  sky: _pinkNight,
  stars: 1,
  from: const Shot(0, 0, .2, .06, 7, y: 2),
  to: const Shot(0, 0, 0, 0, 11, y: 3.4),
  road: _Road.toUs(pace: 1.9, beside: const ['lamppost', 'cherry'], every: 8),
  act: (t, k, a, b, who) {
    final m = _stroll(
      alone: true,
      props: (t, k) => [_moonFace(0, 9.6, -24, 1.8, 1, t)],
    )(t, k, a, b, who);
    return _cut(
      actors: [
        for (final p in m.actors)
          Actor(
            config: p.config,
            pos: p.pos,
            swing: p.swing,
            jump: p.jump * 3,
            arms: .3 + .3 * math.sin(t * 2).abs(),
            nod: -.2,
            blink: p.blink,
          ),
      ],
      bodies: m.bodies,
      air: _hearts(t, 0, .2),
    );
  },
);

// --- nine: our first jobs --------------------------------------------------------------------------------------

final _workNews = _verse(
  [
    'We kept on celebrating.',
    'Every win, small or big, had both our names on it.',
    'b: I got the job!',
    'a: Me too! I got mine!',
    'Our first work. Our very first.',
  ],
  chapter: 'Chapter Nine',
  title: 'Our First Work',
  petals: 1,
  set: _blossoms,
  from: const Shot(0, 0, .35, .14, 9, y: 1.8),
  to: const Shot(0, 0, 0, .1, 6.4, y: 1.8),
  act: _holds(Interaction.cheer),
);

final _workTeacher = _verse(
  [
    'There you were, on your first day.',
    'The same person I once wished good luck.',
    'I did not need to wish it anymore.',
    'You had become the luck.',
  ],
  sky: _pinkRoom,
  petals: .5,
  set: [..._classroom, ..._cushions(.2, -1.5)],
  from: const Shot(0, 0, .25, .2, 10.4, y: 1.6),
  to: const Shot(0, -1, 0, .12, 6.6, y: 1.7),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _stands(
        _teacher(b),
        .2,
        -1.6,
        .15 * math.sin(t * .6),
        t,
        seed: 2,
        reach: .6 + .3 * math.sin(t * 1.3),
        right: .3,
        mouth: .35 * math.sin(t * 6).abs(),
        // Down to the one who has painted something for her.
        turn: .75 * _pulse(.45, .95, k),
        nod: .3 * _pulse(.45, .95, k),
      ),
      ..._storyCircle(.2, -1.5, t),
      _stands(
        _kid(0),
        1.5,
        -.75,
        -2.2,
        t,
        seed: 6,
        reach: .95,
        wrap: .55,
        nod: -.3,
        jump: .08 * math.sin(t * 5).abs() * _pulse(.45, .95, k),
        mouth: .4 * _pulse(.45, .95, k),
      ).copyWith(size: _childSize),
    ],
    bodies: [_prop(const On('letter', 1.23, -.95, y: .98, r: -2.2, k: .9))],
    air: _sparkle(t, .2, -1.6),
  ),
);

final _deskByDay = [
  ..._office,
  const On('worktable', 0, 0),
  const On('laptop', 0, .1, y: 1, r: _pi),
  const On('chair', 0, -1),
];

final _deskByNight = [
  for (final o in _deskByDay)
    o.id == 'daywindow' ? const On('fancywindow', 3.6, -3.2) : o,
];

final _workCoder = _verse(
  [
    'And I sat down in front of a bright screen,',
    'a little proud, a little scared,',
    'writing code for people I would never meet,',
    'and thinking of the one I could not wait to meet after.',
  ],
  sky: _pinkRoom,
  set: _deskByDay,
  from: const Shot(0, 0, -.6, .2, 8),
  to: const Shot(0, -.4, -.2, .14, 5.2, y: 1.5),
  act: _alone(
    (c, t, k, talk) => _atDesk(
      _sits(_coder(c), 0, -1, 0, t, nod: .16 - .24 * _ease(.72, .8, k)),
      t,
      busy: 1 - _ease(.72, .76, k),
    ),
    air: (t, k) => k > .75 ? _hearts(t, 0, -.4, wide: .6) : const [],
  ),
);

final _workCheers = _verse(
  [
    'b: To our first work.',
    'a: To you.',
    'b: To us.',
    'Two cups touched. It was a very small sound.',
    'It was the sound of a life beginning.',
  ],
  sky: _pinkRoom,
  set: _hiroRoom,
  from: const Shot(0, 0, -.35, .24, 7.6, y: 1.2),
  to: const Shot(0, 0, .05, .18, 5, y: 1.3),
  act: _dine(cheers: true, wearA: _coder, wearB: _teacher),
);

final _workDreams = _verse(
  [
    'We used to be two students with nothing but dreams.',
    'Now the dreams had name tags, and alarm clocks.',
    'We were growing up.',
    'And we were doing it together.',
  ],
  sky: _pinkDusk,
  petals: .7,
  from: const Shot(0, 0, .3, .1, 7.4, y: 1.7),
  to: const Shot(0, 0, 0, .08, 5.6, y: 1.8),
  road: _Road.toUs(),
  act: _stroll(hearts: true, wearA: _coder, wearB: _teacher),
);

// --- ten: tired --------------------------------------------------------------------------------------------------

final _tiredHeavy = _verse(
  [
    'But nobody tells you this part.',
    'Dreams are heavy, when you carry them every day.',
    'Some days, your work was too much.',
    'Some days, the stress sat on your shoulders like rain.',
  ],
  chapter: 'Chapter Ten',
  title: 'Tired',
  sky: _greyNight,
  pink: .35,
  gloom: .6,
  set: [
    ..._classroom,
    const On('worktable', 0, .2),
    const On('papers', -.9, .2, y: 1),
    const On('papers', -.9, .2, y: 1.5, r: .3),
    const On('papers', .95, .1, y: 1, r: .2),
    const On('chair', 0, -.8),
  ],
  from: const Shot(0, 0, .5, .24, 9),
  to: const Shot(0, 0, .1, .16, 5.2, y: 1.5),
  act: _alone(
    other: true,
    (c, t, k, talk) => _atDesk(
      _sits(
        _teacher(c),
        0,
        -.8,
        0,
        t,
        seed: 2,
        nod: .2 + .25 * _ease(.5, .62, k),
        blink: k > .64 ? 1 : 0,
      ),
      t * .5,
      busy: 1 - _ease(.5, .6, k),
    ),
  ),
);

final _tiredLight = _verse(
  [
    'I saw it in your eyes, before you said a word.',
    'That light I love, turned down low.',
    'You smiled for everybody, all day long,',
    'and when you got to me, there was only a little left.',
  ],
  sky: _greyNight,
  pink: .35,
  gloom: .5,
  rain: true,
  from: const Shot(0, 0, -.3, .12, 8, y: 1.6),
  to: const Shot(0, 0, 0, .08, 4.8, y: 1.8),
  road: _Road.toUs(pace: .8, beside: const ['lamppost', 'hedge'], every: 8),
  act: (t, k, a, b, who) =>
      _stroll(alone: true, tired: 1, wearA: _teacher)(t, k, b, a, who),
);

final _tiredMe = _verse(
  [
    'And some days, it was me.',
    'My eyes were burning. My back was bent.',
    'My mind was a room with the lights off.',
    'I gave the day everything I had,',
    'and the day did not even say thank you.',
  ],
  sky: _greyNight,
  pink: .3,
  gloom: .75,
  set: _deskByNight,
  from: const Shot(0, 0, .5, .2, 8.4),
  to: const Shot(0, -.4, .15, .12, 4.8, y: 1.5),
  act: _alone(
    (c, t, k, talk) => _atDesk(
      _sits(
        _coder(c),
        0,
        -1,
        0,
        t,
        nod: .18 + .3 * _ease(.55, .68, k),
        blink: k > .7 ? 1 : 0,
      ),
      t * .8,
      busy: 1 - _ease(.55, .65, k),
    ),
  ),
);

final _tiredMeet = _verse(
  [
    'But after work, we would see each other.',
    'Two tired people, under one small light.',
    'b: Long day?',
    'a: Long day. You?',
    'b: ...Long day.',
  ],
  sky: _greyNight,
  pink: .45,
  gloom: .45,
  rain: true,
  set: _lampStreet,
  from: const Shot(-1, 0, -.35, .14, 10, y: 1.9),
  to: const Shot(-1.4, 0, 0, .1, 6, y: 1.7),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _walks(
        _coder(a),
        const Offset(-7, .8),
        const Offset(-2.4, .4),
        .4,
        9,
        t,
        then: _pi / 2 - .3,
        talk: who == 'a',
      ),
      _walks(
        _teacher(b),
        const Offset(4.6, .8),
        const Offset(-.4, .4),
        .4,
        9.6,
        t,
        then: -_pi / 2 + .3,
        talk: who == 'b',
      ),
    ],
  ),
);

final _tiredShore = _verse(
  [
    'And then we did not need any words.',
    'I opened my arms, and you put the whole day down in them.',
    'I felt you breathe out,',
    'like someone who has finally reached the shore.',
  ],
  sky: _greyNight,
  pink: .6,
  gloom: .4,
  rain: true,
  set: _lampStreet,
  from: const Shot(-1.4, .4, .35, .12, 7, y: 1.7),
  to: const Shot(-1.4, .4, 0, .08, 4.8, y: 1.8),
  act: _holds(
    Interaction.hug,
    pa: const Offset(-2.4, .4),
    pb: const Offset(-.4, .4),
    wearA: _coder,
    wearB: _teacher,
  ),
);

final _tiredRest = _verse(
  [
    'b: I am so tired.',
    'a: I know. Rest here.',
    'b: What about you? You are tired too.',
    'a: I was. Then I saw you.',
  ],
  sky: _pinkNight,
  pink: .7,
  gloom: .3,
  set: _parkLights,
  from: const Shot(0, 0, .3, .12, 6.6, y: 1.4),
  to: const Shot(0, 0, 0, .08, 4.4, y: 1.5),
  act: _onBench(
    tired: 1,
    hearts: false,
    rest: (k) => _ease(.3, .42, k),
    wearA: _coder,
    wearB: _teacher,
  ),
);

final _tiredBeside = _verse(
  [
    'I could not fix your day.',
    'I could not fight your work, or slow down the clock.',
    'I could only stand beside you in it,',
    'and be the one place where you did not have to be strong.',
  ],
  sky: _pinkNight,
  pink: .7,
  gloom: .35,
  set: _parkLights,
  from: const Shot(0, 0, 0, .08, 4.6, y: 1.5),
  to: const Shot(0, 0, -.4, .14, 8, y: 1.6),
  act: _onBench(
    tired: 1,
    hearts: false,
    rest: (k) => 1,
    wearA: _coder,
    wearB: _teacher,
  ),
);

final _tiredTwo = _verse(
  [
    'There is a love that dances. We have that one.',
    'But there is a love that sits beside you in the dark,',
    'with wet shoes and heavy eyes, and does not leave.',
    'We have that one too.',
    'I think it is the bigger one.',
  ],
  sky: _greyNight,
  pink: .6,
  gloom: .45,
  rain: true,
  set: _rideStop,
  from: const Shot(-1, -1, .4, .14, 8.4, y: 1.7),
  to: const Shot(-1, -1.4, .05, .1, 5.4, y: 1.6),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _sits(_coder(a), -1.57, -1.9, 0, t, nod: .1, roll: -.12),
      _sits(
        _teacher(b),
        -.43,
        -1.9,
        0,
        t,
        seed: 2,
        nod: .14,
        roll: .3,
        blink: k > .3 ? 1 : 0,
      ),
    ],
  ),
);

final _tiredStay = _verse(
  [
    'If love were only the sunny days, anyone could do it.',
    'But I have seen you at the end of your strength,',
    'and you have seen me at the end of mine,',
    'and I have never wanted to be anywhere else.',
  ],
  sky: _pinkNight,
  pink: .9,
  petals: .3,
  from: const Shot(0, 0, .25, .1, 6.6, y: 1.7),
  to: const Shot(0, 0, 0, .06, 4.8, y: 1.9),
  road: _Road.toUs(pace: .8, beside: const ['lamppost', 'cherry'], every: 8),
  act: _stroll(tired: .4, wearA: _coder, wearB: _teacher),
);

// --- eleven: where your ride waits ------------------------------------------------------------------------------------

final _rideEvery = _verse(
  [
    'And every time, before the night was over,',
    'I walked you to the place where you get your ride home.',
    'Always.',
    'Tired or not tired. Rain or no rain.',
  ],
  chapter: 'Chapter Eleven',
  title: 'Where Your Ride Waits',
  sky: _pinkNight,
  from: const Shot(0, 0, -.35, .1, 9, y: 1.9),
  to: const Shot(0, 0, .05, .08, 6, y: 1.8),
  road: _Road.toUs(pace: 1, beside: const ['lamppost', 'hedge'], every: 7),
  act: _stroll(wearA: _coder, wearB: _teacher),
);

final _rideRoad = _verse(
  [
    'It is not a long walk.',
    'I wish it were.',
    'I know every lamp on that road, and every little stone,',
    'because I walk it as slowly as I can.',
  ],
  sky: _pinkNight,
  from: const Shot(0, 0, .35, .06, 5.4, y: 1.7),
  to: const Shot(0, 0, .1, .1, 7.4, y: 1.8),
  road: _Road.toUs(pace: .6, beside: const ['lamppost', 'hedge'], every: 7),
  act: _stroll(glance: .6, wearA: _coder, wearB: _teacher),
);

final _rideWait = _verse(
  [
    'b: You do not have to wait with me.',
    'a: I want to.',
    'b: But you are tired.',
    'a: Then let me be tired here.',
    'Those minutes were my favorite, and I never wanted them to end.',
  ],
  sky: _pinkNight,
  set: _rideStop,
  from: const Shot(-.6, 0, -.35, .12, 9, y: 1.9),
  to: const Shot(-.6, -.4, .05, .1, 6, y: 1.7),
  act: _both(
    const Offset(-1.5, .2),
    const Offset(.3, .2),
    fa: 1.0,
    fb: -1.0,
    wearA: _coder,
    wearB: _teacher,
  ),
);

/// The ride comes, waits, and takes b home.
Moment _rideScene(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  String who, {
  required double comes,
  required double goes,
}) {
  final x =
      -16 +
      19.4 * _ease(comes, comes + 3, t) +
      20 * math.pow(math.max(0, t - goes) / 5, 2).toDouble();
  final board = t > goes - 2.4;
  final step = _walks(
    _teacher(b),
    const Offset(.3, .2),
    const Offset(2.4, 1.2),
    goes - 4.4,
    goes - 2.4,
    t,
    talk: who == 'b',
  );
  return _cut(
    actors: [
      _stands(
        _coder(a),
        -1.5,
        .2,
        turnToward(1.0, 1.4, _ease(goes - 4, goes - 3, t)),
        t,
        talk: who == 'a',
        arms: t > goes - 2 && t < goes + 5 ? .55 + .15 * math.sin(t * 7) : 0,
        left: 0,
        nod: .2 * _ease(goes + 5, goes + 6, t),
      ),
      if (!board)
        t < goes - 4.4
            ? _stands(
                _teacher(b),
                .3,
                .2,
                turnToward(
                  turnToward(-1.0, .2, _ease(comes, comes + 1, t)),
                  headingOf(const Offset(.3, .2), const Offset(2.4, 1.2)),
                  _ease(goes - 5.2, goes - 4.4, t),
                ),
                t,
                seed: 2,
                talk: who == 'b',
              )
            : step,
    ],
    bodies: [if (x < 30) _prop(On('ride', x, 2.9))],
  );
}

final _rideLights = _verse(
  [
    'Then two lights would turn the corner.',
    'Your ride. Always too early, even when it was late.',
    'b: Good night.',
    'a: Good night. Take care, okay?',
  ],
  sky: _pinkNight,
  set: _rideStop,
  from: const Shot(-.4, 0, -.15, .2, 11, y: 1.8),
  to: const Shot(0, 0, .1, .24, 10, y: 1.8),
  rest: 2.4,
  act: (t, k, a, b, who) => _rideScene(t, a, b, who, comes: 1.4, goes: 24),
);

final _rideGone = _verse(
  [
    'And you would go.',
    'And I would stand there a little longer,',
    'looking at the road that was taking you home,',
    'a little jealous of the road.',
  ],
  sky: _pinkNight,
  gloom: .3,
  set: _rideStop,
  from: const Shot(0, 0, .1, .2, 9.4, y: 1.8),
  to: const Shot(-1.2, 0, -.2, .1, 5.4, y: 1.8),
  // It goes on where the last scene stopped.
  act: (t, k, a, b, who) =>
      _rideScene(t + _rideLights.seconds, a, b, who, comes: 1.4, goes: 24),
);

final _rideBack = _verse(
  [
    'Every night, I gave you back.',
    'And every night, it was harder to open my hand.',
    'The walk to your ride was always short.',
    'The walk back, without you, was always long.',
  ],
  sky: _greyNight,
  pink: .5,
  stars: .3,
  gloom: .45,
  from: const Shot(0, 0, 0, .08, 5.4, y: 1.8),
  to: const Shot(0, 0, -.3, .16, 11, y: 2.2),
  road: _Road.toUs(pace: .9, beside: const ['lamppost', 'hedge'], every: 8),
  act: _stroll(alone: true, tired: .6, wearA: _coder),
);

// --- twelve: I wonder ---------------------------------------------------------------------------------------------------

final _wonderAwake = _verse(
  [
    'Then one night, I could not sleep.',
    'The room was quiet. The city was quiet.',
    'Only my heart was awake, walking around the house.',
    'And I began to wonder.',
  ],
  chapter: 'Chapter Twelve',
  title: 'I Wonder',
  sky: _lateRoom,
  gloom: .55,
  set: _myRoom,
  from: const Shot(-1, 0, .5, .2, 10),
  to: const Shot(-2.8, -1, .3, .1, 6, y: 1.8),
  act: _alone(
    (c, t, k, talk) => _walks(
      c,
      const Offset(1.4, .2),
      const Offset(-3.0, -1.4),
      5,
      15,
      t,
      then: _pi - .3,
    ),
    out: (t, k) => [
      _farMoon(const Shot(-2.8, -1, .3, .1, 6, y: 1.8), -3.8, 3.2, .22, 0, t),
    ],
  ),
);

final _wonderStay = _verse(
  [
    'I wondered about the road, and the ride, and all the good nights.',
    'I wondered how many times I could let you go,',
    'before I said the word I really meant.',
    'Stay.',
  ],
  sky: _lateRoom,
  gloom: .6,
  set: _myRoom,
  rest: 2.6,
  from: const Shot(-2.8, -1, -.5, .1, 6, y: 1.8),
  to: const Shot(-2.9, -1.2, -.2, .06, 4, y: 2),
  act: _alone(
    (c, t, k, talk) => _stands(
      c,
      -3.0,
      -1.4,
      turnToward(_pi - .3, -.2, _ease(.6, .72, k)),
      t,
      nod: .12,
    ),
    out: (t, k) => [
      _farMoon(
        const Shot(-2.9, -1.2, -.3, .08, 5, y: 1.9),
        -3.7,
        3.2,
        .22,
        0,
        t,
      ),
    ],
  ),
);

final _wonderHall = _verse(
  [
    'I thought of two words: good luck.',
    'I thought of one word: thanks.',
    'I thought of a smile in a hallway',
    'that was never just a smile.',
  ],
  sky: _pinkRoom,
  pink: 1,
  petals: 1,
  set: _lockers,
  from: const Shot(0, 0, -1.05, .08, 6.6, y: 1.7),
  to: const Shot(0, 0, 1.05, .08, 6.6, y: 1.7),
  act: _passBy(wide: 4.8, extra: _atLockers),
);

final _wonderSoup = _verse(
  [
    'I thought of warm soup, and your laugh in the steam.',
    'I thought of two caps, and one picture,',
    'and tired eyes that still looked for mine,',
    'and a moon that has been keeping our secret.',
  ],
  sky: _pinkRoom,
  pink: 1,
  petals: .6,
  set: _hiroRoom,
  from: const Shot(0, 0, -.2, .18, 5.4, y: 1.3),
  to: const Shot(0, 0, .2, .24, 7.4, y: 1.2),
  act: _dine(),
);

final _wonderUs = _verse(
  [
    'And I knew.',
    'I want it to be us.',
    'Not for a night. Not for a season.',
    'Us, like the sea and the shore.',
    'Us, like a name and the voice that says it.',
  ],
  sky: _pinkNight,
  stars: 1,
  petals: .5,
  set: _moonStreet,
  from: const Shot(0, 0, .1, .02, 9, y: 2.8),
  to: const Shot(.5, 0, 0, 0, 7, y: 2.7),
  act: _alone(
    (c, t, k, talk) => _stands(c, 0, .4, .1, t, nod: -.24),
    props: (t, k) => [_moonFace(3, 8, -22, 1.7, .15, t)],
  ),
);

final _wonderMine = _verse(
  [
    'I want you to be mine.',
    'Not like a thing that is kept on a shelf.',
    'Like a song is mine, when I sing it.',
    'Like home is mine, when I open the door.',
  ],
  sky: _pinkNight,
  stars: 1,
  petals: .7,
  from: const Shot(0, 0, -.3, .1, 7, y: 1.8),
  to: const Shot(0, 0, 0, .06, 5, y: 1.9),
  road: _Road.toUs(pace: 1, beside: const ['cherry'], every: 5),
  act: _stroll(hearts: true),
);

final _wonderGive = _verse(
  [
    'I want to give you my heart.',
    'It is not new. It has some scratches, and it beats too fast.',
    'But it is honest,',
    'and there is only one name written in it.',
  ],
  sky: _lateRoom,
  gloom: .45,
  set: _myRoom,
  from: const Shot(0, 0, .3, .12, 5.8, y: 1.6),
  to: const Shot(0, .2, 0, .08, 3.8, y: 1.7),
  act: (t, k, a, b, who) {
    final (me, heart) = _heartOf(_stands(a, 0, .1, 0, t, nod: .2), .56, t);
    return _cut(
      actors: [me],
      bodies: [heart],
      air: _hearts(t, 0, .5, wide: .6),
    );
  },
);

final _wonderCarry = _verse(
  [
    'And I want your heart to be mine.',
    'I would carry it carefully, with both hands,',
    'through crowds, through rain, through all the years,',
    'and I would never, never put it down.',
  ],
  sky: _pinkDusk,
  petals: 1,
  set: _blossoms,
  from: const Shot(0, 0, -.35, .1, 6.6, y: 1.7),
  to: const Shot(0, 0, 0, .08, 4.8, y: 1.8),
  // Each has the heart of the other in both hands.
  act: (t, k, a, b, who) {
    final (me, hers) = _heartOf(_stands(a, -1, .2, .75, t, nod: .1), .44, t);
    final (you, his) = _heartOf(
      _stands(b, 1, .2, -.75, t, seed: 2, nod: .1),
      .44,
      t + .4,
    );
    return _cut(actors: [me, you], bodies: [hers, his], air: _hearts(t, 0, .2));
  },
);

final _wonderMoon = _verse(
  [
    'The moon looked at me through the window.',
    'It was not smiling this time. It was waiting.',
    'a: All right.',
    'a: I will tell {b}.',
  ],
  sky: _lateRoom,
  gloom: .5,
  set: _myRoom,
  rest: 3,
  from: const Shot(-2.6, -1, .35, .1, 5.6, y: 1.9),
  to: const Shot(-3.1, -1.6, .1, .02, 3.8, y: 2.3),
  act: _alone(
    (c, t, k, talk) =>
        _stands(c, -2.4, -1.3, _pi + .3, t, talk: talk, nod: -.14, turn: -.2),
    out: (t, k) => [
      _farMoon(
        const Shot(-3.1, -1.6, .1, .02, 3.8, y: 2.3),
        -3.7,
        3.0,
        .22,
        .5 * _ease(.9, 1, k),
        t,
      ),
    ],
  ),
);

// --- thirteen: 2026 --------------------------------------------------------------------------------------------------------

final _yearCard = _verse(
  [
    'And today, we have a date.',
    'I have a clean shirt, two cold hands,',
    'and one thing to say.',
  ],
  title: '2026',
  sky: _pinkDusk,
  petals: .6,
  begin: 6.4,
  soft: 2.4,
  set: _square,
  from: const Shot(0, -6, -.3, -.02, 20, y: 6),
  to: const Shot(0, -4, 0, .06, 14, y: 3),
  act: (t, k, a, b, who) => _cut(actors: _crowd(_walked(0, t), n: 7)),
);

/// Waiting in the square, looking for one face.
_MoonPlay _waits(
  int scene, {
  double face = .1,
  bool fix = false,
  int from = 0,
  int n = 9,
}) =>
    (t, k, a, b, who) => _cut(
      actors: [
        ..._crowd(_walked(scene, t), from: from, n: n),
        _stands(
          a,
          0,
          .4,
          face,
          t,
          turn: .7 * math.sin(t * .5),
          nod: -.06,
          reach: fix ? .7 * _pulse(.5, .72, k) : 0,
          wrap: .8,
          jump: .12 * _ease(.6, .95, math.sin(t * .8)),
        ),
      ],
    );

final _yearEarly = _verse(
  [
    'I was there, waiting for you.',
    'The whole city was outside that day.',
    'So many people. So many shoes, and voices, and colors.',
    'And I was waiting for only one.',
  ],
  sky: _pinkDusk,
  petals: .5,
  set: _square,
  from: const Shot(0, 0, .4, .14, 11, y: 2),
  to: const Shot(0, 0, .1, .1, 7, y: 1.8),
  act: _waits(1),
);

final _yearFaces = _verse(
  [
    'I looked to the left. I looked to the right.',
    'Every face was somebody. No face was you.',
    'I fixed my shirt. I fixed my hair.',
    'I held the words in my mouth, so they would not run away.',
  ],
  sky: _pinkDusk,
  petals: .5,
  set: _square,
  from: const Shot(0, .2, -.35, .1, 6.6, y: 1.8),
  to: const Shot(0, .3, 0, .06, 4.4, y: 1.9),
  act: _waits(2, fix: true, n: 7),
);

final _yearToes = _verse(
  [
    'Have you ever waited for someone,',
    'and felt your whole life standing there with you,',
    'on its toes,',
    'trying to see over the crowd?',
  ],
  sky: _pinkDusk,
  petals: .6,
  set: _square,
  from: const Shot(0, 1, _pi - .3, .16, 7, y: 2.2),
  to: const Shot(0, 1, _pi, .12, 5, y: 2.4),
  act: _waits(3, face: _pi - .1, from: 7, n: 13),
);

/// b, coming through the crowd: from [far] to [near].
_MoonPlay _comes(int scene, double far, double near) => (t, k, a, b, who) {
  final z = far + (near - far) * k;
  final stride = strideAt(z + 7.4);
  final base = _stands(b, 0, z, 0, t, seed: 2);
  return _cut(
    actors: [
      ..._parted(_walked(scene, t) - _walked(4, 0)),
      Actor(
        config: b,
        pos: V3(0, 0, z),
        swing: stride,
        jump: stride.abs() * .06,
        blink: base.blink,
      ),
    ],
    air: k > .3 ? _hearts(t, 0, z + .3, wide: .8) : const [],
  );
};

final _yearSaw = _verse(
  ['And then, from far away,', 'in the middle of the crowd,', 'I saw you.'],
  sky: _pinkDusk,
  petals: .8,
  rest: 4,
  begin: 2.4,
  set: _square,
  from: const Shot(0, -4, 0, .1, 13, y: 2.2),
  to: const Shot(0, -5, 0, .06, 7.6, y: 2),
  act: _comes(4, -7.4, -5.4),
);

final _yearColor = _verse(
  [
    'Everything else lost its color.',
    'The noise went soft, like someone closed a door on it.',
    'There was only you, walking,',
    'and the light, running ahead of you to tell me.',
  ],
  sky: _pinkDusk,
  pink: 1,
  petals: 1,
  set: _square,
  from: const Shot(0, -4.6, .2, .06, 6.4, y: 1.8),
  to: const Shot(0, -3, -.1, .06, 5, y: 1.9),
  act: _comes(5, -5.4, -3.4),
);

final _yearHeart = _verse(
  [
    'And my heart. My poor heart.',
    'It was pounding, like the very first day.',
    'Like the hallway. Like the phone in my hand.',
    'After all this time, it still does not know how to behave.',
  ],
  sky: _pinkDusk,
  nerves: .7,
  petals: .6,
  set: _square,
  // Seen from where {b} comes from.
  from: const Shot(0, .3, _pi + .25, .06, 5, y: 1.9),
  to: const Shot(0, .4, _pi, .04, 3.4, y: 2),
  act: (t, k, a, b, who) => _cut(
    actors: [
      for (final p in _crowd(_walked(6, t), still: .85))
        if (p.pos.z > 1) p,
      _stands(
        a,
        0,
        .4,
        _pi,
        t,
        reach: .8,
        left: 0,
        wrap: 1,
        mouth: .35,
        jump: .06 * math.pow(math.sin(t * 4.4).abs(), 5),
      ),
    ],
    bodies: [_heartIn(-.8, 2.9, .3, .55, t * 1.3)],
    air: _hearts(t * 1.5, 0, .6),
  ),
);

final _yearBeauty = _verse(
  [
    'You are beautiful.',
    'You were beautiful in the school hall. You were beautiful in the rain.',
    'You are always beautiful, in my eyes.',
    'But that day, I had to remind myself to breathe.',
  ],
  sky: _pinkDusk,
  pink: 1,
  petals: 1,
  set: _square,
  from: const Shot(0, -3.2, -.2, .04, 4.4, y: 1.95),
  to: const Shot(0, -2.5, .1, .04, 3.4, y: 2.05),
  act: _comes(7, -3.4, -2.6),
);

final _yearSteps = _verse(
  [
    'Ten steps.',
    'Nine.',
    'Eight. Seven.',
    'And then you saw me.',
    'And you smiled. That same smile.',
  ],
  sky: _pinkDusk,
  petals: .8,
  nerves: .3,
  set: _square,
  from: const Shot(0, -1, .55, .12, 8.4, y: 1.9),
  to: const Shot(0, -.2, .8, .1, 6.4, y: 1.8),
  act: (t, k, a, b, who) {
    final z = -2.6 + 1.5 * k;
    final stride = strideAt(z + 7.4);
    return _cut(
      actors: [
        ..._parted(_walked(8, t) - _walked(4, 0)),
        _stands(a, 0, .6, _pi, t, jump: .04 * math.sin(t * 5).abs()),
        Actor(
          config: b,
          pos: V3(0, 0, z),
          swing: stride,
          jump: stride.abs() * .06,
          arms: .5 * _pulse(.72, .95, k),
          leftArm: 0,
        ),
      ],
      air: k > .7 ? _hearts(t, 0, -.4) : const [],
    );
  },
);

/// Face to face at last. The first time they still have the last step to take:
/// he makes room, and {b} comes to stand before him.
_MoonPlay _atLast(int scene, {double hands = 0, bool shaking = false}) =>
    (t, k, a, b, who) {
      const pa = Offset(-.95, .3), pb = Offset(.95, .3);
      final m = _both(
        pa,
        pb,
        hands: hands,
        shake: shaking ? (t) => .02 * math.sin(t * 24) : null,
      )(t, k, a, b, who);
      final comes = scene == 9 && t < 1.9;
      return _cut(
        actors: [
          for (final p in _crowd(_walked(scene, t), still: .8))
            if (p.pos.z < -1) p,
          if (comes) ...[
            _walks(a, const Offset(0, .6), pa, 0, 1.5, t, then: _pi / 2),
            _walks(b, const Offset(0, -1.1), pb, 0, 1.6, t, then: -_pi / 2),
          ] else
            ...m.actors,
        ],
        bodies: m.bodies,
        air: m.air,
        out: m.out,
      );
    };

final _yearHi = _verse(
  [
    'b: Hi. Did you wait long?',
    'a: All my life, I think.',
    'b: What?',
    'a: Nothing. You look beautiful.',
    'b: ...Why are your hands shaking?',
  ],
  sky: _pinkDusk,
  petals: .7,
  set: _square,
  from: const Shot(0, 0, -.3, .1, 7, y: 1.8),
  to: const Shot(0, .2, 0, .08, 5, y: 1.8),
  act: _atLast(9, shaking: true),
);

final _yearNow = _verse(
  [
    'Now. It has to be now.',
    'Everything I want. Everything I feel.',
    'a: {b}... there is something I want to tell you.',
    'b: What is it?',
    'The crowd. The light. Your eyes.',
  ],
  sky: _pinkDusk,
  petals: .5,
  nerves: .5,
  gloom: .2,
  set: _square,
  from: const Shot(0, .3, .4, .08, 5.2, y: 1.9),
  to: const Shot(.2, .3, .6, .06, 4, y: 2),
  act: _atLast(10, hands: .6),
);

/// The last thing said, and it is not all of it.
final _yearCut = _verse(
  [
    'a: I have been thinking about us.',
    'a: About what I want. About what I feel.',
    'b: {a}...?',
    'a: {b}, I want...',
  ],
  sky: _pinkDusk,
  pink: 1,
  nerves: 1,
  gloom: .5,
  cut: true,
  // Not one second more.
  rest: -1.5,
  set: _square,
  from: const Shot(-.2, .3, .7, .06, 4.2, y: 2),
  to: const Shot(-.6, .3, .95, .04, 2.6, y: 2.15),
  act: _atLast(11, hands: .6, shaking: true),
);

final _yearBlack = FilmShot(
  seconds: 11,
  top: 0,
  low: 0,
  from: const Shot(0, 0, 0, 0, 5),
  to: const Shot(0, 0, 0, 0, 5),
  lines: const [FilmLine(4.6, '', 'But...')],
  play: (t, a, b) => _cut(),
);

final _yearMoon = _verse(
  [
    'What did I say?',
    'What did you answer?',
    'The moon was there. The moon heard everything.',
    'And the moon is not telling. Not yet.',
  ],
  sky: _pinkNight,
  stars: 1,
  gloom: .5,
  rest: 2.4,
  begin: 2.6,
  from: const Shot(0, 0, 0, -.12, 13, y: 5),
  to: const Shot(0, 0, 0, -.16, 8, y: 6.4),
  act: (t, k, a, b, who) => _cut(
    bodies: [
      _moonFace(
        0,
        10,
        -14,
        1.9,
        .1 + .9 * _ease(.72, .84, k),
        t,
        wink: k > .86 && k < .94,
      ),
    ],
  ),
);

final _yearEnd = FilmShot(
  seconds: 18,
  top: 0x24123C,
  low: 0xA14C86,
  stars: 1,
  dark: true,
  pink: 1,
  petals: 1,
  ground: 0xD09ABB,
  ground2: 0xC78FB2,
  title: 'To Be Continued',
  under: 'Jump Then Fall\nPart One\n\nThe story goes on in\nFall Then Stay',
  from: const Shot(0, 0, 0, .06, 12, y: 3),
  to: const Shot(0, 0, 0, .04, 10.6, y: 2.8),
  play: (t, a, b) => _cut(
    actors: [
      for (final (i, c) in [a, b].indexed)
        _stands(
          c,
          i == 0 ? -3.2 : 3.2,
          .4,
          i == 0 ? .9 : -.9,
          t,
          seed: i * 2.0,
          nod: -.1,
        ),
    ],
  ),
);

/// One card of the credits, over a day we have already seen.
FilmShot _card(
  String title,
  String under,
  _MoonPlay act, {
  required Shot from,
  required Shot to,
  _Sky sky = _pinkDay,
  List<On> set = const [],
  _Road? road,
}) {
  const seconds = 9.0;
  return FilmShot(
    seconds: seconds,
    top: sky.top,
    low: sky.low,
    ground: sky.ground,
    ground2: sky.ground2,
    dark: sky.dark,
    stars: sky.stars,
    set: set,
    from: from,
    to: to,
    title: title,
    under: under,
    pink: 1,
    petals: .8,
    road: road,
    play: (t, a, b) => act(t, (t / seconds).clamp(0.0, 1.0), a, b, ''),
  );
}

final _moonCredits = [
  _card(
    'Jump Then Fall',
    'A true story',
    _stroll(hearts: true),
    road: _Road.toUs(pace: 1.7),
    from: const Shot(0, 0, -.25, .04, 9, y: 3),
    to: const Shot(0, 0, 0, .04, 8, y: 2.9),
  ),
  _card(
    'Starring',
    '{a} and {b}\nas themselves',
    _passBy(),
    sky: _pinkDusk,
    set: _campus,
    from: const Shot(0, 0, -.6, .05, 8.4, y: 3),
    to: const Shot(0, 0, .55, .05, 8.4, y: 2.9),
  ),
  _card(
    'Also Starring',
    'Two small words: good luck\nOne small word: thanks',
    _bothTexting(),
    sky: _lateRoom,
    set: _twoRooms,
    from: const Shot(0, 0, -.1, .08, 10, y: 2.9),
    to: const Shot(0, 0, .1, .08, 9, y: 2.8),
  ),
  _card(
    'Dinner By',
    'Hiromitsu\nTwo cups of tea, one small table',
    _dine(),
    sky: _pinkRoom,
    set: _hiroRoom,
    from: const Shot(0, 0, .15, .14, 8.4, y: 2.5),
    to: const Shot(0, 0, -.1, .14, 7.6, y: 2.4),
  ),
  _card(
    'Caps and Gowns By',
    'All those late nights',
    _holds(Interaction.hug, wearA: _gowned, wearB: _gowned),
    set: _campus,
    from: const Shot(0, 0, .2, .04, 9, y: 3.1),
    to: const Shot(0, 0, 0, .04, 8, y: 3),
  ),
  _card(
    'With Love',
    'From {a}\nTo {b}',
    _onBench(rest: (k) => _ease(.3, .5, k)),
    sky: _pinkNight,
    set: _parkLights,
    from: const Shot(0, 0, -.15, .04, 8.4, y: 2.8),
    to: const Shot(0, 0, 0, .04, 7.6, y: 2.7),
  ),
];

// --- the film ------------------------------------------------------------------------------------------------------------------

/// Every chapter and the song under it, a file in `assets/film`. A chapter
/// takes any song: put the file there and write its name here.
final _moonChapters = <(String?, List<FilmShot>)>[
  ('moon_letter.ogg', [_moonOpening, _moonDear, _moonQuiet]),
  (
    'moon_school.ogg',
    [_schoolGate, _schoolHall, _schoolCode, _schoolTeach, _schoolMorning],
  ),
  (
    'moon_message.ogg',
    [
      _luckDemo,
      _luckTyping,
      _luckSent,
      _luckWaiting,
      _luckThanks,
      _luckThere,
      _luckAwake,
    ],
  ),
  (
    'moon_school.ogg',
    [
      _smileEverywhere,
      _smileHall,
      _smileHeart,
      _smileHouse,
      _smileClass,
      _smileKind,
    ],
  ),
  (
    'moon_message.ogg',
    [_chatMore, _chatLamp, _chatDots, _chatBridge, _chatCloud, _chatLiar],
  ),
  ('moon_letter.ogg', [_likeBrave, _likeSay, _likeOpen, _likeOne, _likeGo]),
  (
    'moon_dates.ogg',
    [
      _dateHours,
      _dateLaugh,
      _dateDoor,
      _dateSoup,
      _dateView,
      _dateHome,
      _dateCinema,
      _dateFilm,
      _dateSong,
      _dateDance,
      _dateFive,
      _dateFair,
      _dateSky,
      _dateEyes,
      _dateHands,
      _dateFell,
    ],
  ),
  (
    'moon_caps.ogg',
    [
      _capsDay,
      _capsTeacher,
      _capsCoder,
      _capsHug,
      _capsPicture,
      _capsPhoto,
      _capsPaper,
      _capsSky,
    ],
  ),
  (
    'moon_love.ogg',
    [
      _nightKept,
      _nightSlower,
      _nightWait,
      _nightLove,
      _nightListen,
      _nightToo,
      _moonSmiles,
      _nightSilver,
      _nightThanks,
    ],
  ),
  (
    'moon_caps.ogg',
    [_workNews, _workTeacher, _workCoder, _workCheers, _workDreams],
  ),
  (
    'moon_tired.ogg',
    [
      _tiredHeavy,
      _tiredLight,
      _tiredMe,
      _tiredMeet,
      _tiredShore,
      _tiredRest,
      _tiredBeside,
      _tiredTwo,
      _tiredStay,
    ],
  ),
  (
    'moon_ride.ogg',
    [_rideEvery, _rideRoad, _rideWait, _rideLights, _rideGone, _rideBack],
  ),
  (
    'moon_letter.ogg',
    [
      _wonderAwake,
      _wonderStay,
      _wonderHall,
      _wonderSoup,
      _wonderUs,
      _wonderMine,
      _wonderGive,
      _wonderCarry,
      _wonderMoon,
    ],
  ),
  (
    'moon_crowd.ogg',
    [
      _yearCard,
      _yearEarly,
      _yearFaces,
      _yearToes,
      _yearSaw,
      _yearColor,
      _yearHeart,
      _yearBeauty,
      _yearSteps,
      _yearHi,
    ],
  ),
  ('moon_heart.ogg', [_yearNow, _yearCut]),
  // Nothing at all, for a moment.
  (null, [_yearBlack]),
  ('moon_letter.ogg', [_yearMoon]),
  // The credits: the title song, from its start to the end of its first chorus.
  ('moon_dates.ogg', [..._moonCredits, _yearEnd]),
];

final _theMoonSmiled = Film(
  'moon',
  'Jump Then Fall',
  'Love story, part one',
  'Two schoolmates, one good luck message, and everything that came after. '
      'A true story.',
  const Color(0xFFFF8FC0),
  [for (final (_, shots) in _moonChapters) ...shots],
  told: true,
  forTwo: true,
  cues: _cuesOf(_moonChapters),
  parts: [
    (_moonOpening, 'The Beginning'),
    for (final (_, shots) in _moonChapters)
      for (final s in shots)
        if (s.kicker.startsWith('Chapter')) (s, s.title),
    (_moonCredits.first, 'The Credits'),
  ],
);

List<FilmCue> _cuesOf(List<(String?, List<FilmShot>)> chapters) {
  final out = <FilmCue>[];
  var at = 0.0;
  for (final (song, shots) in chapters) {
    out.add((at: at, song: song));
    at += shots.fold(0.0, (s, x) => s + x.seconds);
  }
  return out;
}
