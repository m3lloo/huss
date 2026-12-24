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
    for (final x in [6.4, 9.6]) ...[
      _b(x, .2, 2.0, .1, 1.6, 2.2, 0xFFFFFF),
      _b(x, .26, 1.7, .06, 1.75, 1.9, 0xBFE0F0),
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
    _b(0, -2.8, 20, .3, 0, 8, 0xE0699A),
    for (var i = 0; i < 12; i++)
      _b(-9.2 + i * 1.67, -2.6, .7, .2, 0, 8, i.isEven ? 0xEC83AE : 0xD75C8E),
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
  'fancywindow': [
    _b(0, 0, 3.4, .14, 1.0, 3.2, 0xFFF4F7),
    _b(0, .08, 3.1, .06, 1.15, 2.9, 0x2A1746),
    _b(0, .13, .1, .06, 1.15, 2.9, 0xFFF4F7),
    _b(0, .13, 3.1, .06, 2.6, .09, 0xFFF4F7),
    _b(0, .3, 3.8, .5, .9, .12, 0xFFF4F7),
  ],
  'daywindow': [
    _b(0, 0, 3.4, .14, 1.0, 3.2, 0xFFF4F7),
    _b(0, .08, 3.1, .06, 1.15, 2.9, 0xBFE3F5),
    _b(0, .13, .1, .06, 1.15, 2.9, 0xFFF4F7),
    _b(0, .13, 3.1, .06, 2.6, .09, 0xFFF4F7),
    _b(0, .3, 3.8, .5, .9, .12, 0xFFF4F7),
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
  final s = math.sin(face), n = math.cos(face);
  final low = y == null ? 0.0 : -.72 + y;
  return (
    y == null
        ? _stands(
            c,
            x,
            z,
            face,
            t,
            reach: .95,
            wrap: .5,
            nod: .2 - .3 * lift,
            seed: seed,
          )
        : _sits(
            c,
            x,
            z,
            face,
            t,
            y: y,
            reach: .95,
            nod: .2 - .3 * lift,
            seed: seed,
          ),
    _prop(On('phone', x + .66 * s, z + .66 * n, y: 1.22 + low, r: face + _pi)),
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
      ],
      bodies: props?.call(t, k) ?? const [],
      air: air?.call(t, k) ?? const [],
    );

/// Passing each other in the hall. With [smile] they slow down just before they
/// meet, each looking at the other, so that both faces can be seen.
_MoonPlay _passBy({bool smile = true, double wide = 5.6}) => (t, k, a, b, who) {
  final x = !smile
      ? wide * (2 * k - 1)
      : k < .3
      ? -wide + (wide - 1.9) * _ease(0, .3, k)
      : k < .74
      ? -1.9 + .8 * (k - .3) / .44
      : -1.1 + (wide + 1.1) * math.pow((k - .74) / .26, 1.4);
  final near = smile ? _pulse(.22, .8, k) : 0.0;
  Actor goes(AvatarConfig c, double way, double z) {
    final stride = strideAt(x + 40);
    return Actor(
      config: c,
      pos: V3(way * x, 0, z),
      facing: way * _pi / 2,
      swing: stride,
      jump: stride.abs() * .05,
      // A little toward us as well.
      turn: -way * .5 * near,
      roll: way * .08 * near,
      blink: _stands(c, 0, 0, 0, t, seed: way).blink,
    );
  }

  return _cut(
    actors: [goes(a, 1, .7), goes(b, -1, -.6)],
    air: near > .4 ? _hearts(t, 0, 0, wide: .4, side: 0) : const [],
  );
};

/// Side by side toward whoever is watching, with the street going by.
_MoonPlay _stroll({
  double pace = 1.5,
  double gap = .86,
  List<String> beside = const ['cherry', 'lamppost'],
  double every = 7,
  double glance = .5,
  double tired = 0,
  bool hearts = false,
  bool alone = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  List<Body> Function(double t, double k)? props,
}) => (t, k, a, b, who) {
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
      // The arm on the other one's side goes out to the hand.
      arms: alone ? 0 : .06,
      leftArm: way > 0 && !alone ? 0 : 1,
      rightArm: way > 0 || alone ? 1 : 0,
      nod: base.nod + .3 * tired,
      bend: .12 * tired,
      roll: way * .12 * (1 - tired) * _ease(.2, .8, math.sin(t * .55 + seed)),
    );
  }

  final n = (42 / every).ceil(), span = n * every;
  return _cut(
    actors: [
      goes(wearA?.call(a) ?? a, alone ? 0 : -gap, 1, 'a', 0),
      if (!alone) goes(wearB?.call(b) ?? b, gap, -1, 'b', .45),
    ],
    bodies: [
      for (var i = 0; i < n; i++)
        for (final side in [-1.0, 1.0])
          _prop(
            On(
              beside[(i + (side > 0 ? 1 : 0)) % beside.length],
              side * (3.7 + (i % 2) * .5),
              // Away from us, since they are coming nearer.
              4 - (i * every + (side > 0 ? every / 2 : 0) - t * pace) % span,
              r: side * -.3,
            ),
          ),
      ...?props?.call(t, k),
    ],
    air: hearts ? _hearts(t, 0, .4) : const [],
  );
};

