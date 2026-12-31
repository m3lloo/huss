part of 'films.dart';

// What everybody feels, line by line.
//
// One text for every shot, with one word for every line in it (or just one
// word when nobody speaks): the mood from `Mood.named` the line brings. A word
// is `a/b/c/d`: the two leads, then Mr Grey or Bolt and all who pass by, then
// the little star or the Hollow. One alone is for both leads, and nothing
// between two strokes leaves a face as it was.

const _faces = <String, List<String>>{
  'star': [
    'glad happy love',
    'glad worry worry/sad',
    '//sad //sad //sad //cry',
    'worry/sad sad/worry worry/scared sad brave/hope',
    'shock/scared think/worry worry/scared worry/doubt scared/worry '
        'shock/scared',
    'worry/doubt think worry shock/angry scared',
    'doubt/worry/sly worry/worry/doubt worry/worry/doubt shock/worry/sad '
        'worry/doubt/sad scared/scared/sad',
    'brave/worry brave/doubt sly/blank sly/shock hope/love brave/happy',
    'worry/worry brave/worry think/worry brave/hope shock/shock/scream '
        'scream/scream/scream',
    'scared/scared/strain strain/scream/strain brave/scream/strain '
        'strain/scream/scream strain/scream/shock happy/laugh brave/happy',
    'brave/worry love/shy strain/scared laugh',
    'calm/dream happy/glad glad/love love/shy love/happy',
    'worry scared/shock worry/scared doubt/worry think/worry scared',
    'worry/scared scream strain/scream strain/scream shock/scream',
    'worry sad/worry worry/sad cry/sad sad/cry moved/cry',
    'hope/hope//scared hope/soft//scared glad/love//hope worry/worry//sad '
        'think/worry//sad doubt/sad//sad',
    'shock/scared/sad/scared worry/worry/sad/worry worry/worry/worry/worry '
        'doubt/angry/cry/sad brave/angry/sad/scared worry/angry/sad/sad',
    'calm/angry/hope/worry sly/shock/hope/shock brave/doubt/worry/worry '
        'calm/worry/sad/hope sly/think sly/sly//hope',
    'shock/shock/sad doubt/angry/sad angry/worry/sad doubt/worry/sad '
        'worry/angry/sad worry/doubt/cry',
    'doubt/doubt/hope calm/sly/worry worry/sly/scared worry/brave/shock '
        'shock/shock/scream scream/scream/cry',
    'scared/scared/cry worry/worry/cry think/shock/cry doubt/worry/sad '
        'worry/scared/sad',
    'shock/shock/sad shock/shock/sad shock/moved/soft sad/sad/sad '
        'cry/cry/cry moved/cry/moved',
    'brave/hope//worry worry/worry//hope think/think//think '
        'strain/hope//hope strain/strain//glad shock/shock//hope '
        'laugh/laugh//laugh',
    'sad/worry/soft worry/hope/soft sad/shock/sad worry/sad/soft '
        'sad/cry/moved cry/cry/soft',
    'tired worry/tired sad/soft soft/tired love/moved',
    'pain/asleep asleep cry/asleep shock/sly moved/soft laugh/happy',
    'dream dream/glad glad/dream think/sad soft/moved love',
    'calm soft/glad soft/sly worry/shock',
    'happy',
  ],
  'sea': [
    'calm sad doubt//think sad//shy',
    'dream calm hope',
    'calm doubt glad shock',
    'hope hope moved soft happy',
    'soft think happy',
    '/calm /dream /moved /think /happy',
    '/calm /sad /sad /cry /soft',
    'laugh/happy shy/laugh glad/soft doubt/worry think/soft',
    'hope/worry hope/sad think/scared worry/sad worry/sad',
    '/calm /shock /sad /cry /cry',
    'hope shock worry sad cry',
    'angry sad doubt shock',
    'sad cry cry',
    '/hope /sad /cry /cry',
    '/strain /scream /scared /worry',
    'think shock scared shock worry',
    'brave brave doubt scared',
    'scream scared scream strain strain',
    'shock scream sad think shock',
    '/shock /moved /strain /worry /strain',
    'happy moved moved strain shock',
    '/scream /shock /strain /cry /cry',
    'asleep/cry asleep/cry asleep/cry asleep/cry soft/moved',
    'worry/soft doubt/sad worry shock/worry worry/moved moved/bliss',
    'doubt/sad shock/soft worry/moved sad/cry shock/cry cry',
    '/sad /sad /soft /moved /moved',
    'sad/moved soft love/moved shy/moved love',
    'soft shy/laugh glad/happy love',
    'glad love/soft love',
    'happy',
  ],
  'house': [
    'calm happy happy',
    'happy/love think/love think/love think/doubt',
    'think think/worry doubt worry',
    'think worry/think doubt/worry calm/think',
    'worry/think worry think think',
    'think calm/worry doubt/shock laugh/worry',
    'calm tired happy/soft',
    'worry/scared calm/soft soft love',
    'asleep shock/asleep think/asleep',
    'worry/asleep worry/asleep scared/asleep tired/asleep',
    'doubt/doubt worry/shock doubt/worry worry/angry',
    'think worry doubt/worry worry/scared',
    'worry/asleep shock/asleep scared/asleep',
    'worry doubt/worry doubt/scared scared',
    'shock/shock worry/shock worry/cry shock/scared',
    'worry scared/worry doubt/scared shock/scared',
    'worry shock shock/scream',
    'think worry/worry think/scared think/worry',
    'think worry/worry doubt/scared worry/scared',
    'brave doubt/worry brave/worry brave/scared',
    'hope hope brave/hope brave/brave',
    'shock shock/scared worry/scared scared',
    'scared scared doubt/worry think/scared',
    'think worry think/shock shock/sad',
    'worry shock sad/scared sad/cry',
    'think/shock shock/sad sad/cry sad/cry',
    'doubt/think sad/sad hope/moved',
    'worry think think shock',
    'think shock scared scared',
    'worry scared/blank brave/blank scared/blank',
    'worry scared shock',
    'calm shock',
    'happy',
  ],
  'distance': _distanceFaces,
  'left': _leftFaces,
  'show': _showFaces,
  'light': _lightFaces,
  'passenger': _passengerFaces,
  'letters': _lettersFaces,
  'table': _tableFaces,
  'percent': _percentFaces,
  'treasure': _treasureFaces,
  'bolt': [
    'glad think/worry shock/worry worry/scared',
    'worry think/dream shock/worry doubt/scared calm/worry',
    'happy glad/hope glad/shock glad/dream',
    'shock/shock/calm happy/happy/think glad/love/glad love/happy/brave '
        'glad/think/brave doubt/worry/think',
    'glad/glad/glad glad/happy/happy doubt/laugh/blank think/worry/worry '
        'worry/shy/worry',
    'calm/sad worry/sad sad/cry soft/cry/think soft/soft/think '
        'glad/moved/happy',
    '//happy //doubt //worry //happy',
    'calm/scared worry scared/worry worry/scream',
    'scared worry/scared scared/worry shock/scared',
    'doubt/doubt/sad worry/worry/think worry/doubt/think glad/worry/calm '
        'worry/shock/worry shock/scared/sad',
    'shock/shock/happy worry/worry/worry scared/angry/worry '
        'doubt/scared/brave shock/scream/scared',
    'doubt/worry think/worry worry/sad worry/shock scared',
    'worry/angry/shock doubt/angry/sad sad/doubt/sad sad/worry/sad '
        'worry/worry/brave',
    '//sad //glad //think //love //happy',
    'shock/scared worry/happy doubt/shock think/worry scared shock/scared',
    'worry/shock shock/shock//blank scream/scared//angry '
        'scared/scream//angry scared/shock//sad scream/scream//sad',
    'strain/scream//sad strain/scream//sad strain/scared//sad '
        'shock/shock//sad strain/worry//sad strain/brave//sad',
    'scared/scared//think scared/scared//think pain/pain//think '
        'scared/scared//doubt doubt/doubt//doubt shock/shock//shock',
    'scream/scream/brave/angry worry/worry/worry/angry sad/cry/brave/angry '
        'hope/hope/brave/angry moved/sad/soft/sad sad/cry/soft/sad',
    'worry/worry/sad scared/worry/calm worry/scared/worry think/sad/sad '
        'shock/sad/brave brave/brave/moved',
    'shock/shock/calm scared/scared/worry scared/shock/worry '
        'worry/worry/worry shock/scared/worry',
    'scared/scared/scared/angry angry/scared/scared/angry '
        'doubt/worry/shock/sad shock/shock/shock/soft '
        'worry/scared/worry/soft shock/cry/worry/soft',
    'worry/angry/worry/sad shock/shock/shock/sad sad/cry/sad/soft '
        'sad/cry/sad/soft moved/moved/moved/hope cry/cry/sad/soft',
    'shock/shock/love/shock moved/moved/love/hope shock/shock/bliss/shock '
        'scared/cry/soft/moved moved/moved/love/moved',
    'glad/moved/happy/shock soft/soft/happy/moved moved/love/love/moved '
        'love/moved/love/love happy/happy/laugh/laugh',
    'happy/happy/happy/happy laugh/happy/happy/love laugh/laugh/happy/happy '
        'happy/happy/laugh/laugh',
    'soft/worry/glad love/moved/soft glad/glad/think soft/soft/think '
        'love/soft/glad laugh/laugh/happy',
    'happy/happy/happy/happy',
  ],
  'moon': [
    'calm calm calm',
    'love shy think dream love love',
    'calm calm calm calm',
    'glad calm think/calm calm dream/calm',
    'calm calm glad dream',
    'calm brave think dream',
    '/glad/glad /happy/happy /glad/happy /dream/happy',
    'calm/glad dream/glad dream/glad love/happy',
    '/worry/think /shy/glad /brave/glad /glad/happy',
    'worry worry hope scared worry',
    'pain shock worry shy',
    'blank worry think worry',
    'shock happy love love',
    '/glad/glad /glad/happy /happy/happy /love/happy',
    'dream dream happy dream',
    'dream/glad hope/glad think/calm love/glad',
    'shy love/shy love/happy dream/shy',
    'love shock shy bliss',
    'love/shy dream/glad happy love',
    'worry love hope worry',
    'think worry love moved',
    'glad happy laugh/happy soft',
    'happy love dream hope',
    '/glad /shy /happy /love',
    'glad happy hope/glad love',
    'glad happy calm love',
    'shy doubt love love',
    'brave worry worry scared',
    'shock/glad worry/glad shy/doubt love/shock',
    'shy/shock worry/shock love shy',
    'shy/moved soft/love love/moved love/shy',
    'shy happy/love happy love',
    'think/glad dream/glad happy laugh',
    'laugh laugh laugh laugh love/laugh',
    'happy love/glad glad/shy love/happy love/shy',
    'glad/happy dream/happy love/glad shy/laugh',
    'love/doubt love/shy love/laugh love happy/shy',
    'dream/glad glad love love/happy',
    'happy/glad/happy glad/happy/glad love/happy/laugh love/bliss/happy',
    'dream/happy/happy sly/laugh/happy love/shy/glad love/bliss/happy',
    'love/glad love/laugh soft/shy love',
    'happy soft glad love',
    'happy sad/soft hope/soft love bliss',
    'happy//happy glad/happy/glad happy//happy shock/laugh/hope '
        'love/shy/hope',
    'shock/shock/shock happy/happy/happy laugh/laugh/laugh '
        'love/love/happy',
    'soft/happy/happy love/dream/happy love/shy/laugh love/bliss/happy',
    'think/glad dream/glad soft/glad love',
    'think/happy glad/happy laugh love/happy love/laugh',
    'glad//happy laugh//happy soft//happy moved//happy',
    'happy/brave/glad love/glad/glad laugh/happy/happy love/moved/happy',
    'brave/glad/glad glad/happy/glad dream/love/happy love/love/happy',
    'laugh//happy laugh//happy happy//happy bliss//happy',
    'happy glad/happy shy/glad love/sly happy',
    'calm calm calm calm',
    'soft dream sad moved',
    'laugh love/laugh glad love',
    'soft glad soft sad',
    'sad/soft sly/happy happy soft love',
    'worry/glad worry scared/worry love/worry',
    'love/shock love/moved moved shy/moved worry/moved',
    'worry/shy scared/shy worry/shy hope/moved',
    'shock/love moved/love love bliss',
    'bliss bliss bliss bliss',
    'love love happy love',
    'dream happy moved love',
    'happy happy laugh laugh happy',
    '/brave/glad /glad/happy /happy/happy /love/laugh',
    'glad shy think love',
    'happy love/glad love happy love',
    'glad think/laugh glad love',
    '/tired /tired /sad /sad',
    '/tired /sad /soft /sad',
    'tired pain sad tired sad',
    'tired soft tired/soft soft/tired tired/soft',
    'soft/sad soft/cry soft/bliss bliss',
    'soft/tired soft/tired soft/worry love/moved',
    'sad/tired worry/tired soft love/bliss',
    'soft/tired tired tired/asleep soft/asleep love/asleep',
    'soft soft/tired tired/soft love',
    'glad glad/happy soft happy',
    'sad/glad sad/soft dream/glad sly/laugh',
    'soft/worry love/shy tired/worry soft/moved love',
    'sad/soft sad soft/love worry/love',
    'sad sad dream doubt',
    'sad sad sad cry',
    'worry tired worry think',
    'think sad worry hope',
    'dream/glad love/shy love/shy moved/love',
    'love/laugh glad/happy soft dream',
    'shock moved brave love love',
    'love soft happy love',
    'love shy hope love',
    'love/moved love soft love/moved',
    'worry worry brave brave',
    'brave worry hope',
    'hope calm dream hope',
    'worry sad worry worry',
    'think worry hope hope',
    'hope/glad hope/glad shock/glad',
    'love/glad love/dream love/glad love/happy',
    'moved shock dream shy',
    'love/glad love/glad love/happy love',
    'worry/glad worry/glad scared/dream love/shock moved/love',
    'love/happy love/glad shy/doubt love/shy worry',
    'brave/glad worry/glad hope/doubt worry/hope moved/worry',
    'brave/worry hope moved/worry moved/hope',
    'calm',
    'calm calm calm calm',
    'happy',
    'shy',
    'happy',
    'love/happy',
    'bliss',
    'love/bliss',
    'love',
  ],
};

