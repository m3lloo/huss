import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart' show V3;
import '../../../core/widgets/blocky_character.dart'
    show BlockyCharacterPainter, blinkAt;
import '../room/room_choreo.dart';

/// What somebody is busy with, on or at a thing.
enum Doing {
  sit,
  lie,
  soak,
  shower,
  wash,
  cook,
  type,
  play,
  drum,
  sing,
  paint,
  run,
  lift,
  stretch,
  dance,
  read,
  admire,
  fish,
  swing,
  ride,
}

/// A counter where something can be bought or chosen.
enum Panel {
  kitchen,
  grocery,
  hiromitsu,
  cafe,
  snacks,
  icecream,
  candy,
  popcorn,
  churros,
  drinks,
  grill,
  tickets,
  cinema,
  outfits,
  furniture,
  arcade,
  booth,
  wish,
  prize,
  rides,
}

/// What a thing is for. [seats] are spots on it (x sideways, y up, z forward);
/// without any you stand in front of it.
class Use {
  const Use(
    this.label,
    this.icon, {
    this.doing,
    this.panel,
    this.seats = const [],
    this.face = 0,
    this.task,
    this.done,
    this.roomy = false,
    this.stretched = false,
  });

  final String label;
  final IconData icon;
  final Doing? doing;
  final Panel? panel;
  final List<V3> seats;

  /// Which way you face on a seat, from the thing's own front.
  final double face;

  /// The daily task it counts for.
  final String? task;

  /// Shown while you are at it.
  final String? done;

  /// A ride to lean back in, with nothing to hold on to.
  final bool roomy;

  /// A ride to sit on flat, legs straight ahead.
  final bool stretched;
}

const _pi = math.pi;
const _sit = Icons.event_seat_rounded;

const _seat = Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .74, .1)]);

