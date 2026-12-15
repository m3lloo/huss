import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/sync_logic.dart';
import 'package:huss/domain/models/space.dart';
import 'package:huss/features/together/date_calendar_screen.dart';

void main() {
  group('Space', () {
    test('a missing document starts with coins and two items', () {
      final s = Space.fromMap(null);
      expect(s.coins, Space.startingCoins);
      expect(s.owned, containsAll(['plant', 'heart']));
      expect(s.placed, isNotEmpty);
    });

    test('round-trips through a map and ignores junk', () {
      final s = Space.fromMap({
        'coins': 7,
        'owned': ['sofa', 3],
        'placed': [
          {'id': 'sofa', 'x': 0.4, 'y': 2.0},
          'nonsense',
        ],
        'scores': {'a': 12, 'b': 'x'},
        'bestTeam': 30,
      });
      expect(s.coins, 7);
      expect(s.owned, ['sofa']);
      expect(s.placed.single.y, 1.0);
      expect(s.scores, {'a': 12});
      expect(Space.fromMap(s.toMap()).bestTeam, 30);
    });

    test('dragging keeps furniture inside the room', () {
      final p = const PlacedItem(id: 'x', x: 0.5, y: 0.5).moved(3, -3);
      expect(p.x, 0.96);
      expect(p.y, 0.04);
    });
  });

  group('DatePlan', () {
    test('day keys are zero padded and parse back', () {
      expect(DatePlan.dayKey(DateTime(2026, 2, 4)), '2026-02-04');
      expect(DatePlan.parseDay('2026-02-04'), DateTime(2026, 2, 4));
      expect(DatePlan.parseDay('nope'), isNull);
    });
  });

  group('MonthGrid', () {
    test('lays out a Monday-first month', () {
      // 1 Dec 2025 is a Monday, 1 Feb 2026 a Sunday.
      expect(MonthGrid.leadingBlanks(DateTime(2025, 12)), 0);
      expect(MonthGrid.leadingBlanks(DateTime(2026, 2)), 6);
      expect(MonthGrid.daysIn(DateTime(2028, 2)), 29);
      expect(MonthGrid.daysIn(DateTime(2026, 12)), 31);
    });
  });

  group('SyncRound', () {
    test('taps on the beat score, count-in beats and misses do not', () {
      final r = SyncRound();
      final iv = r.intervalMs;
      expect(r.tap(0), TapJudge.miss, reason: 'count-in beat');
      expect(r.tap(r.beatTime(3)), TapJudge.perfect);
      expect(r.tap(r.beatTime(3)), TapJudge.miss, reason: 'a beat scores once');
      expect(r.tap(r.beatTime(4) + 100), TapJudge.good);
      expect(r.tap(r.beatTime(5) + iv / 2), TapJudge.miss);
      expect(r.hits, 2);
      expect(r.perfect, 1);
    });

    test('percent, coins and team score', () {
      final r = SyncRound(beats: 4);
      for (var i = 3; i < 5; i++) {
        r.tap(r.beatTime(i));
      }
      expect(r.percent, 50);
      expect(SyncRound.coinsFor(24), 8);
      expect(SyncRound.teamPercent(80, 61), 71);
    });
  });

  group('SyncSession', () {
    test('reads ready flags and results, ignoring junk', () {
      final s = SyncSession.fromMap({
        'round': 2,
        'ready': {'a': 3, 'b': 'x'},
        'results': {
          'a': {'round': 2, 'hits': 20, 'perfect': 9, 'beats': 24},
          'b': 5,
        },
      });
      expect(s.round, 2);
      expect(s.ready, {'a': 3});
      expect(s.results['a']!.percent, 83);
      expect(s.results.containsKey('b'), isFalse);
    });
  });
}