/// Which film, shot, line and person a mood is for, looked up once.
final _script = <FilmShot, List<List<Mood?>>>{
  for (final f in films)
    for (final (i, s) in f.shots.indexed)
      s: [
        for (final word in _faces[f.id]![i].split(' '))
          () {
            final names = word.split('/');
            Mood? of(int n) => n < names.length && names[n].isNotEmpty
                ? Mood.named[names[n]]!
                : null;
            return [of(0), names.length == 1 ? of(0) : of(1), of(2), of(3)];
          }(),
      ],
};

/// The moods of the characters that are not people, and who is speaking. Read
/// while a shot puts its actors together.
({Mood third, Mood fourth, String who}) _air = (
  third: Mood.calm,
  fourth: Mood.calm,
  who: '',
);

/// Two eyes and a mouth on a flat screen that looks toward +z at depth [z], for
/// those who have no face of skin. [at] is the middle between the eyes, [gap]
/// how far each is from it and [w] by [h] half the size of one.
void _screenFace(
  List<Poly> out,
  V3 Function(V3) put,
  Mood m, {
  required Offset at,
  required double z,
  required double gap,
  required double w,
  required double h,
  required Color color,
  Finish finish = Finish.glow,
  bool shut = false,
  bool talks = false,
  double t = 0,

  /// How far under the eyes the mouth is, or null for none.
  double? mouth,
}) {
  final inside = put(V3(at.dx, at.dy, z - 1));
  void shape(List<Offset> pts, [Color? c]) {
    final q = Poly.from(
      [for (final o in pts) put(V3(o.dx, o.dy, z))],
      inside,
      c ?? color,
      finish,
    );
    if (q != null) out.add(q);
  }

  void bar(Offset a, Offset b, double thick) {
    final d = b - a, n = Offset(-d.dy, d.dx) / d.distance * (thick / 2);
    shape([a + n, b + n, b - n, a - n]);
  }

  final glad = m.arc > .5 || m.low > .35 && m.smile > .9;
  final loves = m.blush > .85 && m.smile > .85;
  for (final s in [-1.0, 1.0]) {
    final c = at + Offset(s * gap, m.up * h * .25);
    final big = 1 + .28 * m.wide;
    if (loves && !shut) {
      const pink = Color(0xFFFF5C84);
      final k = w * 1.25;
      for (final d in [-1.0, 1.0]) {
        shape([
          c + Offset(d * k, k * .35),
          c + Offset(d * k * .85, k * .85),
          c + Offset(d * k * .2, k * .85),
          c + Offset(0, k * .5),
          c + Offset(0, -k),
        ], pink);
      }
    } else if (shut || m.open < .15 && m.arc <= 0) {
      bar(c - Offset(w, 0), c + Offset(w, 0), h * .3);
    } else if (glad) {
      bar(c + Offset(-w * 1.15, -h * .45), c + Offset(0, h * .5), h * .42);
      bar(c + Offset(0, h * .5), c + Offset(w * 1.15, -h * .45), h * .42);
    } else {
      final tall = h * big * math.min(1.15, m.open);
      final top = tall * (1 - .9 * m.heavy);
      final inner = top - tall * .95 * math.max(0, m.slant);
      final outer = top - tall * .95 * math.max(0, -m.slant);
      final low = -tall * (1 - .7 * m.low);
      shape([
        c + Offset(-s * w * big, math.max(inner, low + .01)),
        c + Offset(s * w * big, math.max(outer, low + .01)),
        c + Offset(s * w * big, low),
        c + Offset(-s * w * big, low),
      ]);
    }
  }
  if (mouth == null) return;
  final o = at - Offset(0, mouth);
  final half = w * 1.5 * m.broad;
  if (talks) {
    final high = h * (.25 + .5 * math.sin(t * 11).abs());
    shape([
      o + Offset(-half * .8, high / 2),
      o + Offset(half * .8, high / 2),
      o + Offset(half * .6, -high / 2),
      o + Offset(-half * .6, -high / 2),
    ]);
  } else {
    final up = Offset(0, h * .5 * m.smile);
    bar(o + Offset(-half, 0) + up, o + Offset(-half * .4, 0), h * .24);
    bar(o + Offset(-half * .45, 0), o + Offset(half * .45, 0), h * .24);
    bar(o + Offset(half * .4, 0), o + Offset(half, 0) + up, h * .24);
  }
}

