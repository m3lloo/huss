import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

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
  bow('Bow', Icons.accessibility_new_rounded, 3.6, 'bowed to');

  const Interaction(this.label, this.icon, this.seconds, this.verb);

  final String label;
  final IconData icon;
  final double seconds;

  /// "Mello hugged you", for the toast.
  final String verb;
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

  /// Head tipped, nodded and turned; eyes closed; where they look.
  final double roll, nod, turn, blink, look;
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
    this.blink = 0,
  });

  final Offset? at;
  final double? face;
  final double arms, jump, tilt, lean, bend, mouth, reach, leftArm, rightArm;
  final double wrap, sit, swing, foot, roll, nod, blink;
}

/// The poses of both characters [t] seconds into [k]. Both start from where
/// they stand ([meFrom], [partnerFrom]; dx is x, dy is z), walk to each other,
/// do the thing, then walk back. [meLeft] says whether I am on the left of the
/// screen. [seats] are used for a cuddle. They meet half way, or at [meetAt].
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
}) {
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

  // How far apart they stand for each kind, so bodies touch but never cross.
  final gap = switch (k) {
    Interaction.hug => 0.64,
    Interaction.kiss => 0.86,
    Interaction.dance => 1.25,
    Interaction.highFive => 1.55,
    Interaction.headPat => 1.15,
    Interaction.spinRound => 1.75,
    _ => 0.0,
  };
  Offset meTo = meFrom, partnerTo = partnerFrom;
  var meFinal = faceMe, partnerFinal = facePartner;
  var seatMe = 0.0, seatP = 0.0;
  if (!stays) {
    meTo = mid - dir * (gap / 2);
    partnerTo = mid + dir * (gap / 2);
  }
  if (k == Interaction.cuddle) {
    if (seats != null) {
      meTo = Offset(seats.me.x, seats.me.z);
      partnerTo = Offset(seats.partner.x, seats.partner.z);
      meFinal = seats.me.facing;
      partnerFinal = seats.partner.facing;
      seatMe = seats.me.y;
      seatP = seats.partner.y;
    } else {
      // On the floor, side by side, both turned toward the viewer.
      var side = Offset(-dir.dy, dir.dx);
      if (side.dy < 0) side = -side;
      meTo = mid - dir * 0.7;
      partnerTo = mid + dir * 0.7;
      meFinal = headingOf(Offset.zero, side);
      partnerFinal = meFinal;
    }
  }
  final onSeat = k == Interaction.cuddle && seats != null;

  final inK = _smooth(0, tIn, t);
  final outK = _smooth(dur - tOut, dur - 0.1, t);
  Offset place(Offset from, Offset to) =>
      Offset.lerp(from, to, t < dur - tOut ? inK : 1 - outK)!;

  /// The legs' swing on the way there and back, dying down at both ends.
  double strideFor(Offset from, Offset to) {
    if (stays) return 0;
    final way = (to - from).distance;
    final gone = t < dur - tOut ? inK : outK;
    final settle = (4 * gone * (1 - gone) * 2.2).clamp(0.0, 1.0);
    return strideAt(way * gone) * settle;
  }

  double facingFor(Offset from, Offset to, double fin, double start) {
    if (stays) return turnToward(start, fin, _smooth(0, tIn, t));
    final far = (to - from).distance > 0.05;
    final go = far ? headingOf(from, to) : fin;
    if (t < tIn - 0.4) return turnToward(start, go, _smooth(0, 0.35, t));
    if (t < tIn) return turnToward(go, fin, _smooth(tIn - 0.4, tIn, t));
    if (t < dur - tOut) return fin;
    final back = far ? headingOf(to, from) : fin;
    return turnToward(fin, back, _smooth(dur - tOut, dur - tOut + 0.35, t));
  }

  final meAt = place(meFrom, meTo), pAt = place(partnerFrom, partnerTo);
  final meFace = facingFor(meFrom, meTo, meFinal, meFacing);
  final pFace = facingFor(partnerFrom, partnerTo, partnerFinal, partnerFacing);

  // 0 -> 1 -> 0 over the hold, for the main moment.
  final inHold = h >= 0 && h <= hold;
  double ease(double a, double b) =>
      inHold ? _smooth(a, b, h) * (1 - _smooth(hold - b + a, hold, h)) : 0.0;
  final whole = _pulse(0, dur, t);
  // In-place moves fade in and out as a whole.
  final on = _smooth(0, 0.45, t) * (1 - _smooth(dur - 0.45, dur - 0.02, t));

  Pose pose(
    _Act a,
    Offset at,
    double face,
    double stride,
    double seat,
    double blinkSeed,
  ) {
    final p = a.at ?? at;
    return Pose(
      x: p.dx,
      z: p.dy,
      y: seat * a.sit,
      facing: a.face ?? face,
      arms: a.arms,
      jump: a.jump + stride.abs() * 0.05,
      tilt: a.tilt,
      lean: a.lean + stride.abs() * 0.03,
      bend: a.bend,
      mouth: a.mouth,
      swing: stride + a.swing,
      reach: a.reach,
      leftArm: a.leftArm,
      rightArm: a.rightArm,
      wrap: a.wrap,
      sit: a.sit,
      knee: onSeat ? a.sit : 0,
      foot: a.foot,
      roll: a.roll,
      nod: a.nod,
      blink: math.max(a.blink, blinkAt(t, blinkSeed)),
    );
  }

  final (_Act a, _Act b) = switch (k) {
    Interaction.hug => () {
      final wrap = ease(0.0, 0.8);
      final close = ease(0.5, 1.2);
      final squeeze = _pulse(1.0, 1.7, h) + _pulse(2.0, 2.7, h);
      // They rock together: facing each other, opposite tilts go the same way.
      final rock = math.sin(h * 1.9) * 0.045 * close;
      return (
        _Act(
          reach: 1.04 * wrap,
          wrap: close * 0.95 + 0.05 * squeeze,
          tilt: rock,
          lean: 0.02 * close + 0.012 * squeeze,
          roll: 0.24 * close,
          nod: 0.1 * close,
          blink: close,
        ),
        _Act(
          // One pair of arms over, the other under.
          reach: 0.66 * wrap,
          wrap: close * 0.95 + 0.05 * squeeze,
          tilt: -rock,
          lean: 0.02 * close + 0.012 * squeeze,
          roll: 0.24 * close,
          nod: 0.12 * close,
          blink: close,
          foot: 0.7 * _pulse(1.1, 2.6, h),
        ),
      );
    }(),
    Interaction.kiss => () {
      final hold = ease(0.0, 0.7);
      final near = ease(0.7, 1.35);
      return (
        _Act(
          reach: 0.62 * hold,
          wrap: 0.75 * hold,
          lean: 0.062 * near,
          roll: 0.2 * near,
          nod: 0.06 * near,
          blink: _smooth(0.5, 0.9, near),
        ),
        _Act(
          reach: 0.92 * hold,
          wrap: 0.75 * hold,
          lean: 0.062 * near,
          roll: 0.2 * near,
          nod: -0.04 * near,
          jump: 0.06 * near,
          foot: near,
          blink: _smooth(0.5, 0.9, near),
        ),
      );
    }(),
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
          tilt: -side * (0.05 * snug + breath),
          roll: -side * 0.26 * snug,
          blink: ease(2.2, 2.9),
        ),
        _Act(
          sit: down,
          reach: 0.34 * down,
          wrap: 0.5 * down,
          tilt: side * (0.05 * snug - breath),
          roll: side * 0.3 * snug,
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
      final lift = _smooth(1.5, 1.9, h) * (1 - _smooth(2.9, 3.3, h));
      final twirl = _smooth(1.75, 3.05, h) * 2 * _pi;
      return (
        _Act(
          at: inHold ? at(-1) : null,
          face: inHold ? facing : null,
          reach: (0.72 * (1 - lift) + 1.55 * lift) * hands,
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
          reach: 0.66 * hands * (1 - lift),
          arms: 0.92 * lift,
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
      final up = ease(0.0, 0.6);
      final pat = math.sin(h * 8);
      return (
        _Act(
          reach: (1.42 + 0.07 * pat) * up,
          leftArm: 0,
          wrap: 0.75 * up,
          roll: 0.1 * up,
          jump: 0.1 * up,
          mouth: 0.25 * up,
        ),
        _Act(
          nod: (0.2 + 0.04 * pat) * up,
          roll: 0.07 * math.sin(h * 4) * up,
          bend: 0.06 * up,
          tilt: 0.02 * math.sin(h * 4) * up,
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
  return (
    me: pose(a, meAt, meFace, strideFor(meFrom, meTo), seatMe, 0),
    partner: pose(b, pAt, pFace, -strideFor(partnerFrom, partnerTo), seatP, 1),
  );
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
    _ => 'heart',
  };
  final start = switch (k) {
    Interaction.hug => 1.9,
    Interaction.kiss => 2.6,
    Interaction.cuddle => 2.4,
    Interaction.highFive => 2.4,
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
  for (var i = 0; i < 40; i++) {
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
