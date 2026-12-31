part of 'films.dart';

// --- 1. The Last Star ---------------------------------------------------------------

const _night = 0x0C1030, _dusk = 0x3B2F66;

const _terrace = [
  On('telescope', 1.6, -.6, r: .5),
  On('sunbed', -3.6, -.4, r: _pi / 2),
  On('pottree', -5.4, -2.4),
  On('pottree', 5.2, -2.2),
  On('lamppost', 6.4, .4),
];

/// How it was before: a sky full of them.
final FilmShot _starOnce = FilmShot(
  seconds: 22,
  title: 'The Last Star',
  top: _night,
  low: 0x5A4480,
  stars: 1,
  dark: true,
  ground: 0x8A6A52,
  ground2: 0x7F604A,
  set: _terrace,
  from: const Shot(-.4, .6, -.4, -.04, 14, y: 5),
  to: const Shot(-.4, .6, .1, .1, 7, y: 1.6),
  lines: const [
    FilmLine(5, '', '{a} and {b} live in a small house with a flat roof.'),
    FilmLine(10.4, '', 'Every night they climb up and count the stars.'),
    FilmLine(15.6, '', 'It is their favorite thing in the world.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      for (final (i, c) in [a, b].indexed)
        _stands(
          c,
          i == 0 ? -1.16 : .36,
          1,
          0,
          t,
          sit: 1,
          reach: .3 + .7 * _pulse(8 + i * 4, 12 + i * 4, t),
          // Each points with the hand on the outside.
          left: i == 0 ? 1 : 0,
          right: i == 0 ? 0 : 1,
          nod: -.25,
          seed: i * 2.0,
        ),
    ],
  ),
);

final FilmShot _star1 = FilmShot(
  seconds: 17,
  later: true,
  top: _night,
  low: _dusk,
  dark: true,
  ground: 0x8A6A52,
  ground2: 0x7F604A,
  set: _terrace,
  from: const Shot(0, 0, .5, .08, 17, y: 5),
  to: const Shot(1, 0, .2, .2, 9),
  lines: const [
    FilmLine(1, '', 'But this year, the stars began to disappear.'),
    FilmLine(6.5, '', 'First a hundred. Then a thousand. Nobody knows why.'),
    FilmLine(13, 'b', '{a}, look up. There is only one left.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7, 1.4),
        const Offset(-.6, .8),
        6,
        11.5,
        t,
        then: 1.2,
      ),
      _stands(
        b,
        1.3,
        .7,
        2.7,
        t,
        reach: .5,
        right: .2,
        nod: -.1,
        talk: _says(_star1, 'b', t),
        seed: 2,
      ),
    ],
    bodies: [_star(-5, 9, -16, .75, t)],
  ),
);

final FilmShot _star2 = FilmShot(
  seconds: 20,
  top: _night,
  low: _dusk,
  dark: true,
  ground: 0x8A6A52,
  ground2: 0x7F604A,
  set: _terrace,
  from: const Shot(.4, .7, -.35, .16, 7),
  to: const Shot(.4, .7, .3, .1, 5.6, y: 1.8),
  lines: const [
    FilmLine(.8, 'a', 'Are you sure? Count again.'),
    FilmLine(3.6, 'b', 'I counted three times. One star. That is all.'),
    FilmLine(8, 'b', 'And look, it is getting weak. What if it goes out too?'),
    FilmLine(12.6, 'a', 'Then the sky will be black forever.'),
    FilmLine(16, 'a', 'We have to go up there and save it.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(
        a,
        -.4,
        .8,
        1.4,
        t,
        talk: _says(_star2, 'a', t),
        turn: _pulse(7, 9, t) * .6,
      ),
      _stands(
        b,
        1.3,
        .7,
        turnToward(2.7, -1.5, _ease(2.6, 3.4, t)),
        t,
        talk: _says(_star2, 'b', t),
        seed: 2,
        nod: .1 * _ease(12, 13, t),
      ),
    ],
    bodies: [_star(-5, 9, -16, .45 + .2 * (math.sin(t * 9) > .4 ? 1 : 0), t)],
  ),
);

final FilmShot _star3 = FilmShot(
  seconds: 21,
  top: 0x9C7B62,
  low: 0xE8D3BF,
  ground: 0xE8F1F3,
  ground2: 0xD6E6EA,
  set: const [
    On('backwall', 0, -3.4),
    On('toolbench', -4, -2.4),
    On('towels', 3.4, -3.2),
    On('basket', 5, -2.4),
  ],
  from: const Shot(0, 0, -.4, .3, 10),
  to: const Shot(0, 0, .35, .25, 7.5),
  lines: const [
    FilmLine(1, 'a', 'He wants the last star. We must get there first.'),
    FilmLine(5.6, 'b', 'How? We do not have a rocket.'),
    FilmLine(8.6, 'a', 'We have a bathtub.'),
    FilmLine(11.2, 'b', 'A bathtub? To space?'),
    FilmLine(14, 'a', 'Do you trust me?'),
    FilmLine(17, '', 'They worked all night, and the bathtub became a ship.'),
  ],
  play: (t, a, b) {
    final work = t > 14.6;
    return _cut(
      actors: [
        work
            ? actorOf(
                doingPose(Doing.cook, t, const V3(-2.3, 0, .2), _pi / 2),
                a,
              )
            : _stands(
                a,
                -2.3,
                .4,
                1.3,
                t,
                talk: _says(_star3, 'a', t),
                reach: _pulse(8.4, 12, t) * .8,
                left: 0,
              ),
        work
            ? actorOf(
                doingPose(
                  Doing.wash,
                  t,
                  const V3(2.4, 0, .3),
                  -_pi / 2,
                  seed: 1,
                ),
                b,
              )
            : _stands(
                b,
                2.4,
                .5,
                -1.4,
                t,
                talk: _says(_star3, 'b', t),
                seed: 2,
                roll: _pulse(11, 14, t) * .2,
              ),
      ],
      bodies: [
        _prop(const On('bathtub', 0, 0, r: _pi / 2)),
        if (t > 15) _prop(const On('umbrella', 0, -.9, k: .5, y: .5)),
      ],
      air: work ? _sparkle(t, 0, .4) : const [],
    );
  },
);

final FilmShot _star4 = FilmShot(
  seconds: 17,
  top: 0x1B2352,
  low: 0xE58F6B,
  dark: true,
  stars: .02,
  ground: 0x4E7F58,
  ground2: 0x487752,
  set: const [
    On('fhouse1', -5.5, -6),
    On('pine', 4.6, -4),
    On('pine', 6.6, -2.4),
    On('hedge', 0, -5),
  ],
  from: const Shot(0, 0, .4, .1, 12, y: 1.6),
  to: const Shot(0, 0, .1, -.12, 13, y: 5.4),
  lines: const [
    FilmLine(.8, 'b', 'Are we really doing this?'),
    FilmLine(3, 'a', 'Hold my hand.'),
    FilmLine(5, '', 'Three. Two. One.'),
    FilmLine(9, 'b', 'WE ARE FLYING! {a}, WE ARE FLYING!'),
  ],
  play: (t, a, b) {
    final up = math.pow(math.max(0, t - 7.6), 2.1) * .16;
    final shake = t > 5.5 && t < 9 ? .05 * math.sin(t * 50) : 0.0;
    return _cut(
      actors: _crew(
        a,
        b,
        0 + shake,
        up + .3,
        0,
        t,
        yell: t > 8.4 && t < 13,
        talk: _star4,
      ),
      bodies: [
        _prop(On('bathtub', shake, 0, y: up + .3)),
        if (t > 5.4) _flames(-.1 + shake, up + .32, 0, t),
      ],
    );
  },
);

