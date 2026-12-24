part of 'films.dart';

// --- 3. Bolt ---------------------------------------------------------------------------

const _workshop = [
  On('backwall', 0, -3.4),
  On('toolbench', -4.2, -2.4),
  On('tallbooks', 4.6, -2.6),
  On('lamp', 2.4, -2.6),
];

FilmShot _workshopShot({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig) play,
  String title = '',
  List<On> set = _workshop,
}) => FilmShot(
  seconds: seconds,
  title: title,
  top: 0xD9BFA6,
  low: 0xF3E3D3,
  ground: 0xD7A777,
  ground2: 0xCD9A69,
  set: set,
  from: from,
  to: to,
  lines: lines,
  play: play,
);

final FilmShot _bolt1 = _workshopShot(
  seconds: 18,
  from: const Shot(0, 0, .6, .4, 14),
  to: const Shot(0, 0, .1, .2, 7),
  lines: const [
    FilmLine(1, '', 'At home, they built a robot.'),
    FilmLine(5, 'a', 'He is almost done. Give me the heart.'),
    FilmLine(10, 'b', 'It is beating. Can you feel it?'),
    FilmLine(14, 'a', 'Hearts made of metal do not beat.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      actorOf(doingPose(Doing.cook, t, const V3(-1.5, 0, .3), 1.4), a),
      _stands(
        b,
        1.6,
        .4,
        -1.3,
        t,
        talk: _says(_bolt1, 'b', t),
        reach: .6 * _pulse(10, 17, t),
        seed: 2,
      ),
    ],
    bodies: [_bolt(0, 0, 0, t, on: 0, nod: .3)],
    air: _sparkle(t, 0, .4).take(3).toList(),
  ),
);

final FilmShot _bolt2 = _workshopShot(
  seconds: 21,
  from: const Shot(0, 0, -.3, .16, 6, y: 1.6),
  to: const Shot(0, 0, .3, .2, 8),
  lines: const [
    FilmLine(2.4, 'Bolt', 'HELLO. I AM BOLT.'),
    FilmLine(5, 'Bolt', 'WHAT IS MY JOB?'),
    FilmLine(7.6, 'a', 'You do not need a job. You live with us now.'),
    FilmLine(12, 'Bolt', 'THEN I WILL KEEP YOU SAFE.'),
    FilmLine(16, 'b', 'Safe from what?'),
    FilmLine(18.6, 'Bolt', 'I DO NOT KNOW YET.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(a, -1.7, .5, 1.3, t, talk: _says(_bolt2, 'a', t)),
      _stands(
        b,
        1.7,
        .5,
        -1.3,
        t,
        talk: _says(_bolt2, 'b', t),
        seed: 2,
        reach: .7 * _pulse(16.4, 21, t),
        wrap: .9 * _pulse(16.4, 21, t),
      ),
    ],
    bodies: [
      _bolt(
        0,
        0,
        .4 * math.sin(t * .9) * _ease(2, 3, t),
        t,
        on: t > 1.4 ? 1 : 0,
        nod: .3 * (1 - _ease(1.2, 2, t)),
        arms: .4 * _pulse(4.6, 7, t),
      ),
    ],
  ),
);

final FilmShot _bolt3 = _workshopShot(
  seconds: 21,
  set: const [
    On('backwall', 0, -3.4),
    On('sofa', -3.2, -2.2),
    On('tv', 3.6, -2.4),
    On('plant', 5.4, -2.4),
  ],
  from: const Shot(0, 0, .4, .3, 11),
  to: const Shot(.6, 0, -.3, .24, 8),
  lines: const [
    FilmLine(1, '', 'Bolt worked all day. He cleaned everything.'),
    FilmLine(5.4, 'Bolt', 'I CLEANED THE FLOOR. I CLEANED THE CAT.'),
    FilmLine(10.2, 'a', 'We do not have a cat.'),
    FilmLine(13.2, 'Bolt', 'THE FRIDGE IS EMPTY. WHEN DO YOU TWO EAT?'),
    FilmLine(17.6, 'b', '...We just forget sometimes.'),
  ],
  play: (t, a, b) {
    final x = 2.4 * math.sin(t * .8);
    final still = t > 9.6;
    return _cut(
      actors: [
        _stands(a, -1.9, 1.4, .9, t, talk: _says(_bolt3, 'a', t)),
        _stands(b, -3, 1.0, 1.1, t, seed: 2, mouth: _pulse(16.6, 21, t) * .8),
      ],
      bodies: [
        _bolt(
          still ? .9 : x,
          still ? .3 : -.2,
          still ? -.7 : _pi / 2 * (math.cos(t * .8) > 0 ? 1 : -1),
          t,
          walk: !still,
          arms: still ? .95 : .5,
        ),
        if (still) _prop(const On('cat', .5, .95, y: 1.0, r: .5, k: .8)),
      ],
    );
  },
);

final FilmShot _bolt4 = _workshopShot(
  seconds: 22,
  set: const [
    On('backwall', 0, -3.4),
    On('sofa', -4.4, -2.2),
    On('lamp', -2, -2.6),
    On('coats', 4, -3.2),
  ],
  from: const Shot(0, 0, 0, .2, 10),
  to: const Shot(.5, 0, .4, .16, 6.5, y: 1.6),
  lines: const [
    FilmLine(1, '', 'One night, {b} came home sad.'),
    FilmLine(4.6, 'a', 'What is wrong?'),
    FilmLine(6.6, 'b', 'I can not remember being a child.'),
    FilmLine(13, 'Bolt', 'WHAT ARE YOU DOING?'),
    FilmLine(16, 'a', 'It is a hug, Bolt. It helps.'),
    FilmLine(19, 'Bolt', 'I WANT TO LEARN THAT.'),
  ],
  play: (t, a, b) {
    const pa = Offset(-1.2, .4), pb = Offset(1.3, .4);
    final robot = _bolt(3.4, -1, -1.0, t, nod: .1 * math.sin(t));
    if (t < 8) {
      return _cut(
        actors: [
          _stands(a, pa.dx, pa.dy, 1.5, t, talk: _says(_bolt4, 'a', t)),
          _walks(
            b,
            const Offset(5.4, 1.4),
            pb,
            .8,
            4,
            t,
            then: -_pi / 2,
            talk: _says(_bolt4, 'b', t),
          ),
        ],
        bodies: [robot],
      );
    }
    final (who, air) = _hug(t - 8, a, b, pa, pb);
    return _cut(actors: who, bodies: [robot], air: air);
  },
);

