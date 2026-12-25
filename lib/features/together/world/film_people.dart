part of 'films.dart';

// The people round the two. Whatever a line speaks of has to be there to be
// seen: children in a class, neighbours in a street, everybody else who
// graduates. film_people_test looks for them.

/// How big a child is next to a grown-up.
const _childSize = .62;

/// A child, in bright colours.
AvatarConfig _kid(int i) => AvatarConfig(
  skin: const [2, 1, 4, 0, 5, 3, 1, 2][i % 8],
  hair: const [1, 5, 3, 9, 2, 12, 16, 7][i % 8],
  hairColor: const [0, 1, 3, 2, 0, 1][i % 6],
  shirt: const [4, 10, 8, 2, 6, 12, 3, 9][i % 8],
  pants: const [3, 9, 2, 16][i % 4],
  body: i.isEven ? 2 : 1,
);

/// Where the children of her class sit: two rows of four.
final _classSeats = [
  for (final z in const [1.7, 3.3])
    for (final x in const [-2.7, -.9, .9, 2.7]) Offset(x, z),
];

/// Her classroom, with small desks and small chairs.
final _littleClass = [
  ..._classroom,
  for (final o in _classSeats) ...[
    On('chair', o.dx, o.dy, r: _pi, k: _childSize),
    On('schooldesk', o.dx, o.dy - .62, r: _pi, k: _childSize),
  ],
];

/// Her class, all eyes on her. Now and then a hand goes up, or one of them
/// looks at the next.
List<Actor> _children(double t) => [
  for (final (i, at) in _classSeats.indexed)
    () {
      final hand = _ease(.6, .9, math.sin(t * .45 + i * 2.3));
      final peek = _ease(.6, .95, math.sin(t * .31 + i * 1.7 + 1)) * (1 - hand);
      return _sits(
        _kid(i),
        at.dx,
        at.dy,
        _pi,
        t,
        y: .74 * _childSize,
        seed: i * 1.3,
        reach: .5 + 1.2 * hand,
        left: 1 - hand,
        turn: (i.isEven ? -.9 : .9) * peek,
        roll: (i.isEven ? .1 : -.1) * peek,
      ).copyWith(size: _childSize);
    }(),
];

/// The children on cushions in a half circle round ([x], [z]).
const _circle = [-1.9, -1.35, -.8, .8, 1.35, 1.9];

List<On> _cushions(double x, double z, [double far = 2.7]) => [
  for (final a in _circle)
    On(
      'zabuton',
      x + far * math.sin(a),
      z + far * math.cos(a),
      r: a,
      k: _childSize,
    ),
];

List<Actor> _storyCircle(double x, double z, double t, [double far = 2.7]) => [
  for (final (i, a) in _circle.indexed)
    () {
      final hand = _ease(.5, .85, math.sin(t * .6 + i * 1.9));
      return _stands(
        _kid(i + 1),
        x + far * math.sin(a),
        z + far * math.cos(a),
        a + _pi,
        t,
        y: .16 * _childSize,
        sit: 1,
        seed: i * 1.3,
        reach: .3 + 1.4 * hand,
        left: i.isEven ? 1 - hand : 1,
        right: i.isEven ? 1 : 1 - hand,
        wrap: .4 * (1 - hand),
        mouth: .4 * hand,
        roll: .08 * math.sin(t * 1.1 + i),
      ).copyWith(size: _childSize);
    }(),
];

/// Three who study there too: two talk at their lockers, one looks for a book.
List<Actor> _atLockers(double t) => [
  _stands(
    _passer(1),
    -7.0,
    -2.02,
    0,
    t,
    seed: 1,
    turn: .8 * _ease(-.4, .2, math.sin(t * .4)),
    reach: .5 * _ease(.3, .9, math.sin(t * .9)),
    left: 0,
  ),
  _stands(
    _passer(4),
    -5.1,
    -2.02,
    0,
    t,
    seed: 3,
    turn: -.8 * _ease(-.6, 0, math.sin(t * .4 + .5)),
    mouth: .4 * math.sin(t * 6).abs() * _ease(0, .5, math.sin(t * .7)),
  ),
  _stands(
    _passer(7),
    4.2,
    -2.05,
    _pi,
    t,
    seed: 5,
    reach: .9 + .1 * math.sin(t * 1.7),
    left: 0,
    nod: .12,
  ),
];

