part of 'films.dart';

// --- 2. Something for the Sea ----------------------------------------------------------

const _shore = [
  On('palm', -6, -1),
  On('surfboard', 5.4, -.6),
  On('umbrella', 3.4, .2),
];

FilmShot _beachShot({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig) play,
  int top = 0x7CC6F2,
  int low = 0xFFE3C2,
  List<On> set = _shore,
  int sand = 0xF2DDAE,
  int sand2 = 0xEED7A5,
  double rough = 0,
  int? tone,
  String title = '',
  bool dark = false,
  bool rain = false,
  double stars = 0,
}) => FilmShot(
  seconds: seconds,
  title: title,
  top: top,
  low: low,
  ground: sand,
  ground2: sand2,
  far: tone ?? 0x4DB2DC,
  set: set,
  from: from,
  to: to,
  lines: lines,
  dark: dark,
  rain: rain,
  stars: stars,
  play: (t, a, b) {
    final m = play(t, a, b);
    return _cut(
      actors: m.actors,
      bodies: [
        _sea(t, rough, z0: -17.8, z1: -1.8, tone: tone, shore: true),
        ...m.bodies,
      ],
      air: m.air,
      out: m.out,
    );
  },
);

final FilmShot _sea1 = _beachShot(
  seconds: 17,
  top: 0xF2A07B,
  low: 0xFFE3C2,
  from: const Shot(0, -4, .5, .12, 18, y: 3),
  to: const Shot(0, -1, .1, .25, 9),
  lines: const [
    FilmLine(1, '', 'Every morning, {a} walks on the beach.'),
    FilmLine(6, '', 'Most days there are only shells.'),
    FilmLine(11.6, '', 'But today there is a bottle.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7, .4),
        const Offset(-.5, -.8),
        4,
        12.5,
        t,
        then: 1.4,
      ),
    ],
    bodies: [_prop(On('bottle', .7, -1.2, r: .6, y: .04 * math.sin(t * 2)))],
  ),
);

final FilmShot _sea2 = _beachShot(
  seconds: 20,
  top: 0x8CCBEF,
  from: const Shot(0, -1, -.3, .2, 6.5),
  to: const Shot(0, -1, .3, .16, 5, y: 1.8),
  lines: const [
    FilmLine(.8, 'a', 'Let me read it by the water.'),
    FilmLine(
      4,
      'Letter',
      '"To the person who finds this. Are you lonely too?"',
    ),
    FilmLine(9.4, 'Letter', '"Write back to me. I will wait."'),
    FilmLine(14, 'a', 'Someone out there is lonely, like me.'),
    FilmLine(17.4, 'a', 'All right. I will write back.'),
  ],
  play: (t, a, b) {
    final (me, letter) = _inHands(
      _stands(
        a,
        -.4,
        -.9,
        .3,
        t,
        nod: .2,
        talk: _says(_sea2, 'a', t),
        mouth: _pulse(13.8, 15.4, t) * .8,
      ),
      'letter',
    );
    return _cut(
      actors: [me],
      bodies: [letter, _prop(const On('bottle', .7, -1.0))],
    );
  },
);

final FilmShot _sea3 = _beachShot(
  seconds: 18,
  top: 0x6FB6E8,
  low: 0xFFF0D5,
  from: const Shot(0, -1, .2, .3, 9),
  to: const Shot(0, -5, -.2, .2, 12),
  lines: const [
    FilmLine(1, 'a', 'I wrote: "Yes. I am lonely. The sea is too loud here."'),
    FilmLine(6.2, 'a', '"What do you do when it is too loud?"'),
    FilmLine(10.6, 'a', 'Go, little bottle. Find my new friend.'),
  ],
  play: (t, a, b) {
    return _throws(
      _stands(
        a,
        0,
        -1,
        _pi,
        t,
        reach: 1.4 * _pulse(8.8, 11.4, t),
        left: 1 - _ease(8.8, 9.4, t) + _ease(11.4, 12.4, t),
        talk: _says(_sea3, 'a', t),
        arms: .7 * _pulse(13, 17, t),
      ),
      1,
      t - 10,
    );
  },
);

/// The bottle in one hand of [p], and from the moment [t] is 0 on its way over
/// the sea: it leaves from that hand, and drifts off.
Moment _throws(Actor p, int side, double t, {List<Actor> also = const []}) {
  final (held, bottle) = _inHands(
    p,
    'bottle',
    side: side,
    drop: .3,
    r: 0,
    take: 1 - _ease(0, .4, t),
  );
  if (t <= 0) return _cut(actors: [held, ...also], bodies: [bottle]);
  final from = p.copyWith(
    handLeft: held.handLeft,
    handRight: held.handRight,
    grip: 1,
    pos: V3(p.pos.x, p.pos.y, p.pos.z),
  );
  final hand = from.palm(left: side < 0), fly = _ease(0, 1.9, t);
  return _cut(
    actors: [held, ...also],
    bodies: [
      _prop(
        On(
          'bottle',
          hand.x,
          hand.z - .2 - 7 * fly - math.max(0, t - 1.9) * .5,
          y: (hand.y - .3) * (1 - fly) + 2.2 * math.sin(fly * _pi) + .05 * fly,
          r: _pi + fly * 9,
        ),
      ),
    ],
  );
}

const _isle = [
  On('lighthouse', 4.4, -1.6),
  On('rocks', -4.6, -1.8),
  On('rocks', 7.6, .6),
  On('parkbench', -1.8, -1.4),
];