/// How a body goes along with a face, when it has nothing else to do.
class _Way {
  const _Way({
    this.reach = 0,
    this.left = 1,
    this.right = 1,
    this.wrap = 0,
    this.tuck = 0,
    this.arms = 0,
    this.nod = 0,
    this.roll = 0,
    this.bend = 0,
    this.lean = 0,
    this.shake = 0,
    this.bounce = 0,
    this.tender = 0,
    this.hurt = 0,
    this.cold = 0,
  });

  /// Arms forward, how much each joins in, how far they close and fold, and
  /// out at the sides.
  final double reach, left, right, wrap, tuck, arms;
  final double nod, roll, bend, lean;

  /// Trembling, and hopping up and down.
  final double shake, bounce;

  /// Wanting to be near, needing somebody, and wanting neither (0 to 1).
  final double tender, hurt, cold;

  static _Way mix(_Way a, _Way b, double k) {
    if (k <= 0 || identical(a, b)) return a;
    if (k >= 1) return b;
    double m(double x, double y) => x + (y - x) * k;
    return _Way(
      reach: m(a.reach, b.reach),
      left: m(a.left, b.left),
      right: m(a.right, b.right),
      wrap: m(a.wrap, b.wrap),
      tuck: m(a.tuck, b.tuck),
      arms: m(a.arms, b.arms),
      nod: m(a.nod, b.nod),
      roll: m(a.roll, b.roll),
      bend: m(a.bend, b.bend),
      lean: m(a.lean, b.lean),
      shake: m(a.shake, b.shake),
      bounce: m(a.bounce, b.bounce),
      tender: m(a.tender, b.tender),
      hurt: m(a.hurt, b.hurt),
      cold: m(a.cold, b.cold),
    );
  }
}

