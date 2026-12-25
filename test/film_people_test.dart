// How the people in the films move, measured at every moment of every shot:
// nobody goes through anybody, nobody walks backward or slides, nobody does
// the same thing twice because the camera changed, and what is outside a
// window stays outside.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/blocky_character.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/level.dart' show Body;

// The widest and the narrowest people there are.
const _casts = [
  (
    AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 2),
    AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1),
  ),
  (
    AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 0),
    AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 0),
  ),
];

/// One box of somebody, wherever it is turned.
class _Block {
  _Block(this.limb, this.at) {
    var m = const V3(0, 0, 0);
    for (final p in at) {
      m = m + p * .125;
    }
    mid = m;
    r = (at[0] - m).length;
    final e = [at[4] - at[0], at[2] - at[0], at[1] - at[0]];
    axes = [for (final x in e) x.unit];
    size = e.map((x) => x.length).reduce(math.min);
  }

  final String limb;
  final List<V3> at;
  late final V3 mid;
  late final double r, size;
  late final List<V3> axes;

  /// How deep this goes into [o]: the least it would have to move to be out.
  double into(_Block o) {
    if ((mid - o.mid).length > r + o.r) return 0;
    var least = 99.0;
    for (final x in [
      ...axes,
      ...o.axes,
      for (final p in axes)
        for (final q in o.axes)
          if (p.cross(q).length > .05) p.cross(q).unit,
    ]) {
      final (a0, a1) = _along(at, x);
      final (b0, b1) = _along(o.at, x);
      final over = math.min(a1, b1) - math.max(a0, b0);
      if (over <= 0) return 0;
      least = math.min(least, over);
    }
    return least;
  }

  static (double, double) _along(List<V3> at, V3 x) {
    var lo = 99.0, hi = -99.0;
    for (final p in at) {
      final d = p.dot(x);
      lo = math.min(lo, d);
      hi = math.max(hi, d);
    }
    return (lo, hi);
  }
}

List<_Block> _person(Actor p) {
  final out = <_Block>[];
  BlockyCharacterPainter.watch = (limb, side, at) => out.add(_Block(limb, at));
  p.faces(null);
  BlockyCharacterPainter.watch = null;
  // Not the noses and the buttons.
  return [
    for (final q in out)
      if (q.size > .12) q,
  ];
}

double _middle(double a, double b) => (a + b) / 2;

String _name(Film f, int i) {
  final s = f.shots[i];
  return '${f.id} #$i "${s.lines.isEmpty ? '' : s.lines.first.text}"';
}

/// Worst first, and only so many: enough to see what is wrong.
void _none(List<String> wrong) =>
    expect(wrong, isEmpty, reason: wrong.take(20).join('\n'));