final FilmShot _bolt5 = FilmShot(
  seconds: 22,
  top: 0x86CDF2,
  low: 0xF2F8E8,
  ground: 0x8CC68A,
  ground2: 0x86C184,
  set: const [
    On('oak', -4.6, -1.6),
    On('postbox', 0, -.6),
    On('lamppost', 4.4, -.6),
    On('hedge', -1, -4),
    On('fhouse2', 9, -7),
    On('cherry', 7.6, 0),
  ],
  from: const Shot(-4, 0, .3, .2, 9),
  to: const Shot(4, 0, -.1, .2, 9),
  lines: const [
    FilmLine(1, '', 'So Bolt practiced hugs.'),
    FilmLine(3.6, 'Bolt', 'TREE. HARD. IT DID NOT HUG ME BACK.'),
    FilmLine(9, 'Bolt', 'MAIL BOX. SMALL. I THINK I SCARED IT.'),
    FilmLine(15.4, 'Bolt', 'LAMP POST. TALL. WE ARE FRIENDS NOW.'),
  ],
  play: (t, a, b) {
    // From the tree to the letter box to the lamp post.
    final x = t < 8
        ? -3.5
        : t < 14
        ? -3.5 + 2.6 * _ease(7.4, 8.8, t)
        : -.9 + 4.4 * _ease(13.6, 15.2, t);
    final go = (t > 7.4 && t < 8.8) || (t > 13.6 && t < 15.2);
    return _cut(
      bodies: [
        _bolt(
          x,
          -.6,
          go ? _pi / 2 : (t < 8 ? -_pi / 2 : _pi / 2),
          t,
          walk: go,
          arms: go ? 0 : 1,
          open: go ? 0 : .3,
          nod: go ? 0 : .1,
        ),
      ],
      air: t > 16 ? _sparkle(t, 4.2, -.4, kind: 'heart') : const [],
    );
  },
);

final FilmShot _bolt6 = _workshopShot(
  seconds: 20,
  from: const Shot(0, 0, .3, .2, 8),
  to: const Shot(0, 0, -.2, .14, 5.6, y: 1.5),
  lines: const [
    FilmLine(1, 'b', 'It is Bolt! He scares us every night!'),
    FilmLine(5, 'Bolt', 'I DID NOT KNOCK.'),
    FilmLine(8, 'a', 'Bolt... I think you should go.'),
    FilmLine(11.6, 'Bolt', 'I UNDERSTAND.'),
    FilmLine(14, 'Bolt', 'BUT DO NOT OPEN THE DOOR FOR ANYBODY.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(
        a,
        -1.9,
        .6,
        1.3,
        t,
        talk: _says(_bolt6, 'a', t),
        reach: .6 * _pulse(13.6, 17, t),
      ),
      _stands(
        b,
        -3.0,
        .2,
        1.4,
        t,
        talk: _says(_bolt6, 'b', t),
        seed: 2,
        arms: .35 * _pulse(.8, 5, t),
      ),
    ],
    bodies: [
      _bolt(
        .6 + 2.6 * _ease(14.4, 19.6, t),
        0,
        turnToward(-_pi / 2, _pi / 2 - .3, _ease(12.6, 14, t)),
        t,
        walk: t > 14.4,
        arms: .5 * _pulse(3.6, 11, t),
        nod: .28 * _ease(10.6, 12, t),
      ),
    ],
  ),
);

const _street = [
  On('lamppost', 0, -1.6),
  On('fhouse1', -7, -6),
  On('fhouse2', 6, -6),
  On('parkbench', 2.8, -1.4),
];

FilmShot _streetShot({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig) play,
  String title = '',
}) => FilmShot(
  seconds: seconds,
  title: title,
  top: 0x141A33,
  low: 0x4A4C74,
  dark: true,
  rain: true,
  ground: 0x565B6B,
  ground2: 0x515665,
  set: _street,
  from: from,
  to: to,
  lines: lines,
  play: play,
);

/// The town, and what people say about it.
final FilmShot _boltBefore = _streetShot(
  seconds: 25,
  title: 'Bolt',
  from: const Shot(0, -1, .5, .3, 17, y: 2.4),
  to: const Shot(0, 0, -.1, .12, 9, y: 1.8),
  lines: const [
    FilmLine(5, '', '{a} and {b} live next to an old toy factory.'),
    FilmLine(10, '', 'Thirty years ago, the toy maker disappeared.'),
    FilmLine(15, '', 'People say that his last toys could walk and talk.'),
    FilmLine(20, '', 'People say that they never left.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-7, .8),
        const Offset(-.6, .8),
        1,
        12,
        t,
        then: _pi,
      ),
      _walks(
        b,
        const Offset(-8, 1.2),
        const Offset(.7, 1.0),
        1,
        13,
        t,
        then: _pi - .3,
      ),
    ],
    bodies: [
      // Far behind the houses, and only once the two look that way.
      if (t > 19 && t < 24) _hollow(3.4, -9, -.3, t),
    ],
  ),
);

final FilmShot _bolt7 = _streetShot(
  seconds: 24,
  from: const Shot(0, 0, -.5, .3, 13),
  to: const Shot(.2, 0, .1, .16, 5.6, y: 1.2),
  lines: const [
    FilmLine(1.4, '', 'It rained. Bolt was alone in the dark.'),
    FilmLine(6, 'Bolt', 'HELLO, SMALL DOG. YOU ARE COLD.'),
    FilmLine(10.4, 'Bolt', 'I LEARNED SOMETHING FOR THIS.'),
    FilmLine(14.4, 'Bolt', 'SOFT. SOFT. SOFT.'),
    FilmLine(19, 'Bolt', 'YOU ARE BREATHING. HOW NICE.'),
  ],
  play: (t, a, b) {
    final hold = _ease(13, 17, t);
    return _cut(
      bodies: [
        _bolt(
          -.4,
          -.2,
          .5,
          t,
          arms: .85 * _ease(12, 14, t),
          nod: .3 * _ease(5.4, 6.4, t),
          on: 1,
        ),
        _prop(
          On(
            'dog',
            .7 - .62 * hold + (1 - hold) * .02 * math.sin(t * 40),
            .9 - .28 * hold,
            y: .75 * hold,
            r: -2.4,
            k: .72,
          ),
        ),
      ],
      air: t > 18.6 ? _sparkle(t, .1, .5, kind: 'heart') : const [],
    );
  },
);