const _still = _Way();
const _ways = <Mood, _Way>{
  Mood.happy: _Way(arms: .16, bounce: .35, nod: -.05),
  Mood.laugh: _Way(reach: .5, wrap: 1.1, bend: .1, bounce: 1, nod: -.04),
  // A hand on the heart.
  Mood.bliss: _Way(roll: .06, tender: 1),
  Mood.love: _Way(reach: .72, left: 0, wrap: 1.25, roll: .07, tender: 1),
  Mood.moved: _Way(reach: .74, wrap: 1.2, nod: .05, tender: 1),
  Mood.shy: _Way(reach: .4, wrap: 1.05, nod: .12, roll: .12, tender: .4),
  Mood.dream: _Way(nod: -.1, roll: .09),
  Mood.hope: _Way(reach: .7, wrap: 1.15, nod: -.05, tender: 1),
  Mood.sad: _Way(nod: .16, bend: .07, hurt: 1),
  // Wiping the eyes.
  Mood.cry: _Way(
    reach: 1.34,
    left: 0,
    wrap: 1.0,
    nod: .17,
    bend: .07,
    shake: .35,
    hurt: 1,
  ),
  Mood.worry: _Way(reach: .55, wrap: 1.15, nod: .03),
  Mood.scared: _Way(reach: .95, wrap: 1.1, bend: -.03, shake: 1, hurt: 1),
  Mood.shock: _Way(arms: .22, lean: -.05, nod: -.06, cold: 1),
  Mood.scream: _Way(arms: .45, lean: -.03, shake: 1, cold: 1),
  Mood.angry: _Way(reach: .85, left: 0, nod: .06, lean: .05, cold: 1),
  Mood.brave: _Way(arms: .1, nod: -.06, lean: .02),
  // A hand at the chin.
  Mood.think: _Way(reach: 1.22, left: 0, wrap: .95, nod: .04, roll: .08),
  Mood.doubt: _Way(tuck: 1, roll: -.07, cold: 1),
  Mood.sly: _Way(tuck: .9, roll: .1, nod: .04, cold: 1),
  Mood.tired: _Way(nod: .17, bend: .11),
  Mood.soft: _Way(roll: .08, nod: .04, tender: 1),
  Mood.pain: _Way(reach: .9, wrap: 1.1, nod: .14, bend: .1, shake: .5, hurt: 1),
};