final FilmShot _sea4 = _beachShot(
  seconds: 21,
  top: 0x9FC7DA,
  low: 0xF3EEE2,
  set: _isle,
  sand: 0xA9B79A,
  sand2: 0xA1B092,
  from: const Shot(3, -1, -.5, .1, 16, y: 4),
  to: const Shot(-.6, 0, .2, .2, 7),
  lines: const [
    FilmLine(1, '', 'Across the water, {b} takes care of an old lighthouse.'),
    FilmLine(5.6, '', 'Every day, {b} looks at the beach on the other side.'),
    FilmLine(10.4, 'b', 'It came back. After all this time, it came back.'),
    FilmLine(15, 'b', 'What do I do when it is too loud?'),
    FilmLine(18, 'b', 'I shout HUSS, as loud as I can.'),
  ],
  play: (t, a, b) {
    // Down for it, and up with it.
    final (her, bottle) = _inHands(
      _walks(
        b,
        const Offset(3.6, 1.2),
        const Offset(-.6, .2),
        4.5,
        9,
        t,
        then: .3,
        talk: _says(_sea4, 'b', t),
      ).copyWith(bend: .7 * _pulse(9, 10.6, t)),
      'bottle',
      drop: .25,
      r: 0,
      take: _ease(9.4, 10.2, t),
      from: const On('bottle', -.2, .95, y: .02, r: .5),
    );
    return _cut(
      actors: [her],
      bodies: [bottle, _prop(const On('lens', 4.4, -1.6))],
      air: t > 9.6 && t < 14 ? _sparkle(t, -.6, .2) : const [],
    );
  },
);

final FilmShot _sea5 = _beachShot(
  seconds: 22,
  top: 0xF7B98B,
  low: 0xFFE9CF,
  from: const Shot(0, -4, .4, .3, 13),
  to: const Shot(0, -5, -.4, .25, 11),
  lines: const [
    FilmLine(
      1,
      'Letter',
      '"I shouted HUSS. A bird fell off the roof. I laughed."',
    ),
    FilmLine(6.2, 'Letter', '"I burned the soup again today."'),
    FilmLine(10.4, 'Letter', '"You always burn it when you think too much."'),
    FilmLine(15, 'a', 'Strange. How does my friend know that?'),
    FilmLine(18.8, '', 'But the letters felt good, so {a} did not ask.'),
  ],
  play: (t, a, b) {
    // The bottle goes to and fro, and the days with it.
    final go = (t / 5.5) % 2.0, k = go < 1 ? go : 2 - go;
    // One reads what the other wrote.
    final (me, mine) = _inHands(
      _stands(
        a,
        -3.2,
        -.6,
        .6,
        t,
        nod: .2 - .3 * _pulse(14.8, 18, t),
        talk: _says(_sea5, 'a', t),
      ),
      'letter',
    );
    final (you, yours) = _inHands(
      _stands(b, 1.7, -.6, -.6, t, seed: 2, nod: .2),
      'letter',
    );
    return _cut(
      actors: [me, you],
      bodies: [
        mine,
        yours,
        _prop(
          On(
            'bottle',
            -4 + 8 * k,
            -5 - math.sin(k * _pi) * 3,
            y: .1 + .1 * math.sin(t * 3),
            r: t,
          ),
        ),
      ],
    );
  },
);

final FilmShot _sea6 = _beachShot(
  seconds: 18,
  top: 0x6F7F92,
  low: 0xC9CFD6,
  sand: 0xC9C2B0,
  sand2: 0xC1BAA8,
  tone: 0x4E7F96,
  rough: .5,
  from: const Shot(0, -1, -.4, .2, 12),
  to: const Shot(0, -1, 0, .14, 8),
  lines: const [
    FilmLine(1, '', 'Winter came. No letters. One week. One month.'),
    FilmLine(6.4, 'a', 'I miss someone, and I do not even know who.'),
    FilmLine(12.6, 'a', 'I should have written back.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(
        a,
        0,
        -.6,
        _pi - .3 + .5 * _ease(12.6, 13.4, t),
        t,
        talk: _says(_sea6, 'a', t),
        nod: .18 * (1 - _ease(12, 13, t)),
      ),
    ],
    bodies: [_prop(On('boat', -4.4, -4.6, y: _swell(t, .5) - .1, k: .8))],
  ),
);

/// Somebody at sea in the little boat.
Moment _afloat(
  double t,
  AvatarConfig a,
  double rough, {
  bool talk = false,
  double shout = 0,
  double x = 0,
  // Where they look, sitting and standing.
  double turn = -.6,
  double look = -.2,
}) {
  final y = _swell(t, rough);
  // On the bench at the back with an oar in each hand; to shout they stand up.
  final up = _ease(0, .4, shout), row = t * (1.5 + rough);
  final me =
      _stands(
        a,
        x - 1.15,
        0,
        // Up first, and only then round: the legs stay in the boat.
        turnToward(_pi / 2, look, _ease(.8, 1, up)),
        t,
        y: y + .62 - .37 * up,
        sit: 1 - up,
        knee: .4 * (1 - up),
        arms: shout * .9,
        mouth: shout,
        turn: turn * (1 - up),
        tilt: .06 * rough * math.sin(t * 1.7),
        talk: talk,
      ).copyWith(
        handLeft: V3(-.36, 1.38 + .04 * math.cos(row), .4 + .1 * math.sin(row)),
        handRight: V3(.36, 1.38 + .04 * math.cos(row), .4 + .1 * math.sin(row)),
        grip: 1 - up,
        busy: 1 - up,
      );
  return _cut(
    actors: [me],
    bodies: [
      _sea(t, rough, z0: -16, z1: 7.5, tone: rough > .6 ? 0x2E5268 : 0x4DB2DC),
      _prop(On('boat', x, 0, y: y - .05)),
      for (final s in const [-1.0, 1.0])
        _oar(
          // Pulled in when nobody rows.
          V3(x - .8, y + .75, s * .4) * up +
              me.copyWith(grip: 1).palm(left: s < 0) * (1 - up),
          V3(x - .6 + .8 * up, y + .8, s * (.64 - .2 * up)),
        ),
    ],
  );
}

/// An oar from the hand at [a] over the side at [b] and on into the water.
Body _oar(V3 a, V3 b) {
  final polys = <Poly>[];
  final along = (b - a).unit;
  final side = const V3(0, 1, 0).cross(along).unit, up = along.cross(side);
  V3 at(V3 p) => a + along * p.z + side * p.x + up * p.y;
  addBox(
    polys,
    const V3(-.035, -.035, -.16),
    const V3(.035, .035, 1.5),
    const Color(0xFFB98A5E),
    place: at,
  );
  addBox(
    polys,
    const V3(-.12, -.02, 1.45),
    const V3(.12, .02, 1.95),
    const Color(0xFFE5C08E),
    place: at,
  );
  return Body(polys);
}

