part of 'world_screen.dart';

// Food in our little world: buying it, holding it, giving one away, eating it,
// and having a dish brought to the table.

/// One piece of food on its way from one of us to the other.
class _Gift {
  _Gift(this.dish, this.start, {required this.mine, required this.from});
  final String dish;
  final double start;

  /// Whether I am the one who gives, and out of which hand.
  final bool mine;
  final int from;

  /// Whether my partner's phone has it; null while that is not known. Until
  /// then it stays mine.
  bool? sent;
  bool over = false;

  static const seconds = 1.5, patience = 6.0;
}

extension WorldMeals on WorldScreenState {
  /// Hands are free to hold something at [w]'s seat, or on their feet.
  bool _canHold(Walker w) {
    final d = w.busy?.use.doing;
    return w.busy == null ||
        d == Doing.sit ||
        d == Doing.soak ||
        d == Doing.admire;
  }

  Walker _walkerOf(bool mine) => mine ? me : you;

  // --- in the hand --------------------------------------------------------------

  Future<void> _order(Dish d, {required bool two}) async {
    final want = two && !d.seated ? 2 : 1;
    if (!d.seated && me.hands.count + want > 2) {
      _say(
        me.hands.full
            ? 'Your hands are full. Eat or share something first'
            : 'Only one hand is free. Buy one, or eat first',
      );
      return;
    }
    final level = scene.level.id;
    final o = await _change(
      (w, c) => Life.order(w, todayKey(), c, d, two: two),
    );
    if (o == null || !mounted) return;
    _update(() => _panel = null);
    // Walked off meanwhile: then it is eaten on the way.
    if (d.seated && _stillIn(level)) {
      await _serve(d.id, d.name);
      return;
    }
    for (var i = 0; i < want; i++) {
      // A gift may have come in between: then it waits for a free hand.
      _hold(d.id);
    }
    unawaited(_sounds.play('pop', volume: .5));
    _say(
      want == 2
          ? together
                ? '${d.name}, one for each of you'
                : 'Two of them. Keep one for ${_them.displayName}'
          : d.name,
    );
    unawaited(_sendPosition());
  }

  /// [dish] is mine: in my hand, or as soon as one is free. Whether it is there
  /// now.
  bool _hold(String dish) {
    _nearStale = true;
    if (me.hands.take(dish)) return true;
    _later.add(dish);
    return false;
  }

  /// The same, and it says so.
  void _keep(String dish) {
    if (_hold(dish)) {
      _say('${_nameOf(dish)} is for later, in your hand');
      unawaited(_sendPosition());
    } else {
      _say('${_nameOf(dish)} is for when your hands are free');
    }
  }

  /// What I paid for or cooked comes to a table.
  Future<void> _serve(String dish, String name) async {
    if (_close || _dinner?.course != Course.eaten && _atTable(me)) {
      // My partner was just ahead of me, or there is one already.
      _keep(dish);
      return;
    }
    // One I never ate makes room for this one, but is not thrown away.
    if (_untouched case final m?) _keep(m.dish);
    await _meal(dish, name);
  }

  /// The dish of mine on the table that nobody has begun with.
  Meal? get _untouched {
    final m = _dinner;
    return m != null && m.mine && m.course.index <= Course.ready.index
        ? m
        : null;
  }

  /// My partner ordered at [began]. Whether that is the one on the table: when
  /// we both do at the same moment it is the first, on both phones, and nobody
  /// loses what they paid for.
  bool _makeRoomForMeal(int began) {
    final m = _dinner;
    if (m == null || !m.mine || m.course == Course.eaten) return true;
    if (!_atTable(me)) {
      // Mine from before, that I got up from.
      if (_untouched != null) _keep(m.dish);
      return true;
    }
    if (!CarryNote.yields(m.at, began, first: widget.uid.compareTo(_me) < 0)) {
      return false;
    }
    if (m.course != Course.eating) _keep(m.dish);
    return true;
  }

  /// Starts on what I hold.
  void _eat() {
    if (me.eating != null || me.hands.empty || !_free) return;
    HapticFeedback.selectionClick();
    final hand = me.hands.toEat;
    me.eating = Eating(me.hands[hand]!, _clock.value, hand: hand);
    // Turned so that it can be seen.
    if (me.busy == null && me.way.isEmpty && _stick == Offset.zero) {
      me.face = _yaw + (hand == 0 ? -.5 : .5);
    }
    _nearStale = true;
    unawaited(_sendPosition());
  }

