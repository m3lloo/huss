// The world screen's own parts, kept in a file of their own.
// ignore_for_file: library_private_types_in_public_api
part of 'world_screen.dart';

/// Going on the rides of the fair, alone or together. A ride that starts and
/// stops waits for the other one when they are here, and both phones work out
/// where it is from the moment it began, so we sit side by side all the way.
extension WorldRides on WorldScreenState {
  bool get riding => _rideOf(me) != null;

  Ride? _rideOf(Walker w) {
    final b = w.busy;
    return b?.use.doing == Doing.ride ? rides[b!.on.id] : null;
  }

  bool get _theyRide => _rideOf(you) != null && _theirLevel == scene.level.id;

  FairRides? get _fair => switch (_mover) {
    final FairRides f => f,
    _ => null,
  };

  /// How far the ride [id] is.
  double _timeOn(String id) => _fair?.timeOf(id, _worldTime) ?? 0;

  /// The seat [w] is in now, or null when they are not on a ride.
  Frame? _seatOn(Walker w) {
    final r = _rideOf(w);
    return r?.seat(_timeOn(w.busy!.on.id), w.busy!.seat % r.seats);
  }

  RideShot? _rideShot() {
    final r = _rideOf(me);
    if (r == null) return null;
    final shot = r.film(_timeOn(me.busy!.on.id), me.busy!.seat % r.seats);
    // Whoever gets dizzy sees it from one side only.
    return reducedMotion(context) && shot.cut == 0
        ? RideShot(shot.look, shot.dist * 1.3, shot.pitch)
        : shot;
  }

  /// We are both on the same one, at the same moment of it.
  bool get _rideTogether => _theyRide && _rideOf(me) == _rideOf(you);

  /// The fireworks have begun and I am watching: a scene of its own.
  bool get _watching => _rideOf(me) is Fireworks && me.began > 0;

  /// The sky is dark for the fireworks, whatever the weather is.
  Weather get _outside => _rideOf(me) is Fireworks ? Weather.starry : _weather;

