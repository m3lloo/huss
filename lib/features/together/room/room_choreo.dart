import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/fit.dart';
import '../../../core/graphics/solid.dart' show V3;
import '../../../core/widgets/blocky_character.dart' show blinkAt;
import '../../../domain/models/avatar_config.dart';
import 'room3d.dart';

/// Things the two characters can do together in the room.
enum Interaction {
  hug('Hug', Icons.volunteer_activism_rounded, 6.2, 'hugged'),
  kiss('Kiss', Icons.favorite_rounded, 5.8, 'kissed'),
  cuddle('Cuddle', Icons.bedtime_rounded, 8.0, 'cuddled with'),
  dance('Dance', Icons.music_note_rounded, 7.4, 'danced with'),
  highFive('High five', Icons.back_hand_rounded, 4.4, 'high fived'),
  twirl('Twirl', Icons.cyclone_rounded, 3.4, 'twirled with'),
  wave('Wave', Icons.waving_hand_rounded, 3.4, 'waved at'),
  jump('Jump', Icons.arrow_upward_rounded, 3.6, 'jumped with'),
  cheer('Cheer', Icons.celebration_rounded, 3.8, 'cheered with'),
  blowKiss('Blow kisses', Icons.favorite_border_rounded, 3.8, 'blew kisses to'),
  headPat('Head pat', Icons.pets_rounded, 5.2, 'patted the head of'),
  spinRound('Spin round', Icons.rotate_right_rounded, 7.2, 'spun round with'),
  bow('Bow', Icons.accessibility_new_rounded, 3.6, 'bowed to'),
  backHug('Back hug', Icons.diversity_1_rounded, 6.8, 'gave a back hug to'),
  forehead(
    'Forehead kiss',
    Icons.sentiment_very_satisfied_rounded,
    5.8,
    'kissed the forehead of',
  ),
  cheek('Cheek kiss', Icons.face_rounded, 5.2, 'kissed the cheek of'),
  holdHands('Hold hands', Icons.handshake_rounded, 7.2, 'held hands with'),
  heart('Make a heart', Icons.loyalty_rounded, 6, 'made a heart with'),
  boop('Boop', Icons.touch_app_rounded, 5.6, 'booped the nose of'),
  whisper('Whisper', Icons.hearing_rounded, 6, 'whispered something sweet to'),
  liftSpin(
    'Lift and spin',
    Icons.flight_takeoff_rounded,
    7.2,
    'lifted and spun',
  ),
  bridal('Bride carry', Icons.airline_seat_flat_rounded, 10, 'carried'),
  piggyback('Piggyback', Icons.hiking_rounded, 10, 'gave a piggyback ride to');

  const Interaction(this.label, this.icon, this.seconds, this.verb);

  final String label;
  final IconData icon;
  final double seconds;

  /// "Mello hugged you", for the toast.
  final String verb;

  /// Whether one of the two is carried, and stays up until put down.
  bool get carries =>
      this == Interaction.bridal || this == Interaction.piggyback;
}

/// Where one character is and how it moves right now.
class Pose {
  const Pose({
    required this.x,
    required this.z,
    this.y = 0,
    required this.facing,
    this.arms = 0,
    this.jump = 0,
    this.tilt = 0,
    this.lean = 0,
    this.bend = 0,
    this.mouth = 0,
    this.swing = 0,
    this.reach = 0,
    this.leftArm = 1,
    this.rightArm = 1,
    this.wrap = 0,
    this.tuckLeft = 0,
    this.tuckRight = 0,
    this.holdLeft = 0,
    this.holdRight = 0,
    this.handLeft,
    this.handRight,
    this.grip = 0,
    this.spread = 0,
    this.sit = 0,
    this.knee = 0,
    this.foot = 0,
    this.roll = 0,
    this.nod = 0,
    this.turn = 0,
    this.blink = 0,
    this.look = 0,
  });

  final double x, z, y, facing, arms, jump, tilt, mouth;

  /// Leaning forward from the feet, and bending at the waist (radians).
  final double lean, bend;

  /// Walking stride, arms reaching forward, sitting, a raised foot.
  final double swing, reach, sit, foot;

  /// How much each arm joins in, arms closing round someone, shins hanging.
  final double leftArm, rightArm, wrap, knee;

  /// Each arm folded in front, to make room for somebody beside it.
  final double tuckLeft, tuckRight;

  /// Each hand holding something: 1 before the chest, 2 at the mouth, 3 a rope
  /// beside the shoulder.
  final double holdLeft, holdRight;

  /// Where each palm goes and how far it is on its way, see [Actor.handLeft];
  /// how far the legs are apart.
  final V3? handLeft, handRight;
  final double grip, spread;

  /// Head tipped, nodded and turned; eyes closed; where they look.
  final double roll, nod, turn, blink, look;

  /// The same somewhere else.
  Pose at(double x, double z, double facing) => Pose(
    x: x,
    z: z,
    y: y,
    facing: facing,
    arms: arms,
    jump: jump,
    tilt: tilt,
    lean: lean,
    bend: bend,
    mouth: mouth,
    swing: swing,
    reach: reach,
    leftArm: leftArm,
    rightArm: rightArm,
    wrap: wrap,
    tuckLeft: tuckLeft,
    tuckRight: tuckRight,
    holdLeft: holdLeft,
    holdRight: holdRight,
    handLeft: handLeft,
    handRight: handRight,
    grip: grip,
    spread: spread,
    sit: sit,
    knee: knee,
    foot: foot,
    roll: roll,
    nod: nod,
    turn: turn,
    blink: blink,
    look: look,
  );
}

/// The painted character for [p].
Actor actorOf(Pose p, AvatarConfig config, {bool asleep = false}) => Actor(
  config: config,
  pos: V3(p.x, p.y, p.z),
  facing: p.facing,
  arms: p.arms,
  jump: p.jump,
  tilt: p.tilt,
  lean: p.lean,
  bend: p.bend,
  mouth: p.mouth,
  swing: p.swing,
  reach: p.reach,
  leftArm: p.leftArm,
  rightArm: p.rightArm,
  wrap: p.wrap,
  tuckLeft: p.tuckLeft,
  tuckRight: p.tuckRight,
  holdLeft: p.holdLeft,
  holdRight: p.holdRight,
  handLeft: p.handLeft,
  handRight: p.handRight,
  grip: p.grip,
  spread: p.spread,
  sit: p.sit,
  knee: p.knee,
  foot: p.foot,
  roll: p.roll,
  nod: p.nod,
  turn: p.turn,
  blink: p.blink,
  look: p.look,
  asleep: asleep,
);