  /// Gives one of what I hold to my partner, after walking up to them.
  void _offer() {
    if (!_free || me.hands.empty) return;
    if (!together) {
      _say('${_them.displayName} is ${placeText(_theirLevel)}');
      return;
    }
    if (you.hands.full) {
      _say('${_them.displayName} has both hands full');
      return;
    }
    if ((me.pos - you.pos).distance > 2.2 ||
        !(me.busy != null || scene.walk.clear(me.pos, you.pos))) {
      _walkTo(
        _beside(you.pos),
        then: () {
          // They may have walked on, or taken something else, meanwhile.
          if (together && (me.pos - you.pos).distance < 3) _give();
        },
      );
      return;
    }
    _give();
  }

  void _give() {
    if (!_free || me.hands.empty || you.hands.full) return;
    if (_slow != null) {
      // It may be theirs already: giving it again would make two of it.
      _say('The last one is still on its way to ${_them.displayName}');
      return;
    }
    // What I am eating is mine.
    var hand = me.hands.toGive;
    if (me.eating?.hand == hand) hand ^= 1;
    final dish = me.hands[hand];
    if (dish == null) {
      _say('You are eating that one');
      return;
    }
    double r(double v) => double.parse(v.toStringAsFixed(2));
    _handOver(dish, mine: true, from: hand);
    final g = _gift!;
    // One time for it, however often it is sent: only then it counts once.
    unawaited(
      _tell({
        'k': 'give',
        'd': dish,
        'h': hand,
        'mx': r(me.pos.dx),
        'mz': r(me.pos.dy),
      }, at: SharedClock.ms).then((ok) {
        g.sent = ok;
        if (_slow == g) _slow = null;
        if (!mounted || !ok || !g.over) return;
        // It took so long that I had it back already.
        if (me.hands[hand] == dish && me.eating?.hand != hand) {
          _update(() => me.hands.drop(hand));
          _nearStale = true;
          unawaited(_sendPosition());
        }
      }),
    );
  }

  void _handOver(String dish, {required bool mine, required int from}) {
    HapticFeedback.mediumImpact();
    for (final (w, o) in [(me, you), (you, me)]) {
      if (w.busy == null) {
        w
          ..stop()
          ..face = headingOf(w.pos, o.pos);
      }
    }
    _update(() {
      _menuOpen = false;
      _gift = _Gift(dish, _clock.value, mine: mine, from: from);
    });
  }

  /// My partner gives me [dish]. It is mine whatever I am doing.
  void _receive(Map<String, dynamic> m) {
    final dish = '${m['d']}';
    if (!hasFood(dish)) return;
    if (me.hands.full) {
      // They did not know yet. It waits until I can take it.
      _later.add(dish);
      _say(
        '${_them.displayName} has ${_nameOf(dish)} for you, when your hands '
        'are free',
      );
      return;
    }
    final near =
        m['l'] == scene.level.id &&
        together &&
        _free &&
        !_decorating &&
        m['mx'] is num &&
        m['mz'] is num;
    if (!near) {
      me.hands.take(dish);
      _nearStale = true;
      unawaited(_sendPosition());
      _say('${_them.displayName} gave you something: ${_nameOf(dish)}');
      return;
    }
    final at = Offset((m['mx'] as num).toDouble(), (m['mz'] as num).toDouble());
    if (you.busy == null) you.pos = scene.walk.nearest(at);
    final from = m['h'] == 1 ? 1 : 0;
    if (you.hands[from] != dish) you.hands.copy(Hands(dish));
    _handOver(dish, mine: false, from: you.hands[from] == dish ? from : 0);
  }

  String _nameOf(String dish) =>
      dishById(dish)?.name ??
      recipes.where((r) => r.dish == dish).firstOrNull?.name ??
      'something nice';