final FilmShot _bolt8 = _streetShot(
  seconds: 27,
  from: const Shot(-.4, 0, .4, .2, 10),
  to: const Shot(-.4, .2, -.1, .14, 6, y: 1.6),
  lines: const [
    FilmLine(1, 'a', 'BOLT! HELP! It is in the house!'),
    FilmLine(4.4, 'Bolt', 'YOU OPENED THE DOOR.'),
    FilmLine(7, 'b', 'It sounded like you!'),
    FilmLine(10, 'Bolt', 'STAND BEHIND ME. I WILL KEEP YOU SAFE.'),
    FilmLine(15, 'a', 'We sent you away, and you still came back.'),
    FilmLine(20.4, 'b', 'I am so sorry, Bolt.'),
  ],
  play: (t, a, b) {
    final close = _ease(20.6, 23, t);
    return _cut(
      actors:
          [
            _walks(
              a,
              const Offset(-6, 1.4),
              const Offset(-2.1, .5),
              .4,
              3.4,
              t,
              then: 1.5,
              talk: _says(_bolt8, 'a', t),
            ),
            _walks(
              b,
              const Offset(6.4, 1.6),
              const Offset(1.4, .6),
              .8,
              4,
              t,
              then: -1.5,
              talk: _says(_bolt8, 'b', t),
            ),
          ].map((p) {
            if (close == 0) return p;
            final left = p.pos.x < -.4;
            return _stands(
              p.config,
              p.pos.x + (left ? .72 : -.8) * close,
              p.pos.z - .3 * close,
              p.facing,
              t,
              reach: .95 * close,
              wrap: .5 * close,
              roll: .2 * close,
              blink: close,
            );
          }).toList(),
      bodies: [
        _bolt(
          -.4,
          .1,
          .1,
          t,
          arms: .9 * close,
          open: .9 * close,
          nod: .1 * math.sin(t),
        ),
        _prop(const On('dog', .4, 1.6, r: -.6, k: .72)),
      ],
      air: t > 22 ? _sparkle(t, -.4, .4, kind: 'heart') : const [],
    );
  },
);

final FilmShot _bolt9 = FilmShot(
  seconds: 20,
  top: 0x86CDF2,
  low: 0xFFF3D9,
  ground: 0x8CC68A,
  ground2: 0x86C184,
  set: const [
    On('shopdesk', 0, -.8),
    On('cherry', -4.8, -2),
    On('oak', 5.4, -2.4),
    On('flagline', 0, -2.6),
    On('hedge', 0, -5),
  ],
  from: const Shot(0, 0, -.3, .2, 7.5),
  to: const Shot(0, 0, .3, .3, 13),
  lines: const [
    FilmLine(1, '', 'Now Bolt and the Hollow have a job. They give free hugs.'),
    FilmLine(6.4, 'Bolt', 'ONE HUG. NO MONEY. NEXT, PLEASE.'),
    FilmLine(10.6, 'a', 'Look at the line! The whole town is here.'),
    FilmLine(15, 'Bolt', 'THIS IS THE BEST JOB.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(a, -2.3, .7, 1.0, t, talk: _says(_bolt9, 'a', t)),
      _stands(
        b,
        2.3,
        .7,
        -1.0,
        t,
        seed: 2,
        arms: .4 + .4 * math.sin(t * 6),
        mouth: .5,
      ),
    ],
    bodies: [
      _bolt(-.7, -1.7, 0, t, arms: .5 + .4 * math.sin(t * 2), open: .6),
      _hollow(
        1.1,
        -1.9,
        0,
        t,
        kind: 1,
        heart: 1,
        reach: .5 + .4 * math.sin(t * 2 + 1.4),
      ),
      _prop(
        On(
          'dog',
          1.0,
          1.5,
          r: -.5 + .2 * math.sin(t * 3),
          k: .72,
          y: .12 * math.sin(t * 7).abs(),
        ),
      ),
    ],
    air: _sparkle(t, 0, -.8, kind: 'heart'),
  ),
);

// The long version: the heart they built him with belonged to somebody.

const _factory = [
  On('brickwall', 0, -4.4),
  On('toyshelf', -5.4, -3.4),
  On('toyshelf', -1.8, -3.4),
  On('toyshelf', 1.8, -3.4),
  On('toyshelf', 5.4, -3.4),
];

FilmShot _inFactory({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double, AvatarConfig, AvatarConfig, String) act,
  double gloom = .95,
  double nerves = .5,
  List<On> set = _factory,
  double Function(double t)? shade,
  double Function(double t)? flash,
}) => _scene(
  seconds: seconds,
  lines: lines,
  top: 0x06070D,
  low: 0x1C1A22,
  ground: 0x5E5650,
  ground2: 0x574F4A,
  set: set,
  from: from,
  to: to,
  act: act,
  gloom: gloom,
  nerves: nerves,
  shade: shade,
  flash: flash,
);

/// Eyes that open along the shelves, one after another from [from] on.
Body _eyesOpen(double t, double from, {double kind = 0, double each = .35}) {
  final polys = <Poly>[];
  final c = Color.lerp(const Color(0xFFFF3B30), const Color(0xFF7CF3FF), kind)!;
  var n = 0;
  for (final sx in [-5.4, -1.8, 1.8, 5.4]) {
    for (final y in [.5, 1.6, 2.7]) {
      for (final x in [-1.15, -.38, .38, 1.15]) {
        final at = from + ((n * 29) % 48) * each;
        n++;
        if (t < at) continue;
        for (final s in [-1.0, 1.0]) {
          addBox(
            polys,
            V3(sx + x + s * .1 - .035, y + .62, -3.15),
            V3(sx + x + s * .1 + .035, y + .69, -3.13),
            c,
            finish: Finish.glow,
          );
        }
      }
    }
  }
  return Body(polys);
}