/// Somewhere to sit: its spot in the room and the way it faces.
class Seat {
  const Seat(this.x, this.z, this.y, this.facing);
  final double x, z, y, facing;
}

const _pi = math.pi;

double _smooth(double a, double b, double t) {
  final k = ((t - a) / (b - a)).clamp(0.0, 1.0);
  return k * k * (3 - 2 * k);
}

/// Up and back down between [a] and [b].
double _pulse(double a, double b, double t) =>
    t <= a || t >= b ? 0 : math.sin((t - a) / (b - a) * _pi);

/// The shortest way round from angle [a] to angle [b], [k] of the way there.
double turnToward(double a, double b, double k) {
  var d = (b - a) % (2 * _pi);
  if (d > _pi) d -= 2 * _pi;
  if (d < -_pi) d += 2 * _pi;
  return a + d * k.clamp(0.0, 1.0);
}

/// Which way a step from [a] to [b] faces (0 looks toward +z).
double headingOf(Offset a, Offset b) => math.atan2(b.dx - a.dx, b.dy - a.dy);

/// How far to turn the head, facing [facing] at [from], to look at [at].
double glanceAt(Offset from, double facing, Offset at) =>
    turnToward(0, headingOf(from, at) - facing, 1).clamp(-0.8, 0.8);

/// The legs' swing after walking [distance] room units: feet move with the
/// ground instead of sliding over it.
double strideAt(double distance) => math.sin(distance * 3.9) * 0.68;

const _walkIn = 1.5;
const _walkOut = 1.3;

/// How one of the two moves during the hold, before position and walking.
class _Act {
  const _Act({
    this.at,
    this.face,
    this.up = 0,
    this.arms = 0,
    this.jump = 0,
    this.tilt = 0,
    this.lean = 0,
    this.bend = 0,
    this.mouth = 0,
    this.reach = 0,
    this.leftArm = 1,
    this.rightArm = 1,
    this.wrap = 0,
    this.sit = 0,
    this.swing = 0,
    this.foot = 0,
    this.roll = 0,
    this.nod = 0,
    this.turn = 0,
    this.blink = 0,
    this.tuckLeft = 0,
    this.tuckRight = 0,
    this.holdRight = 0,
    this.left,
    this.right,
    this.onLeft,
    this.onRight,
    this.grip = 0,
  });

  final Offset? at;
  final double? face;

  /// Off the ground, in room units.
  final double up;
  final double turn, tuckLeft, tuckRight, holdRight, grip;

  /// Where the palms go: on oneself, or [onLeft] and [onRight] on the other
  /// one, from their feet as they have it (their own left is on my right).
  final V3? left, right, onLeft, onRight;
  final double arms, jump, tilt, lean, bend, mouth, reach, leftArm, rightArm;
  final double wrap, sit, swing, foot, roll, nod, blink;
}

/// Where [at] in the room is for the one in [p], the way palms are given: to
/// the side, up from the feet and forward, before leaning and bending.
V3 _seenBy(Pose p, V3 at) {
  final cf = math.cos(p.facing), sf = math.sin(p.facing);
  final d = at - V3(p.x, p.y, p.z);
  final x = d.x * cf - d.z * sf, far = d.x * sf + d.z * cf;
  final y = d.y - (p.jump * .55 - p.sit * 1.55) * Actor.scale;
  final cl = math.cos(p.lean), sl = math.sin(p.lean);
  final y0 = y * cl + far * sl, z = far * cl - y * sl;
  final ct = math.cos(p.tilt), st = math.sin(p.tilt);
  final px = x * ct + y0 * st, py = y0 * ct - x * st;
  if (p.bend == 0) return V3(px, py, z);
  final cb = math.cos(p.bend), sb = math.sin(p.bend);
  return V3(px, 1 + (py - 1) * cb + z * sb, z * cb - (py - 1) * sb);
}

/// A spot on the one in [p] (side, up from the feet, forward), in the room.
V3 _onBody(Pose p, V3 at) =>
    actorOf(p, AvatarConfig.defaults).place(at * (1 / Actor.scale));

/// How far apart the two end up, looking each other in the eyes.
const _eyeToEye = 1.45;