/// One of the two in the tub, hands in the lap, or up in the air when it goes
/// too fast. They sit side by side, or with [ahead] one behind the other,
/// looking where they go.
Actor _inTub(
  AvatarConfig c,
  int i,
  double x,
  double y,
  double z,
  double t, {
  bool yell = false,
  bool ahead = false,
  bool talk = false,
  double roll = 0,
  double turn = 0,
  double nod = 0,
  double blink = 0,
  double mouth = 0,
}) => _stands(
  c,
  ahead ? x + (i == 0 ? .52 : -.66) : x + (i == 0 ? -.76 : .76),
  ahead ? z : z - .1,
  ahead ? _pi / 2 : 0,
  t,
  y: y + .5,
  sit: 1,
  knee: .9,
  tuck: 1,
  reach: yell ? 1.68 + .05 * math.sin(t * 14 + i) : 0,
  mouth: math.max(mouth, yell ? .9 : 0),
  roll: roll,
  turn: ahead ? turn - .55 : turn,
  nod: nod,
  blink: blink,
  talk: talk,
  seed: i * 2.0,
);

List<Actor> _crew(
  AvatarConfig a,
  AvatarConfig b,
  double x,
  double y,
  double z,
  double t, {
  bool yell = false,
  bool ahead = false,
  double roll = 0,
  FilmShot? talk,
}) => [
  for (final (i, c) in [a, b].indexed)
    _inTub(
      c,
      i,
      x,
      y,
      z,
      t,
      yell: yell,
      ahead: ahead,
      roll: roll * (i == 0 ? 1 : -1),
      // Now and then they look at each other.
      turn: ahead || yell
          ? 0
          : (i == 0 ? .5 : -.5) * _ease(.1, .8, math.sin(t * .6 + i)),
      talk: talk != null && _says(talk, i == 0 ? 'a' : 'b', t),
    ),
];

final FilmShot _star5 = FilmShot(
  seconds: 22,
  top: 0x070918,
  low: 0x1C1A44,
  stars: .03,
  dark: true,
  set: const [
    On('planet', -9, -14, y: 3, r: .5),
    On('planet2', 11, -18, y: -3),
  ],
  from: const Shot(0, 0, -.6, .1, 9),
  to: const Shot(0, 0, .6, .2, 7),
  lines: const [
    FilmLine(1, '', 'Space is dark, and very quiet.'),
    FilmLine(5, 'a', 'I brought one sandwich. Do you want half?'),
    FilmLine(9.4, 'b', 'You always give me the bigger half.'),
    FilmLine(13.4, 'a', 'Because I love to see you eat.'),
    FilmLine(17, 'b', 'One day I will give YOU the bigger half.'),
  ],
  play: (t, a, b) {
    final y = .3 * math.sin(t * .8);
    return _cut(
      actors: _crew(a, b, 0, y, 0, t, talk: _star5),
      bodies: [_prop(On('bathtub', 0, 0, y: y))],
      air: t > 17 ? _sparkle(t, 0, .2, kind: 'heart') : const [],
    );
  },
);

final FilmShot _star6 = FilmShot(
  seconds: 18,
  top: 0x0A0716,
  low: 0x3A1640,
  stars: .02,
  dark: true,
  from: const Shot(0, 0, .5, .2, 10),
  to: const Shot(0, 0, -.5, .05, 8),
  lines: const [
    FilmLine(.8, 'b', 'What is that in front of us?'),
    FilmLine(3.4, 'a', 'Rocks! Hundreds of rocks! Hold on!'),
    FilmLine(7.4, 'b', 'Turn left! LEFT!'),
    FilmLine(10, 'a', 'I AM TURNING LEFT!'),
    FilmLine(13, 'b', 'One hit our air tank! We are losing air!'),
  ],
  play: (t, a, b) {
    final x = 1.6 * math.sin(t * 1.7), y = .7 * math.sin(t * 2.3);
    return _cut(
      actors: _crew(
        a,
        b,
        x,
        y,
        0,
        t,
        yell: t > 2.8,
        roll: .25 * math.cos(t * 1.7),
      ),
      bodies: [
        _prop(On('bathtub', x, 0, y: y)),
        for (var i = 0; i < 7; i++)
          _prop(
            On(
              'rocks',
              math.sin(i * 2.7) * 7,
              -22 + ((t * 9 + i * 5.3) % 30),
              y: math.cos(i * 1.9) * 3 + (i.isEven ? 2.2 : -2.6),
              r: t * 1.4 + i,
              k: .6 + (i % 3) * .25,
            ),
          ),
      ],
    );
  },
);

const _moonset = [On('moonlet', 0, 0), On('planet2', -13, -20, y: 5)];

final FilmShot _star7 = FilmShot(
  seconds: 25,
  top: 0x070918,
  low: 0x221C4E,
  dark: true,
  set: _moonset,
  from: const Shot(0, 0, .7, .35, 14),
  to: const Shot(.4, 0, .1, .16, 7.5, y: 1.6),
  lines: const [
    FilmLine(1.4, '', 'And there it was. The last star. It was so small.'),
    FilmLine(6.6, 'Star', 'Are you here to put me in a jar too?'),
    FilmLine(10.4, 'b', 'No, little one. We came to save you.'),
    FilmLine(14, 'Star', 'The grey man has all the others.'),
    FilmLine(17.6, 'Star', 'He cries every time he takes one of us.'),
    FilmLine(21.6, 'a', 'He cries? Why?'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-3.6, 1.6),
        const Offset(-1.6, .9),
        1.4,
        4.2,
        t,
        then: 1.9,
        talk: _says(_star7, 'a', t),
      ),
      _walks(
        b,
        const Offset(-4.4, -.6),
        const Offset(-1.8, -1.05),
        1.8,
        4.4,
        t,
        then: 1.4,
        talk: _says(_star7, 'b', t),
      ),
    ],
    bodies: [
      _star(
        1.4,
        1.25,
        -.2,
        .34 + .1 * math.sin(t * 5) + .2 * _ease(20, 23, t),
        t,
      ),
    ],
  ),
);

