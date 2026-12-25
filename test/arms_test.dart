// Arms, everywhere they are drawn: in the films, on every seat and ride, in
// every move, pose and job. An arm is always on its own shoulder, two people
// next to each other have room for all four of them, what somebody holds is in
// a hand, and nobody holds the arms out for nothing.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/fit.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/level.dart' show Body;
import 'package:huss/features/together/world/photo_poses.dart';
import 'package:huss/features/together/world/rides.dart';
import 'package:huss/features/together/world/uses.dart';

const _wide = AvatarConfig(skin: 2, hairColor: 1, body: 0);
const _slim = AvatarConfig(skin: 1, hair: 5, hairColor: 6, body: 1);
const _middle = AvatarConfig(skin: 2, hairColor: 1, accessory: 3, body: 2);

const _casts = [(_middle, _slim), (_wide, _wide)];

typedef _Part = ({String limb, double side, List<V3> at});

/// How far [p] is from the box with corners [at].
double _off(V3 p, List<V3> at) {
  var out = const V3(0, 0, 0);
  final d = p - at[0];
  for (final e in [at[4] - at[0], at[2] - at[0], at[1] - at[0]]) {
    final u = e.unit, k = d.dot(u);
    if (k < 0) out = out + u * k;
    if (k > e.length) out = out + u * (k - e.length);
  }
  return out.length;
}

double _volume(_Part q) =>
    (q.at[4] - q.at[0]).length *
    (q.at[2] - q.at[0]).length *
    (q.at[1] - q.at[0]).length;

Iterable<_Part> _arm(List<_Part> all, double side) =>
    all.where((q) => q.limb == 'arm' && q.side == side && _volume(q) > .004);

/// How far each arm of [p] is from the shoulder it belongs to: where it is
/// when it just hangs there, with the rest of the body as it is now.
double _loose(Actor p) {
  final now = p.blocks;
  final calm = p
      .copyWith(
        reach: 0,
        arms: 0,
        wrap: 0,
        swing: 0,
        tuckLeft: 0,
        tuckRight: 0,
        holdLeft: 0,
        holdRight: 0,
        grip: 0,
      )
      .blocks;
  final face = calm.where((q) => q.limb == 'head').reduce((a, b) {
    return _volume(a) >= _volume(b) ? a : b;
  }).at;
  final head = face[0] + face[7];
  var worst = 0.0;
  for (final side in const [-1.0, 1.0]) {
    // The upper one: next to the head, whichever way up they are.
    final hangs = _arm(calm, side).reduce((a, b) {
      double away(_Part q) => (q.at[0] + q.at[7] - head).length;
      return away(a) <= away(b) ? a : b;
    }).at;
    // In the middle of the sleeve, a little under its top.
    final top = (hangs[2] + hangs[3] + hangs[6] + hangs[7]) * .25;
    final down = (hangs[0] - hangs[2]).unit;
    final joint = top + down * (.3 * Actor.scale * p.size);
    final d = _arm(now, side).map((q) => _off(joint, q.at)).reduce(math.min);
    worst = math.max(worst, d / p.size);
  }
  return worst;
}

/// A sleeve is .45 wide: with this the arm is still on the shoulder.
const _most = .1;

String _name(Film f, int i) {
  final s = f.shots[i];
  return '${f.id} #$i "${s.lines.isEmpty ? '' : s.lines.first.text}"';
}

/// Every shot of [f], every [step] seconds.
Iterable<(int, FilmShot, double, Moment)> _all(
  Film f,
  AvatarConfig a,
  AvatarConfig b, {
  double step = .7,
}) sync* {
  for (final (i, s) in f.shots.indexed) {
    for (var t = .3; t < s.seconds; t += step) {
      yield (i, s, t, shownIn(f, s, t, a, b));
    }
  }
}

void _none(Iterable<String> wrong) =>
    expect(wrong, isEmpty, reason: wrong.take(30).join('\n'));

/// The box round a thing.
({V3 lo, V3 hi})? _box(Body o) {
  if (o.polys.isEmpty) return null;
  var lo = const V3(99, 99, 99), hi = const V3(-99, -99, -99);
  for (final q in o.polys) {
    for (var i = 0; i < q.pts.length; i += 3) {
      final (x, y, z) = (q.pts[i], q.pts[i + 1], q.pts[i + 2]);
      lo = V3(math.min(lo.x, x), math.min(lo.y, y), math.min(lo.z, z));
      hi = V3(math.max(hi.x, x), math.max(hi.y, y), math.max(hi.z, z));
    }
  }
  return (lo: lo, hi: hi);
}