/// Puts the feelings on the people in a shot.
/// Two people side by side keep the arms between them to themselves, a hand on
/// the lap, and are never closer than shoulder to shoulder: nobody's arm goes
/// through anybody, and every arm stays on its shoulder. [felt] is everybody
/// with their feelings on, and [planned] as the scene has them: who holds, waves
/// or carries something in it means it.
List<Actor> _elbows(List<Actor> planned, List<Actor> felt) {
  if (planned.length < 2) return felt;
  double out(Actor p) => math.sin((p.arms * 2.6).clamp(0.0, _pi / 2)) * .9;
  bool free(Actor p, double arm, V3? hand) =>
      p.arms * arm < .04 &&
      p.reach * arm < .55 &&
      (hand == null || p.grip < .5);
  return [
    for (final (i, p) in planned.indexed)
      () {
        final f = felt[i];
        if (p.stage != null) return f;
        final l = free(p, p.leftArm, p.handLeft),
            r = free(p, p.rightArm, p.handRight);
        if (!l && !r) return f;
        var left = 0.0, right = 0.0, move = const V3(0, 0, 0);
        final s = math.sin(p.facing), c = math.cos(p.facing);
        for (final (k, o) in planned.indexed) {
          if (k == i || (o.pos.y - p.pos.y).abs() > 1.4) continue;
          final dx = o.pos.x - p.pos.x, dz = o.pos.z - p.pos.z;
          if (dx.abs() > 3.2 || dz.abs() > 3.2) continue;
          final side = dx * c - dz * s, ahead = dx * s + dz * c;
          final by =
              (1 - _ease(.9, 1.4, ahead.abs())) * _ease(.2, .5, side.abs());
          if (by == 0) continue;
          // Arms that go up on both sides take more room.
          final near =
              by *
              Actor.fold(
                p.config,
                side.abs(),
                size: p.size,
                raised: (out(f) + out(felt[k])) / 2,
              );
          if (side < 0) {
            left = math.max(left, near);
          } else {
            right = math.max(right, near);
          }
          // Both looking along the same line, nobody in anybody's arms.
          final along = math.cos(o.facing - p.facing).abs();
          final theirs = side * math.cos(o.facing - p.facing) < 0
              ? free(o, o.rightArm, o.handRight)
              : free(o, o.leftArm, o.handLeft);
          final room = Actor.beside * (p.size + o.size) / 2 - side.abs();
          if (room <= 0 || !theirs || !(side < 0 ? l : r)) continue;
          final step =
              room / 2 * by * _ease(.6, .9, along) * (side < 0 ? 1 : -1);
          move += V3(c * step, 0, -s * step);
        }
        if (!l || left <= f.tuckLeft) left = f.tuckLeft;
        if (!r || right <= f.tuckRight) right = f.tuckRight;
        return left == f.tuckLeft && right == f.tuckRight && move.length < .001
            ? f
            : f.copyWith(pos: f.pos + move, tuckLeft: left, tuckRight: right);
      }(),
  ];
}

