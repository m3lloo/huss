import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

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
    this.mouth = 0,
    this.swing = 0,
    this.reach = 0,
    this.sit = 0,
    this.foot = 0,
  });

  final double x, z, y, facing, arms, jump, tilt, mouth;

  /// Walking stride, arms reaching forward, sitting, a raised foot.
  final double swing, reach, sit, foot;
}

/// The painted character for [p].
Actor actorOf(Pose p, AvatarConfig config, {bool asleep = false}) => Actor(
  config: config,
  pos: V3(p.x, p.y, p.z),
  facing: p.facing,
  arms: p.arms,
  jump: p.jump,
  tilt: p.tilt,
  mouth: p.mouth,
  swing: p.swing,
  reach: p.reach,
  sit: p.sit,
  foot: p.foot,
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

/// The shortest way round from angle [a] to angle [b], [k] of the way there.
double turnToward(double a, double b, double k) {
  var d = (b - a) % (2 * _pi);
  if (d > _pi) d -= 2 * _pi;
  if (d < -_pi) d += 2 * _pi;
  return a + d * k.clamp(0.0, 1.0);
}

/// Which way a step from [a] to [b] faces (0 looks toward +z).
double headingOf(Offset a, Offset b) => math.atan2(b.dx - a.dx, b.dy - a.dy);

/// Dreamy hold time at each end of a walk.
const _walkIn = 1.5;
const _walkOut = 1.3;

/// The poses of both characters [t] seconds into [k]. Both start from where
/// they stand ([meFrom], [partnerFrom]; dx is x, dy is z), walk to each other,
/// do the thing, then walk back. [meLeft] says whether I am on the left of the
/// screen, so leaning goes the right way. [seats] are used for a cuddle.
({Pose me, Pose partner}) posesFor(
  Interaction k,
  double t, {
  required Offset meFrom,
  required Offset partnerFrom,
  required bool meLeft,
  ({Seat me, Seat partner})? seats,
  double meFacing = 0.55,
  double partnerFacing = -0.55,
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
  final lean = meLeft ? 1.0 : -1.0;

  var d = partnerFrom - meFrom;
  if (d.distance < 0.2) d = const Offset(1, 0);
  final dir = d / d.distance;
  var mid = (meFrom + partnerFrom) / 2;
  mid = Offset(mid.dx.clamp(-2.9, 2.9), mid.dy.clamp(-2.9, 2.9));
  final faceMe = headingOf(Offset.zero, dir);
  final facePartner = faceMe + _pi;

  // Spots and distance apart for each kind.
  final gap = switch (k) {
    Interaction.hug => 0.62,
    Interaction.kiss => 0.5,
    Interaction.cuddle => 0.7,
    Interaction.dance => 1.1,
    Interaction.highFive => 2.4,
    Interaction.headPat => 0.9,
    Interaction.spinRound => 1.3,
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
      // On the floor, side by side, looking the same way.
      final side = Offset(-dir.dy, dir.dx);
      meTo = mid - side * 0 - dir * 0.36;
      partnerTo = mid + dir * 0.36;
      meFinal = headingOf(Offset.zero, side);
      partnerFinal = meFinal;
    }
  }

  // Walking in, standing there, walking out.
  Offset place(Offset from, Offset to) {
    if (t < tIn) return Offset.lerp(from, to, _smooth(0, tIn, t))!;
    if (t > dur - tOut) {
      return Offset.lerp(to, from, _smooth(dur - tOut, dur, t))!;
    }
    return to;
  }

  final walkingIn = t < tIn - 0.2;
  final walkingOut = t > dur - tOut && t < dur - 0.15;
  final stride = (walkingIn || walkingOut) && !stays
      ? math.sin(t * 11) * 0.9
      : 0.0;

  double facingFor(
    Offset from,
    Offset to,
    double fin,
    double start,
    double hold2,
  ) {
    if (stays) return turnToward(start, fin, _smooth(0, tIn, t));
    final go = (to - from).distance < 0.05 ? fin : headingOf(from, to);
    if (t < tIn - 0.4) return turnToward(start, go, _smooth(0, 0.35, t));
    if (t < tIn) return turnToward(go, fin, _smooth(tIn - 0.4, tIn, t));
    if (t < dur - tOut) return fin;
    final back = (to - from).distance < 0.05 ? fin : headingOf(to, from);
    return turnToward(fin, back, _smooth(dur - tOut, dur - tOut + 0.35, t));
  }

  final mePos = place(meFrom, meTo);
  final pPos = place(partnerFrom, partnerTo);
  final meFace = facingFor(meFrom, meTo, meFinal, meFacing, h);
  final pFace = facingFor(
    partnerFrom,
    partnerTo,
    partnerFinal,
    partnerFacing,
    h,
  );

  // 0 -> 1 -> 0 over the hold, for the main moment.
  final inHold = h >= 0 && h <= hold;
  double ease(double a, double b) =>
      inHold ? _smooth(a, b, h) * (1 - _smooth(hold - b + a, hold, h)) : 0.0;

  Pose me({
    double arms = 0,
    double jump = 0,
    double tilt = 0,
    double mouth = 0,
    double reach = 0,
    double sit = 0,
    double foot = 0,
    Offset? at,
    double? face,
  }) {
    final p = at ?? mePos;
    return Pose(
      x: p.dx,
      z: p.dy,
      y: seatMe * sit,
      facing: face ?? meFace,
      arms: arms,
      jump: jump + (stride.abs() > 0.05 ? stride.abs() * 0.03 : 0),
      tilt: tilt,
      mouth: mouth,
      swing: stride,
      reach: reach,
      sit: sit,
      foot: foot,
    );
  }

  Pose partner({
    double arms = 0,
    double jump = 0,
    double tilt = 0,
    double mouth = 0,
    double reach = 0,
    double sit = 0,
    double foot = 0,
    Offset? at,
    double? face,
  }) {
    final p = at ?? pPos;
    return Pose(
      x: p.dx,
      z: p.dy,
      y: seatP * sit,
      facing: face ?? pFace,
      arms: arms,
      jump: jump + (stride.abs() > 0.05 ? stride.abs() * 0.03 : 0),
      tilt: tilt,
      mouth: mouth,
      swing: -stride,
      reach: reach,
      sit: sit,
      foot: foot,
    );
  }

  switch (k) {
    case Interaction.hug:
      final wrap = ease(0.0, 0.9);
      final squeeze = math.sin(h * 4.2) * 0.5 + 0.5;
      final rock = math.sin(h * 1.9) * 0.05 * wrap;
      return (
        me: me(
          reach: 0.82 * wrap + 0.06 * squeeze * wrap,
          arms: 0.12 * wrap,
          tilt: lean * (0.06 * wrap + rock),
          jump: 0.04 * wrap,
        ),
        partner: partner(
          reach: 0.82 * wrap + 0.06 * squeeze * wrap,
          arms: 0.12 * wrap,
          tilt: -lean * (0.06 * wrap + rock),
          jump: 0.04 * wrap,
        ),
      );
    case Interaction.kiss:
      final lift = ease(0.0, 0.8);
      final smooch = ease(0.9, 1.5);
      return (
        me: me(
          reach: 0.34 * lift,
          arms: 0.08 * lift,
          tilt: lean * 0.17 * smooch,
          jump: 0.05 * smooch,
          mouth: smooch,
        ),
        partner: partner(
          reach: 0.34 * lift,
          arms: 0.08 * lift,
          tilt: -lean * 0.17 * smooch,
          jump: 0.05 * smooch,
          foot: smooch,
          mouth: smooch,
        ),
      );
    case Interaction.cuddle:
      final down = ease(0.0, 0.9);
      final nuzzle = math.sin(h * 1.7) * 0.03 * down;
      return (
        me: me(
          sit: down,
          reach: 0.22 * down,
          tilt: lean * (0.13 * down + nuzzle),
        ),
        partner: partner(
          sit: down,
          reach: 0.22 * down,
          tilt: -lean * (0.13 * down + nuzzle),
        ),
      );
    case Interaction.dance || Interaction.spinRound:
      final spinning = k == Interaction.spinRound;
      final on = ease(0.0, 0.7);
      final a = inHold ? h * (spinning ? 2.6 : 1.5) : 0.0;
      final r = gap / 2;
      Offset at(double sgn) =>
          mid +
          Offset(
                dir.dx * math.cos(a) - dir.dy * math.sin(a),
                dir.dx * math.sin(a) + dir.dy * math.cos(a),
              ) *
              (sgn * r);
      final meAt = inHold ? Offset.lerp(mePos, at(-1), on)! : mePos;
      final pAt = inHold ? Offset.lerp(pPos, at(1), on)! : pPos;
      final beat = math.sin(h * (spinning ? 9 : 7));
      final dirNow = pAt - meAt;
      final fm = inHold ? headingOf(Offset.zero, dirNow) : meFace;
      return (
        me: me(
          at: meAt,
          face: fm,
          reach: (spinning ? 0.6 : 0.32) * on,
          arms: 0.28 * on * (0.5 + 0.5 * beat),
          jump: beat.abs() * (spinning ? 0.12 : 0.26) * on,
          tilt: lean * beat * (spinning ? 0.16 : 0.09) * on,
        ),
        partner: partner(
          at: pAt,
          face: inHold ? fm + _pi : pFace,
          reach: (spinning ? 0.6 : 0.32) * on,
          arms: 0.28 * on * (0.5 - 0.5 * beat),
          jump:
              (math.sin(h * (spinning ? 9 : 7) + _pi / 2)).abs() *
              (spinning ? 0.12 : 0.26) *
              on,
          tilt: -lean * beat * (spinning ? 0.16 : 0.09) * on,
        ),
      );
    case Interaction.highFive:
      final up = ease(0.0, 0.5);
      final smack = inHold
          ? _smooth(1.0, 1.15, h) * (1 - _smooth(1.35, 1.7, h))
          : 0.0;
      return (
        me: me(
          arms: 0.25 + 0.6 * up * (0.6 + 0.4 * smack),
          reach: 0.5 * up,
          jump: 0.3 * smack,
        ),
        partner: partner(
          arms: 0.25 + 0.6 * up * (0.6 + 0.4 * smack),
          reach: 0.5 * up,
          jump: 0.3 * smack,
        ),
      );
    case Interaction.twirl:
      final spin = _smooth(0.3, dur - 0.3, t) * _pi * 4;
      final up = math.sin(_smooth(0.3, dur - 0.3, t) * _pi) * 0.34;
      final on = math.sin(_smooth(0.0, dur, t) * _pi).clamp(0.0, 1.0);
      return (
        me: me(face: meFace + spin, arms: 0.55 * on, jump: up),
        partner: partner(face: pFace - spin, arms: 0.55 * on, jump: up),
      );
    case Interaction.wave:
      final w = math.sin(t * 9) * 0.5 + 0.5;
      final on = math.sin(_smooth(0.0, dur, t) * _pi).clamp(0.0, 1.0);
      return (
        me: me(arms: (0.45 + 0.3 * w) * on, jump: 0.03),
        partner: partner(arms: (0.45 + 0.3 * (1 - w)) * on, jump: 0.03),
      );
    case Interaction.jump:
      final hop = math.sin(t * 8).abs();
      final on = math.sin(_smooth(0.0, dur, t) * _pi).clamp(0.0, 1.0);
      return (
        me: me(jump: hop * 0.5 * on, arms: 0.4 * on, mouth: on),
        partner: partner(
          jump: math.sin(t * 8 + 0.6).abs() * 0.5 * on,
          arms: 0.4 * on,
          mouth: on,
        ),
      );
    case Interaction.cheer:
      final pump = math.sin(t * 7) * 0.5 + 0.5;
      final on = math.sin(_smooth(0.0, dur, t) * _pi).clamp(0.0, 1.0);
      return (
        me: me(
          arms: (0.75 + 0.25 * pump) * on,
          jump: pump * 0.22 * on,
          mouth: on,
        ),
        partner: partner(
          arms: (0.75 + 0.25 * (1 - pump)) * on,
          jump: (1 - pump) * 0.22 * on,
          mouth: on,
        ),
      );
    case Interaction.blowKiss:
      final on = math.sin(_smooth(0.0, dur, t) * _pi).clamp(0.0, 1.0);
      final blow = (math.sin(t * 3.2) * 0.5 + 0.5) * on;
      return (
        me: me(
          arms: 0.5 * on,
          reach: 0.25 * blow,
          mouth: blow,
          tilt: lean * 0.06 * blow,
        ),
        partner: partner(
          arms: 0.5 * on,
          reach: 0.25 * (1 - blow) * on,
          mouth: 1 - blow,
          tilt: -lean * 0.06 * (1 - blow),
          jump: 0.05 * on,
        ),
      );
    case Interaction.headPat:
      final up = ease(0.0, 0.6);
      final pat = math.sin(h * 7).abs() * up;
      return (
        me: me(arms: 0.6 * up + 0.12 * pat, reach: 0.55 * up, mouth: up),
        partner: partner(
          tilt: -lean * 0.07 * up,
          jump: 0.03 * up + 0.015 * pat,
          mouth: up,
          foot: up,
        ),
      );
    case Interaction.bow:
      final dip = math.sin(_smooth(0.3, dur - 0.3, t) * _pi);
      return (
        me: me(tilt: lean * 0.32 * dip, arms: 0.1 * dip, jump: -0.04 * dip),
        partner: partner(
          tilt: -lean * 0.32 * dip,
          arms: 0.1 * dip,
          jump: -0.04 * dip,
        ),
      );
  }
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
          2.6 + (f * 7 % 1) * 0.6,
          center.dy + (f * 3 % 1 - 0.5) * 0.5,
        ),
        age,
      ),
    );
  }
  return out;
}