/// One of the two in the other's arms or on their back. The one who carries
/// stands [at] a spot and looks [face]; [up] goes from standing by (0) to being
/// carried (1), starting [from] where the other one stood. [stride] walks, and
/// [mirror] puts the head on the other arm.
({Pose me, Pose partner}) carryPoses(
  Interaction k, {
  required Offset at,
  required double face,
  double up = 1,
  double t = 0,
  double stride = 0,
  bool mirror = false,
  ({Offset at, double face})? from,
  double blinkMe = 0,
  double blinkThem = 0,
}) {
  final bride = k == Interaction.bridal;
  final m = mirror ? -1.0 : 1.0;
  final q = up.clamp(0.0, 1.0);
  final cf = math.cos(face), sf = math.sin(face);
  // From the one who carries (side, up, forward) to the room.
  V3 room(double x, double y, double z) =>
      V3(at.dx + x * cf + z * sf, y, at.dy - x * sf + z * cf);
  final step = stride.abs() * .05, sway = math.sin(t * 1.6) * q;
  final dip = math.sin(q * _pi);

  // The one who is carried: held by the hips, everything else follows.
  final held = bride
      ? room(m * .1, 1.84 + step * .5 + .015 * sway, .94)
      : room(0, 1.46 + step * .5 + .015 * sway, -.62);
  final stood =
      from ??
      (
        at: at + Offset(sf, cf) * (bride ? .9 : -.9),
        face: face + (bride ? _pi : 0),
      );
  final hips =
      V3(stood.at.dx, 1, stood.at.dy) * (1 - q) +
      held * q +
      // Out of the other one's way while going up.
      V3(sf, .3, cf) * ((bride ? .36 : 0) * dip) +
      V3(0, .1 * dip, 0);
  final away = bride ? face + m * _pi / 2 : face;
  Pose them(double x, double y, double z) => Pose(
    x: x,
    y: y,
    z: z,
    facing: turnToward(stood.face, away, _smooth(0, .7, q)),
    lean: bride ? -.98 * q : .1 * q,
    sit: (bride ? .58 : .8) * q,
    knee: (bride ? .9 : .95) * q + .12 * stride * q,
    spread: bride ? 0 : .85 * q,
    turn: bride ? m * .95 * q : .25 * q * math.sin(t * .7),
    nod: bride ? .3 * q : .1 * q,
    roll: bride ? m * .1 * q : -.12 * q,
    mouth: .7 * _pulse(.1, .9, q),
    blink: blinkThem,
  );
  final loose = them(0, 0, 0);
  final p0 = _onBody(loose, const V3(0, 1, 0));
  final b0 = them(hips.x - p0.x, hips.y - p0.y, hips.z - p0.z);

  Pose a0(V3? l, V3? r) => Pose(
    x: at.dx,
    z: at.dy,
    facing: face,
    swing: stride,
    jump: step,
    bend: bride ? .1 * dip : .2 * dip + .16 * q,
    lean: bride ? -.03 * q : .02 * q,
    turn: bride ? -m * .72 * q : .3 * q * math.sin(t * .7 + 1),
    nod: bride ? -.04 * q : -.12 * q,
    roll: bride ? .06 * sway : 0,
    blink: blinkMe,
    handLeft: l,
    handRight: r,
    grip: _smooth(0, .3, q),
  );
  final base = a0(null, null);
  // Under the back and the knees, or under both legs.
  final back = room(-m * (.52 + .3 * (1 - q)), 1.62 - .5 * (1 - q), .62);
  final knees = room(m * .45, 1.46 - .6 * (1 - q), .6);
  final a = bride
      ? a0(
          _seenBy(base, mirror ? knees : back),
          _seenBy(base, mirror ? back : knees),
        )
      : a0(
          _seenBy(base, room(-.78, 1.18, -.1)),
          _seenBy(base, room(.78, 1.18, -.1)),
        );
  final hug = bride ? _smooth(0, .5, q) : _smooth(.5, 1, q);
  // One arm round the neck, the other hand on the chest, or both over the
  // shoulders.
  final chest = room(0, 1.95, .42);
  final neck = _onBody(a, V3(-m * .5, 2.26, -.05));
  final l = bride
      ? (mirror ? neck : chest)
      : _onBody(a, const V3(-.52, 2.24, .2));
  final r = bride
      ? (mirror ? chest : neck)
      : _onBody(a, const V3(.52, 2.24, .2));
  final b = Pose(
    x: b0.x,
    y: b0.y,
    z: b0.z,
    facing: b0.facing,
    lean: b0.lean,
    sit: b0.sit,
    knee: b0.knee,
    spread: b0.spread,
    turn: b0.turn,
    nod: b0.nod,
    roll: b0.roll,
    mouth: b0.mouth,
    blink: b0.blink,
    handLeft: _seenBy(b0, l),
    handRight: _seenBy(b0, r),
    grip: hug,
  );
  return (me: a, partner: b);
}

/// When whoever is carried is up, in seconds after a carrying move began. From
/// there [carryPoses] can go on for as long as they like.
const carriedAt = _walkIn + 1.25;

/// The time [carryPoses] wants, [t] seconds after the move began.
double carryClock(double t) => t - _walkIn;

/// How long putting the other one down takes, see [putDownPoses].
const putDownSeconds = 2.3;

/// Puts the one who is carried down again. [t] counts from there; the one who
/// carries stands [at] a spot, looks [face] and turns to [turnTo] first, where
/// there is room. They end up a step apart, looking each other in the eyes.
({Pose me, Pose partner}) putDownPoses(
  Interaction k,
  double t, {
  required Offset at,
  required double face,
  required double turnTo,
  double clock = 0,
  bool mirror = false,
}) {
  final bride = k == Interaction.bridal;
  final now = turnToward(face, turnTo, _smooth(0, .6, t));
  final way = Offset(math.sin(turnTo), math.cos(turnTo)) * (bride ? 1 : -1);
  final stood = (
    at: at + way * (bride ? 1.08 : .9),
    face: turnTo + (bride ? _pi : 0),
  );
  if (t < 1.4) {
    return carryPoses(
      k,
      at: at,
      face: now,
      up: 1 - _smooth(.3, 1.4, t),
      t: clock,
      mirror: mirror,
      from: stood,
    );
  }
  final back = _smooth(1.4, 1.95, t);
  final there = Offset.lerp(stood.at, at + way * _eyeToEye, back)!;
  final step =
      strideAt((_eyeToEye - .9) * back) *
      (4 * back * (1 - back) * 2.2).clamp(0.0, 1.0);
  // Whoever had the other one on their back turns round to them.
  final round = bride ? 0.0 : _pi * _smooth(1.6, 2.25, t);
  return (
    me: Pose(x: at.dx, z: at.dy, facing: turnTo + round),
    partner: Pose(
      x: there.dx,
      z: there.dy,
      facing: stood.face,
      swing: -step,
      jump: step.abs() * .05,
    ),
  );
}

/// Which way to turn so that there is room to put the other one down: as near
/// to [face] as it gets. [free] tells whether somebody can stand in a spot.
double roomToPutDown(
  Interaction k,
  Offset at,
  double face,
  bool Function(Offset) free,
) {
  final far = k == Interaction.bridal ? _eyeToEye : -_eyeToEye;
  for (var i = 0; i < 16; i++) {
    final a = face + (i.isEven ? 1 : -1) * ((i + 1) ~/ 2) * _pi / 8;
    if (free(at + Offset(math.sin(a), math.cos(a)) * far)) return a;
  }
  return face;
}