/// Two and two who go to that school as well, talking before the bell rings.
List<Actor> _atGate(double t) => [
  for (final (i, (x, z, who)) in const [
    (-5.3, -3.2, 1),
    (-3.4, -4.7, 8),
    (3.5, -4.9, 9),
    (5.3, -3.6, 4),
  ].indexed)
    _stands(
      _passer(who),
      x,
      z,
      i.isEven ? 1.1 : -1.1,
      t,
      seed: i * 1.9,
      nod: .1 * math.sin(t * 1.3 + i),
      reach: .8 * _ease(.4, .9, math.sin(t * .8 + i * 1.6)),
      left: i.isEven ? 1 : 0,
      right: i.isEven ? 0 : 1,
      wrap: .4,
      mouth:
          .4 *
          math.sin(t * 6 + i).abs() *
          _ease(0, .5, math.sin(t * .7 + i * _pi)),
    ),
];

/// The others who sit in his lesson.
const _mates = [
  (-2.4, .1, 3),
  (2.4, .1, 6),
  (-3.6, -1.7, 0),
  (-1.2, -1.7, 4),
  (1.2, -1.7, 9),
  (3.6, -1.7, 5),
];

List<Actor> _classmates(double t) => [
  for (final (i, (x, z, who)) in _mates.indexed)
    _sits(
      _passer(who),
      x,
      z,
      0,
      t,
      seed: i * 1.7,
      reach: .6 + .05 * math.sin(t * 7 + i * 2),
      nod: .24 - .2 * _ease(.4, .9, math.sin(t * .5 + i * 2)),
    ),
];

final _lesson = [
  const On('rosewall', 0, -3.4),
  const On('noticeboard', 0, -3.16),
  const On('globe', 5.4, -2.6),
  const On('tallbooks', -6, -2.8),
  const On('schooldesk', 0, 1.1),
  const On('chair', 0, .1),
  for (final (x, z, _) in _mates) ...[
    On('schooldesk', x, z + 1),
    On('chair', x, z),
  ],
];

/// Everybody else who graduates, in gown and cap, in groups in front of the
/// school. With [cheer] they throw their caps up like the two, from [cheer]
/// seconds on.
const _graduates = [
  (-5.0, -2.5, 1.45, 0),
  (-3.4, -2.3, -1.45, 1),
  (3.6, -2.5, 1.45, 2),
  (5.2, -2.3, -1.45, 5),
  (-6.6, .1, .9, 7),
  (6.8, -.3, -.9, 4),
];

List<Actor> _others(double t, {double? cheer}) => [
  for (final (i, (x, z, face, who)) in _graduates.indexed)
    () {
      final up = cheer == null
          ? 0.0
          : _ease(0, .7, t - cheer - i * .13) * (1 - _ease(12, 14, t));
      final says = _ease(.2, .8, math.sin(t * .6 + i * _pi));
      return _stands(
        _gowned(_passer(who)),
        x,
        z,
        turnToward(face, face.sign * .35, up),
        t,
        seed: i * 1.9,
        arms: .95 * up,
        reach: .5 * says * (1 - up),
        left: 0,
        nod: -.25 * up,
        mouth: math.max(.6 * up, .4 * math.sin(t * 6 + i).abs() * says),
        jump: .3 * math.sin(t * 4 + i).abs() * up,
      );
    }(),
];

List<Body> _othersCaps(double t, {double? cheer}) => [
  for (final (i, (x, z, face, _)) in _graduates.indexed)
    () {
      final s = cheer == null ? -1.0 : t - cheer - .3 - i * .13;
      final fly = s < 0 ? 0.0 : math.max(0.0, (5.4 + i % 3) * s - 1.05 * s * s);
      if (fly == 0 && s > 0) return Body(const []);
      return _capOn(
        x,
        z,
        turnToward(face, face.sign * .35, _ease(-.3, .4, s)) +
            (fly > 0 ? s * 2 : 0),
        lift: fly,
      );
    }(),
];

/// The hall on the day of the ceremony: seats on both sides of the carpet, and
/// who sits in them. The first on the left is kept for one of the two.
final _hallSeats = [
  for (final z in [3.6, 5.3])
    for (final s in [-1.0, 1.0])
      for (final x in [2.2, 4.1, 6.0]) (s * x, z),
];