final FilmShot _boltFactory = _inFactory(
  seconds: 26,
  set: [..._factory, const On('crate', 0, -.6)],
  from: const Shot(-2, 0, -.5, .2, 11, y: 2),
  to: const Shot(0, 0, .15, .12, 6, y: 1.7),
  lines: const [
    FilmLine(1, '', 'One night they went inside, to look for robot parts.'),
    FilmLine(6, 'b', 'This is strange. I feel like I know this place.'),
    FilmLine(10.6, 'a', 'Look. A metal heart. And it is still warm.'),
    FilmLine(15, 'b', 'Put it back. It belongs to somebody.'),
    FilmLine(18.4, 'a', 'There is nobody here, {b}.'),
  ],
  act: (t, a, b, who) {
    final up = _ease(8, 10, t);
    return _cut(
      actors: [
        _walks(
          a,
          const Offset(-6, .8),
          const Offset(-.9, .4),
          .4,
          6,
          t,
          then: 1.4,
          talk: who == 'a',
        ),
        _walks(
          b,
          const Offset(-7.4, 1.4),
          const Offset(1.5, .9),
          .4,
          8,
          t,
          then: -1.2,
          talk: who == 'b',
        ),
      ],
      bodies: [
        _prop(On('bulb', -.1, -.4 + .7 * up, y: .85 + .5 * up)),
        _lantern(-6 + 5.4 * ((t - .4) / 5.6).clamp(0.0, 1.0), .8, 1.15),
        // Behind them, somebody has noticed.
        if (t > 20.4 && (t < 20.7 || t > 21.2))
          Body(_hollow(4.0, -2.4, -.5, 0).polys),
      ],
    );
  },
);

final FilmShot _boltScarecrow = _nightRoom(
  seconds: 21,
  set: const [
    On('sofa', -3.4, -2.2),
    On('lamp', -5.6, -2.8),
    On('plant', 5, -2.6),
  ],
  from: const Shot(.6, -1, -.35, .14, 7, y: 1.9),
  to: const Shot(1.2, -2, .05, .08, 4.8, y: 2),
  lines: const [
    FilmLine(1, 'b', 'There is a scarecrow in the street.'),
    FilmLine(5.4, 'a', 'It was not there yesterday.'),
    FilmLine(9.4, 'b', 'Yes, it was. But it was farther away.'),
    FilmLine(14.4, 'b', 'It is looking at me. Close the curtain!'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        b,
        2.4,
        -1.5,
        _pi - .3,
        t,
        seed: 2,
        talk: who == 'b',
        tuck: _ease(12, 13, t),
      ),
      _stands(
        a,
        -.6,
        -.8,
        turnToward(1.2, _pi + .5, _ease(4.6, 5.6, t)),
        t,
        talk: who == 'a',
      ),
    ],
    bodies: [
      // A big window onto the street, and what stands in it.
      Body([..._stand(const On('nightwindow', 1.2, -3.36, k: 1.25, y: -.3))]),
      Body([
        ..._shrunk(
          _hollow(0, 0, .2, 0, eyes: t > 16.6 ? 1 : 0).polys,
          1.2,
          1.75,
          -3.12,
          .34 + .04 * _ease(9, 9.2, t) + .08 * _ease(16, 16.2, t),
        ),
      ]),
    ],
  ),
);

/// A figure made small and flat, for something seen far off through a window.
List<Poly> _shrunk(List<Poly> polys, double x, double y, double z, double k) {
  final out = <Poly>[];
  for (final q in polys) {
    final p = q.pts;
    final corners = [
      for (var i = 0; i < p.length; i += 3)
        V3(x + p[i] * k, y + p[i + 1] * k, z + p[i + 2] * k * .3),
    ];
    var mid = const V3(0, 0, 0);
    for (final c in corners) {
      mid = mid + c * (1 / corners.length);
    }
    final s = Poly.from(
      corners,
      mid - V3(q.n.x, q.n.y, q.n.z / .3).unit,
      Color(q.argb),
      q.finish,
    );
    if (s != null) out.add(s);
  }
  return out;
}

const _bedroom = [
  On('bigbed', 0, _bedZ),
  On('nightstand', -2.6, -2.6),
  On('nightwindow', 4.6, -3.4),
  On('wardrobe', -5.4, -2.9),
];

final FilmShot _boltKnocks = _nightRoom(
  seconds: 25,
  set: _bedroom,
  gloom: .9,
  from: const Shot(0, -1, .4, .5, 8, y: 1.2),
  to: const Shot(0, -1.6, 0, .2, 5.6, y: 1.5),
  lines: const [
    FilmLine(1, '', 'That night, somebody knocked. Three times.'),
    FilmLine(8.4, 'b', 'Is that Bolt?'),
    FilmLine(11.4, 'a', 'No. Bolt is in the living room.'),
    FilmLine(18.4, 'b', 'It is coming from under our bed.'),
  ],
  act: (t, a, b, who) {
    final up = t > 7.4;
    return _cut(
      actors: [
        _inBed(
          a,
          -.8,
          t,
          up: up,
          talk: who == 'a',
          blink: up ? 0 : 1,
          turn: up ? .4 * _pulse(14, 19, t) : 0,
        ),
        _inBed(
          b,
          .8,
          t,
          up: up,
          talk: who == 'b',
          blink: up ? 0 : 1,
          nod: .3 * _ease(18, 19, t),
        ),
      ],
      bodies: [_quilt(up: up)],
    );
  },
);

final FilmShot _boltThree = _nightRoom(
  seconds: 24,
  set: _bedroom,
  gloom: 1,
  nerves: .5,
  from: const Shot(0, 0, -.25, .46, 9, y: 1.4),
  to: const Shot(0, -.6, .1, .2, 7, y: 1.5),
  shade: (t) => t > 18.6 ? _ease(18.6, 18.9, t) : .8 * _flicker(t, 14.4),
  lines: const [
    FilmLine(1, 'Bolt', 'I CAN NOT SLEEP. SO I COUNT.'),
    FilmLine(4.6, 'b', 'Bolt? What are you counting?'),
    FilmLine(7.6, 'Bolt', 'I COUNT WHO IS BREATHING.'),
    FilmLine(11, 'a', 'That is easy. We are two.'),
    FilmLine(13.9, 'Bolt', 'NO.'),
    FilmLine(16.4, 'Bolt', 'I COUNT ZERO.'),
  ],
  act: (t, a, b, who) {
    final up = t > 3.4;
    return _cut(
      actors: [
        _inBed(a, -.8, t, up: up, talk: who == 'a', blink: up ? 0 : 1),
        _inBed(b, .8, t, up: up, talk: who == 'b', blink: up ? 0 : 1),
      ],
      bodies: [
        _quilt(up: up),
        _bolt(2.7, .4, -2.4, t, nod: .1 * _pulse(13, 16, t)),
        // Only for a moment, by the wardrobe.
        if (t > 15.2 && t < 15.7) _hollow(-3.6, -2.4, .7, t, stoop: .2),
      ],
    );
  },
);