/// What a scene shows at [t], for the tests: with the feelings and all.
@visibleForTesting
Moment shownIn(Film f, FilmShot s, double t, AvatarConfig a, AvatarConfig b) =>
    _Acting(f, s, t).play(a, b);

class _Acting {
  _Acting(this.film, this.shot, this.t);
  final Film film;
  final FilmShot shot;
  final double t;

  late final List<List<Mood?>> _lines = _script[shot] ?? const [];

  /// What [lane] (see [_faces]) feels now: the last mood given, coming in over
  /// a moment. Who only listens takes it in a little later.
  (Mood, _Way) _feels(int lane) {
    Mood? last, now;
    var since = 0.0;
    for (final (i, words) in _lines.indexed) {
      final m = words[lane];
      if (m == null) continue;
      final line = i < shot.lines.length ? shot.lines[i] : null;
      final mine =
          line == null ||
          line.who.isEmpty ||
          line.who == 'ab'[lane.clamp(0, 1)];
      final at = i == 0 ? -9.0 : line!.at - .1 + (mine ? 0 : .4);
      if (now != null && t < at) break;
      if (identical(m, now)) continue;
      (last, now, since) = (now, m, at);
    }
    if (now == null) return (Mood.calm, _still);
    final k = _ease(0, .45, t - since);
    return (
      Mood.mix(last ?? now, now, k),
      _Way.mix(_ways[last ?? now] ?? _still, _ways[now] ?? _still, k),
    );
  }