final _capsSeats = [
  ..._hallOfCaps,
  for (final (x, z) in _hallSeats) On('chair', x, z, r: _pi),
];

/// Everybody in the hall. [clap] is when they do.
List<Actor> _audience(double t, double clap, {bool first = false}) => [
  for (final (i, (x, z)) in _hallSeats.indexed)
    if (i > 0 || first)
      () {
        final c = _passer(i + 1), up = _ease(0, .5, t - clap - i * .05);
        return _sits(
          i < 6 ? _gowned(c) : c,
          x,
          z,
          _pi,
          t,
          seed: i * 1.3,
          tuck: .5 * (1 - up),
          reach: .35 + .5 * up,
          turn: -.12 * x.sign * (1 - up),
        ).copyWith(wrap: .4 + up * (.2 + .3 * math.sin(t * 9 + i).abs()));
      }(),
];

List<Body> _audienceCaps({bool first = false}) => [
  for (final (i, (x, z)) in _hallSeats.take(6).indexed)
    if (i > 0 || first) _capOn(x, z - .1, _pi, y: -.04),
];

/// Who hands the papers over.
final AvatarConfig _dean = _gowned(
  const AvatarConfig(skin: 2, hair: 3, hairColor: 5, body: 2),
);

/// The others who eat at Hiromitsu, and who brings them what they ordered.
List<Actor> _guests(double t) => [
  for (final (i, (x, z, face, who)) in const [
    (-6.6, -1.2, 0.0, 1),
    (-6.6, 1.6, _pi, 4),
    (6.6, -1.0, 0.0, 8),
  ].indexed)
    _stands(
      _passer(who),
      x,
      z,
      face,
      t,
      y: .16,
      sit: 1,
      seed: i * 2.1,
      reach: .55 + .2 * _ease(.3, .9, math.sin(t * .9 + i * 2)),
      left: .5,
      wrap: .4,
      nod: .1,
      turn: .2 * math.sin(t * .4 + i),
    ),
  _stands(
    sushiHelper,
    3.7,
    -2.0,
    -.55,
    t,
    seed: 4,
    reach: .72,
    wrap: .5,
    turn: -.2 * _ease(0, .6, math.sin(t * .35)),
  ),
];

/// Whoever queues up in front of ([x], [z]), one after the other to the left.
List<Actor> _queue(double x, double z, double t, int n, {double hug = 0}) => [
  for (var i = 0; i < n; i++)
    () {
      final peek = _ease(.3, .9, math.sin(t * .5 + i * 1.7));
      final child = i % 4 == 2;
      return _stands(
        child ? _kid(i) : _passer(i),
        x - i * 1.5,
        z + .12 * math.sin(i * 2.0),
        _pi / 2,
        t,
        seed: i * 1.4,
        // Looking past the one in front, or at us.
        turn: (i.isEven ? -.7 : .5) * peek,
        reach: i == 0 ? .8 * hug : 0,
        wrap: i == 0 ? .3 * hug : 0,
        arms: child ? .7 * _ease(.2, .8, math.sin(t * 1.3)) : 0,
        jump: child ? .14 * math.sin(t * 5).abs() : 0,
        mouth: .35 * peek * math.sin(t * 6 + i).abs(),
      ).copyWith(size: child ? _childSize : 1);
    }(),
];

/// Two who put their heads together about somebody else.
List<Actor> _whisperers(
  double x,
  double z,
  double t, {
  int who = 0,
  double look = 0,
  double away = 0,
}) => [
  for (final (i, s) in [-1.0, 1.0].indexed)
    _stands(
      _passer(who + i * 3),
      x + s * .85,
      z,
      -s * _pi / 2 + s * .5,
      t,
      seed: i * 2.0 + who,
      turn: s * (.5 * look - .7 * away),
      roll: -s * .1 * (1 - look),
      reach: i == 0 ? 1.05 * (1 - look) : 0,
      right: 0,
      wrap: i == 0 ? .8 : 0,
      nod: .1 * away,
      mouth: i == 0
          ? .3 * math.sin(t * 8).abs() * (1 - look)
          : .3 * look * (1 - away),
    ),
];