final FilmShot _boltNails = _workshopShot(
  seconds: 24,
  set: const [
    On('backwall', 0, -3.4),
    On('doorframe', 1.6, -3.2),
    On('planks', 1.6, -3.1),
    On('toolbench', -4.4, -2.4),
  ],
  from: const Shot(.6, -1, .4, .2, 9, y: 1.6),
  to: const Shot(1, -1.4, -.1, .12, 6.4, y: 1.8),
  lines: const [
    FilmLine(1, 'Bolt', 'GOOD MORNING. I CLOSED THE DOOR WITH NAILS.'),
    FilmLine(6, 'b', 'Why? How do we go out?'),
    FilmLine(9.2, 'Bolt', 'YOU DO NOT. SOMETHING IS OUTSIDE.'),
    FilmLine(13.4, 'a', 'Bolt, where did you get these nails?'),
    FilmLine(17.2, 'Bolt', 'UNDER YOUR BED. SOMEBODY OPENED THE FLOOR.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(
        a,
        -1.4,
        -.4,
        1.7,
        t,
        talk: _says(_boltNails, 'a', t),
        roll: .1 * _ease(17, 18, t),
      ),
      _stands(
        b,
        -2.6,
        .1,
        1.7,
        t,
        seed: 2,
        talk: _says(_boltNails, 'b', t),
        tuck: _ease(17.4, 18.4, t),
      ),
    ],
    bodies: [
      _door(1.6, 0),
      _bolt(2.9, -1.2, -1.1, t, arms: .35, nod: .06 * math.sin(t * 2)),
    ],
  ),
);

final FilmShot _boltNote = _nightRoom(
  seconds: 24,
  set: const [
    On('toolbench', -3.6, -2.6),
    On('tallbooks', 4.6, -2.8),
    On('crate', 0, -.6),
  ],
  from: const Shot(0, -.4, .35, .3, 7, y: 1.4),
  to: const Shot(0, -.2, -.1, .16, 4.8, y: 1.5),
  shade: (t) => .8 * _flicker(t, 19.4),
  lines: const [
    FilmLine(1, 'a', 'There is a note in the box where we found the heart.'),
    FilmLine(6, 'Note', '"This heart is for the one who gave his away."'),
    FilmLine(11, 'Note', '"He will come looking for the one he saved."'),
    FilmLine(15.6, 'b', 'The one he saved? Who is that?'),
    FilmLine(19.4, 'a', 'I do not know. But he is coming.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.9,
        .3,
        .9,
        t,
        talk: who == 'a',
        reach: .95,
        wrap: .5,
        nod: .2,
      ),
      _stands(
        b,
        1.0,
        .3,
        -.9,
        t,
        seed: 2,
        talk: who == 'b',
        tuck: .9,
        turn: .7 * _pulse(18.4, 23, t),
      ),
    ],
    bodies: [
      _prop(const On('letter', -.45, .75, y: 1.2, r: _pi + .4)),
      // The little light of the crate has gone out.
      _prop(const On('glassbits', 0, -.6, y: 1.0, k: .7)),
    ],
  ),
);

const _hall = [
  On('doorframe', 0, -3.4),
  On('coats', 3.4, -3.4),
  On('nightwindow', -4, -3.4),
  On('mirror', 5.4, -3.4),
];

final FilmShot _boltVoice = _nightRoom(
  seconds: 26,
  set: _hall,
  gloom: .9,
  rain: false,
  from: const Shot(0, -1, .4, .18, 9, y: 1.8),
  to: const Shot(0, -2, 0, .08, 5.4, y: 1.9),
  flash: (t) => _bolted(t, 20.4),
  lines: const [
    FilmLine(2.4, 'Voice', 'HELLO. I AM BOLT.'),
    FilmLine(5.4, 'b', 'He came back! Open the door!'),
    FilmLine(8.4, 'a', 'Wait.'),
    FilmLine(10.4, 'a', 'Bolt, what did you clean on your first day?'),
    FilmLine(16.4, 'Voice', '...HELLO. I AM BOLT.'),
    FilmLine(21, 'b', 'That is not Bolt.'),
  ],
  act: (t, a, b, who) {
    final back = _ease(17.6, 19.6, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.0,
          -1.2 + 1.2 * back,
          _pi - .3,
          t,
          talk: who == 'a',
          reach: 1.1 * _pulse(7.4, 10.4, t),
        ),
        _stands(
          b,
          .9 - .2 * _ease(5.4, 6.6, t),
          -.6 - .9 * _ease(5.4, 6.6, t) + 1.4 * back,
          _pi + .3,
          t,
          seed: 2,
          talk: who == 'b',
          tuck: back,
        ),
      ],
      bodies: [_door(0, .02 * _pulse(22.6, 24.6, t) * (1 + math.sin(t * 30)))],
    );
  },
);

