import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'booth_talk.dart';
import 'level.dart';

/// Where somebody is and where they are going, as one phone tells the other.
///
/// Each of the two writes a document of their own (see [docOf]) without reading
/// it first. They used to share one that was read and written in one step: with
/// both walking, half of the steps were lost and the rest came seconds late.
class Footstep {
  const Footstep({
    required this.level,
    required this.at,
    this.pos,
    this.face = 0,
    this.busy = '',
    this.speed = Offset.zero,
    this.way = const [],
    this.hands = '',
    this.eats = 0,
    this.ride = 0,
    this.booth,
    this.carry,
  });

  /// Who has whom in their arms, as they know it.
  final CarryNote? carry;

  /// What they have chosen in the photobooth while they are in it.
  final BoothTalk? booth;

  /// When the go of the ride they are on began, on the shared clock; 0 while
  /// it waits for somebody.
  final int ride;

  /// What they hold (see `Hands`), and when they began to eat it, on the
  /// shared clock; 0 when they are not eating.
  final String hands;
  final int eats;

  /// Empty when they left the world.
  final String level;

  /// When this was written, in milliseconds on the shared clock.
  final int at;
  final Offset? pos;
  final double face;

  /// What they sit on or use, and which seat of it.
  final String busy;

  /// How they walk, in metres a second, or the corners on their way when they
  /// go to a certain spot: the same way round everything, on both phones.
  final Offset speed;
  final List<Offset> way;

  /// The document [uid] writes in, of the two that a pair has for this.
  static String docOf(String uid, String other) =>
      uid.compareTo(other) < 0 ? 'pos' : 'where';

  static const _corners = 12;
  static double _r(double v) => double.parse(v.toStringAsFixed(2));

  String encode(String uid) => jsonEncode({
    uid: {
      'l': level,
      'n': at,
      if (pos case final p?) ...{'x': _r(p.dx), 'z': _r(p.dy)},
      'f': _r(face),
      'a': busy,
      if (hands.isNotEmpty) 'h': hands,
      if (eats > 0) 'e': eats,
      if (ride > 0) 'r': ride,
      'b': ?booth?.encode(),
      'c': ?carry?.encode(),
      if (speed != Offset.zero) 's': [_r(speed.dx), _r(speed.dy)],
      if (way.isNotEmpty)
        'g': [
          for (final p in way.take(_corners)) ...[_r(p.dx), _r(p.dy)],
        ],
    },
  });

  /// What [uid] last wrote, or null.
  static Footstep? decode(String? data, String uid) {
    if (data == null || data.isEmpty) return null;
    Offset? spot(Object? x, Object? z) =>
        x is num && z is num && x.isFinite && z.isFinite
        ? Offset(x.toDouble(), z.toDouble())
        : null;
    Offset? two(Object? v) =>
        v is List && v.length == 2 ? spot(v[0], v[1]) : null;
    try {
      final m = (jsonDecode(data) as Map)[uid];
      if (m is! Map) return null;
      return Footstep(
        level: '${m['l'] ?? ''}',
        at: (m['n'] as num?)?.toInt() ?? 0,
        pos: spot(m['x'], m['z']),
        face: (m['f'] as num?)?.toDouble() ?? 0,
        busy: m['a'] is String ? m['a'] as String : '',
        hands: m['h'] is String ? m['h'] as String : '',
        eats: (m['e'] as num?)?.toInt() ?? 0,
        ride: (m['r'] as num?)?.toInt() ?? 0,
        booth: BoothTalk.decode(m['b']),
        carry: CarryNote.decode(m['c']),
        speed: two(m['s']) ?? Offset.zero,
        way: [
          if (m['g'] case final List g)
            for (var i = 0; i + 1 < math.min(g.length, 2 * _corners); i += 2)
              ?spot(g[i], g[i + 1]),
        ],
      );
    } catch (_) {
      return null;
    }
  }
}

/// One of us has the other in their arms or on their back. It goes along with
/// every message about where somebody is, so that both phones always end up
/// with the same, also when the news of picking up or putting down got lost.
class CarryNote {
  const CarryNote(
    this.kind,
    this.at, {
    required this.mine,
    this.mirror = false,
  });

  /// The name of the interaction.
  final String kind;

  /// When it began, in milliseconds on the shared clock. It tells one time from
  /// another.
  final int at;

  /// Whether whoever writes this carries, and on which arm the head is.
  final bool mine, mirror;

  /// How long after the start they may not have heard of it yet, and two moves
  /// count as pressed at the same moment.
  static const grace = 6000, crossing = 8000;

  List<Object> encode() => [kind, at, mine ? 1 : 0, mirror ? 1 : 0];