final FilmShot _sea7 = FilmShot(
  seconds: 19,
  top: 0x8FB8D6,
  low: 0xF6E7D0,
  from: const Shot(0, 0, .8, .14, 13, y: 2),
  to: const Shot(0, 0, .2, .2, 8, y: 1.8),
  lines: const [
    FilmLine(1, 'a', 'I am coming, friend. I need to know.'),
    FilmLine(5, '', '{a} took a small boat, the compass and a pot of soup.'),
    FilmLine(10.4, 'a', 'Why does this feel like I did it before?'),
    FilmLine(14.6, '', 'Behind {a}, the sky turned black.'),
  ],
  play: (t, a, b) =>
      _afloat(t, a, .15 + .3 * _ease(13, 18, t), talk: _says(_sea7, 'a', t)),
);

final FilmShot _sea8 = FilmShot(
  seconds: 21,
  top: 0x141A2C,
  low: 0x3A4560,
  dark: true,
  rain: true,
  from: const Shot(0, 0, -.4, .16, 10, y: 2),
  to: const Shot(0, 0, .5, .1, 7.5, y: 2.2),
  lines: const [
    FilmLine(1, 'a', 'The waves! They are too big!'),
    FilmLine(5, '', 'No land in front. No land behind.'),
    FilmLine(9.4, 'a', 'It is too loud! What do I do when it is too loud?'),
    FilmLine(13.4, 'a', 'HUSS!'),
    FilmLine(16, 'a', 'HUUUUSS!'),
  ],
  play: (t, a, b) => _afloat(
    t,
    a,
    1,
    talk: _says(_sea8, 'a', t) && t < 13,
    shout: math.max(_pulse(13, 15.4, t), _pulse(15.6, 20, t)),
  ),
);

final FilmShot _sea9 = _beachShot(
  seconds: 22,
  top: 0x18203A,
  low: 0x515D86,
  dark: true,
  rain: true,
  rough: .9,
  tone: 0x2E5268,
  set: _isle,
  sand: 0x5F6D58,
  sand2: 0x586651,
  from: const Shot(2, -1, .4, .1, 14, y: 4),
  to: const Shot(0, -4, .1, .06, 17, y: 4),
  lines: const [
    FilmLine(1, 'b', 'Did the wind just say HUSS?'),
    FilmLine(4.6, 'b', 'Only one person in the world shouts like that.'),
    FilmLine(9, '', 'The lamp had been broken all winter.'),
    FilmLine(12.6, 'b', 'Please work. Please. Not again.'),
    FilmLine(16.4, 'b', 'HUSS! OVER HERE! {a}! HUSS!'),
  ],
  play: (t, a, b) {
    final lit = t > 14.6;
    return _cut(
      actors: [
        _walks(
          b,
          const Offset(-1, .4),
          const Offset(2, .9),
          8.4,
          11,
          t,
          then: turnToward(1.6, _pi - .4, _ease(14.6, 15.1, t)),
          talk: _says(_sea9, 'b', t) && !lit,
        ),
      ],
      bodies: [
        if (lit) _prop(const On('lens', 4.4, -1.6)),
        if (t > 15)
          _prop(On('boat', -6 + (t - 15) * .5, -8.4, y: _swell(t, .8), k: .8)),
      ],
      air: lit ? _sparkle(t, 4.2, -1) : const [],
    );
  },
);

final FilmShot _sea10 = _beachShot(
  seconds: 25,
  top: 0xF4A582,
  low: 0xFFE9CF,
  set: _isle,
  sand: 0xA9B79A,
  sand2: 0xA1B092,
  from: const Shot(0, 0, -.5, .2, 11),
  to: const Shot(0, .6, .2, .14, 6, y: 1.6),
  lines: const [
    FilmLine(1, 'a', 'You are the one who wrote the letters.'),
    FilmLine(5.4, 'b', 'Yes.'),
    FilmLine(7.6, 'a', 'Last night you shouted my name.'),
    FilmLine(11.4, 'a', 'I never told you my name.'),
    FilmLine(15, 'b', '...I know.'),
    FilmLine(
      18.6,
      'b',
      'Let me hold you first. Then I will tell you everything.',
    ),
  ],
  play: (t, a, b) {
    const pa = Offset(-1.5, .6), pb = Offset(1.5, .6);
    final boat = _prop(const On('wreck', -4.8, 1.1, r: .4));
    final lens = _prop(const On('lens', 4.4, -1.6));
    if (t < 16.6) {
      return _cut(
        actors: [
          _walks(
            a,
            const Offset(-4.4, -2),
            pa,
            1.4,
            5,
            t,
            then: _pi / 2,
            talk: _says(_sea10, 'a', t),
          ),
          _stands(
            b,
            pb.dx,
            pb.dy,
            -_pi / 2,
            t,
            talk: _says(_sea10, 'b', t),
            seed: 2,
          ),
        ],
        bodies: [boat, lens],
      );
    }
    final (who, air) = _hug(t - 16.6, a, b, pa, pb, spin: true);
    return _cut(actors: who, bodies: [boat, lens], air: air);
  },
);

final FilmShot _sea11 = _beachShot(
  seconds: 17,
  top: 0x2B2F66,
  low: 0xF08F6F,
  stars: .35,
  dark: true,
  from: const Shot(0, 0, .3, .2, 8),
  to: const Shot(0, -6, 0, .12, 15, y: 3),
  lines: const [
    FilmLine(1, 'a', 'We do not need the bottle anymore.'),
    FilmLine(4.6, 'b', 'Someone else will need it.'),
    FilmLine(
      8,
      'Letter',
      '"If someone forgets you, do not give up. Shout louder."',
    ),
  ],
  play: (t, a, b) {
    return _throws(
      _stands(
        b,
        -1.0,
        -.6,
        _pi + .12,
        t,
        talk: _says(_sea11, 'b', t),
        seed: 2,
        reach: 1.4 * _pulse(5.6, 7.4, t),
        left: 0,
      ),
      1,
      t - 6.4,
      also: [_stands(a, .9, -.6, _pi - .12, t, talk: _says(_sea11, 'a', t))],
    );
  },
);