void main() {
  for (final f in films) {
    test('${f.id}: nobody goes through anybody', () {
      final wrong = <String>[];
      for (final (a, b) in _casts) {
        for (final (i, s) in f.shots.indexed) {
          // For how long two of them are too deep in each other.
          final long = <String, double>{};
          const step = .4;
          for (var t = .2; t < s.seconds; t += step) {
            final m = shownIn(f, s, t, a, b);
            final all = [for (final p in m.actors) _person(p)];
            for (var j = 0; j < all.length; j++) {
              for (var k = j + 1; k < all.length; k++) {
                final d = m.actors[k].pos - m.actors[j].pos;
                if (d.x.abs() > 2.6 || d.z.abs() > 2.6) continue;
                for (final x in all[j]) {
                  for (final y in all[k]) {
                    final arms = [x, y].where((q) => q.limb == 'arm').length;
                    // Hands are held and arms lie round shoulders.
                    final most = const [.1, .16, .3][arms];
                    if (x.into(y) <= most) continue;
                    final key = '${_name(f, i)} $j and $k ($arms arms)';
                    long[key] = (long[key] ?? 0) + step;
                    if (arms == 0) long[key] = 9;
                  }
                }
              }
            }
          }
          for (final e in long.entries) {
            if (e.value > step) wrong.add('${e.key} for ${e.value}s');
          }
        }
      }
      _none(wrong);
    });

    test('${f.id}: everybody walks where they look, on their feet', () {
      final (a, b) = _casts.first;
      final wrong = <String>[];
      for (final (i, s) in f.shots.indexed) {
        final long = <String, double>{};
        void note(String what, double step) =>
            long[what] = (long[what] ?? 0) + step;
        const step = .2, dt = .05;
        for (var t = .1; t < s.seconds - dt; t += step) {
          final m = shownIn(f, s, t, a, b), n = shownIn(f, s, t + dt, a, b);
          final p = m.actors, q = n.actors;
          if (p.length != q.length) continue;
          for (var j = 0; j < p.length; j++) {
            // Whoever sits is carried by what they sit on.
            if (p[j].sit > .05 || q[j].sit > .05 || p[j].stage != null) {
              continue;
            }
            final d = q[j].pos - p[j].pos;
            final v = math.sqrt(d.x * d.x + d.z * d.z) / dt;
            final fx = math.sin(p[j].facing), fz = math.cos(p[j].facing);
            final steps = (q[j].swing - p[j].swing).abs();
            if (v > .3 && v < 14) {
              // Two who hold each other turn round each other.
              final pair = Iterable<int>.generate(p.length).any((k) {
                if (k == j) return false;
                final was = (p[k].pos - p[j].pos).length;
                return was < 2 &&
                    ((q[k].pos - q[j].pos).length - was).abs() < .02 &&
                    (q[k].pos - p[k].pos).dot(d) < 0;
              });
              if (pair) continue;
              if ((d.x * fx + d.z * fz) / dt / v < -.3) {
                note('$j walks backward', step);
              }
              if (v > .6 && steps < .001) note('$j slides', step);
            } else if (v <= .3 && steps > .02 && steps > 4 * v * dt + .01) {
              // Two in each other's arms may dance where they are.
              final dances = p.any(
                (o) =>
                    o != p[j] &&
                    (o.pos - p[j].pos).length < 2.4 &&
                    math.cos(o.facing - p[j].facing) < -.7 &&
                    o.reach > .05 &&
                    p[j].reach > .05,
              );
              if (dances) continue;
              // Whoever takes steps gets somewhere: on a road that goes on
              // and on if it has to, never on the spot before a still wall.
              note('$j walks on the spot', step);
            }
          }
        }
        for (final e in long.entries) {
          // A single step to the side or back is only human.
          if (e.value > .7) wrong.add('${_name(f, i)}: ${e.key} ${e.value}s');
        }
      }
      _none(wrong);
    });

    test('${f.id}: a new camera does not start anything again', () {
      final (a, b) = _casts.first;
      final wrong = <String>[];
      // On a road, how far they are from the camera that goes along.
      List<double> pose(Actor p, V3 along) => [
        p.pos.x - along.x,
        p.pos.y,
        p.pos.z - along.z,
        math.sin(p.facing),
        math.cos(p.facing),
        p.reach * p.leftArm,
        p.reach * p.rightArm,
        p.arms,
        p.sit,
        p.jump,
        p.wrap * p.reach,
        p.holdLeft,
        p.holdRight,
        p.bend,
      ];
      double off(List<double> x, List<double> y) {
        var s = 0.0;
        for (var i = 0; i < x.length; i++) {
          s += (x[i] - y[i]) * (x[i] - y[i]);
        }
        return math.sqrt(s);
      }

      bool same(AvatarConfig x, AvatarConfig y) =>
          x.skin == y.skin && x.hair == y.hair && x.hairColor == y.hairColor;
      String place(FilmShot s) =>
          '${s.top} ${(s.set.map((o) => o.id).toList()..sort()).join(',')}';

      // What one of the two does all through a shot, four times a second.
      const each = .25, w = 10;
      List<List<double>> acts(FilmShot s, AvatarConfig who) => [
        for (var t = .01; t < s.seconds; t += each)
          ...shownIn(f, s, t, a, b).actors
              .where((p) => same(p.config, who))
              .take(1)
              .map((p) => pose(p, roadAt(s, t))),
      ];
      // How far two stretches of a shot are from each other.
      double unlike(List<List<double>> x, int i, List<List<double>> y, int j) {
        var most = 0.0;
        for (var z = 0; z <= w && most < .5; z++) {
          most = math.max(most, off(x[i + z], y[j + z]));
        }
        return most;
      }

      for (final who in [a, b]) {
        var was = acts(f.shots.first, who);
        for (var i = 1; i < f.shots.length; i++) {
          final before = was, now = was = acts(f.shots[i], who);
          if (now.isEmpty || before.isEmpty) continue;
          if (f.shots[i].later) continue;
          if (place(f.shots[i]) != place(f.shots[i - 1])) continue;
          final name = '${_name(f, i)} ${who == a ? 'a' : 'b'}';
          final e = before.last, s = now.first;
          final dx = s[0] - e[0], dz = s[2] - e[2];
          if (math.sqrt(dx * dx + dz * dz) > 1.1) {
            wrong.add('$name is somewhere else after the cut');
          }
          if ((e[8] - s[8]).abs() > .5) {
            wrong.add('$name sat down or got up in the cut');
          }
          search:
          for (var y = 0; y + w < now.length; y += 2) {
            // Has to be something one sees: going, sitting down, getting up.
            var moved = 0.0;
            for (final c in const [0, 1, 2, 8]) {
              final all = [for (var z = 0; z <= w; z++) now[y + z][c]];
              moved += all.reduce(math.max) - all.reduce(math.min);
            }
            if (moved < .5) continue;
            for (var x = 0; x + w < before.length; x++) {
              if (unlike(now, y, before, x) > .3) continue;
              // Rocking and dancing, they did it all the time.
              final always = Iterable<int>.generate(before.length - w).any(
                (z) => (z - x).abs() >= w && unlike(before, z, before, x) < .45,
              );
              if (always) continue;
              wrong.add(
                '$name does at ${y * each}s what was done at ${x * each}s '
                'of the shot before',
              );
              break search;
            }
          }
        }
      }

      // The same for what they ride in and what they carry.
      for (var i = 1; i < f.shots.length; i++) {
        final p = f.shots[i - 1], s = f.shots[i];
        if (place(p) != place(s) || s.later) continue;
        final e = shownIn(f, p, p.seconds - .01, a, b).bodies;
        final q = shownIn(f, s, .01, a, b).bodies;
        for (final x in q) {
          bool like(Body o) => o.polys.length == x.polys.length;
          if (x.polys.length < 30 || q.where(like).length != 1) continue;
          final y = e.where(like).toList();
          if (y.length != 1) continue;
          final dx = _middle(x.x0, x.x1) - _middle(y[0].x0, y[0].x1);
          final dz = _middle(x.z0, x.z1) - _middle(y[0].z0, y[0].z1);
          if (math.sqrt(dx * dx + dz * dz) > 1.1) {
            wrong.add('${_name(f, i)} a thing jumps in the cut');
          }
        }
      }
      _none(wrong);
    });

    test('${f.id}: what is outside is behind the window', () {
      final (a, b) = _casts.first;
      final wrong = <String>[];
      for (final (i, s) in f.shots.indexed) {
        final panes = s.set.where((o) => o.id.endsWith('window')).toList();
        for (var t = .2; t < s.seconds; t += .8) {
          final m = shownIn(f, s, t, a, b);
          if (m.out.isEmpty) continue;
          final wall = panes.map((o) => o.z).fold(-2.0, math.min);
          if (m.out.any((o) => o.polys.isNotEmpty && o.z1 > wall)) {
            wrong.add('${_name(f, i)} at ${t.toStringAsFixed(1)}s');
          }
          if (panes.isEmpty) wrong.add('${_name(f, i)} has no window');
        }
      }
      _none(wrong);
    });
  }
}