  void _given(_Gift g) {
    _update(() => _gift = null);
    if (g.mine && g.sent != true) {
      // Without a connection it never got there.
      g.over = true;
      if (g.sent == null) _slow = g;
      _nearStale = true;
      _catchUp();
      return;
    }
    final from = _walkerOf(g.mine), to = _walkerOf(!g.mine);
    if (from.hands[g.from] == g.dish) from.hands.drop(g.from);
    // With my hands full meanwhile it is still mine.
    g.mine ? to.hands.take(g.dish) : _hold(g.dish);
    _nearStale = true;
    _hearts = _clock.value;
    final mid = (me.pos + you.pos) / 2;
    _heartsAt = V3(mid.dx, 1.7, mid.dy);
    unawaited(_sounds.play('pop', volume: .5));
    if (g.mine) {
      _say('You gave ${_them.displayName} one');
    } else {
      _say('${_them.displayName} gave you: ${_nameOf(g.dish)}');
    }
    _catchUp();
    unawaited(_sendPosition());
  }

  // --- every frame --------------------------------------------------------------

  void _tickFood(double dt, double t, bool still) {
    final g = _gift;
    if (g != null &&
        t - g.start >
            (g.mine && g.sent == null ? _Gift.patience : _Gift.seconds)) {
      _given(g);
    }
    if (_later.isNotEmpty && _gift == null && !me.hands.full) {
      me.hands.take(_later.removeAt(0));
      _nearStale = true;
      unawaited(_sendPosition());
    }
    for (final w in [me, you]) {
      final e = w.eating;
      final free = !_close && _canHold(w);
      double to(int hand) {
        if (!free) return 0;
        final held = w.hands[hand];
        if (hand == w.umbrella) return w.opened > .1 ? 1 : 0;
        if (held == null || (_gift != null && _gift!.mine == (w == me))) {
          return 0;
        }
        return 1;
      }

      final k = still ? 1.0 : 1 - math.exp(-dt * 10);
      w
        ..holdRight += (to(0) - w.holdRight) * k
        ..holdLeft += (to(1) - w.holdLeft) * k;
      if (w.holdRight < .02) w.holdRight = 0;
      if (w.holdLeft < .02) w.holdLeft = 0;
      if (e == null) continue;
      final n = Eating.bitesAt(e.dish, t - e.start);
      if (n != w.bites) {
        w.bites = n;
        if (w == me && n > 0) {
          unawaited(
            _sounds.play(n.isOdd ? 'yum' : 'pop', volume: n == 1 ? .6 : .3),
          );
        }
      }
      if (!e.over(t)) continue;
      w
        ..eating = null
        ..bites = 0;
      if (w.hands[e.hand] == e.dish) w.hands.drop(e.hand);
      final at = _actorPos(w);
      _hearts = t;
      _heartsAt = V3(at.x, at.y + 1.7, at.z);
      if (w == me) {
        _nearStale = true;
        unawaited(_sendPosition());
      }
    }
    _tickMeal(dt, t, still);
  }

  void _tickMeal(double dt, double t, bool still) {
    final m = _dinner;
    final w = _waiter;
    if (w != null) {
      if (still) w.hurry();
      w.tick(still ? 9 : dt);
      if (w.gone) {
        w.area.away = null;
        _waiter = null;
      } else if (m?.course == Course.coming && w.step < 2 && _served != null) {
        // The camera goes with whoever carries it, and waits at the table.
        final table = _served!;
        final far = w.left > 4.2;
        _frame = far
            ? Shot(
                w.pos.dx,
                w.pos.dy,
                turnToward(_yaw, w.face + math.pi - .5, 1),
                .24,
                6.4,
                y: 1.5,
              )
            : table;
      }
    }
    if (m != null &&
        m.course == Course.eaten &&
        !_atTable(me) &&
        !_atTable(you)) {
      // Whoever got up last leaves nothing but an empty plate.
      _dinner = null;
    }
    if (m == null || m.course != Course.eating) return;
    final was = Eating.bitesAt(m.dish, m.ate);
    if (_atTable(me) || _atTable(you)) m.ate += dt;
    final now = Eating.bitesAt(m.dish, m.ate);
    if (now != was && _atTable(me)) {
      unawaited(
        _sounds.play(now.isOdd ? 'yum' : 'pop', volume: now == 1 ? .6 : .3),
      );
    }
    if (m.ate >= Eating.secondsOf(m.dish)) {
      m.course = Course.eaten;
      _nearStale = true;
      if (_atTable(me)) unawaited(_afterMeal(m));
    }
  }

  // --- at a table ---------------------------------------------------------------