final FilmShot _starsBack = FilmShot(
  seconds: 25,
  top: 0x0A0E2A,
  low: 0x3A2F78,
  stars: 1,
  dark: true,
  set: _moonset,
  from: const Shot(0, 0, 0, .1, 7.5, y: 1.8),
  to: const Shot(0, 0, -.5, .02, 17, y: 5),
  lines: const [
    FilmLine(.8, 'a', 'Then tonight we change it. How do we get home?'),
    FilmLine(4.6, 'Star', 'My family can carry you. But they are in the jars.'),
    FilmLine(9, 'Star', 'Glass breaks when something is loud.'),
    FilmLine(11.9, 'a', 'HUSS!'),
    FilmLine(13.4, 'b', 'HUSS! HUSS!'),
    FilmLine(16, '', 'On the black ship, nine thousand jars broke at once.'),
    FilmLine(21, 'Star', 'They are free! Look at them come!'),
  ],
  play: (t, a, b) {
    final shout = _pulse(11.2, 13.4, t), shout2 = _pulse(13.2, 15.8, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.8,
          .9,
          turnToward(1.9, .2, _ease(9, 10, t)),
          t,
          talk: _says(_starsBack, 'a', t) && t < 11,
          arms: shout * .9 + .7 * _ease(20, 21, t),
          right: 0,
          mouth: math.max(shout, .5 * _ease(20, 21, t)),
          nod: -.35 * math.max(shout, _ease(16, 17, t)),
        ),
        _stands(
          b,
          -.7 + 1.4 * _ease(9.4, 11, t),
          -1.1 + 2.1 * _ease(9.4, 11, t),
          t < 10.8
              ? turnToward(1.4, .6, _ease(8.8, 9.6, t))
              : turnToward(.6, -.1, _ease(10.8, 11.4, t)),
          t,
          talk: _says(_starsBack, 'b', t) && t < 5,
          arms: shout2 * .9 + .7 * _ease(20.4, 21.4, t),
          left: 0,
          mouth: math.max(shout2, .5 * _ease(20.4, 21, t)),
          nod: -.35 * math.max(shout2, _ease(16, 17, t)),
          seed: 2,
        ).copyWith(swing: t > 9.4 && t < 11 ? strideAt((t - 9.4) * 2) : 0),
      ],
      bodies: [
        _blackShip(
          2,
          7.4 + .1 * math.sin(t),
          -15,
          jars: 1 - _ease(15.5, 21, t),
          lit: 1 - _ease(20, 21, t),
        ),
        _star(
          -3.1,
          1.25 + .5 * _ease(20, 22, t),
          -.2,
          .5 + .5 * _ease(16, 18, t),
          t,
        ),
        for (var i = 0; i < 7; i++)
          if (t > 15.5 + i * .9)
            _star(
              -9.0 + i * 3.1,
              5 + math.sin(i * 2.2) * 2.4,
              -12 + (i % 3) * 2.0,
              _ease(15.5 + i * .9, 17 + i * .9, t),
              t + i,
            ),
      ],
      air: t > 18 ? _sparkle(t, 0, .2) : const [],
    );
  },
);

final FilmShot _star9 = FilmShot(
  seconds: 19,
  top: _night,
  low: 0x5A4480,
  stars: 1,
  dark: true,
  ground: 0x8A6A52,
  ground2: 0x7F604A,
  set: _terrace,
  from: const Shot(-.4, .6, .5, .1, 7, y: 1.6),
  to: const Shot(-.4, .6, 0, -.08, 13, y: 5),
  lines: const [
    FilmLine(1, 'a', 'One.'),
    FilmLine(2.4, 'b', 'Two.'),
    FilmLine(3.8, 'a', 'Three.'),
    FilmLine(6, 'b', 'Where do you think he is now?'),
    FilmLine(9.4, 'a', 'He is right here. He is home.'),
    FilmLine(13.4, '', 'And one small star, a little to the left, winked.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(
        a,
        -1.05,
        1,
        0,
        t,
        sit: 1,
        reach: .3,
        wrap: .4,
        roll: -.18,
        nod: -.25,
        talk: _says(_star9, 'a', t),
      ),
      _stands(
        b,
        .25,
        1,
        0,
        t,
        sit: 1,
        reach: .3,
        wrap: .4,
        roll: .2,
        nod: -.25,
        talk: _says(_star9, 'b', t),
        seed: 2,
      ),
    ],
    bodies: [_star(-5, 9, -16, t > 13 && (t % 1.6) < .3 ? .55 : 1, t)],
  ),
);

/// One more note under the door.
final _starLast = _nightRoom(
  seconds: 22,
  set: const [
    On('doorframe', 2, -3.4),
    On('sofa', -3.6, -2.4),
    On('nightwindow', -3.6, -3.4),
    On('coats', 4.6, -3.4),
  ],
  nerves: .1,
  from: const Shot(1.4, -1, .3, .2, 7.5),
  to: const Shot(1.2, -.6, -.1, .12, 5, y: 1.6),
  lines: const [
    FilmLine(1, '', 'That night, there was one more note under the door.'),
    FilmLine(6.4, 'Note', '"Thank you. I sleep well now. Keep counting."'),
    FilmLine(12, 'b', 'It is your handwriting again.'),
    FilmLine(16, 'a', '...I did not write it.'),
  ],
  act: (t, a, b, who) {
    final (me, note) = _inHands(
      _stands(
        a,
        .2,
        -1.4,
        .1,
        t,
        nod: .2 - .3 * _ease(15, 16, t),
        talk: who == 'a',
      ),
      'letter',
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          2.4,
          -1.0,
          -1.1,
          t,
          seed: 2,
          talk: who == 'b',
          turn: -.3 * _pulse(5, 12, t),
        ),
      ],
      bodies: [_door(2, 0), note],
    );
  },
);

// The long version: somebody is taking the stars, and he knows who counts them.

const _nightStreet = [
  On('lamppost', 1.6, -1.2),
  On('fhouse1', -6.5, -6),
  On('fhouse2', 5.5, -6.4),
  On('hedge', -1, -4.6),
];

FilmShot _streetAtNight({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  List<On> set = _nightStreet,
  double nerves = .3,
  double gloom = .8,
  _Road? road,
}) => _scene(
  road: road,
  seconds: seconds,
  lines: lines,
  top: 0x090C1E,
  low: 0x272A4C,
  ground: 0x6B7079,
  ground2: 0x666B74,
  set: set,
  from: from,
  to: to,
  act: act,
  gloom: gloom,
  nerves: nerves,
);

final _starWatcher = _streetAtNight(
  seconds: 24,
  from: const Shot(1, 0, -.6, .3, 14, y: 2),
  to: const Shot(1.2, 0, .1, .1, 5.4, y: 2),
  lines: const [
    FilmLine(1, '', 'That same night, a stranger stood in the street.'),
    FilmLine(6, '', 'He watched their house. He listened to every word.'),
    FilmLine(12, '', 'He had already taken every star but one.'),
    FilmLine(17, 'Stranger', 'Only one left. Please... let me be in time.'),
  ],
  act: (t, a, b, who) {
    // Out of his coat.
    final out = _ease(16, 17, t);
    final (him, note) = _inHands(
      _stands(
        _greyHidden(a),
        .4,
        .2,
        turnToward(_pi - .4, .3, _ease(13, 14.6, t)),
        t,
        nod: -.3 * (1 - _ease(12, 13, t)) + .1 * _ease(17, 18, t),
        talk: who == 'Stranger',
      ),
      'letter',
      take: out,
    );
    return _cut(actors: [him], bodies: [if (out > .9) note]);
  },
);