// The long version: what neither of them dared to write.

const _kitchen = [
  On('backwall', 0, -3.6),
  On('stove', -4.6, -2.8),
  On('sinkunit', -6.8, -2.8),
  On('table', 0, 0),
  On('coats', 3.8, -3.4),
  On('nightwindow', 0, -3.4),
];

FilmShot _atHome({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  int top = 0x9C7B62,
  int low = 0xE8D3BF,
  bool dark = false,
  double gloom = .35,
  List<On> set = _kitchen,
  String title = '',
}) => _scene(
  title: title,
  seconds: seconds,
  lines: lines,
  top: top,
  low: low,
  ground: 0xCDA079,
  ground2: 0xC4966E,
  dark: dark,
  gloom: gloom,
  set: set,
  from: from,
  to: to,
  act: act,
);

const _lampRoom = [
  On('stonewall', 0, -3.6),
  On('biglamp', 0, -1.4),
  On('nightwindow', -4.4, -3.4),
  On('nightwindow', 4.4, -3.4),
  On('crate', 5.8, -1.6),
];

FilmShot _inLampRoom({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  double gloom = .6,
  double nerves = .15,
  double Function(double t)? shade,
  double Function(double t)? flash,
}) => _scene(
  seconds: seconds,
  lines: lines,
  top: 0x1A2038,
  low: 0x3E4664,
  ground: 0x8A8078,
  ground2: 0x817870,
  gloom: gloom,
  nerves: nerves,
  set: _lampRoom,
  from: from,
  to: to,
  act: act,
  shade: shade,
  flash: flash,
);

/// A small house by the sea, and what nobody says out loud.
final FilmShot _seaBefore = _beachShot(
  seconds: 25,
  title: 'Something for the Sea',
  top: 0x8FB3CC,
  low: 0xF6DEC2,
  set: const [
    On('cottage', -4.4, -.4, r: .12),
    On('postbox', -2.2, .2),
    On('palm', 6.8, -.8),
  ],
  from: const Shot(-1.6, 0, -.3, .16, 13, y: 2.2),
  to: const Shot(.5, .4, .12, .1, 7.6, y: 1.7),
  lines: const [
    FilmLine(5, '', '{a} lives alone in a small house by the sea.'),
    FilmLine(10, '', 'Two years ago, there was a terrible storm.'),
    FilmLine(15, '', 'Since then, the whole town is strange around {a}.'),
    FilmLine(20, '', 'They smile. They look away. Nobody says why.'),
  ],
  play: (t, a, b) {
    final look = _pulse(14, 21, t), away = _ease(20.8, 21.8, t);
    return _cut(
      actors: [
        // From his door to the sea, past everybody.
        _walks(
          a,
          const Offset(-3.6, 1.0),
          const Offset(.5, 1.5),
          3,
          13.4,
          t,
          then: 1.0,
        ).copyWith(
          turn: .5 * _pulse(15.4, 19, t) - .5 * _ease(22, 23, t),
          nod: .2 * _ease(22, 23, t),
        ),
        ..._whisperers(3.0, .3, t, who: 1, look: look, away: away),
        // Somebody who only smiles, and has to go.
        _roams(_passer(9), const [
          (0, Offset(9.6, -.6)),
          (6, Offset(5.2, -.8)),
          (20.8, Offset(5.2, -.8)),
          (25, Offset(9.4, -.6)),
        ], t),
      ],
    );
  },
);

final FilmShot _seaChair = _atHome(
  seconds: 24,
  from: const Shot(0, 0, .5, .26, 9, y: 1.4),
  to: const Shot(.4, 0, 0, .16, 6, y: 1.5),
  lines: const [
    FilmLine(1, '', 'There are two chairs at the table. {a} always sets both.'),
    FilmLine(6.6, 'a', 'Why do I always cook for two? I live alone.'),
    FilmLine(12, 'a', 'Well, little bottle. Tonight you are my guest.'),
    FilmLine(17, 'a', 'Wait. There is a letter inside.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _sits(
        a,
        -1.75,
        0,
        _pi / 2,
        t,
        reach: .7,
        talk: who == 'a',
        nod: .22 * (1 - _ease(9.6, 10.6, t)) + .3 * _ease(19, 21, t),
      ),
    ],
    bodies: [
      _prop(const On('chair', -1.75, 0, r: _pi / 2)),
      _prop(const On('chair', 1.75, 0, r: -_pi / 2)),
      _prop(const On('soup', -.5, .1, y: .92, k: .8)),
      _prop(const On('soup', .5, .1, y: .92, k: .8)),
      _prop(const On('bottle', 0, -.4, y: .92)),
    ],
  ),
);

final FilmShot _seaStairs = _inLampRoom(
  seconds: 23,
  from: const Shot(-2, 0, -.4, .2, 9, y: 1.6),
  to: const Shot(0, 0, .2, .14, 6.6, y: 1.8),
  lines: const [
    FilmLine(1, '', '{b} lives alone at the top of the lighthouse.'),
    FilmLine(6, 'Letter', '"Do you have a family? Does anyone visit you?"'),
    FilmLine(10.6, 'b', 'Dear friend. I had someone. A long time ago.'),
    FilmLine(15.6, 'b', 'No. I can not write that.'),
    FilmLine(19, 'b', 'Dear friend. Only the birds visit me.'),
  ],
  act: (t, a, b, who) {
    final (her, letter) = _inHands(
      _sits(
        b,
        2.2,
        .7,
        -.5,
        t,
        talk: who == 'b',
        nod: .2 - .3 * _pulse(14.8, 18.4, t),
        roll: .12 * _pulse(15.4, 18, t),
      ),
      'letter',
    );
    return _cut(
      actors: [her],
      bodies: [
        letter,
        _prop(const On('stool', 2.2, .7, k: .82)),
        _prop(const On('biglight', 0, -1.4)),
        _prop(const On('bottle', 3.1, .9)),
      ],
    );
  },
);

