import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Offset;

import '../../../domain/models/avatar_config.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';

/// Something cute to do for the camera, frozen in the best moment.
class PhotoPose {
  const PhotoPose(this.name, this.make, {this.air = ''});

  /// How a strip remembers it.
  final String name;

  /// How the two stand, for what they look like; a pose for just one person has
  /// no second.
  final (Pose, Pose?) Function(AvatarConfig a, AvatarConfig? b) make;

  /// What floats around them.
  final String air;

  /// The same with the two of them the other way round.
  PhotoPose get turned => PhotoPose('$name$_round', (a, b) {
    if (b == null) return make(a, b);
    final (p, q) = make(b, a);
    return (q ?? p, p);
  }, air: air);
}

/// After the name of a pose that is the other way round.
const _round = '~';
bool isTurned(String pose) => pose.endsWith(_round);

/// The name without that, to show.
String poseTitle(String pose) =>
    isTurned(pose) ? pose.substring(0, pose.length - 1) : pose;

const _pi = math.pi;

/// The best moment of something they also do in the world, both of them turned
/// by [spin] so that it shows well.
PhotoPose _together(
  String name,
  Interaction k,
  double t, {
  String air = '',
  double spin = 0,
}) => PhotoPose(name, (a, b) {
  final p = posesFor(
    k,
    t,
    meFrom: const Offset(-1.1, 0),
    partnerFrom: const Offset(1.1, 0),
    meLeft: true,
    room: b == null ? 0 : roomFor(k, a, b),
  );
  final (c, d) = (math.cos(spin), math.sin(spin));
  Pose round(Pose q) =>
      q.at(q.x * c + q.z * d, q.z * c - q.x * d, q.facing + spin);
  return (round(p.me), round(p.partner));
}, air: air);