double _outOf(V3 p, ({V3 lo, V3 hi}) b) {
  double out(double v, double lo, double hi) => v < lo
      ? lo - v
      : v > hi
      ? v - hi
      : 0;
  return V3(
    out(p.x, b.lo.x, b.hi.x),
    out(p.y, b.lo.y, b.hi.y),
    out(p.z, b.lo.z, b.hi.z),
  ).length;
}

/// How far the nearer hand of [p] is from [b]: the end of the arm as it is
/// drawn, not where it would like to be.
double _handTo(Actor p, ({V3 lo, V3 hi}) b) {
  var least = 9.0;
  final all = p.blocks;
  for (final left in const [true, false]) {
    final palm = p.palm(left: left);
    // The arm has to get there.
    final short = _arm(
      all,
      left ? -1 : 1,
    ).map((q) => _off(palm, q.at)).reduce(math.min);
    least = math.min(least, _outOf(palm, b) + short);
  }
  return least;
}

/// Whoever is in seat [n] of [r] at [t], as wild as it gets with [thrill].
Actor _rider(Ride r, double t, int n, AvatarConfig c, double thrill) {
  final f = r.seat(t, n);
  final u = usesOf[rides.entries.firstWhere((e) => e.value == r).key]!;
  final tuck = r.tuck(n, both: true);
  return actorOf(
    doingPose(
      Doing.ride,
      t,
      const V3(0, 0, 0),
      0,
      seed: n.toDouble(),
      tuckLeft: tuck.left,
      tuckRight: tuck.right,
      thrill: thrill,
      roomy: u.roomy,
      stretched: u.stretched,
    ),
    c,
  ).copyWith(pos: f.o, facing: 0, stage: f.put);
}