final FilmShot _seaQuestions = _beachShot(
  seconds: 24,
  top: 0xB98FC4,
  low: 0xFFD3B0,
  from: const Shot(0, -2, -.35, .24, 12),
  to: const Shot(0, -1.4, .2, .16, 9, y: 1.6),
  lines: const [
    FilmLine(1, 'Letter', '"What is your name? You never told me."'),
    FilmLine(5.4, 'Letter', '"My name is not important."'),
    FilmLine(9.4, 'Letter', '"Have we met before?"'),
    FilmLine(13, '', 'This time, the bottle took four days to come back.'),
    FilmLine(18, 'Letter', '"Please ask me something else."'),
  ],
  play: (t, a, b) {
    final wait = _ease(12, 13, t);
    return _cut(
      actors: [
        _stands(
          a,
          -3,
          -.4,
          _pi - .5,
          t,
          sit: 1,
          reach: .3,
          nod: -.1 + .2 * _ease(18, 19, t),
        ),
        _stands(
          b,
          3,
          -.4,
          _pi + .5,
          t,
          seed: 2,
          sit: 1,
          reach: .5,
          nod: .22 * wait,
        ),
      ],
      bodies: [
        _prop(
          On(
            'bottle',
            t < 12 ? 3 * math.cos(t * .7) : 2.4 - 5 * _ease(16.4, 18, t),
            -5.4,
            y: .08 * math.sin(t * 3),
            r: t * .5,
          ),
        ),
        _prop(On('boat', -9 + t * .3, -14, k: .8, y: -.1)),
      ],
    );
  },
);

final FilmShot _seaClosing = _inLampRoom(
  seconds: 24,
  gloom: .75,
  from: const Shot(1, 0, .4, .16, 7, y: 1.7),
  to: const Shot(1.4, .4, 0, .1, 4.8, y: 1.8),
  lines: const [
    FilmLine(1, '', 'Then a different letter came for {b}.'),
    FilmLine(
      5.4,
      'Notice',
      '"The lighthouse is old. We will close it in spring."',
    ),
    FilmLine(10.4, 'Notice', '"You must leave. Thank you for your work."'),
    FilmLine(15, 'b', 'Then I will have no window to watch from.'),
    FilmLine(19.4, 'b', 'I have run out of time.'),
  ],
  act: (t, a, b, who) {
    final fold = _ease(19, 21, t);
    final (her, letter) = _inHands(
      _stands(
        b,
        1.4,
        .4,
        0,
        t,
        talk: who == 'b',
        nod: .24 - .2 * _pulse(14.6, 18, t),
        turn: -.4 * _ease(20, 21.4, t),
      ),
      'letter',
      up: -.3 * fold,
      out: -.04 * fold,
    );
    return _cut(
      actors: [her],
      bodies: [_prop(const On('biglight', 0, -1.4)), letter],
    );
  },
);

final FilmShot _seaDoNot = _beachShot(
  seconds: 22,
  top: 0xC9A98F,
  low: 0xF3DCC0,
  rough: .2,
  from: const Shot(0, -1, .4, .24, 9),
  to: const Shot(0, -.8, -.1, .12, 5, y: 1.7),
  lines: const [
    FilmLine(1, 'a', 'I asked my friend: "Can I visit you?"'),
    FilmLine(5, 'Letter', '"Do not come. Please. Never come here."'),
    FilmLine(9.6, 'a', 'That is all? Maybe there is more on the back.'),
    FilmLine(14, '', 'There was nothing on the back.'),
    FilmLine(17.6, 'a', '...I thought you liked me.'),
  ],
  play: (t, a, b) {
    final flip = _ease(10.4, 11.4, t);
    final (me, letter) = _inHands(
      _stands(
        a,
        0,
        -.7,
        .15,
        t,
        nod: .1 + .24 * _ease(16.4, 18, t),
        talk: _says(_seaDoNot, 'a', t),
        mouth: .5 * _pulse(.4, 4, t),
      ),
      'letter',
      r: _pi + flip * _pi,
      up: -.3 * _ease(17, 19, t),
      out: -.04 * _ease(17, 19, t),
    );
    return _cut(
      actors: [me],
      bodies: [letter, _prop(const On('bottle', .8, -1))],
    );
  },
);

final FilmShot _seaShelf = _atHome(
  seconds: 23,
  dark: true,
  top: 0x22263F,
  low: 0x4A4660,
  gloom: .8,
  set: const [
    On('nightwall', 0, -3.6),
    On('nightwindow', -4, -3.4),
    On('table', -3.6, -.8),
    On('chair', -1.9, -.8, r: -_pi / 2),
    On('tallbooks', 2.6, -2.9),
    On('coats', 5.4, -3.4),
  ],
  from: const Shot(0, 0, -.4, .2, 9, y: 1.6),
  to: const Shot(2, -1, .1, .12, 5.4, y: 1.8),
  lines: const [
    FilmLine(1, 'a', 'Fine. No more letters.'),
    FilmLine(5, '', '{a} hid the bottle, and found an old compass there.'),
    FilmLine(10, 'a', 'I have never seen this before.'),
    FilmLine(
      14.6,
      '',
      'On the back, someone had written: "So you always come home."',
    ),
  ],
  act: (t, a, b, who) {
    // Up to the shelf with it, and there it stays.
    final put = _ease(5.4, 7.4, t);
    final (me, bottle) = _inHands(
      _walks(
        a,
        const Offset(-1.4, .4),
        const Offset(2.4, -1.3),
        2,
        5,
        t,
        then: t < 9 ? _pi : _pi + .1,
        talk: who == 'a',
      ),
      'bottle',
      drop: .25,
      r: 0,
      up: .5 * put,
      out: .1 * put,
      take: 1 - _ease(8, 8.8, t),
      from: t < 8 ? null : const On('bottle', 2.4, -2.3, y: 2.1),
    );
    return _cut(actors: [me], bodies: [bottle]);
  },
);