  static CarryNote? decode(Object? v) =>
      v is List && v.length == 4 && v[1] is num
      ? CarryNote(
          '${v[0]}',
          (v[1] as num).toInt(),
          mine: v[2] == 1,
          mirror: v[3] == 1,
        )
      : null;

  /// Whether what my partner began at [theirs] goes on, and not what I began at
  /// [mine]. Pressed at the same moment, the first counts, on both phones; when
  /// both are the same [first] decides. A later one is simply newer.
  static bool yields(int mine, int theirs, {required bool first}) =>
      (theirs - mine).abs() < crossing
      ? theirs < mine || theirs == mine && first
      : theirs > mine;
}

/// How fast somebody walks with [left] metres to go: a long way is run.
/// With somebody in the arms it is slower, and always the same.
double paceFor(double left, {bool carrying = false}) =>
    carrying ? carryPace : 3.1 + ((left - 4) * .35).clamp(0.0, 2.4);
const carryPace = 2.4;

/// How much there is still to walk from [pos] along [way].
double leftOf(Offset pos, List<Offset> way) =>
    way.isEmpty ? 0 : (way.first - pos).distance + (way.length - 1) * 3;

/// Decides when a walk is worth telling: at once when something changes, now
/// and then while it does not. Every message counts for the free plan.
class StepSender {
  double _at = -10;
  bool _moving = false;
  Offset _wish = Offset.zero;
  Offset? _goal;

  /// The least time between two messages, and the most while walking on
  /// straight or to a goal the other phone knows.
  static const least = .2, onward = .6, known = 1.2;

  /// Messages sent today, by this phone. The free plan has 20000 writes a day
  /// for everything in the app, so after [plenty] (half an hour of nothing but
  /// walking together) they come less often. Walking stays smooth.
  static const plenty = 4000;
  static int today = 0, _day = 0;

  static bool _thrifty() {
    final day = DateTime.now().toUtc().day;
    if (day != _day) {
      _day = day;
      today = 0;
    }
    return today >= plenty;
  }

  bool due(
    double t, {
    required bool moving,
    required Offset wish,
    Offset? goal,
  }) {
    final news =
        moving != _moving ||
        (moving &&
            (goal != _goal || (goal == null && (wish - _wish).distance > .9)));
    final gap = t - _at, thrifty = _thrifty();
    final wait = news
        ? (thrifty ? .6 : least)
        : !moving
        ? double.infinity
        : goal == null
        ? (thrifty ? 1.0 : onward)
        : (thrifty ? 4.0 : known);
    if (gap < wait) return false;
    today++;
    _at = t;
    _moving = moving;
    _wish = wish;
    _goal = goal;
    return true;
  }
}

/// Walks somebody the way their messages say, and on between two of them, so
/// they move all the time and not in hops.
class StepFollower {
  Offset pos = Offset.zero;
  List<Offset> _way = const [];
  Offset _speed = Offset.zero;
  bool _carrying = false;

  /// For how long to walk on without hearing anything.
  double _trust = 0;
  static const patience = 1.1;

  bool get moving => _way.isNotEmpty || (_speed != Offset.zero && _trust > 0);

  /// Is at [p] now, standing still.
  void jump(Offset p) {
    pos = p;
    _way = const [];
    _speed = Offset.zero;
  }

  void hear(Footstep s, WalkMap walk) {
    final p = s.pos;
    if (p == null) return;
    jump(walk.nearest(p));
    if (s.busy.isNotEmpty) return;
    _carrying = s.carry != null;
    if (s.way.isNotEmpty) {
      _way = [...s.way];
    } else {
      _speed = s.speed;
      _trust = patience;
    }
  }

  void tick(double dt, WalkMap walk) {
    if (_way.isNotEmpty) {
      var go = paceFor(leftOf(pos, _way), carrying: _carrying) * dt;
      while (go > 0 && _way.isNotEmpty) {
        final d = _way.first - pos;
        if (d.distance > go) {
          pos += d / d.distance * go;
          return;
        }
        go -= d.distance;
        pos = _way.removeAt(0);
      }
    } else if (_speed != Offset.zero && _trust > 0) {
      _trust -= dt;
      pos = walk.step(pos, _speed * dt);
    }
  }

  /// The next place of somebody at [from] who is catching up with [pos].
  Offset chase(Offset from, double dt) {
    final d = pos - from, far = d.distance;
    if (far < .004) return pos;
    // Most of the way at once, but never faster than one can run.
    final go = math.min(far * (1 - math.exp(-dt * 9)), 8.5 * dt);
    return from + d / far * go;
  }
}