final _starNote = _nightRoom(
  seconds: 25,
  set: const [
    On('doorframe', 2, -3.4),
    On('sofa', -3.6, -2.4),
    On('nightwindow', -3.6, -3.4),
    On('coats', 4.6, -3.4),
  ],
  from: const Shot(1.4, -1, -.3, .2, 8),
  to: const Shot(.6, 0, .25, .14, 5.8, y: 1.6),
  lines: const [
    FilmLine(1, 'b', 'Did you hear that? Somebody is at the door.'),
    FilmLine(4.8, 'a', 'There is a note on the floor.'),
    FilmLine(9, 'Note', '"STOP COUNTING THE STARS. STAY HOME."'),
    FilmLine(13.4, 'b', 'Who knows that we count the stars?'),
    FilmLine(17, 'a', 'Nobody. We never told anyone.'),
    FilmLine(20.8, 'b', '{a}... this looks like your handwriting.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(6.9, 7.9, t);
    // It comes in under the door, and he bends down for it.
    final (me, note) = _inHands(
      t < 6.9
          ? _walks(
              a,
              const Offset(.2, 1.2),
              const Offset(1.2, -1.4),
              4.2,
              6.4,
              t,
              then: .1,
              talk: who == 'a',
            )
          : _stands(
              a,
              1.2,
              -1.4,
              .1,
              t,
              bend: .8 * _pulse(6.9, 8.6, t),
              nod: .2 * _pulse(7, 13, t),
              talk: who == 'a',
            ),
      'letter',
      take: up,
      from: On('letter', 1.3, -2.7 + 1.9 * _ease(1, 2.4, t), y: .02),
    );
    return _cut(
      actors: [
        me,
        _stands(
          b,
          -1.3,
          -.7,
          1.4,
          t,
          seed: 2,
          talk: who == 'b',
          turn: .5 * _pulse(18, 23, t),
          roll: .1,
        ),
      ],
      bodies: [_door(2, 0), note],
    );
  },
);

final _starChart = _nightRoom(
  seconds: 25,
  set: const [
    On('chart', 0, -3.3),
    On('nightwindow', 4.6, -3.4),
    On('lamp', -4, -2.6),
    On('table', -4.6, -.6),
  ],
  from: const Shot(0, -1.4, .3, .16, 8, y: 2),
  to: const Shot(1.4, -1.6, -.35, .12, 6, y: 1.9),
  shade: (t) => .8 * _flicker(t, 17.4),
  lines: const [
    FilmLine(1, 'a', 'I did not write it. I swear. Now look at our map.'),
    FilmLine(6, 'b', 'We marked every star that we counted.'),
    FilmLine(10, 'a', 'And every star we marked was gone the next night.'),
    FilmLine(
      14.4,
      'b',
      'So somebody listens to us, and takes the stars we count.',
    ),
    FilmLine(19.8, 'b', 'Do not turn around. He is at the window.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        1.4,
        -1.6,
        turnToward(_pi + .5, -1.2, _ease(12.6, 13.4, t)),
        t,
        talk: who == 'a',
        reach: 1.2 * _pulse(1, 6, t),
        left: 0,
      ),
      _stands(
        b,
        -1.3,
        -1.4,
        turnToward(_pi - .4, 1.2, _ease(12.8, 13.6, t)),
        t,
        seed: 2,
        talk: who == 'b',
        turn: -.35 * _ease(18.8, 19.4, t),
      ),
    ],
    out: [
      // He is out there, close to the glass.
      if (t > 18.4)
        Body(_stands(_greyHidden(a), 6.05, -5.0, -.55, 0).faces(null)),
    ],
  ),
);

final _starVisit = _nightRoom(
  seconds: 26,
  set: const [
    On('doorframe', 0, -3.4),
    On('coats', 3.6, -3.4),
    On('nightwindow', -4, -3.4),
  ],
  from: const Shot(0, -1, .5, .16, 8, y: 1.9),
  to: const Shot(0, -1.6, -.15, .08, 5.2, y: 2),
  lines: const [
    FilmLine(1.4, 'Mr Grey', 'Good evening. My name is Grey. I collect stars.'),
    FilmLine(
      6,
      'Mr Grey',
      'Tell me the truth. Are you planning to fly up there?',
    ),
    FilmLine(10.8, 'a', 'No. People can not fly.'),
    FilmLine(
      13.6,
      'Mr Grey',
      'You are lying. You always look down when you lie.',
    ),
    FilmLine(18.2, 'b', 'How do you know that?'),
    FilmLine(
      20.6,
      'Mr Grey',
      'Stay home tonight. Or one of you will not come back.',
    ),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      // In from the dark, and out into it again.
      if (t < 2.8)
        _walks(
          _greyHidden(a),
          const Offset(0, -4),
          const Offset(0, -2.6),
          .8,
          2.8,
          t,
        )
      else if (t < 24.6)
        _walks(
          _greyHidden(a),
          const Offset(0, -2.6),
          const Offset(0, -4.2),
          23.1,
          24.6,
          t,
          talk: who == 'Mr Grey',
        ).copyWith(
          facing: turnToward(0, _pi, _ease(22.4, 23.1, t)),
          roll: .14 * _pulse(6, 9.4, t),
        ),
      _stands(
        a,
        -1.5,
        -.6,
        turnToward(_pi - .6, 1.0, _ease(24, 24.8, t)),
        t,
        talk: who == 'a',
      ),
      _stands(b, 1.6, -.4, _pi + .6, t, seed: 2, talk: who == 'b', tuck: .8),
    ],
    bodies: [_door(0, 1 - _ease(24.5, 25.5, t))],
  ),
);