  /// The black bars of a film, what is told, and a way out.
  Widget _show(BuildContext context) {
    final bar = math.min(34.0, MediaQuery.sizeOf(context).height * .08);
    Widget edge(Alignment at) => IgnorePointer(
      child: Align(
        alignment: at,
        child: SizedBox(
          height: bar,
          width: double.infinity,
          child: const ColoredBox(color: Colors.black),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        edge(Alignment.topCenter),
        edge(Alignment.bottomCenter),
        SafeArea(
          minimum: EdgeInsets.fromLTRB(24, 0, 24, bar + 14),
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ListenableBuilder(
                listenable: _clock,
                builder: (context, _) {
                  final r = _rideOf(me);
                  if (r == null) return const SizedBox.shrink();
                  final t = _timeOn(me.busy!.on.id);
                  // The line that is on, coming and going softly.
                  final line = r
                      .words(both: _rideTogether)
                      .where((w) => t >= w.$1 && t < w.$1 + 4.6)
                      .lastOrNull;
                  if (line == null) return const SizedBox.shrink();
                  final s = t - line.$1;
                  return Opacity(
                    opacity: reducedMotion(context)
                        ? 1
                        : math.min(s / .6, (4.6 - s) / .6).clamp(0.0, 1.0),
                    child: Text(
                      line.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        SafeArea(
          minimum: EdgeInsets.fromLTRB(12, bar + 6, 12, 0),
          child: Align(
            alignment: Alignment.topRight,
            child: PillButton(
              icon: Icons.fast_forward_rounded,
              label: 'Skip',
              onTap: () => unawaited(_getOff(over: true)),
            ),
          ),
        ),
      ],
    );
  }

  Pose _ridePose(Walker w, Busy b, double t, double seed, bool still) {
    final r = rides[b.on.id]!;
    final own = r.plays(
      _timeOn(b.on.id),
      b.seat % r.seats,
      both: _rideTogether,
      clock: still ? 0 : t,
    );
    if (own != null) return own;
    final wild = still ? 0.0 : r.thrill(_timeOn(b.on.id), b.seat % r.seats);
    // A hand that holds something stays where it is.
    final k = w.hands.empty ? wild : wild * .2;
    return doingPose(
      Doing.ride,
      still ? 0 : t,
      const V3(0, 0, 0),
      0,
      seed: seed,
      tuckLeft: w.tuckLeft,
      tuckRight: w.tuckRight,
      thrill: k,
      roomy: b.use.roomy,
      stretched: b.use.stretched,
    );
  }

  /// Every frame: whoever sits on a swing makes it go.
  void _tickSwings(double dt, bool still) => _swings.tick(dt, {
    for (final w in [me, if (_theirLevel == scene.level.id) you])
      if (_swingOf(w) case final b? when !still) b.code,
  });

  Busy? _swingOf(Walker w) =>
      w.busy?.use.doing == Doing.swing && w.busy!.on.id == 'swings'
      ? w.busy
      : null;

  /// The seats of the swings here, wherever they are just now.
  Iterable<Body> _swingSeats() sync* {
    for (final (s, u) in scene.uses) {
      if (u.doing != Doing.swing || s.seen < .5) continue;
      for (var i = 0; i < u.seats.length; i++) {
        yield _swings.body(s, i, _swings.angle(s, i, _worldTime));
      }
    }
  }

  /// The seat [w] is carried by now: of a ride, or of a swing once they are
  /// well on it.
  Frame? _carries(Walker w) {
    final b = _swingOf(w);
    if (b == null) return _rideOf(w) is Fireworks ? null : _seatOn(w);
    if (_clock.value - w.since < .35) return null;
    return _swings.sits(b.on, b.seat, _swings.angle(b.on, b.seat, _worldTime));
  }

  /// [a] moved along with whatever [w] rides on.
  Actor _onRide(Walker w, Actor a) => switch (_carries(w)) {
    final f? => a.copyWith(pos: f.o, facing: 0, stage: f.put),
    null => a,
  };

  double _sinceBegan(int began) => (SharedClock.ms - began) / 1000;

  /// Lets me off when the ride is over, also while the map is open.
  bool _endRide() {
    final r = _fair == null ? null : _rideOf(me);
    if (r == null || _travelling || r.trip == 0 || me.began == 0) return false;
    if (_sinceBegan(me.began) < r.trip + .4) return false;
    unawaited(_getOff(over: true));
    return true;
  }

  /// Every frame: tells the rides who is on, and lets me off at the end.
  void _tickRides() {
    final fair = _fair;
    if (fair == null) return;
    fair.held.clear();
    fair.ridden.clear();
    final mine = _rideOf(me), theirs = _theyRide ? _rideOf(you) : null;
    final same = mine != null && theirs == mine;
    if (same &&
        mine.trip > 0 &&
        you.began > 0 &&
        me.began != you.began &&
        // Not the go before this one, that they have not got off from yet.
        _sinceBegan(you.began) < mine.trip) {
      // Whoever pressed first, on both phones.
      if (me.began == 0 || you.began < me.began) me.began = you.began;
    }
    for (final (w, r) in [(you, theirs), (me, mine)]) {
      if (r == null) continue;
      final id = w.busy!.on.id;
      fair.ridden.add(id);
      if (r.trip == 0) continue;
      final began = same && w == you ? me.began : w.began;
      if (began == 0) {
        fair.held.add(id);
      } else {
        fair.began[id] = (began % (FairRides.wrap * 1000)) / 1000;
      }
    }
    fair.hidden
      ..clear()
      ..addAll([
        for (final a in scene.areas)
          for (final s in a.fixed)
            if (s.seen < .5 && rides.containsKey(s.id)) s.id,
      ]);
    if (_size != Size.zero) {
      final cam = camera.at(_size);
      final wide = _size.width / 2 / cam.focal, high = _size.height / cam.focal;
      final kx = math.sqrt(1 + wide * wide), ky = math.sqrt(1 + high * high);
      fair.sees = (at, within) {
        final d = at - cam.eye, depth = d.dot(cam.forward);
        return depth > -within &&
            d.dot(cam.right).abs() < depth * wide + within * kx + 1 &&
            d.dot(cam.up).abs() < depth * high + within * ky + 1;
      };
    }
    if (mine == null || _travelling || _endRide()) return;
    // A bump, a drop: felt as well as seen.
    final id = me.busy!.on.id;
    final wild = mine.thrill(_timeOn(id), me.busy!.seat % mine.seats);
    if (wild > .75 && _lastThrill <= .75) {
      HapticFeedback.mediumImpact();
      if (id == 'bumpercars') unawaited(_sounds.play('pop', volume: .35));
    }
    _lastThrill = wild;
    if (mine is Fireworks) {
      final t = _timeOn(id);
      if (Fireworks.shells.any((s) => s.$1 <= t && s.$1 > _heard) ||
          (t >= Fireworks.heart && _heard < Fireworks.heart)) {
        unawaited(_sounds.play('firework', volume: .4));
      }
      _heard = t;
    }
  }

  /// Black for a moment while [change] happens.
  Future<bool> _blink(VoidCallback change) async {
    if (_travelling) return false;
    final still = reducedMotion(context), level = scene.level.id;
    _stick = Offset.zero;
    me.stop();
    _update(() {
      _travelling = true;
      _veil = true;
    });
    await Future<void>.delayed(Duration(milliseconds: still ? 40 : 250));
    if (!mounted) return false;
    if (scene.level.id == level) _update(change);
    _update(() => _veil = false);
    _lastNear = 0;
    unawaited(_sendPosition());
    await Future<void>.delayed(Duration(milliseconds: still ? 0 : 200));
    if (!mounted) return false;
    _update(() => _travelling = false);
    return true;
  }

  /// Takes a seat on the ride [s]: next to my partner when they are on it.
  Future<void> _board(Standing s, Use u) async {
    final r = rides[s.id];
    if (r == null || _travelling) return;
    final ok = await _blink(() {
      final beside = _theyRide && you.busy!.on.key == s.key;
      final on = beside && r.trip > 0 && you.began > 0;
      final running = on && _sinceBegan(you.began) < r.trip;
      me
        ..busy = Busy(
          s,
          u,
          beside ? (you.busy!.seat % r.seats) ^ 1 : r.board(_timeOn(s.id)),
        )
        ..since = _clock.value
        ..began = r.trip == 0
            ? 0
            : running
            ? you.began
            // Two of us: off it goes. Alone, unless they may still come.
            : beside || !together
            ? SharedClock.ms + 900
            : 0;
      _yaw = 0;
      _yawSpeed = 0;
      _pitch = scene.level.pitch;
      _dist = scene.level.distance;
      _jumpCamera();
    });
    if (!ok || !mounted || me.busy?.on.key != s.key) return;
    if (r is Fireworks) {
      _heard = _timeOn(s.id);
      final song = NewYear.season() ? 'song_auld' : 'song_stars';
      unawaited(BackgroundMusic.instance.suit(song));
    }
    _taskSoon = u.task;
    _rode.add(s.id);
    if (_rode.length >= 3) _task('rides');
    if (r.trip > 0 && me.began == 0) {
      _say('Waiting for ${_them.displayName}');
    } else {
      _say(u.done ?? r.name);
    }
    final talk = rideTalk[s.id];
    if (r.trip > 0 || talk == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted || me.busy?.on.key != s.key || !_free) return;
    await story.play(talk[math.Random().nextInt(talk.length)]);
  }

  /// The camera is where it should be at once, not on its way there.
  void _jumpCamera() {
    final trip = _rideShot();
    _picture = trip?.cut ?? 0;
    final at = _actorPos(me);
    camera
      ..yaw = (trip?.yaw ?? 0) + _yaw
      ..pitch = trip?.pitch ?? _pitch
      ..dist = trip?.dist ?? _dist
      ..target = trip?.look ?? V3(at.x, 1.3, at.z);
    _focus = Offset(at.x, at.z);
    scene.clearView(camera.eye, _focus, 1, keep: {?me.busy?.on, ?you.busy?.on});
  }

  void _startRide() {
    if (!riding || me.began > 0) return;
    me.began = SharedClock.ms + 700;
    _lastNear = 0;
    _nearStale = true;
    _say(me.busy!.use.done ?? 'Here we go');
    unawaited(_sendPosition());
  }

  /// Back on the ground in front of it, at the end or before.
  Future<void> _getOff({bool over = false}) async {
    final b = me.busy;
    if (b == null) return;
    final id = b.on.id;
    final ok = await _blink(() {
      me
        ..busy = null
        ..began = 0
        ..pos = _frontOf(b.on, from: scene.level.start)
        ..face = 0;
      // Whoever rode with me stands next to me, not in me.
      if ((you.pos - me.pos).distance < .9 && you.busy == null) {
        me.pos = _beside(me.pos + const Offset(-.1, 0));
      }
      _yaw = 0;
      _yawSpeed = 0;
      _pitch = scene.level.pitch;
      _dist = scene.level.distance;
      _lastThrill = 0;
      _jumpCamera();
    });
    if (!ok || !mounted || !over) return;
    unawaited(_sounds.play('chime', volume: .4));
    final talk = rideTalk[id];
    if (talk == null || !_free) return;
    await story.play(talk[math.Random().nextInt(talk.length)]);
  }

  /// To the front of the ride [id], from the board.
  Future<void> _goToRide(String id) async {
    final s = [
      for (final (s, _) in scene.uses)
        if (s.id == id) s,
    ].firstOrNull;
    if (s == null) return;
    _update(() => _panel = null);
    await _blink(() {
      me
        ..busy = null
        ..pos = _frontOf(s, from: scene.level.start)
        ..face = headingOf(me.pos, Offset(s.pos.x, s.pos.z));
      _arrivedAt = me.pos;
      _yaw = 0;
      _jumpCamera();
    });
  }

  List<Prompt> _ridePrompts() {
    final b = me.busy!, r = _rideOf(me)!, at = b.on.pos;
    return [
      if (r.trip > 0 && me.began == 0)
        Prompt('start', 'Start now', Icons.play_arrow_rounded, _startRide, at),
      Prompt(
        'off',
        r is Fireworks ? 'Get up' : 'Get off',
        Icons.directions_walk_rounded,
        () => unawaited(_getOff()),
        at,
      ),
    ];
  }

  /// My partner is on a ride: straight onto the seat next to them.
  (double, Prompt)? _joinRide() {
    if (!together || !_theyRide) return null;
    final b = you.busy!;
    return (
      -2,
      Prompt(
        'join/${b.on.id}',
        'Ride with ${_them.displayName}',
        b.use.icon,
        () => unawaited(_board(b.on, b.use)),
        b.on.pos + const V3(0, 3, 0),
      ),
    );
  }

  /// They got on, or have just started: called with every message of theirs.
  void _theirRide() {
    final r = _theyRide ? _rideOf(you) : null;
    final was = _theirRideWas;
    _theirRideWas = r == null ? null : you.busy!.on.id;
    if (r == null || !together) return;
    final same = _rideOf(me) == r;
    if (same && r.trip > 0 && me.began == 0 && you.began == 0) {
      // We both got on and both wait: one phone, always the same, starts it.
      if (_me.compareTo(widget.uid) < 0) _startRide();
      return;
    }
    if (was == _theirRideWas || same || !_free) return;
    _say(
      r.trip > 0 && you.began == 0
          ? '${_them.displayName} is waiting for you: ${r.name}'
          : '${_them.displayName} is on the ride: ${r.name}',
    );
  }
}