  /// Whether [w] sits at the table that [_dinner] is on.
  bool _atTable(Walker w) {
    final m = _dinner, b = w.busy;
    return m != null && b != null && m.places.contains(b.code);
  }

  /// Sits down for [dish], which is brought with a few words. [treat]: my
  /// partner paid.
  Future<void> _meal(
    String dish,
    String name, {
    bool treat = false,
    String? table,
  }) async {
    final t = _table(table);
    if (t == null) {
      // Nowhere to sit: something for on the way.
      if (treat ? me.hands.take(dish) : _hold(dish)) unawaited(_sendPosition());
      return;
    }
    final two = _withMe;
    final now = SharedClock.ms;
    if (together && !treat) {
      unawaited(_tell({'k': 'meal', 'd': dish, 't': t.table.key}, at: now));
    }
    // The one who paid takes the first place, on both phones.
    final mine = t.seats[treat ? 1 : 0], theirs = t.seats[treat ? 0 : 1];
    _clearTable();
    me
      ..stop()
      ..busy = mine
      ..since = _clock.value;
    if (two) {
      you
        ..stop()
        ..busy = theirs
        ..since = _clock.value;
    }
    unawaited(_sendPosition());
    final a = mine.on.world(mine.use.seats[mine.seat]);
    final b = theirs.on.world(theirs.use.seats[theirs.seat]);
    var side = headingOf(Offset.zero, Offset(-(b.z - a.z), b.x - a.x));
    if (math.cos(side - _yaw) < 0) side += math.pi;
    final n = ++_sceneNo;
    final meal = Meal(
      dish,
      t.table,
      {mine.code, theirs.code},
      level: scene.level.id,
      mine: !treat,
      at: now,
    );
    final cook = _cookHere();
    _update(() {
      _dinner = meal;
      _served = _frame = Shot(
        t.table.pos.x,
        t.table.pos.z,
        turnToward(_yaw, side + .2, 1),
        .3,
        6.6,
        y: 1.3,
      );
    });
    if (cook != null) {
      final at = Offset(t.table.pos.x, t.table.pos.z);
      final way = _wayTo(cook.spot, at, side);
      cook.area.away = cook.who;
      _waiter = Waiter(cook.area, cook.who, cook.spot, way, at);
      // Skipped, walked away from, or served: whichever comes first.
      while (_waiter?.served == false && n == _sceneNo) {
        await Future<void>.delayed(const Duration(milliseconds: 80));
        if (!mounted) return;
      }
      if (n != _sceneNo || meal.course != Course.coming) return;
      _frame = _served;
    }
    final talks = cook == null && treat
        ? treatedTalk
        : servedTalk[cook?.who.id ?? ''] ?? servedTalk['']!;
    final day = DateTime.now().day + name.length;
    await story.play([
      if (treat) const Beat.say('', '{you} is treating you.'),
      ...talks[day % talks.length],
      if (cook == null && two && !treat) ...cookedTalk[day % cookedTalk.length],
    ], n: name);
    if (!mounted) return;
    _waiter?.thanked();
    if (n != _sceneNo || meal.course != Course.coming) return;
    _update(() => meal.course = Course.ready);
    _nearStale = true;
  }

  /// Who cooks here and brings it, or null at home.
  ({Area area, Extra who, Offset spot})? _cookHere() {
    final id = switch (scene.level.id) {
      'hiromitsu' => 'chef',
      'cafe' => 'barista',
      _ => '',
    };
    for (final a in scene.areas) {
      for (final e in a.room.people) {
        if (e.id == id) return (area: a, who: e, spot: _spotOf(a, e));
      }
    }
    return null;
  }

  /// From the counter to the side of a table at [at] that the camera sees.
  List<Offset> _wayTo(Offset from, Offset at, double side) {
    final to = scene.walk.nearest(
      at - Offset(math.sin(side), math.cos(side)) * 1.7,
      from: scene.level.start,
    );
    return scene.walk.path(from, to);
  }

  /// Both of us start, on both phones.
  void _dig({bool tell = true, double late = 0}) {
    final m = _dinner;
    if (m == null || m.course.index > Course.ready.index) return;
    HapticFeedback.selectionClick();
    if (story.playing) story.finish();
    _waiter
      ?..hurry()
      ..thanked();
    _frame = _served;
    _update(() {
      m
        ..course = Course.eating
        ..ate = late;
    });
    _nearStale = true;
    if (tell && together) {
      unawaited(_tell({'k': 'eat', 't': m.table.key}));
    }
  }

