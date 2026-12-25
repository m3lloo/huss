// Everything the two can do together, measured at every moment: no heads, bodies
// or arms go through each other, a kiss is a kiss and a hug is a hug, and
// afterwards they look each other in the eyes.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/graphics/fit.dart';
import 'package:huss/core/graphics/solid.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/features/together/room/room3d.dart';
import 'package:huss/features/together/room/room_choreo.dart';

const _boy = AvatarConfig(skin: 2, hairColor: 1, accessory: 3, body: 2);
const _girl = AvatarConfig(skin: 1, hair: 5, hairColor: 6, body: 1);

final _casts = [
  (_boy, _girl),
  (_girl, _boy),
  (const AvatarConfig(body: 0), const AvatarConfig(body: 0, hair: 2)),
  (
    const AvatarConfig(top: 11, hair: 16, bottom: 8, shoes: 7),
    const AvatarConfig(top: 8, hair: 2, bottom: 9, shoes: 8, body: 1),
  ),
];

double _wrap(double a) => math.atan2(math.sin(a), math.cos(a));

({Pose me, Pose partner}) _at(
  Interaction k,
  double t,
  AvatarConfig a,
  AvatarConfig b, {
  Offset me = const Offset(-1.5, .3),
  Offset them = const Offset(1.5, 0),
  bool swap = false,
}) => posesFor(
  k,
  t,
  meFrom: me,
  partnerFrom: them,
  meLeft: true,
  room: roomFor(k, a, b),
  swap: swap,
);

V3 _face(Pose p) => actorOf(p, _boy).place(const V3(0, 4.6, .56));

void main() {
  for (final k in Interaction.values) {
    test('${k.name}: nobody goes through anybody', () {
      final wrong = <String, double>{}, worst = <String, double>{};
      for (final (a, b) in _casts) {
        for (var t = .1; t < k.seconds; t += .15) {
          final p = _at(k, t, a, b);
          List<(String, Solid)> parts(Pose p, AvatarConfig c) => [
            for (final q in actorOf(p, c).blocks)
              if (Solid(q.at) case final s when s.size > .1) (q.limb, s),
          ];
          final x = parts(p.me, a), y = parts(p.partner, b);
          for (final (m, u) in x) {
            for (final (n, v) in y) {
              final deep = u.into(v);
              final arms = [m, n].where((l) => l == 'arm').length;
              final most = switch ((m, n)) {
                ('head', 'head') => .05,
                // Arms hold: they lie on what they hold.
                ('arm', 'arm') => .36,
                _ when arms > 0 => k.carries ? .36 : .27,
                // Toes and heels, two steps from each other.
                ('leg', 'leg') => .23,
                // Whoever is carried lies against the other one.
                _ when k.carries => .2,
                _ => .1,
              };
              if (deep > most) {
                final key = '$m/$n ${a.top}${b.top}';
                worst[key] = math.max(worst[key] ?? 0, deep);
                wrong[key] = (wrong[key] ?? 0) + .15;
                if (deep > most * 2) wrong[key] = 9;
              }
            }
          }
        }
      }
      wrong.removeWhere((_, long) => long < .5);
      expect([
        for (final e in wrong.entries)
          '${k.name} ${e.key} ${worst[e.key]!.toStringAsFixed(2)} for ${e.value.toStringAsFixed(1)}',
      ], isEmpty);
    });
  }

  test('afterwards they stand close and look each other in the eyes', () {
    for (final k in Interaction.values) {
      for (final swap in [false, true]) {
        for (final them in const [
          Offset(1.5, 0),
          Offset(-.4, 3),
          Offset(-4, 1),
        ]) {
          final p = _at(
            k,
            k.seconds - .002,
            _boy,
            _girl,
            them: them,
            swap: swap,
          );
          final d = Offset(p.partner.x - p.me.x, p.partner.z - p.me.z);
          final to = math.atan2(d.dx, d.dy);
          expect(
            _wrap(p.me.facing + p.me.turn - to).abs(),
            lessThan(.12),
            reason: '${k.name} me $them',
          );
          expect(
            _wrap(p.partner.facing + p.partner.turn - to - math.pi).abs(),
            lessThan(.12),
            reason: '${k.name} partner $them',
          );
          expect((p.me.y, p.partner.y), (0, 0), reason: k.name);
          expect(p.me.blink + p.partner.blink, lessThan(.1), reason: k.name);
        }
      }
    }
  });

  test('nobody jumps from one spot to another', () {
    for (final k in Interaction.values) {
      ({Pose me, Pose partner})? was;
      for (var t = 0.0; t < k.seconds; t += .02) {
        final p = _at(k, t, _boy, _girl);
        if (was case final w?) {
          for (final (a, b) in [(w.me, p.me), (w.partner, p.partner)]) {
            final d = V3(b.x - a.x, b.y - a.y, b.z - a.z).length;
            expect(d, lessThan(.17), reason: '${k.name} at $t');
            final turn = _wrap(b.facing - a.facing).abs();
            expect(turn, lessThan(.5), reason: '${k.name} turns at $t');
          }
        }
        was = p;
      }
    }
  });

  test('a kiss is a kiss, and a hug is close', () {
    for (final (a, b) in _casts) {
      for (final (k, near) in const [
        (Interaction.kiss, .16),
        (Interaction.hug, .35),
      ]) {
        final p = _at(k, k.seconds * .5, a, b);
        final d = (_face(p.me) - _face(p.partner)).length;
        expect(d, lessThan(near + roomFor(k, a, b)), reason: k.name);
        expect(p.me.blink, greaterThan(.8), reason: k.name);
      }
    }
  });

  test('whatever they wear, the heads stay apart', () {
    final dice = math.Random(7);
    for (var i = 0; i < 12; i++) {
      AvatarConfig any() => AvatarConfig(
        hair: dice.nextInt(16),
        accessory: dice.nextInt(12),
        top: dice.nextInt(12),
        body: dice.nextInt(3),
      );
      final a = any(), b = any();
      for (final k in const [Interaction.kiss, Interaction.hug]) {
        final room = roomFor(k, a, b);
        expect(room, lessThan(.5), reason: '${k.name} $i');
        expect(headsApart(k, a, b, room: room), isTrue);
      }
    }
  });
}