final FilmShot _seaWaits = _beachShot(
  seconds: 22,
  top: 0x5F6E82,
  low: 0xB9C2CB,
  set: _isle,
  sand: 0x8F9C86,
  sand2: 0x88957F,
  tone: 0x47748A,
  rough: .6,
  rain: true,
  from: const Shot(2, -1, .5, .16, 15, y: 3),
  to: const Shot(-.6, -1.2, 0, .12, 6.4, y: 1.6),
  lines: const [
    FilmLine(1, '', '{b} waited by the water every morning.'),
    FilmLine(6, '', 'No bottle came.'),
    FilmLine(10, 'b', 'I told you not to come. I was trying to protect you.'),
    FilmLine(16, 'b', 'I should have told you the truth.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _walks(
        b,
        const Offset(3, 1.2),
        const Offset(-.6, -1.2),
        .6,
        6,
        t,
        then: _pi - .5 + 1.0 * _ease(10, 11, t),
        talk: _says(_seaWaits, 'b', t),
      ),
    ],
    bodies: [_prop(const On('dimlight', 4.4, -1.6, y: 6.2, k: .9))],
  ),
);

final FilmShot _seaGlass = _inLampRoom(
  seconds: 23,
  gloom: .9,
  nerves: .7,
  from: const Shot(0, 0, -.3, .14, 8, y: 1.8),
  to: const Shot(-.4, 0, .2, .2, 6, y: 1.4),
  flash: (t) => _bolted(t, 3.4) + _bolted(t, 15.6),
  shade: (t) => t < 4 ? 0 : .7 * _flicker(t, 4),
  lines: const [
    FilmLine(.8, 'b', 'The wind is too strong. Hold on, please!'),
    FilmLine(6, 'b', 'No! The lamp! The glass is broken!'),
    FilmLine(10.4, '', 'Now the lighthouse was dark.'),
    FilmLine(15.6, 'b', 'If a boat comes tonight, it will hit the rocks.'),
  ],
  act: (t, a, b, who) {
    final out = t > 5.4;
    return _cut(
      actors: [
        _stands(
          b,
          -1.32,
          -.55,
          // Both hands against the lamp.
          2.15 - 1.75 * _ease(14.6, 16, t),
          t,
          talk: who == 'b',
          reach: 1.2 * _pulse(.4, 7, t),
          bend: .5 * _ease(7.4, 9, t) * (1 - _ease(14, 15, t)),
          knee: .3 * _ease(7.4, 9, t) * (1 - _ease(14, 15, t)),
          tuck: _ease(15, 16, t),
          mouth: _pulse(5, 6, t),
        ),
      ],
      bodies: [
        _prop(On(out ? 'dimlight' : 'biglight', 0, -1.4)),
        if (out) _prop(const On('glassbits', -.6, .3)),
        if (out) _prop(const On('glassbits', .5, .4, r: 2)),
      ],
    );
  },
);

final FilmShot _seaCork = _atHome(
  seconds: 24,
  dark: true,
  top: 0x3A4054,
  low: 0x7E8494,
  gloom: .5,
  from: const Shot(-1, 0, .3, .18, 7, y: 1.5),
  to: const Shot(-1.4, 0, -.1, .1, 4.8, y: 1.6),
  lines: const [
    FilmLine(1, 'a', 'Wait. There is another paper under the cork.'),
    FilmLine(5.6, 'Letter', '"I said do not come because I am scared."'),
    FilmLine(10.4, 'Letter', '"The sea already took you from me once."'),
    FilmLine(15.4, 'a', 'Took me? From who?'),
    FilmLine(19.4, 'a', 'Who ARE you?'),
  ],
  act: (t, a, b, who) {
    final (me, letter) = _inHands(
      _sits(
        a,
        -1.75,
        0,
        _pi / 2 - .7,
        t,
        talk: who == 'a',
        nod: .2 - .3 * _ease(18.4, 19.4, t),
        mouth: .5 * _pulse(13.8, 16, t),
      ),
      'letter',
    );
    return _cut(
      actors: [me],
      bodies: [
        letter,
        _prop(const On('chair', -1.75, 0, r: _pi / 2 - .7)),
        _prop(const On('chair', 1.75, 0, r: -_pi / 2)),
        _prop(const On('bottle', -.4, -.3, y: .92)),
      ],
    );
  },
);

final FilmShot _seaCompass = FilmShot(
  seconds: 22,
  top: 0x0E1322,
  low: 0x2E3850,
  dark: true,
  rain: true,
  gloom: .8,
  nerves: 1,
  from: const Shot(0, 0, .5, .1, 9, y: 2.2),
  to: const Shot(0, 0, -.3, .2, 6.6, y: 1.8),
  flash: (t) => _bolted(t, 2.4) + _bolted(t, 13),
  shade: (t) => t < 4.4 || t > 6 ? 0 : .9 * _pulse(4.4, 6, t),
  lines: const [
    FilmLine(.8, 'a', 'I know this storm. I have been in it before!'),
    FilmLine(6.4, 'a', 'The compass! No!'),
    FilmLine(10.2, '', 'The compass fell into the deep water.'),
    FilmLine(14.4, 'a', 'Somebody was shouting my name that night.'),
    FilmLine(18.8, 'a', 'Who was shouting?'),
  ],
  play: (t, a, b) {
    // The storm of the scene before goes on.
    final m = _afloat(t + 21, a, 1, talk: _says(_seaCompass, 'a', t));
    return _cut(
      actors: m.actors,
      bodies: [
        ...m.bodies,
        if (t < 5)
          _prop(On('compass', 0, .3, y: _swell(t + 21, 1) + .6))
        else if (t < 9)
          _prop(On('compass', 1.4, 2.2, y: .5 - (t - 5) * .5, r: t)),
        // The wave.
        if (t > 3 && t < 7)
          Body([
            for (var i = 0; i < 5; i++)
              ..._stand(
                On(
                  'cloud',
                  -9 + (t - 3) * 5 + i * .5,
                  -2.4 + i * 1.2,
                  y: 1.6 + math.sin(i * 1.4),
                  k: .8,
                ),
              ),
          ]),
      ],
    );
  },
);

