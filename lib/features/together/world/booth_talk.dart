/// The four photos of a strip while they are being taken. Both phones have the
/// same one: whatever either of the two does makes a newer one of it.
class BoothShoot {
  const BoothShoot({
    required this.id,
    required this.pose,
    this.taken = const [],
    this.flash = 0,
    this.step = 0,
  });

  static const photos = 4;

  /// From the button to the flash, and how long the pose is held after it, in
  /// milliseconds.
  static const count = 3200, hold = 1000;

  /// When it began, on the shared clock.
  final int id;

  /// The pose they are in now, and the ones that are on the strip already.
  final String pose;
  final List<String> taken;

  /// When the photo is taken, on the shared clock; 0 while they still choose.
  final int flash;

  /// One more with everything that is done.
  final int step;

  bool get done => taken.length >= photos;

  BoothShoot choose(String pose) =>
      BoothShoot(id: id, pose: pose, taken: taken, step: step + 1);

  /// Somebody pressed the button at [now].
  BoothShoot press(int now) => BoothShoot(
    id: id,
    pose: pose,
    taken: taken,
    flash: now + count,
    step: step + 1,
  );

  /// The photo is taken; [next] is what they do after it.
  BoothShoot keep(String next) =>
      BoothShoot(id: id, pose: next, taken: [...taken, pose], step: step + 1);

  /// Never both ways round, so that both phones agree.
  bool newerThan(BoothShoot o) {
    if (id != o.id) return id > o.id;
    if (taken.length != o.taken.length) return taken.length > o.taken.length;
    if (step != o.step) return step > o.step;
    if (flash != o.flash) return flash > o.flash;
    return pose.compareTo(o.pose) > 0;
  }

  List<Object> encode() => [id, flash, step, pose, ...taken];

  static BoothShoot? decode(Object? v) {
    if (v is! List || v.length < 4) return null;
    final id = v[0], flash = v[1], step = v[2];
    if (id is! num || flash is! num || step is! num) return null;
    return BoothShoot(
      id: id.toInt(),
      flash: flash.toInt(),
      step: step.toInt(),
      pose: '${v[3]}',
      taken: [for (final p in v.skip(4).take(photos)) '$p'],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BoothShoot &&
      other.id == id &&
      other.flash == flash &&
      other.step == step &&
      other.pose == pose &&
      other.taken.join('/') == taken.join('/');

  @override
  int get hashCode => Object.hash(id, flash, step, pose, taken.join('/'));
}

/// What somebody has chosen in the photobooth, as their phone tells the other
/// one. It travels with their steps (see `Footstep`), so it needs no document
/// of its own; phones with an older version do not look at it.
class BoothTalk {
  const BoothTalk({
    required this.curtain,
    required this.paper,
    this.at = 0,
    this.props = 0,
    this.solo = false,
    this.shoot,
  });

  /// By name, like a strip remembers them.
  final String curtain, paper;

  /// When the curtain or the paper was last chosen, on the shared clock. The
  /// newest choice of the two counts, for both.
  final int at;

  /// What they are dressed up in: a mask of `PhotoProp`.
  final int props;

  /// They are taking one of just themselves.
  final bool solo;

  /// The photos, once they have begun.
  final BoothShoot? shoot;

  bool newerThan(BoothTalk o) => at == o.at
      ? '$curtain/$paper'.compareTo('${o.curtain}/${o.paper}') > 0
      : at > o.at;

  List<Object> encode() => [
    curtain,
    paper,
    at,
    props,
    if (solo || shoot != null) solo ? 1 : 0,
    ?shoot?.encode(),
  ];

  static BoothTalk? decode(Object? v) {
    if (v is! List || v.length < 4) return null;
    final at = v[2], props = v[3];
    if (at is! num || props is! num) return null;
    return BoothTalk(
      curtain: '${v[0]}',
      paper: '${v[1]}',
      at: at.toInt(),
      props: props.toInt(),
      solo: v.length > 4 && v[4] == 1,
      shoot: v.length > 5 ? BoothShoot.decode(v[5]) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BoothTalk &&
      other.curtain == curtain &&
      other.paper == paper &&
      other.at == at &&
      other.props == props &&
      other.solo == solo &&
      other.shoot == shoot;

  @override
  int get hashCode => Object.hash(curtain, paper, at, props, solo, shoot);
}