/// At the low table in Hiromitsu.
_MoonPlay _dine({
  bool cheers = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
}) => (t, k, a, b, who) {
  final up = cheers ? _pulse(.5, .95, k) : 0.0;
  double eats(double s) => .18 * _ease(.3, .9, math.sin(t * 1.1 + s));
  return _cut(
    actors: [
      for (final (i, c) in [wearA?.call(a) ?? a, wearB?.call(b) ?? b].indexed)
        _stands(
          c,
          i == 0 ? -1.75 : 1.75,
          .1,
          i == 0 ? _pi / 2 - .35 : -_pi / 2 + .35,
          t,
          y: .16,
          sit: 1,
          reach: .62 + (up > 0 ? .4 * up : eats(i * 2.0)),
          left: i == 0 ? .5 : 1,
          right: i == 0 ? 1 : .5,
          wrap: .3,
          talk: who == (i == 0 ? 'a' : 'b'),
          turn: (i == 0 ? .28 : -.28),
          nod: up > 0 ? 0 : .12 * _ease(.3, .9, math.sin(t * 1.1 + i * 2.0)),
          seed: i * 2.0,
        ),
    ],
    bodies: [
      _prop(const On('chabudai', 0, 0)),
      _prop(const On('zabuton', -1.75, .1)),
      _prop(const On('zabuton', 1.75, .1)),
      _prop(const On('noodles', -.62, .1, y: .88)),
      _prop(const On('noodles', .62, .1, y: .88)),
      _prop(const On('sushiset', 0, -.36, y: .88, k: .8)),
      _prop(On('teacup', -.3 + .22 * up, .42, y: .88 + .7 * up)),
      _prop(On('teacup', .3 - .22 * up, .42, y: .88 + .7 * up)),
    ],
    air: [if (!cheers || k > .7) ..._hearts(t, 0, -.2, wide: .8, side: 0)],
  );
};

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
        -.5,
        -.05,
        .06,
        t,
        talk: who == 'a',
        nod: .16 * tired * (1 - r),
        turn: .3 * _ease(.2, .8, math.sin(t * .5)) * (1 - r),
        roll: -.2 * r,
      ),
      _sits(
        wearB?.call(b) ?? b,
        .5,
        -.05,
        -.06,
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

/// One of the couple's own moves, held for as long as the scene lasts.
_MoonPlay _holds(
  Interaction move, {
  double y = 0,
  bool spin = false,
  AvatarConfig Function(AvatarConfig)? wearA,
  AvatarConfig Function(AvatarConfig)? wearB,
  List<Body> Function(double t, double k)? props,
}) => (t, k, a, b, who) {
  final a1 = wearA?.call(a) ?? a, b1 = wearB?.call(b) ?? b;
  final long = move.seconds - 3.0;
  final (actors, air) = move == Interaction.hug
      ? _hug(t, a1, b1, const Offset(-1.6, 0), const Offset(1.6, 0), spin: spin)
      : _together(
          move,
          t < 1.5 ? t : 1.5 + (t - 1.5) % long,
          a1,
          b1,
          const Offset(-1.6, 0),
          const Offset(1.6, 0),
          y: y,
        );
  return _cut(
    actors: actors,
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
}) =>
    (t, k, a, b, who) => _cut(
      actors: [act(other ? b : a, t, k, who == (other ? 'b' : 'a'))],
      bodies: props?.call(t, k) ?? const [],
      air: air?.call(t, k) ?? const [],
    );

/// Whoever goes by, before or behind the two; [still] slows them to a stop.
List<Actor> _crowd(double t, {double still = 0, int n = 9, double clear = 0}) =>
    [
      for (var i = 0; i < n; i++)
        () {
          final way = i.isEven ? 1.0 : -1.0;
          final speed = (.7 + (i % 3) * .22) * way;
          final x = (i * 3.7 + t * speed * (1 - still)) % 20 - 10;
          // Rows behind and in front, never through the middle.
          final z = const [
            -2.6,
            -3.5,
            -4.4,
            -2.0,
            -5.2,
            -3.0,
            -4.0,
            3.4,
            4.0,
          ][i % 9];
          final part = clear * (x < 0 ? -1 : 1) * math.max(0, 2.2 - x.abs());
          final stride =
              strideAt(t * speed.abs() * (1 - still) + i) * (1 - still * .7);
          return Actor(
            config: _passer(i),
            pos: V3(x + part, 0, z),
            facing: way * _pi / 2,
            swing: stride,
            jump: stride.abs() * .05,
          );
        }(),
    ];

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
const _lockers = [On('hallwall', 0, -2.6)];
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
  On('bonsai', 5.8, -1.6),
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

/// Children at their desks, seen from behind.
List<Actor> _pupils(double t) => [
  for (var i = 0; i < 4; i++)
    _stands(
      _passer(i + 3).copyWith(shirt: i.isEven ? 12 : 6),
      -2.4 + i * 1.6,
      2.5,
      _pi,
      t,
      y: -.5,
      sit: .6,
      seed: i * 1.0,
      arms: i == 2 ? .8 * _ease(.2, .7, math.sin(t * .5)) : 0,
    ),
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
    actors: [
      _walks(a, const Offset(-8, .6), const Offset(-1.6, -5.6), 1, 24, t),
      _walks(b, const Offset(8, 1.4), const Offset(1.2, -5.2), 5, 36, t),
      _walks(_passer(2), const Offset(3, 2), const Offset(.6, -6), 0, 16, t),
      _walks(_passer(5), const Offset(-3, 3), const Offset(-.4, -6), 8, 26, t),
    ].where((p) => p.pos.z > -5.5).toList(),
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
  act: _passBy(smile: false),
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
    (c, t, k, talk) => _sits(
      c,
      0,
      -1,
      0,
      t,
      reach: .82 + .05 * math.sin(t * 9),
      nod: .2 - .3 * _ease(.6, .72, k),
      turn: -.5 * _ease(.66, .8, k),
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
  set: _classroom,
  from: const Shot(0, -1, .5, .16, 8.5),
  to: const Shot(.4, -1.4, .1, .1, 5.6, y: 1.7),
  act: _alone(
    other: true,
    (c, t, k, talk) => _stands(
      c,
      -.4,
      -1.9,
      turnToward(_pi - .4, .1, _ease(.35, .45, k)),
      t,
      reach: k < .4 ? 1.1 + .1 * math.sin(t * 5) : .5 * _pulse(.5, .8, k),
      left: 0,
      mouth: k > .45 ? .25 * math.sin(t * 6).abs() : 0,
    ),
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
  set: _classroom,
  from: const Shot(0, 0, -.35, .2, 10.5),
  to: const Shot(0, -1, .1, .16, 8, y: 1.6),
  act: (t, k, a, b, who) => _cut(
    actors: [
      _stands(
        b,
        1.5 * math.sin(t * .22),
        -1.8,
        .2 * math.sin(t * .3),
        t,
        seed: 2,
        reach: .9,
        wrap: .5,
        nod: .24,
        mouth: .3 * math.sin(t * 5).abs(),
      ),
    ],
    bodies: [
      _prop(On('letter', 1.5 * math.sin(t * .22), -1.25, y: 1.2, r: _pi)),
      for (final x in [-2.4, -.8, .8, 2.4])
        _prop(On('schooldesk', x, 1.6, r: _pi)),
    ],
  ),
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
    // Up and down the room.
    const p = Offset(-1.8, .4), q = Offset(1.6, .4);
    final round = (t / 5) % 2;
    return round < 1
        ? _walks(c, p, q, 0, 4.4, round * 5)
        : _walks(c, q, p, 0, 4.4, (round - 1) * 5);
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
  set: _classroom,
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
      ..._pupils(t),
    ],
    bodies: [
      for (final x in [-2.4, -.8, .8, 2.4])
        _prop(On('schooldesk', x, 1.5, r: _pi)),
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
    props: (t, k) => [_smallMoon(-3.9, 3.0, -3.05, .3, .3, t)],
    air: (t, k) => k > .7 ? _hearts(t, -3, -1.4, wide: .5) : const [],
  ),
);

/// The moon as seen through a window: small, and flat against the glass.
Body _smallMoon(
  double x,
  double y,
  double z,
  double k,
  double smile,
  double t,
) => Body(_shrunk(_moonFace(0, 0, 0, 1, smile, t).polys, x, y, z, k * .72));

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
      _walks(b, const Offset(9, -1.6), const Offset(-1.2, -4.6), 6, 32, t),
      _walks(_passer(4), const Offset(-8, -3), const Offset(8, -3), 2, 24, t),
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
  from: const Shot(-.6, 0, -.28, .1, 7.4, y: 1.5),
  to: const Shot(.4, 0, .22, .1, 6.4, y: 1.6),
  act: _passBy(),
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
  from: const Shot(0, 0, .3, .12, 6.4, y: 1.5),
  to: const Shot(0, 0, 0, .06, 3.6, y: 1.9),
  act: _alone(
    (c, t, k, talk) => _stands(
      c,
      0,
      0,
      .1,
      t,
      reach: .8,
      left: 0,
      wrap: 1,
      mouth: .4 * (.5 + .5 * math.sin(t * 6)),
      jump: .05 * math.pow(math.sin(t * 4.4).abs(), 5),
      blink: k > .7 && k < .9 ? 1 : 0,
    ),
    props: (t, k) => [_heartIn(.75, 2.9, .2, .5, t)],
    air: (t, k) => _hearts(t * 1.6, 0, .3),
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
  from: const Shot(0, 0, .3, .12, 8, y: 1.6),
  to: const Shot(0, 0, -.2, .1, 6.4, y: 1.6),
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
  set: [
    ..._classroom,
    const On('schooldesk', 0, 1.1),
    const On('schooldesk', -2.4, 1.1),
    const On('schooldesk', 2.4, 1.1),
    const On('chair', 0, .1),
  ],
  from: const Shot(0, .4, -.5, .2, 7.6),
  to: const Shot(0, .3, -.1, .14, 5, y: 1.5),
  act: _alone(
    (c, t, k, talk) => _sits(
      c,
      0,
      .1,
      0,
      t,
      reach: .7,
      roll: .16 * math.sin(t * .5),
      nod: -.12,
      turn: .4 * math.sin(t * .4),
    ),
    air: (t, k) => _hearts(t, 0, .2, wide: .7),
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
      bodies: [phone, _smallMoon(3.6, 2.9, -3.05, .3, .4, t)],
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
  act: _both(
    const Offset(-1.0, .2),
    const Offset(1.0, .2),
    nodB: (k) => .12 * _ease(.6, .7, k),
    props: (t, k) => [
      if (k > .3) _heartIn(-.1, 1.7, .5, .42 * _ease(.3, .42, k), t),
    ],
  ),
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
  act: _stroll(hearts: true, pace: 1.7),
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
          i == 0 ? -.85 : .85,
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
        const Offset(-6, 1.6),
        const Offset(.6, .1),
        .4,
        11.4,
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
    'The steam went up between us like a soft curtain,',
    'and behind it, you were smiling.',
    'I forgot to eat. The noodles did not forgive me.',
  ],
  sky: _pinkRoom,
  set: _hiroRoom,
  from: const Shot(0, 0, .4, .3, 9, y: 1.2),
  to: const Shot(0, 0, 0, .22, 6.4, y: 1.2),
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
  from: const Shot(.3, 0, -.3, .16, 5.6, y: 1.3),
  to: const Shot(.7, 0, -.1, .14, 4.4, y: 1.4),
  act: _dine(),
);

final _dateHome = _verse(
  [
    'Some people travel far to find a place that feels like home.',
    'Mine had a small table, two cups of tea,',
    'and you, on the other side of it.',
    'I would order that evening again, and again, and again.',
  ],
  sky: _lateRoom,
  gloom: .25,
  set: _hiroRoom,
  from: const Shot(0, 0, .1, .2, 5.6, y: 1.2),
  to: const Shot(0, 0, -.4, .3, 8.6, y: 1.2),
  act: _dine(cheers: true),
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
  act: _stroll(beside: const ['lamppost', 'cherry'], every: 8, pace: 1.2),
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
    props: (t, k) => [_capOn(-.8, .2, .15), _capOn(.8, .2, -.15)],
  ),
);

/// Across the stage for the scroll.
_MoonPlay _crosses({required bool other}) => (t, k, a, b, who) {
  final c = _gowned(other ? b : a);
  final p = _walks(
    c,
    const Offset(-6, -1),
    const Offset(0, -.8),
    1,
    9,
    t,
    then: 0,
  );
  final got = _ease(10, 11, t);
  return _cut(
    actors: [
      _stands(
        p.config,
        p.pos.x,
        p.pos.z,
        p.facing,
        t,
        y: .5,
        arms: .75 * _ease(13, 14, t),
        reach: .7 * got * (1 - _ease(13, 14, t)),
        mouth: .4 * _ease(13, 14, t),
      ).withSwing(p.swing),
    ],
    bodies: [
      _capOn(p.pos.x, p.pos.z, p.facing, y: .5),
      if (t > 9.6)
        _prop(On('scroll', 0, .2 - .1 * got, y: 1.7 + 1.5 * _ease(13, 14, t))),
    ],
    air: t > 13 ? _sparkle(t, 0, -.4) : const [],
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
  set: _hallOfCaps,
  from: const Shot(-1, 0, .35, .06, 11, y: 2.6),
  to: const Shot(0, 0, 0, .04, 7, y: 2.4),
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
  set: _hallOfCaps,
  from: const Shot(-1, 0, -.35, .06, 11, y: 2.6),
  to: const Shot(0, 0, 0, .04, 7, y: 2.4),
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
  act: _holds(Interaction.hug, spin: true, wearA: _gowned, wearB: _gowned),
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
    final near = .34 * _ease(.3, .4, k) + .2 * _ease(.62, .7, k);
    final xa = -1.2 + near, xb = 1.2 - near;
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
      ],
      bodies: [_capOn(xa, .4, .1), _capOn(xb, .4, -.1)],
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
  act: _alone(
    (c, t, k, talk) => _sits(c, 2.2, -.9, 0, t, reach: .9, nod: .22),
    props: (t, k) => [_prop(const On('letter', 2.2, -.2, y: 1.16, r: _pi))],
    air: (t, k) => k > .6 ? _hearts(t, 2.2, -.4, wide: .5) : const [],
  ),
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
            i == 0 ? -.8 : .8,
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
      ],
      bodies: [
        for (final (i, x) in [-.8, .8].indexed)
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
  act: _stroll(
    pace: 1.1,
    beside: const ['lamppost', 'cherry'],
    every: 8,
    props: (t, k) => [_moonFace(5, 9, -26, 1.1, .1, t)],
  ),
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
  act: _stroll(
    pace: .75,
    beside: const ['lamppost', 'cherry'],
    every: 8,
    glance: .6,
  ),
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
    hands: .55,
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
    hands: .55,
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
    hands: .55,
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
  act: (t, k, a, b, who) {
    final m = _stroll(
      alone: true,
      pace: 1.9,
      beside: const ['lamppost', 'cherry'],
      every: 8,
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
  set: _classroom,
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
      ),
      ..._pupils(t),
    ],
    bodies: [
      for (final x in [-2.4, -.8, .8, 2.4])
        _prop(On('schooldesk', x, 1.5, r: _pi)),
    ],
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
    (c, t, k, talk) => _sits(
      _coder(c),
      0,
      -1,
      0,
      t,
      reach: .82 + .05 * math.sin(t * 9),
      nod: .16 - .24 * _ease(.72, .8, k),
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
    (c, t, k, talk) => _sits(
      _teacher(c),
      0,
      -.8,
      0,
      t,
      seed: 2,
      reach: .8 + .04 * math.sin(t * 5) * (1 - _ease(.5, .6, k)),
      nod: .2 + .25 * _ease(.5, .62, k),
      blink: k > .64 ? 1 : 0,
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
  act: (t, k, a, b, who) => _stroll(
    alone: true,
    pace: .8,
    tired: 1,
    beside: const ['lamppost', 'hedge'],
    every: 8,
    wearA: _teacher,
  )(t, k, b, a, who),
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
    (c, t, k, talk) => _sits(
      _coder(c),
      0,
      -1,
      0,
      t,
      reach: .8 + .05 * math.sin(t * 8) * (1 - _ease(.55, .65, k)),
      nod: .18 + .3 * _ease(.55, .68, k),
      blink: k > .7 ? 1 : 0,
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
  from: const Shot(0, 0, .35, .12, 7, y: 1.7),
  to: const Shot(0, 0, 0, .08, 4.8, y: 1.8),
  act: _holds(Interaction.hug, wearA: _coder, wearB: _teacher),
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
      _sits(_coder(a), -1.5, -1.9, .05, t, nod: .1, roll: -.12),
      _sits(
        _teacher(b),
        -.5,
        -1.9,
        -.05,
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
  act: _stroll(
    pace: .8,
    gap: .8,
    tired: .4,
    beside: const ['lamppost', 'cherry'],
    every: 8,
    wearA: _coder,
    wearB: _teacher,
  ),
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
  act: _stroll(
    pace: 1,
    beside: const ['lamppost', 'hedge'],
    every: 7,
    wearA: _coder,
    wearB: _teacher,
  ),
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
  act: _stroll(
    pace: .6,
    beside: const ['lamppost', 'hedge'],
    every: 7,
    glance: .6,
    wearA: _coder,
    wearB: _teacher,
  ),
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
                turnToward(-1.0, .2, _ease(comes, comes + 1, t)),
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
  act: (t, k, a, b, who) => _rideScene(t, a, b, who, comes: -10, goes: 1),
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
  act: _stroll(
    alone: true,
    pace: .9,
    tired: .6,
    beside: const ['lamppost', 'hedge'],
    every: 8,
    wearA: _coder,
  ),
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
    props: (t, k) => [_smallMoon(-3.9, 3.0, -3.05, .32, 0, t)],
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
    props: (t, k) => [_smallMoon(-3.9, 3.0, -3.05, .32, 0, t)],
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
  from: const Shot(.6, 0, .3, .08, 6.4, y: 1.6),
  to: const Shot(-.2, 0, 0, .08, 5.6, y: 1.7),
  act: _passBy(wide: 4.8),
);

final _wonderSoup = _verse(
  [
    'I thought of warm soup, and your laugh behind the steam.',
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
  act: _stroll(hearts: true, pace: 1, beside: const ['cherry'], every: 5),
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
  act: _alone(
    (c, t, k, talk) => _stands(c, 0, .1, 0, t, reach: .82, wrap: .5, nod: .2),
    props: (t, k) => [_heartIn(0, 1.62 + .04 * math.sin(t * 2), .92, .5, t)],
    air: (t, k) => _hearts(t, 0, .5, wide: .6),
  ),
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
  act: _both(
    const Offset(-.95, .2),
    const Offset(.95, .2),
    hands: .7,
    nodA: (k) => .1,
    nodB: (k) => .1,
    props: (t, k) => [
      _heartIn(-.2 + .16 * math.sin(t), 1.75, .3, .36, t),
      _heartIn(.2 + .16 * math.sin(t), 1.75, .1, .36, t + .4),
    ],
    air: (t, k) => _hearts(t, 0, .2),
  ),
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
    props: (t, k) => [
      _smallMoon(-3.3, 2.9, -3.05, .36, .5 * _ease(.9, 1, k), t),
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
  act: (t, k, a, b, who) => _cut(actors: _crowd(t, n: 7)),
);

/// Waiting in the square, looking for one face.
_MoonPlay _waits({double still = 0, bool fix = false}) =>
    (t, k, a, b, who) => _cut(
      actors: [
        ..._crowd(t, still: still),
        _stands(
          a,
          0,
          .4,
          .1,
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
  act: _waits(),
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
  act: _waits(fix: true),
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
  act: _waits(),
);

/// b, coming through the crowd: from [far] to [near].
_MoonPlay _comes(double far, double near, {double still = .85}) =>
    (t, k, a, b, who) {
      final z = far + (near - far) * k;
      final stride = strideAt((z - far) * 1.0);
      final base = _stands(b, 0, z, 0, t, seed: 2);
      return _cut(
        actors: [
          for (final p in _crowd(t, still: still, clear: 1))
            if (p.pos.z < 1 && (p.pos.x.abs() > 1.5 || p.pos.z < z - .8)) p,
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
  act: _comes(-7.4, -5.4, still: .6),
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
  act: _comes(-5.4, -3.2),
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
  from: const Shot(0, .3, .25, .06, 5, y: 1.9),
  to: const Shot(0, .4, 0, .04, 3.4, y: 2),
  act: (t, k, a, b, who) => _cut(
    actors: [
      for (final p in _crowd(t, still: .85))
        if (p.pos.z < 0) p,
      _stands(
        a,
        0,
        .4,
        0,
        t,
        reach: .8,
        left: 0,
        wrap: 1,
        mouth: .35,
        jump: .06 * math.pow(math.sin(t * 4.4).abs(), 5),
      ),
    ],
    bodies: [_heartIn(.8, 2.9, .5, .55, t * 1.3)],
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
  from: const Shot(0, -2.6, -.2, .04, 4.4, y: 1.95),
  to: const Shot(0, -1.4, .1, .04, 3.4, y: 2.05),
  act: _comes(-3.2, -1.6),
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
    final z = -4.6 + 3.4 * k;
    final stride = strideAt(3.4 * k);
    return _cut(
      actors: [
        for (final p in _crowd(t, still: .8, clear: 1))
          if (p.pos.z < -4.9 || (p.pos.x.abs() > 2.4 && p.pos.z < 1)) p,
        _stands(a, 0, 1.0, _pi, t, jump: .04 * math.sin(t * 5).abs()),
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

_MoonPlay _atLast({double hands = 0, bool shaking = false}) =>
    (t, k, a, b, who) {
      final m = _both(
        const Offset(-.95, .3),
        const Offset(.95, .3),
        hands: hands,
        shake: shaking ? (t) => .02 * math.sin(t * 24) : null,
      )(t, k, a, b, who);
      return _cut(
        actors: [
          for (final p in _crowd(t, still: .9))
            if (p.pos.z < -1) p,
          ...m.actors,
        ],
        bodies: m.bodies,
        air: m.air,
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
  act: _atLast(shaking: true),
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
  act: _atLast(hands: .6),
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
  act: _atLast(hands: .6, shaking: true),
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
    play: (t, a, b) => act(t, (t / seconds).clamp(0.0, 1.0), a, b, ''),
  );
}

final _moonCredits = [
  _card(
    'Jump Then Fall',
    'A true story',
    _stroll(hearts: true, pace: 1.7),
    from: const Shot(0, 0, -.25, .04, 9, y: 3),
    to: const Shot(0, 0, 0, .04, 8, y: 2.9),
  ),
  _card(
    'Starring',
    '{a} and {b}\nas themselves',
    _passBy(),
    sky: _pinkDusk,
    set: _campus,
    from: const Shot(0, 0, .15, .05, 9, y: 3),
    to: const Shot(0, 0, -.1, .05, 8, y: 2.9),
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
      _dateSong,
      _dateDance,
      _dateFive,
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
  cues: _cuesOf(_moonChapters),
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

extension on Actor {
  /// The same pose with the legs of somebody walking.
  Actor withSwing(double swing) => swing == 0
      ? this
      : Actor(config: config, pos: pos, facing: facing, swing: swing, busy: 1);
}
