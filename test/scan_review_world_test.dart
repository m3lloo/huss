// Found while checking the fixes of the big scan of our little world, its
// cinema and its films once more.
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/world_life.dart';
import 'package:huss/features/together/world/films.dart';
import 'package:huss/features/together/world/rides.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

const _a = AvatarConfig(skin: 2, hairColor: 1, shirt: 2, accessory: 3, body: 2);
const _b = AvatarConfig(skin: 1, hair: 5, hairColor: 6, shirt: 10, body: 1);

/// Who is turned by more than [most] from one picture to the next in [s].
List<String> _jerks(Film f, FilmShot s, double most) {
  final out = <String>[];
  var was = shownIn(f, s, 0, _a, _b).actors;
  for (var t = .05; t < s.seconds; t += .05) {
    final now = shownIn(f, s, t, _a, _b).actors;
    for (var j = 0; j < now.length && now.length == was.length; j++) {
      if (now[j].config != was[j].config) continue;
      final d = now[j].facing - was[j].facing;
      final turn = math.atan2(math.sin(d), math.cos(d)).abs();
      if (turn > most) {
        out.add(
          '${f.id} #${f.shots.indexOf(s)} "${s.lines.firstOrNull?.text}" at '
          '${t.toStringAsFixed(2)}: number $j turns ${turn.toStringAsFixed(2)}',
        );
      }
    }
    was = now;
  }
  return out;
}

void main() {
  for (final f in films) {
    test('${f.id}: people turn, also round a corner', () {
      final wrong = [
        for (final s in f.shots)
          // Except when they twirl.
          if (!s.lines.any((l) => l.text.startsWith('If someone asks me what')))
            ..._jerks(f, s, 1),
      ];
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    });

    // The love story has credits of its own.
    final end = f.shots.last;
    if (end.title != 'The End') continue;
    test('${f.id}: they wave and bow at the end without a jerk', () {
      expect(_jerks(f, end, .3), isEmpty);
    });
  }

  test('a ride that somebody was on long ago does not stand still', () {
    // It began half a minute into the shared time, which is over by now.
    final fair = FairRides()..began['coaster'] = 30;
    final at = [for (var t = 0.0; t < 30; t += 5) fair.timeOf('coaster', t)];
    expect(at.toSet(), hasLength(at.length));
    // Just before it sets off it waits, with or without somebody on it.
    expect(fair.timeOf('coaster', 29.2), 0);
    fair.ridden.add('coaster');
    expect(fair.timeOf('coaster', 29.2), 0);
    expect(fair.timeOf('coaster', 35), 5);
  });

  testWidgets('a gift that had to be sent twice counts once', (tester) async {
    fakePhone();
    await loadFonts();
    final h = await openApp(
      tester,
      '/together/u2/home',
      const Size(851, 393),
      online: true,
      before: (h) => h.bobbyIn('home', at: const Offset(6.4, -5)),
      space: _TwiceSpace(),
    );
    final s = screenOf(tester);
    s.standForTest(s.you.pos + const Offset(1.2, 0));
    s.me.hands.take('churro');
    await wait(tester, 1);
    await tester.tap(find.text('Give one to Bobby'));
    await wait(tester, 2);
    final room = jsonDecode(h.space.live['room']!.data) as Map;
    expect(room['k'], 'give');
    // Whoever hears of both takes the one from that time only once.
    expect((room['gifts'] as List).map((g) => (g as List)[1]), [room['n']]);
  });

  test('a late phone does not stop the chapter that was chosen since', () {
    const w = WorldLife(ticket: Ticket('star', start: 5000));
    final on = Life.skipTo(w, 'd', 'star', 60000, 90000).life;
    LifeChange hold(WorldLife w, int? showing) => Life.holdFilm(
      w,
      'd',
      'star',
      42000,
      gone: 'b',
      stays: 'a',
      showing: showing,
    );
    final late = hold(on, 5000).life.ticket!;
    expect((late.idle, late.start), (false, on.ticket!.start));
    expect(hold(w, 5000).life.ticket!.held, 42000);
    expect(hold(on, on.ticket!.start).life.ticket!.held, 42000);
    // Whoever walks out stops it, whatever they saw.
    expect(hold(on, null).life.ticket!.held, 42000);
  });
}

/// The connection drops just after it was written: it is written again.
class _TwiceSpace extends FakeSpaceRepository {
  @override
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  ) async {
    await super.editLive(pairId, game, change);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await super.editLive(pairId, game, change);
  }
}