final FilmShot _boltEnters = _nightRoom(
  seconds: 23,
  set: _hall,
  gloom: 1,
  nerves: .9,
  soft: .1,
  from: const Shot(0, -1, -.1, .1, 7, y: 1.8),
  to: const Shot(0, -1, .2, .03, 5.6, y: 2.2),
  flash: (t) => _bolted(t, 5) + _bolted(t, 13.4),
  shade: (t) => _ease(20.6, 20.9, t),
  lines: const [
    FilmLine(1, 'a', 'Did you lock the door?'),
    FilmLine(3.6, 'b', 'I thought YOU locked the door!'),
    FilmLine(8.4, 'The Hollow', 'GIVE.'),
    FilmLine(11.4, 'The Hollow', 'BACK.'),
    FilmLine(15, 'b', 'There is a hole where its heart should be!'),
    FilmLine(19.4, 'a', 'RUN!'),
  ],
  act: (t, a, b, who) {
    final back = 1.8 * _ease(6, 12, t);
    return _cut(
      actors: [
        _stands(
          a,
          -1.4,
          -.6 + back,
          _pi - .3,
          t,
          talk: who == 'a',
          arms: .4 * _ease(8, 9, t),
          mouth: _pulse(19.2, 21, t),
        ),
        _stands(
          b,
          1.4,
          -.4 + back,
          _pi + .3,
          t,
          seed: 2,
          talk: who == 'b',
          tuck: 1,
        ),
      ],
      bodies: [
        _door(0, _ease(4, 5.6, t)),
        if (t > 4.6)
          _hollow(
            0,
            -4.6 + 2.6 * _ease(6, 13, t),
            0,
            t,
            // It has to bend to come in at all.
            stoop: .7 * (1 - _ease(11, 14, t)),
            reach: .75 * _ease(8, 12, t),
            walk: t > 6 && t < 13,
          ),
      ],
    );
  },
);

final FilmShot _boltChase = _nightRoom(
  seconds: 24,
  gloom: .9,
  nerves: 1,
  soft: .2,
  from: const Shot(1, 0, .5, .12, 9, y: 1.7),
  to: const Shot(1.4, 0, -.35, .1, 7, y: 1.8),
  shade: (t) => .85 * _flicker(t, 12),
  lines: const [
    FilmLine(.8, 'a', 'DO NOT LOOK BACK!'),
    FilmLine(3.6, 'b', 'IT IS RIGHT BEHIND US!'),
    FilmLine(7, 'The Hollow', 'DO NOT RUN. PLEASE.'),
    FilmLine(10.6, 'b', 'DID IT JUST SAY PLEASE?'),
    FilmLine(14, 'a', 'Keep running! Are you tired?'),
    FilmLine(18, 'b', 'No. I am never tired!'),
  ],
  act: (t, a, b, who) {
    final run = t * 7;
    Actor runs(AvatarConfig c, double x, double z, bool talk, double seed) {
      final s = strideAt(run + seed);
      return Actor(
        config: c,
        pos: V3(x, 0, z),
        facing: _pi / 2,
        swing: s * 1.3,
        jump: s.abs() * .12,
        lean: .12,
        turn: seed > 0 ? -.9 * _pulse(3, 6, t) : 0,
        mouth: talk ? .7 : .25,
      );
    }

    return _cut(
      actors: [
        runs(a, 2.6, -.2, who == 'a', 0),
        runs(b, 1.5 + .2 * math.sin(t), .9, who == 'b', .6),
      ],
      bodies: [
        _hollow(
          -5.6 + 2.8 * _ease(5, 17, t),
          .2,
          _pi / 2,
          t * 1.6,
          reach: .8,
          stoop: .25,
          walk: true,
        ),
        ..._passing('nightwindow', t, speed: 7, gap: 8, z: -3.4),
        ..._passing('coats', t, speed: 7, gap: 16, z: -3.4, from: 4),
        ..._passing('nightstand', t, speed: 7, gap: 16, z: -2.9, from: 11),
      ],
    );
  },
);

final FilmShot _boltHide = _nightRoom(
  seconds: 27,
  gloom: 1,
  nerves: .15,
  set: const [
    On('wardrobe', -5, -2.8),
    On('nightwindow', 4.6, -3.4),
    On('sofa', 0, .2),
    On('lamp', 3, -2.8),
  ],
  from: const Shot(0, .6, .25, .2, 7, y: 1.2),
  to: const Shot(0, .8, -.05, .14, 5, y: 1.3),
  shade: (t) => t > 23.4 ? 1 : 0,
  lines: const [
    FilmLine(1, '', 'It could not see in the dark. So it listened.'),
    FilmLine(6, 'The Hollow', 'I LISTEN FOR BREATHING.'),
    FilmLine(10, '', 'They held their breath for five whole minutes.'),
    FilmLine(15, 'The Hollow', '...NOTHING.'),
    FilmLine(17.8, '', 'It was strangely easy.'),
    FilmLine(21.6, 'b', 'Hic.'),
  ],
  act: (t, a, b, who) {
    // It comes along behind the sofa, stops, bends, and goes on.
    final x = -5.4 + 5.2 * _ease(2, 8, t) + 4.6 * _ease(17.6, 21, t);
    final go = (t > 2 && t < 8) || (t > 17.6 && t < 21);
    final look = _pulse(8, 17, t);
    return _cut(
      actors: [
        for (final (i, c) in [a, b].indexed)
          _stands(
            c,
            i == 0 ? -.62 : .62,
            1.5,
            i == 0 ? .3 : -.3,
            t,
            sit: 1,
            reach: .3,
            tuck: 1,
            nod: .2 - .5 * _pulse(8, 12, t) * i,
            blink: i == 0 && t > 11 && t < 17 ? 1 : 0,
            mouth: i == 1 ? .9 * _pulse(21.4, 22.2, t) : 0,
            jump: i == 1 ? .1 * _pulse(21.4, 21.9, t) : 0,
            seed: i * 2.0,
          ),
      ],
      bodies: [
        _hollow(
          x,
          -1.2,
          t > 21.8
              ? 0
              : go
              ? _pi / 2
              : .1,
          t,
          walk: go,
          stoop: .8 * look,
          turn: t > 21.8 ? 0 : .5 * math.sin(t * .8) * look,
          eyes: t > 21.8 ? 1.8 : 1,
        ),
      ],
    );
  },
);