final _starOutside = _nightRoom(
  seconds: 24,
  set: const [
    On('doorframe', 3.6, -3.4),
    On('nightwindow', -3, -3.4),
    On('toolbench', -6, -2.4),
  ],
  nerves: .7,
  from: const Shot(0, 0, .3, .2, 9),
  to: const Shot(1, -.6, -.2, .12, 6.4, y: 1.7),
  shade: (t) => t > 14.6 && t < 15 ? .7 : 0,
  lines: const [
    FilmLine(1, 'b', 'His car is still outside. He has been there all night.'),
    FilmLine(6, 'a', 'Is the ship ready?'),
    FilmLine(8.4, 'b', 'Yes. But we only have air for a short trip.'),
    FilmLine(12.4, 'a', 'Then we will be quick.'),
    FilmLine(15.4, 'Mr Grey', 'Do not get into that bathtub!'),
    FilmLine(19.6, 'a', 'He is inside! Push! PUSH!'),
  ],
  act: (t, a, b, who) {
    final go = 5 * _ease(19.8, 23.6, t);
    // One pulls and one pushes, with real steps.
    final stride = go > 0 && go < 5 ? strideAt(go * 1.3) : 0.0;
    return _cut(
      actors: [
        _stands(
          a,
          -2.4 - go,
          .5,
          turnToward(1.3, -_pi / 2, _ease(18.4, 19.4, t)),
          t,
          talk: who == 'a',
          turn: .7 * _pulse(14.6, 18.6, t),
        ).copyWith(swing: stride),
        // Until the turn at the end is done as well.
        if (t < 8)
          _roams(
            b,
            const [
              (0, Offset(-2.6, -2.2)),
              (4.2, Offset(-2.6, -2.2)),
              (6.2, Offset(1.3, -1.8)),
              (7.5, Offset(2.0, .5)),
            ],
            t,
            then: -1.4,
            talk: who == 'b',
          )
        else
          _stands(
            b,
            2.0 - go,
            .5,
            -1.4 - .17 * _ease(19, 19.8, t),
            t,
            seed: 2,
            talk: who == 'b',
            reach: .8 * _ease(19, 19.6, t),
            turn: -.7 * _pulse(14.6, 18.6, t),
          ).copyWith(swing: stride),
        if (t > 14.8)
          _stands(_greyHidden(a), 3.6, -3.2, -.4, t, talk: who == 'Mr Grey'),
      ],
      bodies: [
        _door(3.6, _ease(14.2, 14.9, t)),
        _prop(On('wheels', -.2 - go, .5)),
        _prop(On('bathtub', -.2 - go, .5, y: .34)),
        _prop(On('umbrella', -.2 - go, .1, y: .7, k: .45)),
      ],
    );
  },
);

final _starChase = _streetAtNight(
  seconds: 26,
  nerves: 1,
  gloom: .6,
  road: _townRoad,
  set: const [],
  from: const Shot(-1, 0, .55, .14, 11, y: 1.6),
  to: const Shot(-.6, 0, -.45, .1, 8, y: 1.6),
  lines: const [
    FilmLine(.8, 'b', 'He is following us!'),
    FilmLine(4, 'a', 'Hold on! This thing has no brakes!'),
    FilmLine(8, 'b', 'He is getting closer!'),
    FilmLine(11, 'Mr Grey', 'STOP! You do not know what happens up there!'),
    FilmLine(16, 'a', 'Lean left! NOW!'),
    FilmLine(19.4, 'b', 'We lost him! He is in the duck pond!'),
    FilmLine(22.8, 'a', 'Good. Now we fly.'),
  ],
  act: (t, a, b, who) {
    final x = 1.4 + .5 * math.sin(t * 1.3);
    // To their left: away from us.
    final z = -1.2 * _pulse(15.6, 19, t);
    final near = -7.6 + 2.2 * _ease(6, 14, t) - 5 * _ease(16.4, 18.6, t);
    final bump = .06 * math.sin(t * 17).abs();
    return _cut(
      actors: _crew(
        a,
        b,
        x,
        .34 + bump,
        z,
        t,
        yell: who == 'a' || who == 'b',
        ahead: true,
        roll: .1 * math.sin(t * 2.4),
      ),
      bodies: [
        _prop(On('wheels', x, z, y: bump)),
        _prop(On('bathtub', x, z, y: .34 + bump)),
        _prop(On('blackcar', near, .1 * math.sin(t * 2), y: bump * .3)),
      ],
      air: t > 18.6 && t < 21 ? _sparkle(t * 3, x, z) : const [],
    );
  },
);

const _deep = 0x04050F;

FilmShot _inSpace({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  List<On> set = const [],
  double nerves = .3,
  double gloom = .5,
  double stars = .03,
  double Function(double t)? shade,
  V3 Function(double t)? seeker,
}) => _scene(
  seeker: seeker,
  seconds: seconds,
  lines: lines,
  top: _deep,
  low: 0x1C1A44,
  stars: stars,
  set: set,
  from: from,
  to: to,
  act: act,
  nerves: nerves,
  gloom: gloom,
  shade: shade,
);

final _starShip = _inSpace(
  seconds: 26,
  set: const [On('planet', -12, -20, y: 2, r: .5)],
  from: const Shot(0, 0, -.35, .04, 9, y: 1.4),
  to: const Shot(.6, 0, .3, .12, 11, y: 2.4),
  lines: const [
    FilmLine(1, 'b', 'It got dark behind us.'),
    FilmLine(4.4, 'a', 'That is not the sky. That is a ship.'),
    FilmLine(8.6, 'b', 'It is him.'),
    FilmLine(11.4, 'Radio', 'Turn around. I am begging you. Go home.'),
    FilmLine(16, 'a', 'He is not angry. He sounds... scared.'),
    FilmLine(20, 'Radio', 'I have seen how this night ends.'),
  ],
  act: (t, a, b, who) {
    final y = .3 * math.sin(t * .8);
    return _cut(
      actors: [
        for (final (i, c) in [a, b].indexed)
          _inTub(
            c,
            i,
            0,
            y,
            0,
            t,
            talk: who == (i == 0 ? 'a' : 'b'),
            turn: (i == 0 ? -.9 : .9) * _ease(8.4, 9.4, t),
          ),
      ],
      bodies: [
        _prop(On('bathtub', 0, 0, y: y)),
        _blackShip(
          -20 + 20 * _ease(4, 15, t),
          4.6 + .2 * math.sin(t * .6),
          -9,
          k: 1.5,
        ),
      ],
    );
  },
);

/// Where the ship is while its lamp goes over the rocks, there and back.
double _sweeps(double t) => -9 * math.cos(t * .28);

final _starHide = _inSpace(
  seconds: 26,
  gloom: .8,
  seeker: (t) => V3(_sweeps(t), 6.6, -8.5),
  set: const [
    // Rock behind them and over them: from the ship there is only a stone.
    On('rockcave', 0, 0),
  ],
  from: const Shot(0, 0, .3, .02, 11, y: 2.4),
  to: const Shot(0, 0, -.12, .04, 6.6, y: 1.7),
  lines: const [
    FilmLine(1, 'b', 'How much air do we have now?'),
    FilmLine(4.4, 'a', 'Not much. Twenty minutes, for two people.'),
    FilmLine(9, 'b', 'And for one person?'),
    FilmLine(12, 'a', 'Do not ask me that.'),
    FilmLine(15, 'Radio', 'Forty minutes, for one. I know that number well.'),
    FilmLine(20.4, '', 'They held hands, and did not say a word.'),
  ],
  act: (t, a, b, who) {
    // The lamp of the ship goes over the rocks.
    final sweep = _sweeps(t);
    return _cut(
      actors: [
        for (final (i, c) in [a, b].indexed)
          _inTub(
            c,
            i,
            0,
            -.4,
            0,
            t,
            talk: who == (i == 0 ? 'a' : 'b'),
            // Heads together when the light comes near.
            turn: (i == 0 ? 1 : -1) * (.3 + .4 * _ease(17, 18.4, t)),
            roll: (i == 0 ? -.12 : .12) * _ease(17, 18.4, t),
            nod: -.2 * _pulse(12.6, 17, t),
          ),
      ],
      bodies: [
        _prop(const On('bathtub', 0, 0, y: -.4)),
        _blackShip(sweep, 6.9, -8.5, k: 1.2),
      ],
    );
  },
);

