part of 'films.dart';

// Who and what turns up in more than one scene of the long films.

/// The man in grey: a suit, a hat, dark glasses, and never a hurry.
AvatarConfig _greyHidden(AvatarConfig a) =>
    _greyOf(a).copyWith(accessories: (1 << 25) | (1 << 2));

/// A room at night.
FilmShot _nightRoom({
  required double seconds,
  required List<FilmLine> lines,
  required Shot from,
  required Shot to,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b, String who)
  act,
  List<On> set = const [],
  double gloom = .75,
  double nerves = .3,
  double soft = .7,
  bool rain = false,
  double Function(double t)? shade,
  double Function(double t)? flash,
}) => _scene(
  seconds: seconds,
  lines: lines,
  top: 0x10142A,
  low: 0x2A2E4A,
  ground: 0x8A6B58,
  ground2: 0x80624F,
  set: [const On('nightwall', 0, -3.6), ...set],
  from: from,
  to: to,
  act: act,
  gloom: gloom,
  nerves: nerves,
  soft: soft,
  rain: rain,
  shade: shade,
  flash: flash,
);

/// A door in the back wall at [x], [open] from 0 to 1 into the room.
Body _door(double x, double open, {double z = -3.3}) =>
    _prop(On('doorleaf', x - .88, z, r: -1.75 * open));

/// Things going past while whoever we follow stays in the picture.
List<Body> _passing(
  String id,
  double t, {
  required double speed,
  required double gap,
  required double z,
  double k = 1,
  double r = 0,
  double y = 0,
  double from = 0,
}) {
  final n = (48 / gap).ceil();
  final span = n * gap;
  return [
    for (var i = 0; i < n; i++)
      _prop(
        On(
          id,
          (from + i * gap - t * speed) % span - span / 2,
          z,
          k: k,
          r: r,
          y: y,
        ),
      ),
  ];
}

/// A star in a jar at ([x], [y], [z]), as bright as [glow]; [crack] 0 to 1
/// breaks the glass and lets it out.
Body _jar(
  double x,
  double y,
  double z,
  double glow,
  double t, {
  double crack = 0,
  double k = 1,
}) {
  final polys = <Poly>[];
  void box(double w, double h, double dx, double dy, Color c, Finish f) =>
      addBox(
        polys,
        V3(x + (dx - w / 2) * k, y + dy * k, z - w / 2 * k),
        V3(x + (dx + w / 2) * k, y + (dy + h) * k, z + w / 2 * k),
        c,
        finish: f,
      );
  const glass = Color(0xFF9FC4D8), lid = Color(0xFF5A5F6B);
  box(.62, .08, 0, 0, lid, Finish.lit);
  if (crack < .5) {
    for (final s in [-1.0, 1.0]) {
      box(.05, .62, s * .28, .08, glass, Finish.lit);
    }
    box(.6, .1, 0, .7, lid, Finish.lit);
  } else {
    // Only the jagged foot of it is left.
    for (final (dx, h) in [(-.27, .3), (-.1, .16), (.12, .2), (.27, .34)]) {
      box(.06, h, dx, .08, glass, Finish.lit);
    }
  }
  final up = crack <= .5 ? 0.0 : (crack - .5) * 14;
  final c = Color.lerp(const Color(0xFF6E6A7C), const Color(0xFFFFE27A), glow)!;
  final bob = .03 * math.sin(t * 2 + x * 3);
  box(.26, .26, 0, .28 + bob + up, c, glow > .4 ? Finish.glow : Finish.lit);
  box(.1, .42, 0, .2 + bob + up, c, glow > .4 ? Finish.glow : Finish.lit);
  return Body(polys);
}

/// The black ship, long and quiet, [k] times its size. Its lamp is [lit].
Body _blackShip(
  double x,
  double y,
  double z, {
  double k = 1,
  double face = 0,
  double lit = 1,
  double jars = 1,
}) {
  final polys = <Poly>[];
  final c = math.cos(face), s = math.sin(face);
  V3 at(V3 p) => V3(
    x + (p.x * c + p.z * s) * k,
    y + p.y * k,
    z + (-p.x * s + p.z * c) * k,
  );
  void box(
    double x0,
    double x1,
    double y0,
    double y1,
    double w,
    int color, [
    bool glow = false,
  ]) => addBox(
    polys,
    V3(x0, y0, -w),
    V3(x1, y1, w),
    Color(0xFF000000 | color),
    finish: glow ? Finish.glow : Finish.lit,
    place: at,
  );
  box(-5, 4, -.7, .7, 1.1, 0x24262F);
  box(4, 5.4, -.45, .4, .7, 0x2E313C);
  box(-3.6, 1.6, .7, 1.5, .8, 0x1B1D25);
  box(-6, -5, -.5, .5, .7, 0x3A3E4B);
  box(-6.2, -6, -.35, .35, .5, 0xFF5B3A, true);
  box(-4.6, -3.2, -.3, 2.4, .12, 0x2E313C);
  // The jars show through its windows.
  for (var i = 0; i < 6; i++) {
    box(
      -3.6 + i * 1.1,
      -3.0 + i * 1.1,
      -.2,
      .25,
      1.14,
      jars > i / 6 ? 0xFFE27A : 0x2B2E3A,
      jars > i / 6,
    );
  }
  if (lit > .1) box(5.4, 5.6, -.25, .2, .35, 0xEAF2FF, true);
  return Body(polys);
}