// --- lights in the sky ---------------------------------------------------------------------

/// The whole display, [t] seconds in: single ones first, then more and more,
/// and at [last] a heart.
const _shells = [
  (1.6, -5.0, 9.0, 0xFF6FA8),
  (3.4, 4.6, 10.4, 0xFFD36A),
  (5.4, -1.2, 11.6, 0x7CC8FF),
  (7.2, 7.4, 8.6, 0xC79BFF),
  (8.4, -7.2, 10.8, 0xFFB26A),
  (10.0, 1.6, 9.2, 0xFF6FA8),
  (11.2, -3.8, 11.8, 0x8CF0C8),
  (12.4, 5.6, 11.6, 0xFFD36A),
  (13.8, -6.6, 8.8, 0x7CC8FF),
  (14.8, 2.8, 11.4, 0xFF8FC0),
  (16.0, 7.0, 9.8, 0x8CF0C8),
  (17.0, -2.6, 9.4, 0xFFD36A),
  (18.0, 4.8, 10.6, 0xC79BFF),
  (19.0, -6.0, 10.2, 0xFF6FA8),
  (19.8, 1.0, 11.4, 0x7CC8FF),
  (20.8, 6.4, 9.0, 0xFFB26A),
];

List<Body> _display(double t, {double z = -20, double last = 99}) => [
  for (final (born, x, y, c) in _shells)
    if (born < last - 1.6) burst(t, born, x, y, z, c),
  burst(t, last - .5, -7.4, 8.4, z, 0xFFD36A, wide: 3.2),
  burst(t, last - .5, 7.4, 8.4, z, 0xFFD36A, wide: 3.2),
  burst(t, last, 0, 10.4, z, 0xFF5C93, wide: 4.6, heart: true),
];

/// Its light on whoever watches.
double _displayLight(double t) {
  var k = 0.0;
  for (final (born, _, _, _) in _shells) {
    final s = t - born;
    if (s > 0 && s < 1.4) k = math.max(k, .16 * math.exp(-s * 3));
  }
  return k;
}

/// A giant wheel in the distance, turning, with a light on every cabin.
Body _farWheel(double x, double y, double z, double r, double t) {
  final polys = <Poly>[];
  const colors = [0xFF5C84, 0x6CCBFF, 0xFFC857, 0x5CE8C0];
  void bar(double a, double from, double to, double w, int c) {
    final s = math.sin(a), k = math.cos(a);
    addBox(
      polys,
      V3(from, -w, -w),
      V3(to, w, w),
      Color(0xFF000000 | c),
      place: (p) => V3(x + p.x * k - p.y * s, y + p.x * s + p.y * k, z + p.z),
    );
  }

  const n = 10;
  for (var i = 0; i < n; i++) {
    final a = i / n * 2 * _pi + t * .07, b = a + _pi / n;
    bar(a, 0, r, .05, 0xF4DDEB);
    // The rim, piece by piece.
    final s = math.sin(b), k = math.cos(b);
    final far = r * math.cos(_pi / n), half = r * math.sin(_pi / n);
    addBox(
      polys,
      V3(far - .07, -half, -.07),
      V3(far + .07, half, .07),
      const Color(0xFFFFE9F2),
      finish: Finish.glow,
      place: (p) => V3(x + p.x * k - p.y * s, y + p.x * s + p.y * k, z + p.z),
    );
    final cx = x + r * math.cos(a), cy = y + r * math.sin(a);
    addBox(
      polys,
      V3(cx - .5, cy - 1.1, z - .4),
      V3(cx + .5, cy - .1, z + .4),
      Color(0xFF000000 | colors[i % 4]),
    );
    addBox(
      polys,
      V3(cx - .38, cy - .72, z + .38),
      V3(cx + .38, cy - .3, z + .44),
      const Color(0xFFFFF3C4),
      finish: Finish.glow,
    );
  }
  for (final s in [-1.0, 1.0]) {
    addBox(
      polys,
      const V3(-.14, 0, -.14),
      V3(.14, y + .4, .14),
      const Color(0xFFE58AAE),
      place: (p) =>
          V3(x + p.x + s * (1 - p.y / (y + .4)) * r * .55, p.y, z - .5),
    );
  }
  return Body(polys);
}