final _starGrey = _inSpace(
  seconds: 25,
  set: _moonset,
  from: const Shot(.4, 0, -.5, .2, 11, y: 2),
  to: const Shot(.4, 0, .05, .1, 6.4, y: 1.8),
  lines: const [
    FilmLine(1, 'Mr Grey', 'I told you to stay home. Both of you.'),
    FilmLine(5, 'Star', 'That is him.'),
    FilmLine(
      7.4,
      'Mr Grey',
      'Your air is almost gone. My ship has enough for all.',
    ),
    FilmLine(12, 'Mr Grey', 'Give me the star, and come with me. Please.'),
    FilmLine(16.6, 'b', 'Never. We do not trust you.'),
    FilmLine(20.4, 'Star', 'Do not fight because of me.'),
  ],
  act: (t, a, b, who) {
    // From under his coat: an empty jar.
    final out = _ease(6.4, 7.2, t);
    final (him, jar) = _holdsUp(
      _walks(
        _greyHidden(a),
        const Offset(4.4, -1.2),
        const Offset(2.5, .5),
        .4,
        4.4,
        t,
        then: -1.5,
        talk: who == 'Mr Grey',
      ),
      (at, _) => _jar(at.x, at.y - .2, at.z, 0, t, k: .8),
      take: out,
    );
    return _cut(
      actors: [
        him,
        _stands(
          a,
          -.8,
          1.0,
          1.5,
          t,
          arms: .3 * _ease(5.6, 6.4, t),
          right: 0,
          talk: who == 'a',
        ),
        _stands(
          b,
          -.6,
          -1.0,
          1.5,
          t,
          seed: 2,
          arms: .35 * _ease(5.8, 6.6, t),
          left: 0,
          talk: who == 'b',
          nod: -.1 * _pulse(16, 18.4, t),
        ),
      ],
      bodies: [
        _star(-2.1, 1.2, 0, .3 + .08 * math.sin(t * 6), t),
        _blackShip(5, 6.4, -13),
        if (out > .9) jar,
      ],
    );
  },
);

final _starDeal = _inSpace(
  seconds: 24,
  set: _moonset,
  from: const Shot(-.4, 0, .4, .12, 6, y: 1.7),
  to: const Shot(-.2, 0, -.2, .1, 5.2, y: 1.7),
  lines: const [
    FilmLine(1, 'a', 'Fine. We will come with you.'),
    FilmLine(4, 'b', 'WHAT? Are you crazy?'),
    FilmLine(6.8, 'a', 'But first, show us the other stars.'),
    FilmLine(11, 'Mr Grey', '...All right. You should see them.'),
    FilmLine(15.4, 'b', 'What is your plan?'),
    FilmLine(18.4, 'a', 'We get inside, and we set them all free.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.9,
        .7,
        turnToward(1.4, .9, _ease(16, 17, t)),
        t,
        talk: who == 'a',
        roll: .1 * _pulse(17, 23, t),
      ),
      if (t < 2.4)
        _walks(
          b,
          const Offset(-.6, -1.0),
          const Offset(.5, -.6),
          .6,
          2.2,
          t,
          then: 1.4,
          talk: who == 'b',
        )
      else
        _stands(
          b,
          .5,
          -.6,
          turnToward(1.4, -1.0, _ease(3, 3.6, t)),
          t,
          seed: 2,
          talk: who == 'b',
          arms: .6 * _pulse(3.2, 5.2, t),
          mouth: _pulse(3.2, 5, t),
        ),
      _stands(
        _greyHidden(a),
        2.7,
        -.4,
        turnToward(-1.4, 1.6, _ease(14, 15, t)),
        t,
        talk: who == 'Mr Grey',
        nod: .14 * _pulse(9.6, 14, t),
      ),
    ],
    bodies: [
      _star(-2.4, 1.2, -.3, .3, t),
      _blackShip(5, 6.4 - 3 * _ease(14, 23, t), -13),
    ],
  ),
);

/// The hold of the black ship: shelves and shelves of jars.
List<Body> _hold(double t, {double crack = 0}) => [
  for (var row = 0; row < 3; row++)
    for (var i = 0; i < 9; i++)
      _jar(
        -6 + i * 1.5,
        .58 + row * 1.2,
        -3.3,
        .55 + .3 * math.sin(t * 1.3 + i * 1.7 + row * 2.3),
        t + i,
        crack: crack,
      ),
];

/// A pipe out of the wall of the hold, as far as [z].
Body _pipe(double x, double y, double z) {
  final polys = <Poly>[];
  addBox(
    polys,
    V3(x - .08, y - .08, -3.4),
    V3(x + .08, y + .08, z),
    const Color(0xFF6C7480),
  );
  addBox(
    polys,
    V3(x - .13, y - .13, z - .1),
    V3(x + .13, y + .13, z),
    const Color(0xFF8A929E),
  );
  return Body(polys);
}

FilmShot _inTheHold({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  double nerves = .2,
  double gloom = .6,
  double Function(double t)? shade,
}) => _scene(
  seconds: seconds,
  lines: lines,
  top: 0x08090F,
  low: 0x14161D,
  ground: 0x4A4F5C,
  ground2: 0x444956,
  set: const [On('shelfwall', 0, -3.4)],
  from: from,
  to: to,
  act: act,
  nerves: nerves,
  gloom: gloom,
  shade: shade,
);

final _starJars = _inTheHold(
  seconds: 26,
  from: const Shot(-3, -1, -.4, .12, 8, y: 2.2),
  to: const Shot(1, -1, .3, .1, 7.4, y: 2),
  lines: const [
    FilmLine(1, 'b', 'So many jars. This is the whole sky.'),
    FilmLine(5, 'Mr Grey', 'I had to take them. All of them.'),
    FilmLine(9, 'a', 'Why would anyone do that?'),
    FilmLine(12, 'Mr Grey', 'So that two people would stay home tonight.'),
    FilmLine(17, 'b', 'He is crazy. {a}, get ready.'),
    FilmLine(21, 'Mr Grey', 'I lost someone I love up here.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-5.6, .2),
        const Offset(-1.7, .2),
        .2,
        5.6,
        t,
        then: 1.4,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-6.8, -1.5),
        const Offset(-2.3, -1.7),
        .2,
        5.8,
        t,
        then: 1.5,
        talk: who == 'b',
      ),
      _stands(
        _greyHidden(a),
        1.6,
        -1.2,
        turnToward(_pi, -1.4, _ease(21, 22, t)),
        t,
        talk: who == 'Mr Grey',
        nod: -.2 * _pulse(4, 20, t) + .24 * _ease(21.6, 23, t),
        reach: .8 * _pulse(9, 18, t),
        left: 0,
      ),
    ],
    bodies: _hold(t),
  ),
);