  /// The plate is empty: hearts, and a few words while still sitting there.
  Future<void> _afterMeal(Meal m) async {
    _hearts = _clock.value;
    _heartsAt = V3(m.table.pos.x, 1.7, m.table.pos.z);
    unawaited(_sounds.play('chime', volume: .5));
    if (story.playing) return;
    final talk = _atTable(you) ? mealTalk : aloneTalk;
    final day = DateTime.now().day + m.dish.length;
    var lines = talk[day % talk.length];
    if (_me.compareTo(widget.uid) > 0) {
      // The same talk, told from the other side of the table.
      lines = [
        for (final l in lines) Beat.say(l.who == 'me' ? 'you' : 'me', l.text),
      ];
    }
    // Nobody to talk to: the words are mine.
    if (talk == aloneTalk) lines = talk[day % talk.length];
    await story.play(lines);
    if (!mounted) return;
    if (_dinner == m && _frame == _served) _frame = null;
  }

  /// I got up. An empty plate goes; one that is not empty waits for me.
  void _leftTable() {
    if (_frame != null && _frame == _served) _frame = null;
    final m = _dinner;
    if (m == null) return;
    if (m.course == Course.coming) {
      // Off before it came: it is put down anyway.
      _sceneNo++;
      // The camera may still be walking along with it.
      _frame = null;
      _waiter
        ?..hurry()
        ..thanked();
      m.course = Course.ready;
    } else if (m.course == Course.eaten && !_atTable(you)) {
      _dinner = null;
    }
  }

  void _clearTable() {
    _dinner = null;
    _served = null;
    final w = _waiter;
    if (w != null) w.area.away = null;
    _waiter = null;
  }

  // --- what can be done with it -------------------------------------------------

  List<Prompt> _foodPrompts() {
    if (!_free || _panel != null) return const [];
    final out = <Prompt>[];
    final m = _dinner, here = V3(me.pos.dx, 2.9, me.pos.dy);
    if (m != null && m.course == Course.ready && _atTable(me)) {
      out.add(
        Prompt(
          'dig',
          _atTable(you) ? 'Eat together' : 'Eat',
          Icons.restaurant_rounded,
          _dig,
          here,
        ),
      );
    }
    if (me.hands.empty || !_canHold(me) || m != null && _atTable(me)) {
      return out;
    }
    if (me.eating == null) {
      final dish = me.hands[me.hands.toEat]!;
      final drink = Eating.isDrink(dish);
      out.add(
        Prompt(
          'eat/$dish',
          drink ? 'Drink it' : 'Eat it',
          drink ? Icons.local_drink_rounded : Icons.restaurant_rounded,
          _eat,
          here,
        ),
      );
    }
    if (together && !you.hands.full && (me.eating == null || me.hands.full)) {
      out.add(
        Prompt(
          'give',
          'Give one to ${_them.displayName}',
          Icons.volunteer_activism_rounded,
          _offer,
          here,
        ),
      );
    }
    return out;
  }

  // --- drawing ------------------------------------------------------------------

