part of 'films.dart';

// What the two do with each other: hugs that are felt, hands that find each
// other.

/// A hug that is held to the end of the shot. They come with open arms, close
/// them, squeeze, rock and pat; now and then they let go just enough to look at
/// each other. With [spin] the first one lifts the other and turns once round.
(List<Actor>, List<Particle>) _hug(
  double t,
  AvatarConfig a,
  AvatarConfig b,
  Offset pa,
  Offset pb, {
  bool spin = false,
}) {
  final mid = (pa + pb) / 2, way = headingOf(pa, pb);
  final far = (pb - pa).distance / 2;
  final close = _ease(.95, 1.75, t);
  final h = math.max(0.0, t - 1.75);

  // Every now and then, foreheads together.
  final c = h % 11;
  final see = _ease(4.6, 5.8, c) * (1 - _ease(8.6, 9.8, c));
  final tight = close * (1 - see);
  final squeeze = _hump(.3, 1.5, c) + .8 * _hump(2.4, 3.4, c);

  final round = spin ? _ease(.5, 3.7, h) : 0.0;
  final up = spin ? _ease(.35, .95, h) * (1 - _ease(3.3, 4.0, h)) : 0.0;
  // Turning a little all the time, so each face is seen.
  final turn =
      way +
      2 * _pi * round +
      .42 * close * math.sin(h * .3) +
      .1 * _ease(0, 1, h) * math.sin(h * .9);
  final rock = math.sin(h * 1.5) * .045 * tight * (1 - up);

  // The feet slow down as they arrive.
  final gone = Curves.easeInOutSine.transform((t / 1.45).clamp(0.0, 1.0));
  final gap = .39 + .06 * see - .008 * squeeze * tight;
  final apart = far + (gap - far) * gone;
  final step = far < .4
      ? 0.0
      : strideAt((far - gap) * gone) * 4 * gone * (1 - gone);

  final open = _hump(.35, 1.55, t);
  Actor one(AvatarConfig k, double side, double seed) {
    final first = side < 0;
    final face = first ? turn : turn + _pi;
    final dir = Offset(math.sin(turn), math.cos(turn)) * (side * apart);
    // One hand strokes the back, then the other one's does.
    final pat = tight * _ease(.75, 1, math.sin(h * .8 + (first ? 0 : _pi)));
    final beat = pat * math.sin(h * 7);
    // One holds the other round the waist, who has both arms round a neck.
    final reach = first ? .5 : 1.42;
    return Actor(
      config: k,
      pos: V3(mid.dx + dir.dx, 0, mid.dy + dir.dy),
      facing: face,
      swing: step,
      arms: (first ? .08 : .2) * open * (1 - close),
      // The arms are where they belong before the two are close.
      reach: reach * _ease(.35, 1.0, t) - .06 * see * close,
      wrap: first ? 0 : (.1 + .05 * squeeze) * close,
      leftArm: 1 - .05 * pat + .05 * (first ? beat : 0),
      rightArm: 1 - .05 * pat + .05 * (first ? 0 : beat),
      tilt: first ? rock : -rock,
      lean: .006 * squeeze * tight + .03 * see,
      roll: .2 * tight + .03 * math.sin(h * .5 + seed) * see,
      nod: .04 * tight + .13 * see,
      // On tiptoe, or off the ground altogether.
      jump: first ? 0 : .05 * squeeze * tight + .5 * up,
      foot: first ? 0 : math.max(.9 * up, .7 * _hump(1.6, 4.2, h)),
      bend: first ? -.05 * up : 0,
      blink: math.max(
        tight,
        // Eyes closed again just before they hold each other close.
        math.max(
          see * _hump(6.9, 8.3, c),
          _ease(.97, 1, math.sin(t * 1.7 + seed)),
        ),
      ),
      busy: 1,
    );
  }

  return (
    [one(a, -1, 0), one(b, 1, 2)],
    [
      for (var i = 0; i < 5; i++)
        if (h > i * .5)
          Particle(
            'heart',
            V3(
              mid.dx + math.sin(i * 2.4 + 1) * .8,
              2.5 + (i % 2) * .3,
              mid.dy + math.cos(i * 1.9) * .35,
            ),
            (h * .28 + i / 5) % 1.0,
          ),
    ],
  );
}

/// Up and down again between [a] and [b], softly.
double _hump(double a, double b, double t) {
  if (t <= a || t >= b) return 0;
  final s = math.sin((t - a) / (b - a) * _pi);
  return s * s;
}

/// What the hands of the two leads do when they stand close: hold each other's
/// when both feel tender, and comfort when one is hurt.
typedef _Touch = ({double hold, double comfort, double reach});

const _noTouch = (hold: 0.0, comfort: 0.0, reach: 0.0);

/// How [me] touches [you]: 0 when they are too far apart, look elsewhere, or
/// something stands between them.
_Touch _touchOf(
  Actor me,
  _Way mine,
  Actor you,
  _Way yours,
  Moment m,
  List<_Room> set,
) {
  final d = you.pos - me.pos;
  final far = math.sqrt(d.x * d.x + d.z * d.z);
  if (far < .9 || far > 2.3 || d.y.abs() > .3) return _noTouch;
  double at(Actor p, V3 to) => _ease(
    .72,
    .93,
    (math.sin(p.facing) * to.x + math.cos(p.facing) * to.z) / far,
  );
  final near =
      at(me, d) *
      at(you, d * -1) *
      _ease(.9, 1.1, far) *
      (1 - _ease(2.0, 2.3, far));
  if (near <= 0) return _noTouch;
  final x = me.pos.x + d.x / 2, z = me.pos.z + d.z / 2, y = me.pos.y;
  final between = _Room(x - .14, x + .14, y + .95, y + 2, z - .14, z + .14);
  if (set.any(between.meets)) return _noTouch;
  for (final b in m.bodies) {
    if (b.polys.isNotEmpty && between.meets(_Room.of(b.polys))) return _noTouch;
  }
  for (final p in m.actors) {
    if (identical(p, me) || identical(p, you)) continue;
    final dx = p.pos.x - x, dz = p.pos.z - z;
    if (dx * dx + dz * dz < .5) return _noTouch;
  }
  final hurt = yours.hurt * (1 - mine.hurt);
  return (
    hold: near * math.max(mine.tender * yours.tender, mine.hurt * yours.hurt),
    comfort: near * hurt * math.max(.0, 1 - mine.cold),
    // As far as the arms must go to meet half way.
    reach: (math.asin(((far - .3) / 2 / .98).clamp(0.0, 1.0)) / 1.5).clamp(
      .3,
      1.0,
    ),
  );
}
