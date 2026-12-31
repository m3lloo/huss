// Found while looking through every place of our little world: gates and arches
// one walks through, and who holds the umbrella for two.
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/theme/new_year.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/world/level.dart';
import 'package:huss/features/together/world/places.dart';
import 'package:huss/features/together/world/steps.dart';
import 'package:huss/features/together/world/weather.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

WorldScene _place(String id, {bool newYear = false}) {
  NewYear.today = newYear ? DateTime(2026, 12, 25) : DateTime(2026, 6, 15);
  return WorldScene(placeById(id));
}

/// Where one gets from [from] by pushing the stick one way for [far].
Offset _push(WorldScene s, Offset from, Offset way, double far) {
  var p = from;
  for (var i = 0; i < far / .05; i++) {
    p = s.walk.step(p, way * .05);
  }
  return p;
}

const _north = Offset(0, -1);

void main() {
  setUpAll(loadFonts);
  setUp(fakePhone);
  tearDown(() {
    NewYear.today = null;
    Weather.always = null;
  });

  test('straight through the gate of the fair', () {
    final s = _place('fair'), at = s.level.start;
    expect(_push(s, at, _north, 6).dy, lessThan(at.dy - 5));
    expect(s.walk.path(at, at + const Offset(0, -6)), hasLength(1));
    // Its towers are still in the way.
    expect(s.walk.free(const Offset(-4.4, 6.2)), isFalse);
    expect(s.walk.free(const Offset(4.4, 6.2)), isFalse);
  });

  test('one walks between the posts of every arch and string of lights', () {
    const open = {
      'arch',
      'fairgate',
      'flagline',
      'newyeararch',
      'stringlights',
    };
    final seen = <String>{}, bad = <String>[];
    for (final l in places) {
      for (final a in _place(l.id, newYear: true).areas) {
        for (final s in a.all.where((s) => open.contains(s.id))) {
          seen.add(s.id);
          final feet = s.feet(), all = s.footprint()!;
          if (feet.length != 2) bad.add('${l.id} ${s.key}: $feet');
          if (feet.any((f) => f.inflate(.5).contains(all.center))) {
            bad.add('${l.id} ${s.key} is shut in the middle');
          }
          if (feet.any((f) => f.expandToInclude(all) != all)) {
            bad.add('${l.id} ${s.key} has a foot somewhere else');
          }
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
    expect(seen, open);
  });

  for (final newYear in [false, true]) {
    test('no door is shut by what stands before it, New Year: $newYear', () {
      final bad = <String>[];
      final scenes = {
        for (final l in places) l.id: _place(l.id, newYear: newYear),
      };
      for (final from in scenes.values) {
        for (final e in from.level.exits) {
          // Back out through the door one came in by, with the stick alone.
          final to = scenes[e.to]!;
          for (final back in to.level.exits) {
            if (back.to != from.level.id) continue;
            final d = back.at - e.arrive;
            if (d.dx.abs() > .3 && d.dy.abs() > .3) continue;
            final p = _push(to, e.arrive, d / d.distance, d.distance + .4);
            if ((p - back.at).distance > .8) {
              bad.add('${e.to}: ${back.label} from ${e.arrive} ends at $p');
            }
          }
        }
      }
      expect(bad, isEmpty, reason: bad.join('\n'));
    });
  }

  test('through the arch of the park and on to the fair', () {
    final s = _place('town');
    final fair = s.level.exits.singleWhere((e) => e.to == 'fair').at;
    final arch = s.areas
        .expand((a) => a.all)
        .singleWhere((p) => p.id == 'arch');
    final under = Offset(arch.pos.x, arch.pos.z);
    expect(s.walk.free(under), isTrue);
    expect(s.walk.clear(under + const Offset(0, -1), under), isTrue);
    expect(s.walk.connected(s.level.start, fair), isTrue);
  });

  // Which of the two holds it goes by their ids, so one time it is me and one
  // time the other.
  for (final them in ['u2', 'a1']) {
    testWidgets('a hand free holds the umbrella for two, with $them', (
      tester,
    ) async {
      Weather.always = Weather.rainy;
      final h = await openApp(
        tester,
        '/together/$them/home',
        const Size(851, 393),
        online: true,
        before: (h) async {
          if (them == 'u2') return;
          h.profiles.add(
            UserProfile(
              uid: them,
              username: 'ann',
              displayName: 'Ann',
              hussCode: '333333',
            ),
          );
          await h.conns.sendRequest(myUid: them, target: mello);
          await h.conns.accept(myUid: 'u1', connectionId: '${them}_u1');
        },
      );
      final s = screenOf(tester);
      await s.travelTo(tester, 'town');
      await h.space.setLive(
        '',
        Footstep.docOf(them, 'u1'),
        Footstep(
          level: 'town',
          at: SharedClock.ms,
          pos: s.me.pos + const Offset(1.2, 0),
        ).encode(them),
      );
      await wait(tester, 4);
      final (holds, other) = them == 'u2' ? (s.me, s.you) : (s.you, s.me);
      expect(holds.umbrella, isNotNull);
      expect(other.umbrella, isNull);
      holds.hands
        ..take('churros')
        ..take('churros');
      await wait(tester, 2);
      expect(holds.umbrella, isNull);
      expect(other.umbrella, isNotNull);
    });
  }
}