final FilmShot _seaSees = FilmShot(
  seconds: 22,
  top: 0x10162A,
  low: 0x3A4668,
  dark: true,
  rain: true,
  gloom: .6,
  nerves: .7,
  from: const Shot(0, 0, 0, .06, 7, y: 2.4),
  to: const Shot(1, -3, -.15, .06, 12, y: 3),
  lines: const [
    FilmLine(1, 'a', 'A light! There is a light!'),
    FilmLine(5, 'a', 'And that voice. I know that voice.'),
    FilmLine(9, 'a', 'I knew it before the letters.'),
    FilmLine(13, 'a', 'I AM HERE! I AM HERE!'),
    FilmLine(17.4, '', 'Then the light went out.'),
  ],
  play: (t, a, b) {
    final m = _afloat(
      t,
      a,
      .9,
      talk: _says(_seaSees, 'a', t) && t < 13,
      shout: _pulse(12.6, 16, t),
      x: 2 * _ease(9, 21, t),
      turn: .9,
      look: _pi - .5,
    );
    final lit = math.sin(t * 1.6) > -.2;
    return _cut(
      actors: m.actors,
      bodies: [
        ...m.bodies,
        _prop(const On('lighthouse', 5, -17, y: -.6)),
        _prop(const On('rocks', 5, -16, y: -.4, k: 1.6)),
        if (lit) _prop(const On('lens', 5, -17, y: -.6)),
      ],
    );
  },
);

final FilmShot _seaShouts = _beachShot(
  seconds: 23,
  top: 0x0C1122,
  low: 0x2C3550,
  dark: true,
  rain: true,
  rough: 1,
  tone: 0x243F52,
  set: _isle,
  sand: 0x5F6D58,
  sand2: 0x586651,
  from: const Shot(2.4, 0, .35, .1, 11, y: 3),
  to: const Shot(1.4, -.6, 0, .08, 6, y: 1.8),
  lines: const [
    FilmLine(1, 'b', 'No! Not now! Come back on!'),
    FilmLine(5, '', 'The lamp died. This time it did not come back.'),
    FilmLine(9.6, 'b', 'HUSS! THIS WAY! HUSS!'),
    FilmLine(13.4, '', '{b} shouted until there was no voice left.'),
    FilmLine(18.4, 'b', '...Please. Do not take {a} from me twice.'),
  ],
  play: (t, a, b) {
    final shout = _pulse(9, 13, t);
    return _cut(
      actors: [
        t < 8.4
            ? _walks(
                b,
                const Offset(3.0, .9),
                const Offset(1.4, -1.2),
                4.6,
                7.6,
                t,
                then: _pi,
                talk: t < 4,
              )
            : _stands(
                b,
                1.4,
                -1.2,
                _pi - .7 * _ease(16, 18, t),
                t,
                arms: .9 * shout,
                mouth: math.max(shout, .3 * _pulse(18.4, 20, t)),
                nod: .3 * _ease(16.6, 18, t),
                bend: .3 * _ease(16.6, 19, t),
              ),
      ],
      bodies: [
        if (t < 2.4 && math.sin(t * 7) > 0) _prop(const On('lens', 4.4, -1.6)),
      ],
    );
  },
);

final FilmShot _seaWreck = _beachShot(
  seconds: 25,
  top: 0x9FA9B8,
  low: 0xE9D9CC,
  set: _isle,
  sand: 0xA0AD93,
  sand2: 0x99A68B,
  from: const Shot(-2, 0, .4, .3, 13, y: 1.4),
  to: const Shot(-3.6, .4, .1, .18, 6.4, y: 1.4),
  lines: const [
    FilmLine(1.4, '', 'In the morning, the sea was calm.'),
    FilmLine(6, '', 'There was a broken boat on the sand.'),
    FilmLine(11, 'b', 'I told you not to come.'),
    FilmLine(15.4, 'b', 'Why did you not listen? You never listen.'),
    FilmLine(21, 'a', '...huss.'),
  ],
  play: (t, a, b) {
    final down = _ease(9, 10.4, t) - _ease(21, 22, t);
    return _cut(
      actors: [
        t < 9
            ? _walks(
                b,
                const Offset(3, 1),
                const Offset(-3.0, .8),
                2,
                8,
                t,
                then: -_pi / 2,
              )
            : _stands(
                b,
                -3.0,
                .8,
                -_pi / 2 - 1.1 * _ease(21, 21.8, t),
                t,
                talk: _says(_seaWreck, 'b', t),
                bend: .35 * down,
                nod: .35 * down,
                tuck: .7 * down,
                mouth: .7 * _pulse(21, 24, t),
              ),
      ],
      bodies: [
        _prop(const On('wreck', -4.8, 1.1, r: .4)),
        _prop(const On('soup', -3.9, 1.9, r: 1)),
      ],
    );
  },
);

final FilmShot _seaTruth = _inLampRoom(
  seconds: 24,
  gloom: .3,
  nerves: 0,
  from: const Shot(0, .8, .35, .18, 7, y: 1.5),
  to: const Shot(0, .8, -.1, .12, 5, y: 1.5),
  lines: const [
    FilmLine(1, 'b', 'Two years ago we lived in your house. You and me.'),
    FilmLine(6, 'a', 'The second chair...'),
    FilmLine(8.8, 'b', 'It is mine.'),
    FilmLine(11.4, 'b', 'In the storm you hit your head. You forgot me.'),
    FilmLine(16.4, 'a', 'I forgot you?'),
    FilmLine(19, 'b', 'You looked at me and asked: "Who are you?"'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _sits(
        a,
        -1.5,
        1,
        1.0,
        t,
        reach: .7,
        talk: who == 'a',
        nod: .2 * _pulse(11, 17, t) + .2 * _pulse(18.6, 20, t),
      ),
      _sits(
        b,
        1.5,
        1,
        -1.0,
        t,
        seed: 2,
        reach: .7,
        talk: who == 'b',
        nod: .25 * _pulse(.2, 12, t),
      ),
    ],
    bodies: [
      _prop(const On('dimlight', 0, -1.4)),
      _prop(const On('stool', -1.5, 1, k: .82)),
      _prop(const On('stool', 1.5, 1, k: .82)),
      _prop(const On('crate', 0, 1.2, k: .9)),
      _prop(const On('soup', 0, 1.2, y: .9)),
    ],
  ),
);