const usesOf = <String, Use>{
  // Your own furniture.
  'sofa': Use(
    'Sit',
    Icons.weekend_rounded,
    doing: Doing.sit,
    seats: [V3(-.77, .72, .16), V3(.77, .72, .16)],
  ),
  'bed': Use(
    'Lie down',
    Icons.bed_rounded,
    doing: Doing.lie,
    seats: [V3(-1.05, 1.13, 1.42), V3(1.05, 1.13, 1.42)],
  ),
  'beanbag': Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .7, .1)]),
  'armchair': Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .68, .15)]),
  'piano': Use('Play', Icons.piano_rounded, doing: Doing.play, task: 'music'),
  'arcade': Use('Play', Icons.sports_esports_rounded, panel: Panel.arcade),
  'telescope': Use(
    'Look at the stars',
    Icons.auto_awesome_rounded,
    doing: Doing.admire,
    task: 'stars',
  ),
  'fridge': Use('Cook', Icons.soup_kitchen_rounded, panel: Panel.kitchen),
  'tv': Use('Watch', Icons.tv_rounded, doing: Doing.admire),
  // The house.
  'stove': Use('Cook', Icons.soup_kitchen_rounded, panel: Panel.kitchen),
  'bigfridge': Use(
    'Open the fridge',
    Icons.kitchen_rounded,
    panel: Panel.kitchen,
  ),
  'sinkunit': Use(
    'Wash up',
    Icons.water_drop_rounded,
    doing: Doing.wash,
    done: 'Squeaky clean',
  ),
  'chair': _seat,
  'chairred': _seat,
  'chairmint': _seat,
  'stool': Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .9, .05)]),
  'toilet': Use(
    'Sit',
    Icons.wc_rounded,
    doing: Doing.sit,
    seats: [V3(0, .7, .1)],
    done: 'No peeking!',
  ),
  'bathtub': Use(
    'Take a bath',
    Icons.bathtub_rounded,
    doing: Doing.soak,
    seats: [V3(-.88, .32, 0), V3(.2, .32, 0)],
    face: _pi / 2,
    task: 'relax',
    done: 'Bubbles everywhere',
  ),
  'shower': Use(
    'Take a shower',
    Icons.shower_rounded,
    doing: Doing.shower,
    seats: [V3(0, .12, .05)],
    done: 'La la la',
  ),
  'vanity': Use(
    'Freshen up',
    Icons.face_retouching_natural_rounded,
    doing: Doing.wash,
    done: 'Looking good',
  ),
  'dresser': Use(
    'Try an outfit',
    Icons.checkroom_rounded,
    panel: Panel.outfits,
  ),
  'wardrobe': Use(
    'Try an outfit',
    Icons.checkroom_rounded,
    panel: Panel.outfits,
  ),
  'bigbed': Use(
    'Lie down',
    Icons.bed_rounded,
    doing: Doing.lie,
    seats: [V3(-1.06, 1.1, 1.45), V3(1.06, 1.1, 1.45)],
    done: 'Five more minutes',
  ),
  'guestbed': Use(
    'Lie down',
    Icons.bed_rounded,
    doing: Doing.lie,
    seats: [V3(0, 1.13, 1.42)],
    done: 'Nap time',
  ),
  'gamechair': Use(
    'Use the computer',
    Icons.computer_rounded,
    doing: Doing.type,
    seats: [V3(0, .74, .05)],
    task: 'computer',
    done: 'One more round',
  ),
  'bigscreen': Use(
    'Game night',
    Icons.sports_esports_rounded,
    panel: Panel.arcade,
  ),
  'arcade2': Use('Play', Icons.sports_esports_rounded, panel: Panel.arcade),
  'dancepad': Use(
    'Dance',
    Icons.music_note_rounded,
    doing: Doing.dance,
    seats: [V3(0, .2, .05)],
    task: 'dance',
    done: 'Perfect! Perfect!',
  ),
  'pooltable': Use(
    'Play pool',
    Icons.sports_baseball_rounded,
    doing: Doing.cook,
    done: 'Corner pocket',
  ),
  'tallbooks': Use(
    'Read',
    Icons.menu_book_rounded,
    doing: Doing.read,
    task: 'read',
    done: 'Chapter one',
  ),
  'books': Use(
    'Read',
    Icons.menu_book_rounded,
    doing: Doing.read,
    task: 'read',
    done: 'Chapter one',
  ),
  'readchair': Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .74, .1)]),
  'bench': Use(
    'Play the piano',
    Icons.piano_rounded,
    doing: Doing.play,
    seats: [V3(0, .74, 0)],
    task: 'music',
    done: 'A song for two',
  ),
  'drums': Use(
    'Play the drums',
    Icons.album_rounded,
    doing: Doing.drum,
    seats: [V3(0, .5, -.7)],
    task: 'music',
    done: 'Ba dum tss',
  ),
  'mic': Use(
    'Sing',
    Icons.mic_rounded,
    doing: Doing.sing,
    task: 'music',
    done: 'HUSS HUSS HUSS',
  ),
  'easel': Use(
    'Paint',
    Icons.brush_rounded,
    doing: Doing.paint,
    task: 'paint',
    done: 'A masterpiece',
  ),
  'treadmill': Use(
    'Run',
    Icons.directions_run_rounded,
    doing: Doing.run,
    seats: [V3(0, .25, .1)],
    face: _pi,
    task: 'gym',
    done: 'Keep going',
  ),
  'weights': Use(
    'Lift',
    Icons.fitness_center_rounded,
    doing: Doing.lift,
    task: 'gym',
    done: 'So strong',
  ),
  'yogamat': Use(
    'Stretch',
    Icons.self_improvement_rounded,
    doing: Doing.stretch,
    seats: [V3(0, .05, 0)],
    task: 'gym',
    done: 'Breathe in, breathe out',
  ),
  'hottub': Use(
    'Soak',
    Icons.hot_tub_rounded,
    doing: Doing.soak,
    seats: [V3(-.76, .4, -1.0), V3(.76, .4, -1.0)],
    task: 'relax',
    done: 'This is the life',
  ),
  'sunbed': Use(
    'Lie down',
    Icons.beach_access_rounded,
    doing: Doing.lie,
    seats: [V3(0, .82, 1.4)],
    done: 'Soaking up the sun',
  ),
  'hammock': Use(
    'Swing in it',
    Icons.airline_seat_flat_rounded,
    doing: Doing.sit,
    seats: [V3(0, .95, 0)],
    task: 'relax',
  ),
  'grill': Use(
    'Grill',
    Icons.outdoor_grill_rounded,
    doing: Doing.cook,
    done: 'Smells amazing',
  ),
  'washer': Use(
    'Do the laundry',
    Icons.local_laundry_service_rounded,
    doing: Doing.wash,
    task: 'chores',
    done: 'Fresh and clean',
  ),
  // Shops.
  'checkout': Use(
    'Buy groceries',
    Icons.shopping_cart_rounded,
    panel: Panel.grocery,
  ),
  'veg': Use(
    'Buy groceries',
    Icons.shopping_basket_rounded,
    panel: Panel.grocery,
  ),
  'shopdesk': Use(
    'Matching outfits',
    Icons.checkroom_rounded,
    panel: Panel.outfits,
  ),
  'rack': Use('Try an outfit', Icons.checkroom_rounded, panel: Panel.outfits),
  'catalog': Use('Buy furniture', Icons.chair_rounded, panel: Panel.furniture),
  'claw': Use('Try to win', Icons.smart_toy_rounded, panel: Panel.prize),
  'foodstall': Use('Get a snack', Icons.fastfood_rounded, panel: Panel.snacks),
  'photobooth': Use(
    'Take photos',
    Icons.photo_camera_rounded,
    panel: Panel.booth,
  ),
  'fountain': Use('Make a wish', Icons.auto_awesome_rounded, panel: Panel.wish),
  'ticketbooth': Use(
    'Buy tickets',
    Icons.confirmation_num_rounded,
    panel: Panel.tickets,
  ),
  'popcorn': Use('Get popcorn', Icons.fastfood_rounded, panel: Panel.popcorn),
  'churrostall': Use('Get churros', Icons.cookie_rounded, panel: Panel.churros),
  'drinkstall': Use(
    'Get a cold drink',
    Icons.local_drink_rounded,
    panel: Panel.drinks,
  ),
  'grillstall': Use(
    'Get something grilled',
    Icons.outdoor_grill_rounded,
    panel: Panel.grill,
  ),
  // Sat in by hand (see the cinema), but your partner is looked up here.
  'cineseat': Use(
    'Watch the film',
    Icons.movie_rounded,
    panel: Panel.cinema,
    doing: Doing.sit,
    seats: [V3(0, .74, .1)],
  ),
  'sushibar': Use('Order', Icons.ramen_dining_rounded, panel: Panel.hiromitsu),
  'zabuton': Use('Sit', _sit, doing: Doing.sit, seats: [V3(0, .2, 0)]),
  'cafebar': Use('Order', Icons.local_cafe_rounded, panel: Panel.cafe),
  'boothseat': Use(
    'Sit',
    _sit,
    doing: Doing.sit,
    seats: [V3(-.76, .74, .1), V3(.76, .74, .1)],
  ),
  // Outdoors.
  'parkbench': Use(
    'Sit',
    _sit,
    doing: Doing.sit,
    seats: [V3(-.76, .72, 0), V3(.76, .72, 0)],
    task: 'bench',
  ),
  'swings': Use(
    'Swing',
    Icons.attractions_rounded,
    doing: Doing.swing,
    seats: [V3(-1.18, .78, -.2), V3(1.18, .78, -.2)],
    done: 'Higher!',
  ),
  'pond': Use(
    'Watch the ducks',
    Icons.water_rounded,
    doing: Doing.admire,
    done: 'Quack',
  ),
  'koipond': Use(
    'Watch the koi',
    Icons.water_rounded,
    doing: Doing.admire,
    done: 'So calm',
  ),
  'icecart': Use(
    'Get ice cream',
    Icons.icecream_rounded,
    panel: Panel.icecream,
  ),
  'candystall': Use('Get sweets', Icons.cookie_rounded, panel: Panel.candy),
  'log': Use(
    'Sit by the fire',
    _sit,
    doing: Doing.sit,
    seats: [V3(-.76, .6, 0), V3(.76, .6, 0)],
    task: 'sea',
  ),
  'sandcastle': Use(
    'Build',
    Icons.castle_rounded,
    doing: Doing.cook,
    task: 'sea',
    done: 'Fit for a king',
  ),
  'fishrod': Use(
    'Fish',
    Icons.phishing_rounded,
    doing: Doing.fish,
    task: 'sea',
    done: 'Wait for it...',
  ),
  'balloonstall': Use(
    'Pop balloons',
    Icons.celebration_rounded,
    panel: Panel.prize,
  ),
  // The rides know their own seats (see `rides.dart`).
  'wheelbase': Use(
    'Ride the wheel',
    Icons.attractions_rounded,
    doing: Doing.ride,
    task: 'wheel',
    done: 'You can see everything',
    roomy: true,
  ),
  'coaster': Use(
    'Ride the Comet',
    Icons.rocket_launch_rounded,
    doing: Doing.ride,
    task: 'coaster',
    done: 'Hold on tight!',
  ),
  'carousel': Use(
    'Ride the carousel',
    Icons.attractions_rounded,
    doing: Doing.ride,
    done: 'Giddy up',
  ),
  'pirateship': Use(
    'Ride the pirate ship',
    Icons.sailing_rounded,
    doing: Doing.ride,
    done: 'All aboard!',
  ),
  'droptower': Use(
    'Ride the Star Drop',
    Icons.south_rounded,
    doing: Doing.ride,
    done: 'Do not look down',
  ),
  'flyingchairs': Use(
    'Ride the flying chairs',
    Icons.cyclone_rounded,
    doing: Doing.ride,
    done: 'Up, up and round',
  ),
  'bumpercars': Use(
    'Drive a bumper car',
    Icons.directions_car_rounded,
    doing: Doing.ride,
    done: 'Bump!',
  ),
  'teacups': Use(
    'Spin in a teacup',
    Icons.coffee_rounded,
    doing: Doing.ride,
    done: 'Round and round',
  ),
  'bigslide': Use(
    'Ride the big slide',
    Icons.waves_rounded,
    doing: Doing.ride,
    task: 'slide',
    done: 'Wheeee!',
    stretched: true,
  ),
  'fireworks': Use(
    'Watch the fireworks',
    Icons.celebration_rounded,
    doing: Doing.ride,
    task: 'fireworks',
    done: 'Look up',
    stretched: true,
  ),
  'highstriker': Use('Hit the bell', Icons.gavel_rounded, panel: Panel.prize),
  'ringtoss': Use('Throw rings', Icons.trip_origin_rounded, panel: Panel.prize),
  'duckpond': Use('Hook a duck', Icons.phishing_rounded, panel: Panel.prize),
  'fairboard': Use('Choose a ride', Icons.map_rounded, panel: Panel.rides),
};