void main() {
  group('every arm is on its shoulder', () {
    for (final f in films) {
      test('in ${f.id}', () {
        final wrong = <String, double>{};
        for (final (a, b) in _casts) {
          for (final (i, _, _, m) in _all(f, a, b)) {
            for (final (j, p) in m.actors.indexed) {
              final d = _loose(p);
              if (d < _most) continue;
              final key = '${_name(f, i)}: $j';
              wrong[key] = math.max(wrong[key] ?? 0, d);
            }
          }
        }
        _none([
          for (final e in wrong.entries)
            '${e.key} by ${e.value.toStringAsFixed(2)}',
        ]);
      });
    }

    test('in everything they do together', () {
      final wrong = <String>{};
      for (final k in Interaction.values) {
        for (final (a, b) in _casts) {
          for (var t = .1; t < k.seconds; t += .15) {
            final p = posesFor(
              k,
              t,
              meFrom: const Offset(-1.5, .3),
              partnerFrom: const Offset(1.5, 0),
              meLeft: true,
              room: roomFor(k, a, b),
            );
            for (final x in [actorOf(p.me, a), actorOf(p.partner, b)]) {
              if (_loose(x) >= _most) wrong.add('${k.name} at $t');
            }
          }
        }
      }
      _none(wrong);
    });

    test('in every pose of the photobooth', () {
      final wrong = <String>{};
      for (final (a, b) in _casts) {
        for (final (list, other) in [(photoPoses, b), (soloPoses, null)]) {
          for (final p in list) {
            final (x, y) = p.make(a, other);
            if (_loose(actorOf(x, a)) >= _most) wrong.add(p.name);
            if (y != null && _loose(actorOf(y, b)) >= _most) wrong.add(p.name);
          }
        }
      }
      _none(wrong);
    });

    test('and in no pose of the photobooth in somebody else', () {
      final wrong = <String>{};
      const carried = {'Piggyback', 'Bride carry', 'Up in the air'};
      for (final (a, b) in [..._casts, (_slim, _middle)]) {
        List<(String, Solid)> parts(Pose p, AvatarConfig c) => [
          for (final q in actorOf(p, c).blocks)
            if (Solid(q.at) case final s when s.size > .1) (q.limb, s),
        ];
        for (final p in photoPoses) {
          final (x, y) = p.make(a, b);
          final hers = parts(y!, b), held = carried.contains(p.name);
          for (final (m, u) in parts(x, a)) {
            for (final (n, v) in hers) {
              final most = switch ((m, n)) {
                ('head', 'head') => .05,
                // Hands in hands, and arms on what they hold.
                ('arm', 'arm') => .37,
                ('arm', _) || (_, 'arm') => held ? .36 : .27,
                ('leg', 'leg') => .23,
                _ => held ? .2 : .1,
              };
              final deep = u.into(v);
              if (deep > most) {
                wrong.add('${p.name}: $m/$n ${deep.toStringAsFixed(2)}');
              }
            }
          }
        }
      }
      _none(wrong);
    });

    test('on every seat and in every job', () {
      final wrong = <String>{};
      for (final MapEntry(key: id, value: u) in usesOf.entries) {
        if (u.doing == null) continue;
        for (final c in [_wide, _slim]) {
          for (final n in Iterable<int>.generate(u.seats.length)) {
            for (final both in {false, u.seats.length > 1}) {
              final tuck = tuckOn(u, n, both: both);
              for (var t = 0.0; t < 9; t += .37) {
                final x = actorOf(
                  doingPose(
                    u.doing!,
                    t,
                    u.seats[n],
                    u.face,
                    seed: n * 1.0,
                    tuckLeft: tuck.left,
                    tuckRight: tuck.right,
                  ),
                  c,
                );
                if (_loose(x) >= _most) wrong.add('$id, seat $n, both $both');
              }
            }
          }
        }
      }
      _none(wrong);
    });

    test('on every ride', () {
      final wrong = <String>{};
      for (final MapEntry(key: id, value: r) in rides.entries) {
        final long = r.trip == 0 ? 40.0 : r.trip;
        for (var n = 0; n < math.min(4, r.seats); n++) {
          for (var k = 0; k < 40; k++) {
            final x = _rider(r, long * k / 40, n, _wide, k.isEven ? 0 : 1);
            if (_loose(x) >= _most) wrong.add('$id, seat $n');
          }
        }
      }
      _none(wrong);
    });
  });

  group('shoulder to shoulder', () {
    test('every seat for two has room for two', () {
      for (final MapEntry(key: id, value: u) in usesOf.entries) {
        if (u.seats.length != 2 || u.doing == Doing.lie) continue;
        // In the bath they sit one behind the other.
        if (id == 'bathtub') continue;
        expect(
          (u.seats[0] - u.seats[1]).length,
          greaterThanOrEqualTo(Actor.beside),
          reason: id,
        );
      }
      for (final MapEntry(key: id, value: r) in rides.entries) {
        for (final t in const [0.0, 7.3, 19.1]) {
          expect(
            (r.seat(t, 0).o - r.seat(t, 1).o).length,
            greaterThanOrEqualTo(Actor.beside - .02),
            reason: id,
          );
        }
      }
    });

    for (final f in films) {
      test('in ${f.id}', () {
        final wrong = <String, double>{};
        for (final (a, b) in _casts) {
          for (final (i, _, _, m) in _all(f, a, b, step: .5)) {
            final all = m.actors;
            for (var j = 0; j < all.length; j++) {
              for (var k = j + 1; k < all.length; k++) {
                final p = all[j], q = all[k], d = q.pos - p.pos;
                if (p.stage != null || q.stage != null) continue;
                // Next to each other, and looking the same way.
                if (d.length > 2.2 || d.y.abs() > .4) continue;
                if (math.cos(p.facing - q.facing) < .8) continue;
                final ahead =
                    d.x * math.sin(p.facing) + d.z * math.cos(p.facing);
                if (ahead.abs() > .4 || d.length < .5) continue;
                // An arm round somebody is not in the way.
                if (p.busy > .3 || q.busy > .3) continue;
                if (math.max(p.arms, q.arms) > .1) continue;
                if (math.max(p.reach, q.reach) > .9) continue;
                final need = Actor.beside * (p.size + q.size) / 2;
                if (d.length > need - .06) continue;
                final key = '${_name(f, i)}: $j and $k';
                wrong[key] = math.max(wrong[key] ?? 0, need - d.length);
              }
            }
          }
        }
        _none([
          for (final e in wrong.entries)
            '${e.key}, ${e.value.toStringAsFixed(2)} too close',
        ]);
      });
    }
  });

  test('nobody has the feet through the side of the little boat', () {
    final wrong = <String>{};
    var seen = 0;
    final sea = films.firstWhere((f) => f.id == 'sea');
    for (final (a, b) in _casts) {
      for (final (i, _, _, m) in _all(sea, a, b)) {
        for (final o in m.bodies) {
          final box = _box(o);
          if (box == null) continue;
          final long = box.hi.x - box.lo.x, wide = box.hi.z - box.lo.z;
          if ((long - 3.9).abs() > .05 || (wide - 1.4).abs() > .05) continue;
          for (final p in m.actors) {
            if (_outOf(p.pos, box) > .5) continue;
            seen++;
            final out = p.blocks.where((q) => q.limb == 'leg').any((q) {
              return q.at.any((v) => v.z > box.hi.z || v.z < box.lo.z);
            });
            if (out) wrong.add(_name(sea, i));
          }
        }
      }
    }
    expect(seen, greaterThan(50));
    _none(wrong);
  });

  group('what somebody has is in the hands', () {
    for (final f in films) {
      test('in ${f.id}', () {
        final long = <String, double>{};
        const step = .4;
        for (final (i, _, _, m) in _all(f, _middle, _slim, step: step)) {
          for (final (n, o) in m.bodies.indexed) {
            final b = _box(o);
            if (b == null) continue;
            final size = b.hi - b.lo, mid = (b.lo + b.hi) * .5;
            if (math.max(size.x, math.max(size.y, size.z)) > .9) continue;
            for (final (j, p) in m.actors.indexed) {
              if (p.stage != null) continue;
              final d = mid - p.pos, k = p.size;
              if (math.sqrt(d.x * d.x + d.z * d.z) > 1.0 * k) continue;
              final feet = p.pos.y - .775 * p.sit * k;
              if (b.lo.y < feet + .7 * k || mid.y > feet + 1.95 * k) continue;
              if (m.actors.any((q) => _handTo(q, b) < .3)) continue;
              // A pencil.
              if (size.length < .12) continue;
              final key = '${_name(f, i)}: thing $n by $j';
              long[key] = (long[key] ?? 0) + step;
            }
          }
        }
        _none([
          for (final e in long.entries)
            // A moment on its way from one to the other is fine.
            if (e.value > 2.1) '${e.key} for ${e.value.toStringAsFixed(1)} s',
        ]);
      });

      test('and nobody holds the arms out for nothing in ${f.id}', () {
        final long = <String, double>{}, gaps = <int, double>{};
        const step = .4;
        for (final (i, _, _, m) in _all(f, _middle, _slim, step: step)) {
          for (final (j, p) in m.actors.indexed) {
            if (p.stage != null || p.arms > .1) continue;
            final fx = math.sin(p.facing), fz = math.cos(p.facing);
            // Both hands far out in front, as high as the shoulders.
            final out = [true, false].every((left) {
              final d = p.palm(left: left) - p.pos;
              return d.x * fx + d.z * fz > .6 * p.size &&
                  d.y > (1.45 - .775 * p.sit) * p.size;
            });
            if (!out) continue;
            // Clapping.
            final gap = (p.palm(left: true) - p.palm(left: false)).length;
            final was = gaps[j] ?? gap;
            gaps[j] = gap;
            if ((gap - was).abs() > .02) continue;
            // To somebody, or to a thing.
            final who = m.actors.any((q) {
              final d = q.pos - p.pos;
              return q != p && d.length < 3 && d.x * fx + d.z * fz > .3;
            });
            final what = m.bodies.any((o) {
              final b = _box(o);
              return b != null &&
                  (b.hi - b.lo).length < 5 &&
                  // Or its frame, for the lamp of the lighthouse.
                  _handTo(p, b) < .7;
            });
            if (who || what) continue;
            final key = '${_name(f, i)}: $j';
            long[key] = (long[key] ?? 0) + step;
          }
        }
        _none([
          for (final e in long.entries)
            if (e.value > 3) '${e.key} for ${e.value.toStringAsFixed(1)} s',
        ]);
      });
    }
  });
}