/// The poses of both characters [t] seconds into [k]. Both start from where
/// they stand ([meFrom], [partnerFrom]; dx is x, dy is z), walk to each other
/// and do the thing. Then they let go, take a step back and look each other in
/// the eyes: nobody walks off. [meLeft] says whether I am on the left of the
/// screen. [seats] are used for a cuddle. They meet half way, or at [meetAt].
///
/// I am the one who kisses, lifts or carries; with [swap] my partner is.
/// [room] is how much farther apart they stand because of what they wear, see
/// [roomFor], and [view] the way the camera looks from (its yaw).
({Pose me, Pose partner}) posesFor(
  Interaction k,
  double t, {
  required Offset meFrom,
  required Offset partnerFrom,
  required bool meLeft,
  ({Seat me, Seat partner})? seats,
  double meFacing = 0.55,
  double partnerFacing = -0.55,
  Offset? meetAt,
  double room = 0,
  bool swap = false,
  double view = 0,
}) {
  if (swap) {
    final p = posesFor(
      k,
      t,
      meFrom: partnerFrom,
      partnerFrom: meFrom,
      meLeft: !meLeft,
      seats: seats == null ? null : (me: seats.partner, partner: seats.me),
      meFacing: partnerFacing,
      partnerFacing: meFacing,
      meetAt: meetAt,
      room: room,
      view: view,
    );
    return (me: p.partner, partner: p.me);
  }
  final dur = k.seconds;
  final stays = const {
    Interaction.twirl,
    Interaction.wave,
    Interaction.jump,
    Interaction.cheer,
    Interaction.blowKiss,
    Interaction.bow,
  }.contains(k);
  final tIn = stays ? 0.5 : _walkIn;
  final tOut = stays ? 0.5 : _walkOut;
  final h = t - tIn; // time into the hold
  final hold = dur - tIn - tOut;

  var d = partnerFrom - meFrom;
  if (d.distance < 0.2) d = const Offset(1, 0);
  final dir = d / d.distance;
  // Everything happens round this point.
  final mid = meetAt ?? (meFrom + partnerFrom) / 2;
  final faceMe = headingOf(Offset.zero, dir);
  final facePartner = faceMe + _pi;
  // Beside each other they look at whoever is watching.
  var side = Offset(-dir.dy, dir.dx);
  if (side.dx * math.sin(view) + side.dy * math.cos(view) < 0) side = -side;
  final faceSide = headingOf(Offset.zero, side);

  // How far apart they stand for each kind, so bodies touch but never cross.
  final gap =
      room +
      switch (k) {
        Interaction.hug => 0.78,
        Interaction.kiss => 0.8,
        Interaction.dance => 1.6,
        Interaction.highFive => 1.55,
        Interaction.headPat => 1.0,
        Interaction.spinRound => 1.75,
        Interaction.backHug => 0.86,
        Interaction.forehead => 0.88,
        Interaction.cheek => 0.96,
        Interaction.holdHands => 1.2,
        Interaction.heart => 2.04,
        Interaction.boop => 1.15,
        Interaction.whisper => 0.92,
        Interaction.liftSpin => 0.78,
        Interaction.bridal => 1.08,
        Interaction.piggyback => 0.9,
        _ => 0.0,
      };
  // Whoever comes from behind waits until the other one has turned round.
  final apart =
      .45 *
      math.max(
        1 - _smooth(tIn - .1, tIn + .45, t),
        _smooth(dur - tOut - .45, dur - tOut + .05, t),
      );
  Offset meTo = meFrom, partnerTo = partnerFrom;
  var meFinal = faceMe, partnerFinal = facePartner;
  var seatMe = 0.0, seatP = 0.0;
  if (!stays) {
    meTo = mid - dir * (gap / 2);
    partnerTo = mid + dir * (gap / 2);
  }
  switch (k) {
    case Interaction.cuddle when seats != null:
      meTo = Offset(seats.me.x, seats.me.z);
      partnerTo = Offset(seats.partner.x, seats.partner.z);
      meFinal = seats.me.facing;
      partnerFinal = seats.partner.facing;
      seatMe = seats.me.y;
      seatP = seats.partner.y;
    case Interaction.cuddle:
      // On the floor, side by side, both turned toward the viewer.
      meTo = mid - dir * .77;
      partnerTo = mid + dir * .77;
      meFinal = partnerFinal = faceSide;
    case Interaction.heart:
      meFinal = partnerFinal = faceSide;
    case Interaction.cheek:
      partnerFinal = faceSide;
    case Interaction.backHug:
      // One behind the other, turned so both faces are seen.
      meFinal = partnerFinal = turnToward(faceMe, faceSide, .55);
      final way = Offset(math.sin(meFinal), math.cos(meFinal));
      meTo = mid - way * (gap / 2 + apart);
      partnerTo = mid + way * (gap / 2);
    case Interaction.piggyback:
      meFinal = partnerFinal = turnToward(facePartner, faceSide, .55);
      final way = Offset(math.sin(meFinal), math.cos(meFinal));
      meTo = mid + way * (gap / 2) - dir * .3;
      partnerTo = meTo - way * (gap + apart);
    case Interaction.bridal:
      meFinal = turnToward(faceMe, faceSide, .7);
    default:
  }
  final onSeat = k == Interaction.cuddle && seats != null;

  // Afterwards: a step back and eye to eye, or back from where they sat.
  final meEnd = stays || onSeat ? meFrom : mid - dir * (_eyeToEye / 2);
  final pEnd = stays || onSeat ? partnerFrom : mid + dir * (_eyeToEye / 2);
  final inK = _smooth(0, tIn, t);
  final outK = onSeat
      ? _smooth(dur - tOut, dur - 0.1, t)
      : _smooth(dur - tOut, dur - 0.5, t);
  final after = t >= dur - tOut;
  Offset place(Offset from, Offset to, Offset end) =>
      after ? Offset.lerp(to, end, outK)! : Offset.lerp(from, to, inK)!;

  /// The legs' swing on the way there and back, dying down at both ends.
  double strideFor(Offset from, Offset to, Offset end) {
    if (stays) return 0;
    final way = after ? (end - to).distance : (to - from).distance;
    final gone = after ? outK : inK;
    final settle = (4 * gone * (1 - gone) * 2.2).clamp(0.0, 1.0);
    return strideAt(way * gone) * settle;
  }

  double facingFor(
    Offset from,
    Offset to,
    Offset end,
    double fin,
    double start,
    double eyes,
  ) {
    if (stays) return turnToward(start, fin, _smooth(0, tIn, t));
    final far = (to - from).distance > 0.05;
    final go = far ? headingOf(from, to) : fin;
    if (t < tIn - 0.4) return turnToward(start, go, _smooth(0, 0.35, t));
    if (t < tIn) return turnToward(go, fin, _smooth(tIn - 0.4, tIn, t));
    if (!after) return fin;
    if (!onSeat || (end - to).distance < 0.05) {
      return turnToward(fin, eyes, _smooth(dur - tOut, dur - tOut + 0.55, t));
    }
    // Up from the seat, back to where they came from, and round to the other.
    final back = turnToward(
      fin,
      headingOf(to, end),
      _smooth(dur - tOut, dur - tOut + 0.35, t),
    );
    return turnToward(back, eyes, _smooth(dur - 0.45, dur - 0.08, t));
  }

  final meAt = place(meFrom, meTo, meEnd);
  final pAt = place(partnerFrom, partnerTo, pEnd);
  final meFace = facingFor(meFrom, meTo, meEnd, meFinal, meFacing, faceMe);
  final pFace = facingFor(
    partnerFrom,
    partnerTo,
    pEnd,
    partnerFinal,
    partnerFacing,
    facePartner,
  );
  final meStride = strideFor(meFrom, meTo, meEnd);
  final pStride = -strideFor(partnerFrom, partnerTo, pEnd);

  // 0 -> 1 -> 0 over the hold, for the main moment.
  final inHold = h >= 0 && h <= hold;
  double ease(double a, double b) =>
      inHold ? _smooth(a, b, h) * (1 - _smooth(hold - b + a, hold, h)) : 0.0;
  // Arms open on the way there and let go on the way back.
  final open =
      _smooth(tIn - .8, tIn - .1, t) *
      (1 - _smooth(dur - tOut, dur - tOut + .5, t));
  // Close from the moment they are there, until they step back.
  final close = _smooth(tIn - .3, tIn + .4, t) * (1 - outK);
  final whole = _pulse(0, dur, t);
  // In-place moves fade in and out as a whole.
  final on = _smooth(0, 0.45, t) * (1 - _smooth(dur - 0.45, dur - 0.02, t));

  if (k.carries && t >= tIn && !after) {
    final up = _smooth(.1, 1.2, h) * (1 - _smooth(hold - 1.15, hold - .05, h));
    // Turning slowly from side to side, so both faces are seen.
    final turn = .35 * math.sin(h * .9) * up;
    return carryPoses(
      k,
      at: meTo,
      face: meFinal + turn,
      up: up,
      t: h,
      from: (at: partnerTo, face: partnerFinal),
      mirror:
          k == Interaction.bridal &&
          math.cos(meFinal) * dir.dx - math.sin(meFinal) * dir.dy > 0,
      blinkMe: blinkAt(t, 0),
      blinkThem: blinkAt(t, 1),
    );
  }

  Pose pose(
    _Act a,
    Offset at,
    double face,
    double stride,
    double seat,
    double blinkSeed, [
    V3? left,
    V3? right,
  ]) {
    final p = a.at ?? at;
    return Pose(
      x: p.dx,
      z: p.dy,
      y: seat * a.sit + a.up,
      facing: a.face ?? face,
      arms: a.arms,
      jump: a.jump + stride.abs() * 0.05,
      tilt: a.tilt,
      lean: a.lean + stride.abs() * (after ? 0 : 0.03),
      bend: a.bend,
      mouth: a.mouth,
      swing: stride + a.swing,
      reach: a.reach,
      leftArm: a.leftArm,
      rightArm: a.rightArm,
      wrap: a.wrap,
      tuckLeft: a.tuckLeft,
      tuckRight: a.tuckRight,
      holdRight: a.holdRight,
      handLeft: left ?? a.left,
      handRight: right ?? a.right,
      grip: a.grip,
      sit: a.sit,
      knee: onSeat ? a.sit : 0,
      foot: a.foot,
      roll: a.roll,
      nod: a.nod,
      turn: a.turn,
      blink: math.max(
        a.blink,
        // While they look at each other nobody blinks.
        after ? 0 : blinkAt(t, blinkSeed),
      ),
    );
  }

  final (_Act a, _Act b) = switch (k) {
    Interaction.hug => () {
      final snug = close * _smooth(tIn, tIn + .5, t);
      final squeeze = _pulse(1.0, 1.7, h) + _pulse(2.0, 2.7, h);
      // They rock together: facing each other, opposite tilts go the same way.
      final rock = math.sin(h * 1.9) * 0.04 * snug;
      final pat = snug * math.sin(h * 7) * _pulse(1.6, 3.0, h);
      return (
        // One holds the other round the waist, who has both arms round a neck.
        _Act(
          reach: .5 * open,
          rightArm: 1 + .06 * pat,
          tilt: rock,
          roll: .2 * snug,
          nod: .03 * snug,
          blink: snug,
        ),
        _Act(
          reach: 1.42 * open,
          wrap: (.1 + .05 * squeeze) * close,
          tilt: -rock,
          roll: .2 * snug,
          nod: .03 * snug,
          blink: snug,
          jump: .05 * squeeze * snug,
          foot: .8 * _pulse(1.0, 3.2, h),
        ),
      );
    }(),
    Interaction.kiss => () {
      final near = ease(0.45, 1.1);
      return (
        _Act(
          onLeft: const V3(.7, 1.24, .3),
          onRight: const V3(-.7, 1.24, .3),
          grip: open,
          lean: .037 * near,
          roll: .17 * near,
          blink: _smooth(.4, .85, near),
        ),
        _Act(
          // Both hands on the other one's chest: nothing hides the faces.
          onLeft: const V3(.28, 1.84, .34),
          onRight: const V3(-.28, 1.84, .34),
          grip: open,
          lean: .037 * near,
          roll: .17 * near,
          jump: .1 * near,
          foot: near,
          blink: _smooth(.4, .85, near),
        ),
      );
    }(),
    Interaction.forehead => () {
      final near = ease(0.45, 1.1);
      return (
        _Act(
          onLeft: const V3(.56, 1.92, .3),
          onRight: const V3(-.56, 1.92, .3),
          grip: open,
          lean: .045 * near,
          nod: -.1 * near,
          jump: .3 * near,
          blink: _smooth(.4, .85, near),
        ),
        _Act(
          onLeft: const V3(.6, 1.36, .34),
          onRight: const V3(-.6, 1.36, .34),
          grip: open,
          nod: .3 * near,
          blink: _smooth(.2, .7, near),
        ),
      );
    }(),
    Interaction.cheek => () {
      final near = ease(0.4, 1.0);
      final glad = ease(0.9, 1.3);
      // Which of their sides I am on.
      final s =
          (math.cos(partnerFinal) * dir.dx - math.sin(partnerFinal) * dir.dy) >
              0
          ? -1.0
          : 1.0;
      return (
        _Act(
          left: const V3(-.3, 1.2, -.36),
          right: const V3(.3, 1.2, -.36),
          grip: open,
          bend: .14 * near,
          lean: .06 * near,
          jump: .12 * near,
          blink: near,
        ),
        _Act(
          tuckLeft: s < 0 ? open : 0,
          tuckRight: s > 0 ? open : 0,
          roll: -s * .1 * glad,
          turn: s * .12 * (1 - glad) * open,
          foot: glad,
          blink: glad,
        ),
      );
    }(),
    Interaction.backHug => () {
      final snug = close * _smooth(tIn, tIn + .5, t);
      final rock = math.sin(h * 1.7) * 0.035 * snug;
      return (
        _Act(
          swing: .4 * (_pulse(-.1, .45, h) - _pulse(hold - .45, hold + .05, h)),
          onLeft: const V3(-.64, 1.5, -.06),
          onRight: const V3(.64, 1.5, -.06),
          grip: open,
          tilt: .1 * snug + rock,
          roll: .14 * snug,
          nod: .06 * snug,
          blink: snug,
        ),
        _Act(
          // Holding the arms that are round them.
          left: const V3(-.36, 1.5, .4),
          right: const V3(.36, 1.5, .4),
          grip: snug,
          tilt: -.04 * snug + rock,
          roll: -.16 * snug,
          turn: -.3 * _pulse(1.2, 3.4, h),
          blink: ease(1.6, 2.2),
        ),
      );
    }(),
    Interaction.holdHands => () {
      final sw = .13 * math.sin(h * 2.3) * close;
      final lean = .05 * math.sin(h * 1.15) * close;
      _Act one(double s) => _Act(
        left: V3(-.44 + s * sw, 1.56 + .05 * math.sin(h * 4.6) * close, .5),
        right: V3(.44 + s * sw, 1.56 + .05 * math.sin(h * 4.6) * close, .5),
        grip: open,
        tilt: s * lean,
        roll: s * lean * 1.6,
        jump: .1 * _pulse(2.4, 2.9, h) + .1 * _pulse(3.0, 3.5, h),
      );
      return (one(1), one(-1));
    }(),
    Interaction.heart => () {
      final up = ease(0.1, 0.8);
      final beat = math.sin(h * 5).abs() * up;
      final across = V3(math.cos(faceSide), 0, -math.sin(faceSide));
      final s = across.x * dir.dx + across.z * dir.dy > 0 ? 1.0 : -1.0;
      _Act one(double s) {
        final inner = V3(s * .7, 2.62, .1), hip = V3(-s * .66, 1.42, .3);
        return _Act(
          left: s < 0 ? inner : hip,
          right: s > 0 ? inner : hip,
          grip: up,
          tuckLeft: s < 0 ? open : 0,
          tuckRight: s > 0 ? open : 0,
          tilt: -s * .05 * up,
          roll: -s * .14 * up,
          jump: .1 * beat,
          foot: s > 0 ? .7 * up : 0,
          blink: _pulse(1.2, 2.2, h),
        );
      }

      return (one(s), one(-s));
    }(),
    Interaction.boop => () {
      // First one of them, then the other.
      _Act one(double poke, double gets) {
        final out = _pulse(poke - .55, poke + .55, h);
        final tap = _pulse(poke - .12, poke + .3, h);
        final hit = _pulse(gets - .05, gets + .9, h);
        return _Act(
          face: (poke < gets ? meFace : pFace) + .6 * out,
          turn: -.6 * out,
          onLeft: V3(0, 2.2, .56 - .12 * tap),
          grip: out,
          lean: .03 * tap - .05 * hit,
          nod: -.16 * hit,
          roll: .1 * hit,
          jump: .16 * hit,
          mouth: .55 * hit,
          blink: hit > .3 ? 1 : 0,
        );
      }

      return (one(.75, 1.9), one(1.9, .75));
    }(),
    Interaction.whisper => () {
      final near = ease(0.3, 0.9);
      final giggle = _smooth(1.7, 2.0, h) * (1 - _smooth(hold - .3, hold, h));
      return (
        _Act(
          left: const V3(-.36, 2.16, .4),
          grip: near,
          bend: .08 * near,
          tilt: .09 * near,
          roll: .1 * near,
          mouth: .3 * math.sin(h * 11).abs() * near * (1 - giggle),
        ),
        _Act(
          turn: .95 * near * (1 - .5 * giggle),
          roll: -.1 * near,
          holdRight: 2 * giggle,
          mouth: .6 * giggle,
          jump: .1 * math.sin(h * 9).abs() * giggle,
          blink: giggle,
        ),
      );
    }(),
    Interaction.liftSpin => () {
      final up = ease(0.3, 1.0);
      final u = _smooth(.7, hold - .6, h);
      final a = 2 * 2 * _pi * u, pull = math.sin(u * _pi) * up;
      final c = Offset(
        dir.dx * math.cos(a) - dir.dy * math.sin(a),
        dir.dx * math.sin(a) + dir.dy * math.cos(a),
      );
      const lean = .1;
      return (
        _Act(
          face: inHold ? faceMe - a : null,
          onLeft: const V3(.62, 1.34, .16),
          onRight: const V3(-.62, 1.34, .16),
          grip: open,
          nod: -.2 * up,
          lean: -.03 * up,
          swing: math.sin(h * 11) * .3 * pull,
          mouth: .6 * pull,
        ),
        _Act(
          at: inHold ? meTo + c * (gap + .08 * pull) : null,
          face: inHold ? facePartner - a : null,
          up: .5 * up,
          onLeft: const V3(.6, 2.24, .08),
          onRight: const V3(-.6, 2.24, .08),
          grip: open,
          nod: .22 * up,
          lean: lean * .4 * pull,
          foot: up,
          swing: .2 * math.sin(h * 3) * up,
          mouth: .8 * pull,
        ),
      );
    }(),
    Interaction.bridal || Interaction.piggyback => (const _Act(), const _Act()),
    Interaction.cuddle => () {
      final down = ease(0.0, 0.8);
      final snug = ease(0.8, 1.8);
      final breath = math.sin(h * 1.7) * 0.012 * snug;
      // Which side the other one is on, seen from me.
      final to = partnerTo - meTo;
      final side = (to.dx * math.cos(meFinal) - to.dy * math.sin(meFinal)) >= 0
          ? 1.0
          : -1.0;
      return (
        _Act(
          sit: down,
          reach: 0.34 * down,
          wrap: 0.5 * down,
          // The arm between the two lies on the lap.
          tuckLeft: side < 0 ? open : 0,
          tuckRight: side > 0 ? open : 0,
          tilt: -side * (0.03 * snug + breath),
          roll: -side * 0.2 * snug,
          blink: ease(2.2, 2.9),
        ),
        _Act(
          sit: down,
          reach: 0.34 * down,
          wrap: 0.5 * down,
          tuckLeft: side > 0 ? open : 0,
          tuckRight: side < 0 ? open : 0,
          tilt: side * (0.03 * snug - breath),
          roll: side * 0.22 * snug,
          nod: 0.08 * snug,
          blink: ease(1.7, 2.3),
        ),
      );
    }(),
    Interaction.dance || Interaction.spinRound => () {
      final spinning = k == Interaction.spinRound;
      final hands = ease(0.0, 0.55);
      final u = _smooth(0.2, hold - 0.2, h);
      final a = (spinning ? 3 : 1) * 2 * _pi * u;
      // Spinning fast pulls them apart a little.
      final pull = spinning ? math.sin(u * _pi) : 0.0;
      final r = gap / 2 + 0.06 * pull;
      Offset at(double sgn) =>
          mid +
          Offset(
                dir.dx * math.cos(a) - dir.dy * math.sin(a),
                dir.dx * math.sin(a) + dir.dy * math.cos(a),
              ) *
              (sgn * r);
      final facing = faceMe - a;
      final beat = math.sin(h * 5.2);
      final step = 0.32 * beat * hands;
      if (spinning) {
        final run = math.sin(h * 13) * 0.45 * pull;
        return (
          _Act(
            at: inHold ? at(-1) : null,
            face: inHold ? facing : null,
            reach: 0.98 * hands,
            wrap: 0.35 * hands,
            lean: -0.13 * pull,
            swing: run,
            mouth: 0.75 * pull,
            nod: -0.12 * pull,
          ),
          _Act(
            at: inHold ? at(1) : null,
            face: inHold ? facing + _pi : null,
            reach: 0.98 * hands,
            wrap: 0.35 * hands,
            lean: -0.13 * pull,
            swing: -run,
            mouth: 0.75 * pull,
            nod: -0.12 * pull,
          ),
        );
      }
      // Half way through, one lifts a hand and the other twirls under it.
      final lift = _smooth(1.3, 1.7, h) * (1 - _smooth(3.1, 3.5, h));
      final twirl = _smooth(1.7, 3.1, h) * 2 * _pi;
      return (
        _Act(
          at: inHold ? at(-1) : null,
          face: inHold ? facing : null,
          reach: (0.48 * (1 - lift) + 1.55 * lift) * hands,
          leftArm: 1 - lift,
          wrap: 0.4 * hands * (1 - lift),
          tilt: 0.05 * beat * hands,
          jump: 0.07 * beat.abs() * hands,
          swing: step,
          roll: 0.08 * beat * hands,
        ),
        _Act(
          at: inHold ? at(1) : null,
          face: inHold ? facing + _pi + twirl : null,
          reach: 0.46 * hands * (1 - lift) + 1.66 * lift,
          leftArm: 1 - lift,
          wrap: 0.4 * hands * (1 - lift),
          tilt: -0.05 * beat * hands,
          jump: 0.07 * beat.abs() * hands,
          swing: -step,
          roll: -0.08 * beat * hands,
          mouth: 0.5 * lift,
        ),
      );
    }(),
    Interaction.highFive => () {
      final raise = ease(0.0, 0.35);
      // Wind up, smack at 0.9 s, bounce off.
      final wind = _pulse(0.35, 0.9, h);
      final smack = _pulse(0.75, 1.15, h);
      _Act one(bool right) => _Act(
        reach: (1.28 + 0.35 * wind) * raise,
        leftArm: right ? 0 : 1,
        rightArm: right ? 1 : 0,
        lean: 0.05 * smack - 0.05 * wind * (1 - smack),
        jump: 0.32 * smack,
        mouth: 0.9 * _smooth(0.7, 0.9, h) * raise,
        nod: -0.1 * raise,
      );
      return (one(true), one(false));
    }(),
    Interaction.twirl => () {
      final spin = _smooth(0.35, dur - 0.35, t) * _pi * 4;
      final up = _pulse(0.35, dur - 0.35, t);
      _Act one(double s) => _Act(
        face: (s > 0 ? meFace : pFace) + s * spin,
        arms: 0.5 * on + 0.35 * up,
        jump: 0.22 * up + 0.05 * math.sin(t * 9).abs() * up,
        foot: 0.6 * up,
        nod: -0.1 * up,
        mouth: 0.4 * up,
      );
      return (one(1), one(-1));
    }(),
    Interaction.wave => () {
      _Act one(double s, double late) {
        final o =
            _smooth(late, late + 0.4, t) *
            (1 - _smooth(dur - 0.45, dur - .02, t));
        return _Act(
          arms: (0.86 + 0.09 * math.sin((t - late) * 13)) * o,
          leftArm: s > 0 ? 0 : 1,
          rightArm: s > 0 ? 1 : 0,
          roll: s * 0.12 * o,
          tilt: s * 0.02 * math.sin(t * 6.5) * o,
          jump: 0.05 * math.sin(t * 6.5).abs() * o,
          mouth: 0.45 * o,
        );
      }

      return (one(1, 0), one(-1, 0.45));
    }(),
    Interaction.jump => () {
      _Act one(double late) {
        final p = (t - 0.45 - late) * 5.4;
        final going = t > 0.45 + late && t < dur - 0.35;
        final hop = going ? math.max(0.0, math.sin(p)) : 0.0;
        final dip = going ? math.max(0.0, -math.sin(p)) : 0.0;
        return _Act(
          jump: 0.75 * hop * on,
          arms: 0.72 * hop * on,
          sit: 0.0,
          bend: 0.22 * dip * on,
          foot: 0.5 * hop * on,
          mouth: 0.8 * on,
          nod: -0.12 * hop * on,
        );
      }

      return (one(0), one(0.18));
    }(),
    Interaction.cheer => () {
      _Act one(double phase) {
        final p = math.sin(t * 8 + phase);
        return _Act(
          arms: (0.86 + 0.12 * p) * on,
          jump: 0.3 * math.max(0, p) * on,
          tilt: 0.04 * math.sin(t * 4 + phase) * on,
          nod: -0.14 * on,
          mouth: (0.75 + 0.2 * p) * on,
        );
      }

      return (one(0), one(1.3));
    }(),
    Interaction.blowKiss => () {
      // Hand to the lips, then an open arm: first one of them, then the other.
      _Act blow(double from, double caught) {
        final toLips = _smooth(from, from + 0.4, t);
        final send = _smooth(from + 0.55, from + 0.95, t);
        final rest = 1 - _smooth(from + 1.35, from + 1.7, t);
        final o = toLips * rest;
        final glad = _pulse(caught, caught + 1.3, t);
        return _Act(
          reach: (1.32 - 0.42 * send) * o + 0.75 * glad,
          leftArm: glad > 0 ? 1 : 0,
          wrap: 1.5 * (1 - send) * o + 0.9 * glad,
          lean: 0.05 * send * o,
          blink: math.max(_pulse(from + 0.3, from + 0.75, t), glad),
          mouth: 0.25 * _pulse(from + 0.45, from + 1.0, t),
          roll: 0.16 * glad + 0.1 * o,
          jump: 0.12 * glad,
          foot: 0.8 * glad,
        );
      }

      return (blow(0.35, 2.3), blow(1.85, 0.85));
    }(),
    Interaction.headPat => () {
      final up = ease(0.1, 0.7);
      final pat = math.sin(h * 7);
      return (
        _Act(
          face: meFace + .55 * up,
          turn: -.55 * up,
          onLeft: V3(.38, 2.5 + .05 * pat, .2 + .04 * math.sin(h * 3.5)),
          grip: up,
          roll: 0.08 * up,
          jump: 0.2 * up,
        ),
        _Act(
          nod: (0.12 + 0.03 * pat) * up,
          roll: 0.07 * math.sin(h * 3.5) * up,
          tilt: 0.02 * math.sin(h * 3.5) * up,
          blink: up,
          foot: 0.5 * ease(1.0, 1.5),
        ),
      );
    }(),
    Interaction.bow => () {
      final dip = _smooth(0.4, 1.1, t) * (1 - _smooth(dur - 1.0, dur - 0.3, t));
      return (
        _Act(
          bend: 0.75 * dip,
          reach: 0.55 * dip,
          leftArm: 0,
          wrap: 1.4 * dip,
          nod: 0.2 * dip,
          blink: dip,
          arms: 0.06 * whole,
        ),
        _Act(
          // A curtsey back: arms out, knees giving a little.
          arms: 0.24 * dip,
          bend: 0.25 * dip,
          foot: 0.45 * dip,
          nod: 0.28 * dip,
          blink: dip,
        ),
      );
    }(),
  };
  final me = pose(a, meAt, meFace, meStride, seatMe, 0);
  final partner = pose(b, pAt, pFace, pStride, seatP, 1);
  // Hands that go to the other one, wherever that one is by now.
  V3? to(V3? on, Pose from, Pose other) =>
      on == null ? null : _seenBy(from, _onBody(other, on));
  return (
    me: a.onLeft == null && a.onRight == null
        ? me
        : pose(
            a,
            meAt,
            meFace,
            meStride,
            seatMe,
            0,
            to(a.onLeft, me, partner),
            to(a.onRight, me, partner),
          ),
    partner: b.onLeft == null && b.onRight == null
        ? partner
        : pose(
            b,
            pAt,
            pFace,
            pStride,
            seatP,
            1,
            to(b.onLeft, partner, me),
            to(b.onRight, partner, me),
          ),
  );
}