/// Which arms to fold in on [seat] of [u], so nobody sits in anybody's arm:
/// the one next to your partner when they are there too ([both]), and both
/// where there is only just room for a body. The rides have their own, see
/// `Ride.tuck`.
({double left, double right}) tuckOn(Use u, int seat, {required bool both}) {
  // In bed they lie at the sides. On the chest they would hide the face.
  if (u.doing == Doing.lie) return (left: 0, right: 0);
  if (u.doing == Doing.swing || u.seats.length != 2) {
    return (left: 0, right: 0);
  }
  final gap = u.seats[(seat + 1) % 2] - u.seats[seat % 2];
  final side = gap.x * math.cos(u.face) - gap.z * math.sin(u.face);
  // One behind the other: a narrow bath.
  if (side.abs() < .3) return (left: 1, right: 1);
  if (!both) return (left: 0, right: 0);
  return (left: side < 0 ? 1 : 0, right: side > 0 ? 1 : 0);
}

/// Somebody at [at] facing [facing], [t] seconds into [d]. [tuckLeft] and
/// [tuckRight] fold an arm in, see [tuckOn]. Lying down, [glance] turns the head
/// to whoever is beside them. [thrill] is how wild a ride is, and on a swing how
/// fast it goes, forward or (below 0) back. [roomy] is for the rides with room and
/// [stretched] for the ones to sit on flat, see [Use].
Pose doingPose(
  Doing d,
  double t,
  V3 at,
  double facing, {
  double seed = 0,
  double tuckLeft = 0,
  double tuckRight = 0,
  double glance = 0,
  double thrill = 0,
  bool roomy = false,
  bool stretched = false,
}) {
  final breath = (math.sin(t * 2.1 + seed) + 1) * .02;
  final blink = blinkAt(t, seed);
  final beat = math.sin(t * 6 + seed);
  Pose pose({
    double arms = 0,
    double jump = 0,
    double tilt = 0,
    double lean = 0,
    double bend = 0,
    double mouth = 0,
    double swing = 0,
    double reach = 0,
    double left = 1,
    double right = 1,
    double hold = 0,
    double wrap = 0,
    double sit = 0,
    double knee = 0,
    double roll = 0,
    double nod = 0,
    double turn = 0,
    double? eyes,
    double y = 0,
    double dx = 0,
    double dz = 0,
    double spin = 0,
  }) => Pose(
    x: at.x + dx,
    y: at.y + y,
    z: at.z + dz,
    facing: facing + spin,
    arms: arms,
    jump: jump,
    tilt: tilt,
    lean: lean,
    bend: bend,
    mouth: mouth,
    swing: swing,
    reach: reach,
    leftArm: left,
    rightArm: right,
    wrap: wrap,
    holdLeft: hold,
    holdRight: hold,
    tuckLeft: tuckLeft,
    tuckRight: tuckRight,
    sit: sit,
    knee: knee,
    roll: roll,
    nod: nod,
    turn: turn,
    blink: eyes ?? blink,
  );

  return switch (d) {
    // Leaning back with the hands on the bench, looking about.
    Doing.ride when roomy => pose(
      sit: 1,
      knee: 1,
      reach: .06 + .03 * math.sin(t * .8 + seed),
      jump: breath * .5,
      mouth: .12,
      roll: .05 * math.sin(t * .7 + seed),
      turn: .4 * math.sin(t * .31 + seed),
    ),
    // Hands up and screaming, the wilder it gets.
    Doing.ride => pose(
      sit: 1,
      knee: stretched ? 0 : 1,
      // Up past the front, so that nobody gets an elbow in the ear.
      reach: .3 * (1 - thrill) + thrill * (1.7 + .06 * math.sin(t * 13 + seed)),
      wrap: .4 * (1 - thrill),
      mouth: thrill < .15 ? .12 : .3 + .6 * thrill,
      eyes: thrill > .8 && seed > .5 ? 1 : blink,
      roll: .05 * math.sin(t * .7 + seed) * (1 - thrill),
      nod: -.1 * thrill,
      turn: .25 * math.sin(t * .4 + seed) * (1 - thrill),
    ),
    Doing.sit => pose(
      sit: 1,
      knee: at.y > .5 ? 1 : 0,
      reach: .3,
      wrap: .4,
      roll: .05 * math.sin(t * .7 + seed),
      jump: breath * .5,
      turn: .25 * math.sin(t * .4 + seed),
    ),
    // Flat on the back with the head up on the pillow, arms straight down.
    Doing.lie => pose(
      lean: -_pi / 2,
      arms: -.027,
      nod: .24 + .02 * math.sin(t * 1.1 + seed),
      turn: glance,
      y: breath * .4,
      eyes: math.sin(t * .4 + seed) > .5 ? 1 : blink,
    ),
    Doing.soak => pose(
      sit: 1,
      arms: .1 + .05 * math.sin(t * 1.4),
      roll: .1 * math.sin(t * .8),
      eyes: math.sin(t * .5) > 0 ? 1 : blink,
    ),
    Doing.shower => pose(
      reach: 1.5,
      wrap: .9,
      arms: .1 * beat.abs(),
      spin: math.sin(t * .8) * .8,
      eyes: 1,
      mouth: .35 + .3 * math.sin(t * 5).abs(),
    ),
    Doing.wash => pose(
      reach: .75 + .1 * beat,
      wrap: .5,
      bend: .16,
      nod: .2,
      left: 1,
      right: 1,
    ),
    Doing.cook => pose(
      reach: .8 + .12 * beat,
      left: .4,
      bend: .12,
      nod: .22,
      tilt: .02 * beat,
    ),
    Doing.type => pose(
      sit: 1,
      knee: 1,
      reach: .74 + .04 * math.sin(t * 14),
      wrap: .3,
      nod: .04,
      turn: .1 * math.sin(t * .9),
    ),
    Doing.play => pose(
      sit: at.y > .3 ? 1 : 0,
      knee: at.y > .3 ? 1 : 0,
      reach: .74 + .07 * math.sin(t * 9),
      left: .92 + .08 * math.sin(t * 7),
      roll: .1 * math.sin(t * 1.6),
      tilt: .04 * math.sin(t * 1.6),
      eyes: math.sin(t * .8) > .3 ? 1 : blink,
    ),
    Doing.drum => pose(
      sit: 1,
      knee: 1,
      reach: .8,
      left: 1 + .35 * math.sin(t * 11),
      right: 1 - .35 * math.sin(t * 11),
      nod: .1 * math.sin(t * 5.5),
      mouth: .3,
    ),
    Doing.sing => pose(
      reach: 1.15,
      left: 0,
      wrap: 1.1,
      tilt: .05 * math.sin(t * 2),
      mouth: .3 + .5 * math.sin(t * 4).abs(),
      eyes: math.sin(t) > 0 ? 1 : blink,
      arms: 0,
    ),
    Doing.paint => pose(
      reach: 1.05 + .16 * math.sin(t * 2.6),
      left: .3,
      wrap: .25 * math.sin(t * 1.9),
      roll: .12 * math.sin(t * .6),
    ),
    Doing.run => pose(
      swing: .85 * math.sin(t * 9),
      lean: .06,
      jump: .12 * math.sin(t * 9).abs(),
      reach: .15,
    ),
    Doing.lift => pose(
      arms: .35 + .55 * math.sin(t * 2.2).abs(),
      mouth: .2,
      bend: .08 * (1 - math.sin(t * 2.2).abs()),
    ),
    Doing.stretch => pose(
      arms: .5 + .45 * math.sin(t * .9),
      tilt: .16 * math.sin(t * .9),
      eyes: 1,
    ),
    Doing.dance => pose(
      swing: .4 * math.sin(t * 6),
      arms: .45 + .4 * math.sin(t * 3),
      jump: .25 * math.sin(t * 6).abs(),
      spin: .5 * math.sin(t * 1.5),
      tilt: .06 * math.sin(t * 3),
      mouth: .5,
    ),
    Doing.read => pose(
      reach: .95,
      wrap: .55,
      nod: .24,
      turn: .16 * math.sin(t * .8),
    ),
    Doing.admire => pose(
      roll: .08 * math.sin(t * .6),
      nod: -.06,
      jump: breath,
      mouth: math.sin(t * .5) > .8 ? .4 : 0,
    ),
    Doing.fish => pose(
      reach: .8 + .05 * math.sin(t * 1.2),
      left: .8,
      wrap: .5,
      jump: breath,
    ),
    // The swing itself takes them along. Legs out on the way forward, and under
    // the seat on the way back.
    Doing.swing => pose(
      sit: 1,
      knee: .55 - .5 * thrill,
      lean: -.1 * thrill,
      hold: BlockyCharacterPainter.onRope,
      nod: .1 * thrill,
      mouth: .2 + .4 * thrill.abs(),
      turn: .3 * math.sin(t * .4 + seed),
    ),
  };
}