  static bool _same(AvatarConfig x, AvatarConfig y) =>
      x.body == y.body &&
      x.skin == y.skin &&
      x.face == y.face &&
      x.hair == y.hair &&
      x.hairColor == y.hairColor;

  static bool _grey(AvatarConfig x) =>
      x.hairColor == 5 && x.shirt == 17 && x.pants == 13 && x.top == 12;

  Moment play(AvatarConfig a, AvatarConfig b) {
    final feels = [for (var i = 0; i < 4; i++) _feels(i)];
    final who = shot.line(t)?.who ?? '';
    _air = (third: feels[2].$1, fourth: feels[3].$1, who: who);
    final Moment m;
    try {
      m = shot.play(t, a, b);
    } finally {
      _air = (third: Mood.calm, fourth: Mood.calm, who: '');
    }
    // Who is who.
    final lanes = List.filled(m.actors.length, 2);
    var ia = -1, ib = -1;
    for (final (i, p) in m.actors.indexed) {
      if (film.id == 'star' && _grey(p.config) && !_grey(a)) continue;
      if (ia < 0 && _same(p.config, a)) {
        lanes[ia = i] = 0;
      } else if (ib < 0 && _same(p.config, b)) {
        lanes[ib = i] = 1;
      }
    }
    // Look-alikes: the one who is alone here is the one with something to feel.
    if (ib < 0 && ia >= 0 && _same(a, b) && _lines.every((l) => l[0] == null)) {
      lanes[ia] = 1;
    }
    final speaks = who == 'a'
        ? ia
        : who == 'b'
        ? ib
        : -1;
    return (
      actors: _elbows(m.actors, [
        for (final (i, p) in m.actors.indexed)
          _with(
            p,
            feels[lanes[i]],
            i,
            // At whoever speaks, else at each other.
            lanes[i] > 1
                ? null
                : _other(
                    m.actors,
                    i,
                    speaks >= 0 && speaks != i ? speaks : -1,
                    [ia, ib],
                  ),
            i == ia && ib >= 0
                ? _touchOf(
                    p,
                    feels[0].$2,
                    m.actors[ib],
                    feels[1].$2,
                    m,
                    shot._own,
                  )
                : i == ib && ia >= 0
                ? _touchOf(
                    p,
                    feels[1].$2,
                    m.actors[ia],
                    feels[0].$2,
                    m,
                    shot._own,
                  )
                : _noTouch,
          ),
      ]),
      bodies: m.bodies,
      air: m.air,
      out: m.out,
    );
  }