/// What {b} did in the dark, every night.
final FilmShot _seaRowing = _beachShot(
  seconds: 26,
  top: 0x1B2450,
  low: 0x6A6E9E,
  tone: 0x2F5C86,
  sand: 0xC9B78E,
  sand2: 0xC2AF86,
  dark: true,
  stars: .8,
  from: const Shot(0, -2, -.5, .16, 13, y: 2.4),
  to: const Shot(.2, -.6, .15, .14, 6.4, y: 1.4),
  lines: const [
    FilmLine(1, 'b', 'The doctor said the truth could hurt you.'),
    FilmLine(6, 'b', 'So I moved to where I could see your window.'),
    FilmLine(11, 'b', 'The bottle never crossed the sea, {a}.'),
    FilmLine(15.6, 'b', 'I rowed here every night, and put it in the sand.'),
    FilmLine(21, 'b', 'I only wanted you to know me again.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      if (t < 13)
        _walks(
          b,
          const Offset(-4.2, -1.4),
          const Offset(.2, -.4),
          3,
          10,
          t,
          then: .4,
        )
      else
        _stands(
          b,
          .2,
          -.4,
          turnToward(.4, 1.1, _ease(18, 20, t)),
          t,
          bend: .8 * _pulse(13, 17, t),
          reach: .8 * _pulse(13, 17, t),
          nod: .2 * _ease(19, 21, t),
        ),
    ],
    bodies: [
      _prop(On('boat', -5.4, -3.4, y: _swell(t, .1) - .1, k: .8)),
      if (t > 15) _prop(const On('bottle', .6, .4, r: .6)),
    ],
  ),
);

final FilmShot _seaLast = _inLampRoom(
  seconds: 22,
  gloom: .35,
  nerves: 0,
  from: const Shot(0, 0, -.35, .16, 9, y: 1.8),
  to: const Shot(0, 0, 0, .12, 7, y: 1.9),
  shade: (t) => .88 * _ease(17.6, 18.4, t),
  lines: const [
    FilmLine(1, 'a', 'I am sorry. I still do not remember you.'),
    FilmLine(5.2, 'b', 'I know. It is all right.'),
    FilmLine(8.6, 'a', 'But I fell in love with you anyway. Twice.'),
    FilmLine(13.6, 'a', 'So tell me again. What is your name?'),
    FilmLine(17.4, 'b', '{b}. My name is {b}.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -1.5,
        -.3,
        1.9,
        t,
        talk: who == 'a',
        reach: 1.1 * _ease(9.6, 10.4, t),
        left: 0,
      ),
      _stands(
        b,
        1.5,
        -.3,
        -1.9,
        t,
        seed: 2,
        talk: who == 'b' && t < 14,
        reach: 1.1 * _ease(9.6, 10.4, t),
        right: 0,
        nod: .3 * _pulse(13.8, 17, t),
      ),
    ],
    bodies: [_prop(On(t > 17.9 ? 'dimlight' : 'biglight', 0, -1.4))],
  ),
);

final FilmShot _seaYear = _atHome(
  seconds: 19,
  gloom: .1,
  from: const Shot(0, 0, -.4, .22, 8, y: 1.4),
  to: const Shot(0, 0, .15, .16, 6, y: 1.5),
  lines: const [
    FilmLine(1, '', 'One year later. Two chairs. Two people.'),
    FilmLine(5.4, 'a', 'I burned the soup.'),
    FilmLine(8, 'b', 'You were thinking too much again.'),
    FilmLine(12, 'a', 'I was thinking about you.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _sits(a, -1.75, 0, _pi / 2 - .3, t, reach: .7, talk: who == 'a'),
      _sits(
        b,
        1.75,
        0,
        -_pi / 2 + .3,
        t,
        seed: 2,
        reach: .7,
        talk: who == 'b',
        turn: .4 * _pulse(10, 13, t),
      ),
    ],
    bodies: [
      _prop(const On('chair', -1.75, 0, r: _pi / 2 - .3)),
      _prop(const On('chair', 1.75, 0, r: -_pi / 2 + .3)),
      _prop(const On('soup', -.5, .1, y: .92, k: .8)),
      _prop(const On('soup', .5, .1, y: .92, k: .8)),
      _prop(const On('bottle', 0, -.4, y: .92)),
    ],
    air: t > 13 ? _sparkle(t, 0, 0, kind: 'heart') : const [],
  ),
);

final _somethingForTheSea = Film(
  'sea',
  'Something for the Sea',
  'Drama',
  'Two lonely people write to each other in a bottle. One of them is '
      'hiding something.',
  const Color(0xFF4DB2DC),
  [
    _seaBefore,
    _sea1,
    _seaChair,
    _sea2,
    _sea3,
    _sea4,
    _seaStairs,
    _sea5,
    _seaQuestions,
    _seaClosing,
    _seaDoNot,
    _seaShelf,
    _sea6,
    _seaWaits,
    _seaGlass,
    _seaCork,
    _sea7,
    _sea8,
    _seaCompass,
    _sea9,
    _seaSees,
    _seaShouts,
    _seaWreck,
    _sea10,
    _seaTruth,
    _seaRowing,
    _seaLast,
    _seaYear,
    _sea11,
    _credits('Something for the Sea', const [
      'The bottle: itself',
      'Soup by {a}',
      'For everyone who waits to be known again',
    ]),
  ],
  parts: [
    (_seaBefore, 'A House by the Sea'),
    (_sea1, 'The Bottle'),
    (_sea4, 'The Lighthouse'),
    (_seaQuestions, 'What Is Your Name?'),
    (_seaDoNot, 'Do Not Come'),
    (_sea6, 'Winter'),
    (_seaCork, 'Under the Cork'),
    (_sea7, 'Into the Storm'),
    (_sea9, 'The Light'),
    (_seaWreck, 'The Morning After'),
    (_seaTruth, 'Two Chairs'),
    (_seaYear, 'One Year Later'),
  ],
);