/// How much farther apart than usual the two have to stand for [k], so that
/// nobody's hat, hair or glasses go into the other one's head.
double roomFor(Interaction k, AvatarConfig a, AvatarConfig b) {
  const near = {
    Interaction.hug,
    Interaction.kiss,
    Interaction.forehead,
    Interaction.cheek,
    Interaction.backHug,
    Interaction.whisper,
    Interaction.liftSpin,
  };
  if (!near.contains(k)) return 0;
  return _rooms[(k, a, b)] ??= () {
    for (var more = 0.0; more < .5; more += .04) {
      if (headsApart(k, a, b, room: more)) return more;
    }
    return .5;
  }();
}

final _rooms = <(Interaction, AvatarConfig, AvatarConfig), double>{};

/// Whether the heads stay out of each other all through the middle of [k].
bool headsApart(
  Interaction k,
  AvatarConfig a,
  AvatarConfig b, {
  double room = 0,
}) {
  for (final part in const [.36, .5, .64]) {
    final p = posesFor(
      k,
      k.seconds * part,
      meFrom: const Offset(-1.2, 0),
      partnerFrom: const Offset(1.2, 0),
      meLeft: true,
      room: room,
    );
    List<Solid> parts(Pose p, AvatarConfig c) => [
      for (final q in actorOf(p, c).blocks)
        if (q.limb == 'head' || q.limb == 'none') Solid(q.at),
    ];
    final x = parts(p.me, a), y = parts(p.partner, b);
    for (final m in x) {
      for (final n in y) {
        if (m.into(n) > .03) return false;
      }
    }
  }
  return true;
}