final _starPlug = _inTheHold(
  seconds: 27,
  nerves: .9,
  from: const Shot(0, -1, .35, .16, 8, y: 1.8),
  to: const Shot(0, -.6, -.3, .1, 6.4, y: 1.8),
  shade: (t) => t < 18 ? 0 : .75 * _flicker(t, 18) + .5 * _ease(19.5, 21, t),
  lines: const [
    FilmLine(1, 'Mr Grey', 'Please, sit down. We can still go home.'),
    FilmLine(5.4, 'b', 'What does this plug do?'),
    FilmLine(8, 'Mr Grey', 'Do not touch it. That is all the air we have.'),
    FilmLine(12.4, 'b', 'Then you can not follow us.'),
    FilmLine(15, 'Mr Grey', 'NO! THAT AIR WAS FOR YOU!'),
    FilmLine(19.4, 'a', 'RUN! Take the little star and RUN!'),
  ],
  act: (t, a, b, who) {
    final run = _ease(19, 25, t) * 8;
    final runs = run > 0 && run < 8 ? strideAt(run * 1.1) * 1.2 : 0.0;
    final wind = t > 16.6 ? .12 * math.sin(t * 21) : 0.0;
    // Both hands on the red knob at the end of the pipe, until it flies off.
    final (her, knob) = _inHands(
      t < 3
          ? _walks(
              b,
              const Offset(-2.3, -1.7),
              const Offset(-.2, -1.6),
              .4,
              2.8,
              t,
              then: _pi - .4,
              talk: who == 'b',
            )
          : _stands(
              b,
              -.2 - run * .95,
              -1.6 + .3 * _ease(19.4, 21.4, t),
              turnToward(_pi - .4, -_pi / 2, _ease(18.2, 18.8, t)),
              t,
              seed: 2,
              talk: who == 'b',
              turn: .1 * math.sin(t * 5) * _pulse(12, 16.2, t),
            ).copyWith(swing: runs, jump: runs.abs() * .12),
      'bulb',
      take: _ease(4, 5, t) * (1 - _ease(16, 16.4, t)),
    );
    final off = _ease(16, 16.5, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.6 - run,
          .6,
          turnToward(1.4, -_pi / 2, _ease(18.4, 19, t)),
          t,
          talk: who == 'a',
          mouth: _pulse(19, 22, t),
        ).copyWith(swing: runs, jump: runs.abs() * .12),
        her,
        if (t < 2.9)
          _walks(
            _greyHidden(a),
            const Offset(1.6, -1.2),
            const Offset(2.6, -.3),
            .6,
            2.4,
            t,
            then: -1.5,
            talk: who == 'Mr Grey',
          )
        else
          _stands(
            _greyHidden(a),
            2.6 - .8 * _ease(12, 14, t),
            -.3,
            -1.5 + wind,
            t,
            talk: who == 'Mr Grey',
            arms: .7 * _ease(13.4, 14.4, t),
            mouth: _pulse(13.6, 17, t),
            roll: wind,
          ).copyWith(swing: t > 12 && t < 14 ? strideAt(t * 1.2) * .6 : 0),
      ],
      bodies: [
        ..._hold(t),
        _star(-2.6 - run, 1.3, -.4, .4, t),
        _pipe(-.01, 1.5, -2.04),
        if (t > 4.9 && t < 16)
          knob
        else if (off < 1)
          _prop(
            On('bulb', -.01, -2.05 + 1.2 * off, y: 1.42 + 1.4 * off, r: t * 2),
          ),
      ],
      air: t > 16.4 ? _sparkle(t * 2.4, 0, -1) : const [],
    );
  },
);

final _starAlone = _inSpace(
  seconds: 24,
  set: _moonset,
  gloom: .8,
  from: const Shot(0, 0, -.4, .3, 12, y: 1.6),
  to: const Shot(-.4, 0, .1, .12, 6, y: 1.6),
  lines: const [
    FilmLine(1, 'Radio', 'You have two minutes of air left.'),
    FilmLine(5, 'Radio', 'I brought enough for three. Now it is gone.'),
    FilmLine(10, 'b', 'For three? What did I do?'),
    FilmLine(14, 'a', 'Why would he bring air for us?'),
    FilmLine(18, 'b', 'He is coming. Look. He took off his hat.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -1.2,
        .6,
        .12,
        t,
        sit: 1,
        reach: .3,
        talk: who == 'a',
        nod: .2 * (1 - _ease(12, 13, t)),
        roll: -.1,
        turn: .6,
      ),
      _stands(
        b,
        .3,
        .6,
        -.12,
        t,
        seed: 2,
        sit: 1,
        reach: .3,
        talk: who == 'b',
        nod: .1,
        roll: .12 * _ease(16, 17, t),
        turn: -.5,
      ),
    ],
    bodies: [
      _star(-2.6, 1.1, -.4, .25 + .05 * math.sin(t * 7), t),
      _blackShip(-14 + t * .9, 7, -15),
    ],
  ),
);

/// Mr Grey without his hat: {a}, fifty years older.
AvatarConfig _greyOf(AvatarConfig a) =>
    a.copyWith(hairColor: 5, shirt: 17, pants: 13, top: 12, accessories: 0);

final _starFace = _inSpace(
  seconds: 29,
  set: _moonset,
  gloom: .6,
  from: const Shot(.6, .2, -.35, .16, 9, y: 1.8),
  to: const Shot(1.0, .3, .15, .06, 4.4, y: 2),
  lines: const [
    FilmLine(1, 'b', 'No. That is not possible.'),
    FilmLine(4.8, 'b', '{a}... he has your face.'),
    FilmLine(9, 'Mr Grey', 'I am you, {a}. Fifty years from now.'),
    FilmLine(14, 'Mr Grey', 'That night, we had air for one person.'),
    FilmLine(18.6, 'Mr Grey', 'I fell asleep. And {b} gave me all of it.'),
    FilmLine(24, 'Mr Grey', 'I have missed you for fifty years.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        _greyOf(a),
        const Offset(4.6, -.6),
        const Offset(1.9, .5),
        .3,
        4.4,
        t,
        then: -1.2,
        talk: who == 'Mr Grey',
      ),
      // Up from the ground, both of them; {b} goes to stand behind.
      _stands(
        a,
        -1.2,
        .75,
        turnToward(.12, 1.4, _ease(.8, 2, t)),
        t,
        sit: 1 - _ease(.3, 1.2, t),
        talk: who == 'a',
        mouth: .4 * _pulse(8, 12, t),
      ),
      if (t < 3.7)
        _walks(
          b,
          const Offset(.3, .6),
          const Offset(-.6, -1.2),
          1.4,
          3.2,
          t,
          then: 1.3,
          talk: who == 'b',
        ).copyWith(sit: 1 - _ease(.4, 1.3, t))
      else
        _stands(
          b,
          -.6 + .8 * _ease(22, 25, t),
          -1.2 + .4 * _ease(22, 25, t),
          1.3,
          t,
          seed: 2,
          talk: who == 'b',
          tuck: 1 - _ease(21, 23, t),
          reach: .8 * _ease(23, 25, t),
          left: 0,
        ).copyWith(swing: strideAt(.9 * _ease(22, 25, t)) * .6),
    ],
    bodies: [_star(-2.4, 1.1, -.4, .3, t)],
  ),
);