final FilmShot _boltPlan = _streetShot(
  seconds: 24,
  from: const Shot(0, 0, -.4, .2, 10),
  to: const Shot(0, 0, .15, .12, 6, y: 1.6),
  lines: const [
    FilmLine(1, 'Bolt', 'IT WANTS A HEART. LIKE THE ONE IN ME.'),
    FilmLine(5.4, 'a', 'Then we run.'),
    FilmLine(8, 'Bolt', 'IT WILL NEVER STOP. IT DOES NOT SLEEP.'),
    FilmLine(12.4, 'Bolt', 'IT IS NOT ANGRY. IT IS EMPTY AND SAD.'),
    FilmLine(17, 'Bolt', 'I WILL BRING THE HEART BACK.'),
    FilmLine(20.4, 'b', 'Not alone. We go with you.'),
  ],
  play: (t, a, b) => _cut(
    actors: [
      _stands(a, -2.0, .5, 1.3, t, talk: _says(_boltPlan, 'a', t)),
      _stands(
        b,
        1.7,
        .6,
        -1.3,
        t,
        seed: 2,
        talk: _says(_boltPlan, 'b', t),
        reach: .9 * _ease(20, 21, t),
        left: 0,
      ),
    ],
    bodies: [
      _bolt(
        -.2,
        .1,
        .2 * math.sin(t * .6),
        t,
        nod: .2 * _pulse(12, 17, t),
        arms: .35 * _ease(12, 13, t),
      ),
      _prop(const On('dog', .7, 1.7, r: -.6, k: .72)),
      if (t > 7 && t < 11) _hollow(8.4, -4.4, -1.0, t, walk: true),
    ],
  ),
);

final FilmShot _boltRows = _inFactory(
  seconds: 26,
  from: const Shot(-3, 0, -.45, .16, 10, y: 1.8),
  to: const Shot(1, -.6, .2, .08, 8, y: 2),
  shade: (t) => .8 * _flicker(t, 6.6),
  lines: const [
    FilmLine(1, 'b', 'There are so many toys here.'),
    FilmLine(5, 'a', 'Look. Their eyes are opening.'),
    FilmLine(10, 'Toys', 'HOME. HOME. HOME.'),
    FilmLine(14, 'a', 'Bolt, they are all looking at you.'),
    FilmLine(18.4, 'Bolt', 'NO. THEY ARE LOOKING AT {b}.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _walks(
        a,
        const Offset(-6.4, .9),
        const Offset(-.9, .7),
        .2,
        7,
        t,
        then: _pi - .5,
        talk: who == 'a',
      ),
      _walks(
        b,
        const Offset(-7.6, -.2),
        const Offset(-2.2, .1),
        .2,
        7,
        t,
        then: _pi - .7,
        talk: who == 'b',
      ),
    ],
    bodies: [
      _bolt(
        -4.6 + 5.4 * ((t - .2) / 7).clamp(0.0, 1.0),
        -.4,
        t < 7.2 ? _pi / 2 : turnToward(_pi / 2, _pi, _ease(8, 9, t)),
        t,
        walk: t < 7.2,
        nod: -.1,
      ),
      _eyesOpen(t, 7.6, each: .22),
      _lantern(-5.9 + 5.5 * ((t - .2) / 6.8).clamp(0.0, 1.0), .8, 1.3),
    ],
  ),
);

final FilmShot _boltJob = _inFactory(
  seconds: 24,
  nerves: .7,
  from: const Shot(.6, 0, .4, .1, 9, y: 2),
  to: const Shot(.8, 0, -.05, .06, 6, y: 2),
  flash: (t) => _bolted(t, 1.2),
  lines: const [
    FilmLine(1, 'The Hollow', 'MINE.'),
    FilmLine(4, 'a', 'No! You can not take Bolt!'),
    FilmLine(7.4, 'The Hollow', 'NOT THE ROBOT.'),
    FilmLine(11, 'The Hollow', '{b}.'),
    FilmLine(14.6, 'b', 'Me? Why me?'),
    FilmLine(17.6, 'The Hollow', 'WE WERE MADE HERE. YOU AND ME.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -.9 + .5 * _ease(3.6, 4.6, t),
        .9,
        1.4,
        t,
        talk: who == 'a',
        arms: .7 * _pulse(3.6, 9, t),
      ),
      _stands(b, -2.2, .7, 1.4, t, seed: 2, tuck: 1),
    ],
    bodies: [
      _bolt(
        -.4 + .8 * _ease(6.6, 8, t),
        -.6,
        _pi / 2,
        t,
        arms: .3 * _ease(7, 8, t),
        nod: -.2,
        walk: t > 6.6 && t < 8,
      ),
      _hollow(
        4.6 - 2.0 * _ease(.6, 4, t),
        -.6,
        -_pi / 2,
        t,
        walk: t > .6 && t < 4,
        reach: 1.1 * (1 - _ease(10.6, 13, t)),
        stoop: .55 * _ease(9, 12, t),
        eyes: 1 - .4 * _ease(13, 15, t),
      ),
      _eyesOpen(t, -20),
    ],
  ),
);

/// Whose heart it was, all along.
final _boltTruth = _inFactory(
  seconds: 29,
  gloom: .85,
  nerves: .15,
  from: const Shot(.2, 0, .4, .16, 7.6, y: 1.8),
  to: const Shot(.4, .2, -.1, .1, 4.8, y: 1.7),
  lines: const [
    FilmLine(1, 'b', 'No. I am a person. I have a heart.'),
    FilmLine(5.4, 'The Hollow', 'YES. IT WAS MINE.'),
    FilmLine(9.4, 'The Hollow', 'YOU WERE BROKEN. SO I GAVE YOU MY HEART.'),
    FilmLine(14.8, 'b', 'That is why I can not remember being a child.'),
    FilmLine(20, 'The Hollow', 'I ONLY CAME TO HEAR IF IT STILL BEATS.'),
    FilmLine(25.4, 'a', '{b}...'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(a, -2.0, .9, 1.3, t, talk: who == 'a', nod: .1),
      _stands(
        b,
        -.7 + .6 * _ease(16, 19, t),
        .3,
        1.5,
        t,
        seed: 2,
        talk: who == 'b',
        tuck: _ease(.4, 1.4, t) * (1 - _ease(21, 23, t)),
        nod: .22 * _pulse(9, 16, t),
        reach: .7 * _ease(22, 24, t),
        left: 0,
      ),
    ],
    bodies: [
      _hollow(
        2.0,
        .1,
        -_pi / 2,
        t,
        stoop: .5 + .2 * _ease(19, 21, t),
        reach: .5 * _ease(20, 22, t),
        eyes: .7,
        kind: .5 * _ease(9, 14, t),
      ),
      _bolt(-3.4, -.8, 1.2, t, nod: .1),
      _eyesOpen(t, -20, kind: .5 * _ease(9, 14, t)),
    ],
    air: t > 10 && t < 15 ? _sparkle(t, 0, .3, kind: 'heart') : const [],
  ),
);