/// The Hollow: as Bolt is, but twice as thin and with nothing in its chest.
/// [reach] lifts its arms, [stoop] bends it down, [eyes] lights them, [kind]
/// turns them from red to blue and [heart] fills the hole.
Body _hollow(
  double x,
  double z,
  double face,
  double t, {
  double reach = 0,
  double wrap = 0,
  double stoop = 0,
  double eyes = 1,
  double kind = 0,
  double heart = 0,
  double turn = 0,
  bool walk = false,
  double y = 0,
}) {
  final polys = <Poly>[];
  final cf = math.cos(face), sf = math.sin(face);
  final step = walk ? math.sin(t * 3.4) : 0.0;
  final bob = walk ? .08 * step.abs() : .015 * math.sin(t * 1.3);
  V3 put(V3 p) =>
      V3(x + p.x * cf + p.z * sf, y + p.y + bob, z - p.x * sf + p.z * cf);
  // Everything above the hips leans forward.
  V3 body(V3 p) {
    final a = stoop * .9, dy = p.y - 1.5;
    final c = math.cos(a), s = math.sin(a);
    return V3(p.x, 1.5 + dy * c - p.z * s, dy * s + p.z * c);
  }

  void box(V3 a, V3 b, int c, [Finish f = Finish.lit, V3 Function(V3)? via]) =>
      addBox(
        polys,
        a,
        b,
        Color(0xFF000000 | c),
        finish: f,
        place: (p) => put(via == null ? p : via(p)),
      );
  const steel = 0x5C626D, dark = 0x33373F, pale = 0x7B828E;
  for (final s in [-1.0, 1.0]) {
    final z0 = step * s * .34;
    box(V3(s * .2 - .16, 0, z0 - .2), V3(s * .2 + .16, .14, z0 + .34), dark);
    box(
      V3(s * .2 - .06, .14, z0 * .6 - .06),
      V3(s * .2 + .06, 1.5, z0 * .6 + .06),
      steel,
    );
  }
  // Ribs with a hole where a heart was.
  box(
    const V3(-.36, 1.5, -.2),
    const V3(.36, 1.78, .2),
    steel,
    Finish.lit,
    body,
  );
  box(
    const V3(-.4, 2.3, -.22),
    const V3(.4, 2.62, .22),
    steel,
    Finish.lit,
    body,
  );
  box(
    const V3(-.4, 1.78, -.22),
    const V3(-.2, 2.3, .22),
    pale,
    Finish.lit,
    body,
  );
  box(const V3(.2, 1.78, -.22), const V3(.4, 2.3, .22), pale, Finish.lit, body);
  box(
    const V3(-.2, 1.78, -.2),
    const V3(.2, 2.3, -.12),
    0x050608,
    Finish.flat,
    body,
  );
  if (heart > .05) {
    final h = .15 * heart;
    box(
      V3(-h, 2.04 - h, -.1),
      V3(h, 2.04 + h, .14),
      0xFF5C84,
      Finish.glow,
      body,
    );
  }
  V3 head(V3 p) {
    final c = math.cos(turn), s = math.sin(turn);
    return body(V3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c));
  }

  box(
    const V3(-.08, 2.62, -.08),
    const V3(.08, 2.8, .08),
    dark,
    Finish.lit,
    head,
  );
  box(const V3(-.3, 2.8, -.26), const V3(.3, 3.4, .26), pale, Finish.lit, head);
  box(
    const V3(-.24, 2.94, .26),
    const V3(.24, 3.28, .29),
    0x0B0C10,
    Finish.lit,
    head,
  );
  if (eyes > .1) {
    final c = Color.lerp(
      const Color(0xFFFF3B30),
      const Color(0xFF7CF3FF),
      kind,
    )!;
    _screenFace(
      polys,
      (p) => put(head(p)),
      _air.fourth,
      at: const Offset(0, 3.14),
      z: .31,
      gap: .12,
      w: .055 + .015 * kind,
      h: (.06 + .02 * kind) * eyes,
      color: c,
      talks: _air.who == 'The Hollow',
      t: t,
      mouth: .1,
    );
  }
  // Arms down to its knees.
  for (final s in [-1.0, 1.0]) {
    final a = reach * _pi / 2;
    V3 arm(V3 p) {
      final dy = p.y - 2.5, c = math.cos(a), n = math.sin(a);
      final y1 = dy * c + p.z * n, z1 = -dy * n + p.z * c;
      return body(V3(p.x - s * wrap * math.max(0, z1) * .36, 2.5 + y1, z1));
    }

    final x0 = s * .5;
    box(
      V3(x0 - .07, 1.6, -.07),
      V3(x0 + .07, 2.56, .07),
      steel,
      Finish.lit,
      arm,
    );
    box(V3(x0 - .06, .75, -.06), V3(x0 + .06, 1.6, .06), pale, Finish.lit, arm);
    for (final f in [-.09, 0.0, .09]) {
      box(
        V3(x0 + f - .03, .45, -.03),
        V3(x0 + f + .03, .75, .03),
        dark,
        Finish.lit,
        arm,
      );
    }
  }
  return Body(polys);
}

/// A lantern somebody carries, and its light on the floor.
Body _lantern(double x, double y, double z) =>
    Body([..._stand(On('lantern', x, z, y: y))]);

/// Up from nothing in one beat, for a fright: 1 is black, until [at].
double _blackUntil(double t, double at) => t < at ? 1 : 0;