  /// [p] with something in their hands, or eating.
  Pose _handsOn(Walker w, Pose p, double t) {
    var right = w.holdRight, left = w.holdLeft;
    var nod = p.nod, mouth = p.mouth, turn = p.turn, reach = p.reach;
    var leftArm = p.leftArm, rightArm = p.rightArm;
    final e = w.eating, g = _gift, m = _dinner;
    if (e != null && (e.hand == 0 ? right : left) > .5) {
      final a = Eating.actAt(e.dish, t - e.start);
      final up =
          1 + a.up * liftFor(e.dish, Eating.eatenAt(e.dish, t - e.start));
      e.hand == 0 ? right = up : left = up;
      nod -= a.back;
      mouth = math.max(mouth, a.mouth);
      turn *= 1 - a.up;
    } else if (m != null && m.course == Course.eating && _atTable(w)) {
      // Not quite in step with each other.
      final a = Eating.actAt(m.dish, m.ate - (w == me ? 0 : .35));
      right = math.max(.01, .55 + a.up * 1.45);
      nod += .14 * (1 - a.up) - a.back;
      mouth = math.max(mouth, a.mouth);
      turn *= .3;
    }
    if (g != null) {
      final k = ((t - g.start) / _Gift.seconds).clamp(0.0, 1.0);
      final out = math.sin(k * math.pi);
      final gives = g.mine == (w == me);
      final hand = gives
          ? g.from
          : w.hands.right == null
          ? 0
          : 1;
      reach = math.max(reach, 1.1 * math.min(1, out * 1.6));
      hand == 0 ? leftArm = .1 : rightArm = .1;
      hand == 0 ? right = 0 : left = 0;
      nod += .08 * out;
    }
    if (right == 0 &&
        left == 0 &&
        g == null &&
        nod == p.nod &&
        mouth == p.mouth) {
      return p;
    }
    return Pose(
      x: p.x,
      y: p.y,
      z: p.z,
      facing: p.facing,
      arms: p.arms,
      jump: p.jump,
      tilt: p.tilt,
      lean: p.lean,
      bend: p.bend,
      mouth: mouth,
      swing: p.swing,
      reach: reach,
      leftArm: leftArm,
      rightArm: rightArm,
      wrap: g == null ? p.wrap : 0,
      tuckLeft: p.tuckLeft,
      tuckRight: p.tuckRight,
      holdLeft: left,
      holdRight: right,
      sit: p.sit,
      knee: p.knee,
      foot: p.foot,
      roll: p.roll,
      nod: nod,
      turn: turn,
      blink: p.blink,
      look: p.look,
    );
  }

  /// Everything there is to eat in the picture. [a] and [b] are me and my
  /// partner, who is null when they are somewhere else.
  List<Body> _foodBodies(Actor a, Actor? b, double t) {
    final out = <Body>[];
    final m = _dinner, g = _gift, waiter = _waiter;
    final coming = m?.course == Course.coming && (waiter?.carries ?? false);
    if (m != null && !coming) out.add(m.onTable);
    if (_close) return out;
    for (final (w, who) in [(me, a), (you, b)]) {
      if (who == null) continue;
      if (_canHold(w)) {
        for (final hand in [0, 1]) {
          final dish = w.hands[hand];
          if (dish == null) continue;
          if (g != null && g.mine == (w == me) && g.from == hand) continue;
          final e = w.eating?.hand == hand ? w.eating : null;
          final act = e == null ? null : Eating.actAt(dish, t - e.start);
          out.add(
            inHand(
              who,
              dish,
              left: hand == 1,
              eaten: e == null ? 0 : Eating.eatenAt(dish, t - e.start),
              tip: act == null ? 0 : -act.up * (act.back > 0 ? .5 : .25),
            ),
          );
        }
        final e = w.eating;
        if (e != null && !Eating.isDrink(e.dish)) {
          final age = Eating.sinceBite(e.dish, t - e.start);
          final n = Eating.eatenAt(e.dish, t - e.start);
          if (age != null) {
            final c = crumbs(
              who,
              mealFor(e.dish)
                  .taste(math.max(0, n - 1 / Eating.mouthfulsOf(e.dish))),
              age,
            );
            if (c != null) out.add(c);
          }
        }
      }
      if (m != null && m.course == Course.eating && _atTable(w)) {
        final at = m.ate - (w == me ? 0 : .35);
        final act = Eating.actAt(m.dish, at);
        final eaten = Eating.eatenAt(m.dish, at);
        final age = Eating.sinceBite(m.dish, at);
        // A morsel goes up and does not come back down.
        final full = act.up > .02 && (age == null || age > 1);
        out.add(
          cutlery(
            who,
            m.dish,
            morsel: full ? mealFor(m.dish).taste(eaten) : null,
            sticks: m.level == 'hiromitsu',
          ),
        );
        if (age != null && !Eating.isDrink(m.dish)) {
          final c = crumbs(
            who,
            mealFor(m.dish)
                .taste(math.max(0, eaten - 1 / Eating.mouthfulsOf(m.dish))),
            age,
          );
          if (c != null) out.add(c);
        }
      }
    }
    if (g != null && b != null) {
      final from = g.mine ? a : b, to = g.mine ? b : a;
      out.add(
        between(
          from,
          to,
          g.dish,
          ((t - g.start) / _Gift.seconds - .35) / .35,
          fromLeft: g.from == 1,
          toLeft: _walkerOf(!g.mine).hands.right != null,
        ),
      );
    }
    return out;
  }
}