final _starLookUp = _inSpace(
  seconds: 25,
  stars: 1,
  gloom: .2,
  nerves: 0,
  set: _moonset,
  from: const Shot(1, 0, .4, .14, 7, y: 1.6),
  to: const Shot(.4, 0, -.1, -.02, 9, y: 2.8),
  lines: const [
    FilmLine(1, 'Mr Grey', 'Go now. The stars will push you home.'),
    FilmLine(5.4, 'b', 'Come with us!'),
    FilmLine(8, 'Mr Grey', 'I can not. If {b} lives, I never happen.'),
    FilmLine(13, 'a', 'You will disappear?'),
    FilmLine(16, 'Mr Grey', 'I hope so. It is all I ever wanted.'),
    FilmLine(21, 'Mr Grey', 'Take my last air. Go.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        _greyOf(a),
        1.4,
        .5,
        0,
        t,
        sit: 1,
        reach: .3,
        talk: who == 'Mr Grey',
        nod: .3 - .62 * _ease(6.4, 8, t),
      ),
      _stands(a, -2.9, .1, 1.0, t, talk: who == 'a'),
      _stands(b, -1.0, .4, .8, t, seed: 2, talk: who == 'b'),
    ],
    bodies: [_star(2.9, 1.2, -.3, .9, t), _jar(.4, 0, 1.4, 0, t, crack: .5)],
  ),
);

final _starAir = _inSpace(
  seconds: 25,
  stars: .8,
  gloom: .7,
  nerves: 0,
  set: const [On('planet2', 8, -20, y: -4)],
  from: const Shot(0, 0, .5, .14, 9, y: 1.4),
  to: const Shot(0, 0, 0, .1, 5, y: 1.5),
  shade: (t) => .55 * _ease(15, 24, t),
  lines: const [
    FilmLine(1, '', 'The stars pushed them home. They had one minute of air.'),
    FilmLine(6, 'b', 'Do not talk, {a}. Save your air.'),
    FilmLine(10, 'b', 'I gave you my half. Do not be angry.'),
    FilmLine(14.6, 'a', 'I know. I gave it back while you were talking.'),
    FilmLine(20, 'b', '...You always do that.'),
  ],
  act: (t, a, b, who) {
    final y = .2 * math.sin(t * .8), sleepy = _ease(17, 22, t);
    return _cut(
      actors: [
        for (final (i, c) in [a, b].indexed)
          _inTub(
            c,
            i,
            0,
            y,
            0,
            t,
            talk: who == (i == 0 ? 'a' : 'b'),
            turn: (i == 0 ? .4 : -.4) * (1 - sleepy),
            roll: (i == 0 ? -.22 : .22) * sleepy,
            nod: .18 * sleepy,
            blink: sleepy > .8 ? 1 : 0,
          ),
      ],
      bodies: [
        _prop(On('bathtub', 0, 0, y: y)),
        for (var i = 0; i < 5; i++)
          _star(
            -5.6 + i * .5 + (i.isOdd ? -1.4 : 0),
            -1.6 + i * 1.1 + .2 * math.sin(t * 2 + i),
            -2.6 + (i % 2) * 1.2,
            .9,
            t + i,
          ),
      ],
    );
  },
);

final _starPond = _scene(
  seconds: 24,
  top: 0x3B4A86,
  low: 0xF3A77C,
  stars: .3,
  ground: 0x6FA06B,
  ground2: 0x689964,
  gloom: .3,
  set: const [
    On('pond', 0, 0, k: 1.4),
    On('oak', -5, -3),
    On('cherry', 5.4, -2.6),
    On('hedge', 0, -5),
    On('fhouse1', 9, -7),
  ],
  from: const Shot(0, 0, -.4, .4, 12, y: 1),
  to: const Shot(0, 0, .15, .16, 6, y: 1.4),
  shade: (t) => _blackUntil(t, 2.6),
  lines: const [
    FilmLine(3.4, '', 'They fell back to earth, into the duck pond.'),
    FilmLine(8, '', 'For a long time, nobody moved.'),
    FilmLine(11.6, 'a', '{b}? Please. Say something.'),
    FilmLine(14.8, 'b', '...Something.'),
    FilmLine(17, 'a', 'We are both here. Both of us.'),
    FilmLine(20, 'b', 'Open your eyes. The stars are back.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(11, 12.4, t), up2 = _ease(13.4, 14.4, t);
    return _cut(
      actors: [
        _inTub(
          a,
          0,
          0,
          -.1,
          0,
          t,
          nod: .5 * (1 - up) - .2 * _ease(20.6, 21.6, t),
          roll: -.2 * (1 - up),
          blink: t < 21 ? 1 : 0,
          talk: who == 'a',
        ),
        _inTub(
          b,
          1,
          0,
          -.1,
          0,
          t,
          nod: .5 * (1 - up2),
          roll: .2 * (1 - up2),
          blink: up2 < .5 ? 1 : 0,
          talk: who == 'b',
        ),
      ],
      bodies: [
        _prop(const On('bathtub', 0, 0, y: .02, r: .12)),
        _prop(const On('umbrella', 2.6, .8, k: .4, y: -.2)),
      ],
    );
  },
);

final _theLastStar = Film(
  'star',
  'The Last Star',
  'Thriller',
  'The stars are disappearing. A man in grey is taking them, and he '
      'knows too much about the two people who count them.',
  const Color(0xFF2B2F66),
  [
    _starOnce,
    _star1,
    _starWatcher,
    _star2,
    _starNote,
    _starChart,
    _starVisit,
    _star3,
    _starOutside,
    _starChase,
    _star4,
    _star5,
    _starShip,
    _star6,
    _starHide,
    _star7,
    _starGrey,
    _starDeal,
    _starJars,
    _starPlug,
    _starAlone,
    _starFace,
    _starsBack,
    _starLookUp,
    _starAir,
    _starPond,
    _star9,
    _starLast,
    _credits('The Last Star', const [
      'Mr Grey: himself',
      'One bathtub, two umbrellas',
      'No stars were kept',
    ]),
  ],
  parts: [
    (_starOnce, 'Counting Stars'),
    (_starNote, 'A Note Under the Door'),
    (_starVisit, 'The Man in Grey'),
    (_starOutside, 'Run!'),
    (_star4, 'The Flying Bathtub'),
    (_starShip, 'Rocks and a Black Ship'),
    (_star7, 'The Last Star'),
    (_starDeal, 'The Sky in Jars'),
    (_starAlone, 'Two Minutes of Air'),
    (_starsBack, 'The Way Home'),
    (_star9, 'Counting Again'),
  ],
);