/// Floating hearts, stars or notes for [k] at [t] seconds.
List<Particle> particlesFor(
  Interaction k,
  double t, {
  Offset center = Offset.zero,
}) {
  final out = <Particle>[];
  final kind = switch (k) {
    Interaction.dance => 'note',
    Interaction.spinRound => 'note',
    Interaction.highFive => 'star',
    Interaction.twirl => 'star',
    Interaction.jump => 'star',
    Interaction.cheer => 'star',
    Interaction.bow => 'star',
    Interaction.wave => 'heart',
    Interaction.liftSpin => 'star',
    Interaction.boop => 'star',
    _ => 'heart',
  };
  final start = switch (k) {
    Interaction.hug => 1.9,
    Interaction.kiss => 2.6,
    Interaction.cuddle => 2.4,
    Interaction.highFive => 2.4,
    Interaction.backHug || Interaction.forehead || Interaction.cheek => 2.2,
    Interaction.holdHands || Interaction.heart => 1.8,
    Interaction.boop || Interaction.whisper || Interaction.liftSpin => 2.1,
    Interaction.bridal || Interaction.piggyback => 2.8,
    _ => 0.4,
  };
  final every = switch (k) {
    Interaction.kiss => 0.22,
    Interaction.blowKiss => 0.25,
    Interaction.cheer => 0.2,
    Interaction.dance || Interaction.spinRound => 0.3,
    _ => 0.35,
  };
  const life = 1.5;
  for (var i = 0; i < 46; i++) {
    final born = start + i * every;
    if (born > k.seconds) break;
    final age = (t - born) / life;
    if (age < 0 || age > 1) continue;
    final r = math.sin(i * 12.9898) * 43758.5453;
    final f = r - r.floor();
    out.add(
      Particle(
        kind,
        V3(
          center.dx + (f - 0.5) * 1.6,
          2.5 + (f * 7 % 1) * 0.6,
          center.dy + (f * 3 % 1 - 0.5) * 0.5,
        ),
        age,
      ),
    );
  }
  return out;
}