/// Everything to do together. The names are kept in the gallery, so they never
/// change.
final photoPoses = <PhotoPose>[
  _together('A big hug', Interaction.hug, 3.5, air: 'heart'),
  _together('A kiss', Interaction.kiss, 3.1, air: 'heart'),
  PhotoPose(
    'Peace',
    (_, _) => const (
      Pose(
        tuckRight: 1,
        x: -.84,
        z: 0,
        facing: .12,
        arms: .82,
        rightArm: 0,
        roll: -.2,
        tilt: -.05,
        mouth: .5,
      ),
      Pose(
        tuckLeft: 1,
        x: .84,
        z: 0,
        facing: -.12,
        arms: .82,
        leftArm: 0,
        roll: .2,
        tilt: .05,
        blink: 1,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Too cool',
    (_, _) => const (
      Pose(x: -.56, z: 0, facing: -1.0, reach: .85, wrap: 1, turn: .5),
      Pose(x: .56, z: 0, facing: 1.0, reach: .85, wrap: 1, turn: -.5),
    ),
  ),
  PhotoPose(
    'One big heart',
    (_, _) => const (
      Pose(
        x: -1.02,
        z: 0,
        facing: 0,
        arms: .86,
        leftArm: 0,
        roll: -.15,
        blink: 1,
      ),
      Pose(
        x: 1.02,
        z: 0,
        facing: 0,
        arms: .86,
        rightArm: 0,
        roll: .15,
        blink: 1,
      ),
    ),
    air: 'heart',
  ),
  _together('Piggyback', Interaction.piggyback, 5, spin: .2),
  PhotoPose(
    'Jump',
    (_, _) => const (
      Pose(
        x: -.9,
        z: 0,
        facing: .2,
        arms: .9,
        rightArm: 0,
        tuckRight: .6,
        jump: 1.5,
        swing: .6,
        mouth: .9,
      ),
      Pose(
        x: .9,
        z: 0,
        facing: -.2,
        arms: .9,
        leftArm: 0,
        tuckLeft: .6,
        jump: 1.2,
        swing: -.6,
        mouth: .9,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Silly faces',
    (_, _) => const (
      Pose(
        x: -.92,
        z: .1,
        facing: .1,
        tilt: .16,
        roll: .4,
        mouth: 1,
        arms: .45,
        rightArm: .3,
      ),
      Pose(
        x: .92,
        z: -.1,
        facing: -.1,
        tilt: -.12,
        roll: -.45,
        mouth: 1,
        blink: 1,
        arms: .6,
        leftArm: .3,
      ),
    ),
  ),
  PhotoPose(
    'Nose to nose',
    (_, _) => const (
      Pose(
        x: -.62,
        z: 0,
        facing: _pi / 2 - .25,
        lean: .07,
        handLeft: V3(-.62, 1.2, .3),
        handRight: V3(.62, 1.2, .3),
        grip: 1,
        blink: 1,
      ),
      Pose(
        x: .62,
        z: 0,
        facing: -_pi / 2 + .25,
        lean: .07,
        handLeft: V3(-.62, 1.2, .24),
        handRight: V3(.62, 1.2, .24),
        grip: 1,
        blink: 1,
      ),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Side by side',
    (_, _) => const (
      Pose(
        tuckRight: 1,
        x: -.8,
        z: 0,
        facing: -.34,
        sit: 1,
        roll: -.24,
        blink: 1,
        turn: .3,
      ),
      Pose(tuckLeft: 1, x: .8, z: 0, facing: .34, sit: 1, roll: .24, turn: -.3),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Surprise',
    (_, _) => const (
      Pose(x: -.55, z: .25, facing: 0, mouth: .5),
      Pose(
        x: .75,
        z: -.25,
        facing: -.1,
        arms: .97,
        leftArm: 0,
        mouth: .8,
        roll: -.12,
      ),
    ),
    air: 'star',
  ),
  _together('Kiss on the cheek', Interaction.cheek, 2.6, air: 'heart'),
  _together('Forehead kiss', Interaction.forehead, 2.9, air: 'heart'),
  _together('Back hug', Interaction.backHug, 3.4, air: 'heart'),
  _together('Bride carry', Interaction.bridal, 5, spin: .3, air: 'heart'),
  _together('Up in the air', Interaction.liftSpin, 2.6, spin: .9, air: 'star'),
  PhotoPose(
    'Hand in hand',
    (_, _) => const (
      Pose(
        x: -.92,
        z: 0,
        facing: .12,
        roll: -.14,
        handRight: V3(.68, 1.16, .16),
        grip: 1,
      ),
      Pose(
        x: .92,
        z: 0,
        facing: -.12,
        roll: .14,
        blink: 1,
        handLeft: V3(-.68, 1.16, .16),
        grip: 1,
      ),
    ),
    air: 'heart',
  ),
  _together('Boop', Interaction.boop, 2.3, spin: -.25),
  _together('Head pat', Interaction.headPat, 2.6),
  _together('Tell me a secret', Interaction.whisper, 3),
  _together('High five', Interaction.highFive, 2.75, air: 'star'),
  _together('Slow dance', Interaction.dance, 2.4, air: 'heart'),
  PhotoPose(
    'Heads together',
    (_, _) => const (
      Pose(
        tuckRight: 1,
        tilt: -.05,
        x: -.84,
        z: 0,
        facing: .06,
        roll: -.3,
        blink: 1,
      ),
      Pose(
        tuckLeft: 1,
        tilt: .05,
        x: .84,
        z: 0,
        facing: -.06,
        roll: .3,
        blink: 1,
      ),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Selfie',
    (_, _) => const (
      Pose(
        tuckRight: 1,
        x: -.8,
        z: .1,
        facing: .1,
        roll: -.16,
        mouth: .5,
        handLeft: V3(-.62, 2.3, .62),
        grip: 1,
      ),
      Pose(
        tuckLeft: 1,
        x: .76,
        z: -.12,
        facing: -.08,
        arms: .82,
        leftArm: 0,
        roll: .24,
        mouth: .6,
      ),
    ),
  ),
  PhotoPose(
    'Squishy cheeks',
    (_, _) => const (
      Pose(
        x: -.43,
        z: 0,
        facing: _pi / 2 - .12,
        handLeft: V3(-.3, 2.3, .6),
        handRight: V3(.3, 2.3, .6),
        grip: 1,
        mouth: .4,
      ),
      Pose(x: .43, z: 0, facing: -_pi / 2 + .5, blink: 1, mouth: .3),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Bunny ears',
    (_, _) => const (
      Pose(
        x: -.5,
        z: -.62,
        y: .22,
        facing: .05,
        mouth: .7,
        roll: .1,
        handRight: V3(.9, 2.6, .3),
        grip: 1,
      ),
      Pose(x: .42, z: .2, facing: -.1, roll: .1, mouth: .2),
    ),
  ),
  PhotoPose(
    'So shy',
    (_, _) => const (
      Pose(
        x: -.86,
        z: 0,
        facing: .2,
        roll: -.16,
        blink: 1,
        handLeft: V3(-.32, 2.2, .24),
        handRight: V3(.32, 2.2, .24),
        grip: 1,
      ),
      Pose(
        x: .86,
        z: 0,
        facing: -.2,
        roll: .16,
        handLeft: V3(-.32, 2.2, .24),
        handRight: V3(.32, 2.2, .24),
        grip: 1,
      ),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Two little cats',
    (_, _) => const (
      Pose(
        x: -.98,
        z: 0,
        facing: .1,
        roll: -.2,
        mouth: .3,
        handLeft: V3(-.42, 2.0, .46),
        handRight: V3(.42, 2.0, .46),
        grip: 1,
      ),
      Pose(
        x: .98,
        z: 0,
        facing: -.1,
        roll: .2,
        blink: 1,
        handLeft: V3(-.42, 2.0, .46),
        handRight: V3(.42, 2.0, .46),
        grip: 1,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Peekaboo',
    (_, _) => const (
      Pose(
        x: -.82,
        z: 0,
        facing: .1,
        handLeft: V3(-.18, 2.34, .34),
        handRight: V3(.18, 2.34, .34),
        grip: 1,
        mouth: .5,
      ),
      Pose(x: 1.0, z: 0, facing: -.35, arms: .5, mouth: .9),
    ),
  ),
  PhotoPose(
    'Sweet dreams',
    (_, _) => const (
      Pose(
        tuckRight: 1,
        x: -.82,
        z: 0,
        facing: .1,
        roll: -.32,
        blink: 1,
        handLeft: V3(-.12, 1.72, .42),
        handRight: V3(.12, 1.72, .42),
        grip: 1,
      ),
      Pose(tuckLeft: 1, x: .78, z: -.05, facing: -.1, roll: .3, blink: 1),
    ),
  ),
  PhotoPose(
    'Shall we dance',
    (_, _) => const (
      Pose(
        x: -.98,
        z: 0,
        facing: 1.0,
        bend: .42,
        handRight: V3(.42, 1.55, .66),
        grip: 1,
      ),
      Pose(
        x: .72,
        z: 0,
        facing: -.7,
        roll: .12,
        mouth: .4,
        handLeft: V3(-.3, 2.18, .26),
        handRight: V3(.3, 2.18, .26),
        grip: 1,
      ),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Strong team',
    (_, _) => const (
      Pose(
        x: -1.12,
        z: 0,
        facing: .1,
        mouth: .5,
        handLeft: V3(-.86, 2.42, .16),
        handRight: V3(.86, 2.42, .16),
        grip: 1,
      ),
      Pose(
        x: 1.12,
        z: 0,
        facing: -.1,
        blink: 1,
        handLeft: V3(-.86, 2.42, .16),
        handRight: V3(.86, 2.42, .16),
        grip: 1,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Flying kisses',
    (_, _) => const (
      Pose(
        x: -1.0,
        z: 0,
        facing: .5,
        roll: -.1,
        blink: 1,
        handRight: V3(.34, 1.92, .52),
        grip: 1,
      ),
      Pose(
        x: 1.0,
        z: 0,
        facing: -.5,
        roll: .1,
        blink: 1,
        handLeft: V3(-.34, 1.92, .52),
        grip: 1,
      ),
    ),
    air: 'heart',
  ),
];

/// The same for one person alone; none has a name like one of [photoPoses].
final soloPoses = <PhotoPose>[
  PhotoPose(
    'Hello there',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .1, arms: .95, leftArm: 0, roll: .1, mouth: .5),
      null,
    ),
  ),
  PhotoPose(
    'Superstar',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: 0, arms: .92, roll: -.12, mouth: .7),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Cool as ice',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .7, reach: .85, wrap: 1, turn: -.5, tilt: -.05),
      null,
    ),
  ),
  PhotoPose(
    'Jump for joy',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .1, arms: .9, jump: 1.5, swing: .6, mouth: .9),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'A wink',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: -.15,
        arms: .72,
        rightArm: 0,
        roll: .24,
        blink: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'All the love',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: 0, reach: .62, wrap: 1, nod: .06, blink: 1),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Silly me',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .1,
        tilt: .16,
        roll: .42,
        mouth: 1,
        arms: .5,
        swing: .3,
      ),
      null,
    ),
  ),
  PhotoPose(
    'Sitting pretty',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .62, sit: 1, turn: -.4, roll: .1, mouth: .3),
      null,
    ),
  ),
  PhotoPose(
    'Ta-da',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .2, arms: .55, lean: .08, mouth: .8),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Dance move',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: -.3,
        arms: .9,
        rightArm: .35,
        swing: -.7,
        roll: -.2,
        tilt: .08,
        mouth: .4,
      ),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Flower face',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: 0,
        roll: .12,
        mouth: .3,
        handLeft: V3(-.2, 1.86, .4),
        handRight: V3(.2, 1.86, .4),
        grip: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Little cat',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .1,
        roll: -.22,
        blink: 1,
        handLeft: V3(-.42, 2.0, .46),
        handRight: V3(.42, 2.0, .46),
        grip: 1,
      ),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Blushing',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: 0,
        roll: .16,
        blink: 1,
        handLeft: V3(-.32, 2.2, .24),
        handRight: V3(.32, 2.2, .24),
        grip: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Guess who',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: 0,
        mouth: .6,
        handLeft: V3(-.18, 2.34, .34),
        handRight: V3(.18, 2.34, .34),
        grip: 1,
      ),
      null,
    ),
  ),
  PhotoPose(
    'Heart hands',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: 0,
        mouth: .3,
        handLeft: V3(-.1, 1.72, .5),
        handRight: V3(.1, 1.72, .5),
        grip: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Deep in thought',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .3,
        nod: -.12,
        roll: .1,
        handRight: V3(.1, 1.99, .36),
        handLeft: V3(-.1, 1.5, .42),
        grip: 1,
      ),
      null,
    ),
  ),
  PhotoPose(
    'Yes, captain',
    (_, _) => const (
      Pose(x: 0, z: 0, facing: .1, handRight: V3(.52, 2.46, .16), grip: 1),
      null,
    ),
  ),
  PhotoPose(
    'Catch my kiss',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: -.2,
        roll: .12,
        blink: 1,
        handRight: V3(.36, 1.94, .52),
        grip: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Super strong',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: 0,
        mouth: .5,
        handLeft: V3(-.86, 2.42, .16),
        handRight: V3(.86, 2.42, .16),
        grip: 1,
      ),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Nap time',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .1,
        roll: .34,
        blink: 1,
        handLeft: V3(-.02, 1.98, .34),
        handRight: V3(.18, 1.96, .34),
        grip: 1,
      ),
      null,
    ),
  ),
  PhotoPose(
    'On the runway',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .5,
        turn: -.35,
        swing: .35,
        handLeft: V3(-.56, 1.2, .1),
        handRight: V3(.56, 1.2, .1),
        grip: 1,
      ),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Take a bow',
    (_, _) => const (
      Pose(
        x: 0,
        z: 0,
        facing: .5,
        bend: .5,
        handRight: V3(.1, 1.45, .45),
        handLeft: V3(-1.2, 1.6, -.2),
        grip: 1,
      ),
      null,
    ),
  ),
];

final _named = {
  for (final p in [...photoPoses, ...soloPoses]) p.name: p,
};

/// The pose a strip remembers as [name].
PhotoPose poseNamed(String name) {
  final p = _named[poseTitle(name)];
  if (p == null) return readyPose;
  return isTurned(name) ? p.turned : p;
}

/// How they stand before the flash.
final readyPose = PhotoPose(
  'Ready',
  (_, _) => const (
    Pose(x: -.98, z: 0, facing: .15),
    Pose(x: .98, z: 0, facing: -.15),
  ),
);

/// How one person stands before the flash.
final readySolo = PhotoPose(
  'Ready',
  (_, _) => const (Pose(x: 0, z: 0, facing: 0), null),
);