  static V3? _other(List<Actor> all, int me, int speaker, List<int> leads) {
    if (speaker >= 0) return all[speaker].pos;
    for (final i in leads) {
      if (i >= 0 && i != me) return all[i].pos;
    }
    return null;
  }

  Actor _with(Actor p, (Mood, _Way) feels, int i, V3? at, _Touch touch) {
    var (mood, way) = feels;
    final talk = p.mouth > .02;
    // Laughing people open their eyes now and then.
    if (mood.arc > .9 && math.sin(t * 1.3 + i) > .55) {
      mood = Mood.mix(mood, Mood.happy, _ease(.55, .8, math.sin(t * 1.3 + i)));
    }
    mood = mood.stir(
      lift: talk
          ? .22 * math.sin(t * 2.7 + i).abs()
          : .1 * _ease(.6, 1, math.sin(t * .9 + i * 2)),
    );
    var look = p.look;
    if (at != null) {
      final d = at - p.pos;
      final turned = math.atan2(d.x, d.z) - p.facing - p.turn;
      // Now and then a glance away, as people do.
      look =
          (math.sin(turned) * 1.5).clamp(-1.0, 1.0) *
          (math.sin(t * .7 + i * 2.4) > .93 ? .1 : 1);
    }
    if (p.lean < -1) {
      return p.copyWith(mood: mood, clock: t, look: look);
    }
    // Hands that are busy stay busy.
    double free(double v, [double some = 0]) => 1 - _ease(.06, .34, v - some);
    final idle =
        free(p.arms) *
        free(p.reach, .16) *
        free(p.wrap) *
        free(p.tuckLeft) *
        free(p.swing.abs()) *
        free(p.sit) *
        free(p.foot) *
        (1 - p.busy);
    final stir = p.reach > 0 && p.reach <= .17 ? p.reach : 0.0;
    final hop = way.bounce * .09 * math.sin(t * 9 + i * 1.4).abs() * idle;
    final shiver = way.shake * .012 * math.sin(t * 31 + i * 2);
    double hand(double own, double his) => own + (his - own) * idle;
    // Both hands for holding hands, one on the other's shoulder to comfort.
    final can =
        free(p.arms) *
        free(p.wrap) *
        free(p.tuckLeft) *
        free(p.swing.abs()) *
        free(p.sit) *
        free(p.foot) *
        (1 - p.busy);
    final hold = touch.hold * can, comfort = touch.comfort * can * (1 - hold);
    final given = math.max(hold, comfort);
    double give(double v, double both, double one) =>
        v * (1 - given) + both * hold + one * comfort;
    final reach = hand(p.reach, math.max(way.reach + stir * .5, stir));
    final left = way.reach > .05 ? hand(p.leftArm, way.left) : p.leftArm;
    final right = way.reach > .05 ? hand(p.rightArm, way.right) : p.rightArm;
    final wrap = p.wrap + way.wrap * idle * (way.reach > .05 ? 1 : 0);
    final tuck = way.tuck * idle * (1 - given);
    final sway = .03 * math.sin(t * 1.5);
    return p.copyWith(
      mood: mood,
      clock: t + i * .7,
      look: look,
      arms:
          p.arms +
          way.arms * idle * (1 - given) * (1 + .3 * math.sin(t * 4 + i)),
      reach: give(
        reach,
        touch.reach + sway,
        touch.reach + .22 + .03 * math.sin(t * 3),
      ),
      leftArm: give(left, 1, 0),
      rightArm: give(right, 1, 1),
      wrap: give(wrap, .12, .2),
      tuckLeft: p.tuckLeft + tuck,
      tuckRight: p.tuckRight + tuck,
      nod: p.nod + way.nod * (p.nod.abs() > .15 ? .4 : 1),
      roll:
          p.roll + way.roll * (p.roll.abs() > .1 ? .3 : 1) * (i.isOdd ? -1 : 1),
      bend: p.bend + way.bend * idle * (1 - given),
      lean: p.lean + way.lean * idle * (1 - given) + .035 * given,
      tilt: p.tilt + shiver,
      jump: p.jump + hop * (1 - given),
    );
  }
}