final FilmShot _boltHeart = _inFactory(
  seconds: 27,
  gloom: .8,
  nerves: 0,
  from: const Shot(1, 0, -.3, .14, 7, y: 1.8),
  to: const Shot(1, 0, .15, .1, 5, y: 1.8),
  lines: const [
    FilmLine(1, 'Bolt', 'THEN THE HEART IN ME WAS MADE FOR YOU.'),
    FilmLine(6, 'Bolt', 'COME HERE. SOFT. SOFT.'),
    FilmLine(11, '', 'Bolt opened the little door in his chest.'),
    FilmLine(16, 'b', 'Bolt, no! You will stop working!'),
    FilmLine(20, 'Bolt', 'NO. THERE IS ENOUGH FOR TWO.'),
  ],
  act: (t, a, b, who) {
    final hold = _ease(3, 7, t), give = _ease(14, 19, t);
    return _cut(
      actors: [
        _stands(a, -1.5, .9, 1.2, t, talk: who == 'a', nod: -.1),
        _stands(
          b,
          -2.6,
          .5,
          1.3,
          t,
          seed: 2,
          talk: who == 'b',
          reach: .9 * _pulse(15.6, 20, t),
        ),
      ],
      bodies: [
        _bolt(
          .4 + .5 * hold,
          -.4,
          _pi / 2,
          t,
          arms: .95 * hold,
          open: .5 * (1 - hold),
          nod: -.15,
        ),
        _hollow(
          2.6 - .5 * hold,
          -.4,
          -_pi / 2,
          t,
          stoop: .6,
          reach: .2 + .6 * _ease(20, 24, t),
          wrap: .6 * _ease(20, 24, t),
          heart: give,
          kind: _ease(17, 21, t),
          eyes: .6 + .4 * give,
        ),
        if (t > 11.6 && give < 1)
          _prop(On('bulb', 1.3 + .5 * give, .15, y: .95 + .55 * give, k: .7)),
        _eyesOpen(t, -20, kind: _ease(20, 25, t)),
      ],
      air: t > 18 ? _sparkle(t, 1.4, 0, kind: 'heart') : const [],
    );
  },
);

final FilmShot _boltMany = _inFactory(
  seconds: 24,
  gloom: .45,
  nerves: 0,
  from: const Shot(.6, 0, .3, .1, 7, y: 1.9),
  to: const Shot(0, 0, -.1, .18, 13, y: 2.4),
  lines: const [
    FilmLine(1, 'The Hollow', 'WHAT IS THIS WARM FEELING?'),
    FilmLine(5, 'a', 'It is called a hug.'),
    FilmLine(8, 'b', 'Thank you for my heart.'),
    FilmLine(12, 'The Hollow', 'TAKE GOOD CARE OF IT.'),
    FilmLine(16, '', 'One by one, all the toys woke up.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _stands(
        a,
        -1.6,
        .8,
        1.1,
        t,
        talk: who == 'a',
        reach: .6 * _pulse(4, 8, t),
      ),
      _stands(
        b,
        -2.7,
        .5,
        1.2,
        t,
        seed: 2,
        arms: .8 * _ease(12.4, 13.4, t),
        mouth: .6 * _ease(12.4, 13.4, t),
      ),
    ],
    bodies: [
      _bolt(
        .3,
        -.3,
        turnToward(_pi / 2, .5, _ease(6.6, 7.6, t)),
        t,
        arms: .4 * _pulse(7, 12, t),
      ),
      _hollow(
        2.1,
        -.3,
        -.7,
        t,
        kind: 1,
        heart: 1,
        stoop: .35 - .25 * _ease(11, 13, t),
        turn: -.4 * _pulse(1, 11, t),
        reach: .5 * _ease(12, 13.4, t),
        wrap: .4,
      ),
      _eyesOpen(t, 15, kind: 1, each: .1),
    ],
    air: t > 12 ? _sparkle(t, 1.2, 0, kind: 'heart') : const [],
  ),
);

final FilmShot _boltAgain = _nightRoom(
  seconds: 32,
  set: _bedroom,
  gloom: .95,
  nerves: .1,
  from: const Shot(0, 0, .2, .5, 9, y: 1.4),
  to: const Shot(0, .5, 0, .46, 7.2, y: 1),
  shade: (t) => t > 28.6 ? 1 : 0,
  lines: const [
    FilmLine(1, 'b', 'Do you still love me? I am only a machine.'),
    FilmLine(6, 'a', 'You are {b}. That is all I need to know.'),
    FilmLine(11, 'Bolt', 'I AM COUNTING WHO IS BREATHING.'),
    FilmLine(15, 'a', 'I know, Bolt. Only one now. Only me.'),
    FilmLine(20, 'Bolt', 'YES. I COUNT ONE.'),
    FilmLine(25, 'Bolt', 'IT IS THE DOG.'),
  ],
  act: (t, a, b, who) => _cut(
    actors: [
      _inBed(a, -.8, t, talk: who == 'a', blink: t > 26 || t < 10.4 ? 0 : 1),
      _inBed(b, .8, t, talk: who == 'b', blink: t > 26 || t < 10.4 ? 0 : 1),
    ],
    bodies: [
      _quilt(),
      _bolt(2.7, .4, -2.4, t),
      _prop(const On('dog', -.1, 1.5, r: .5, k: .72)),
      _hollow(-3.0, .1, 2.3, t, kind: 1, heart: 1),
    ],
  ),
);

final _theBolt = Film(
  'bolt',
  'Bolt',
  'Horror',
  'They found a warm metal heart, and built a robot around it. Now '
      'something knocks at night.',
  const Color(0xFFE5484D),
  [
    _boltBefore,
    _boltFactory,
    _bolt1,
    _bolt2,
    _bolt3,
    _bolt4,
    _bolt5,
    _boltScarecrow,
    _boltKnocks,
    _boltThree,
    _boltNails,
    _boltNote,
    _bolt6,
    _bolt7,
    _boltVoice,
    _boltEnters,
    _boltChase,
    _boltHide,
    _bolt8,
    _boltPlan,
    _boltRows,
    _boltJob,
    _boltTruth,
    _boltHeart,
    _boltMany,
    _bolt9,
    _boltAgain,
    _credits('Bolt', const [
      'Bolt: himself',
      'The Hollow: also just here',
      'We still do not have a cat',
    ]),
  ],
);
