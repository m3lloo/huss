import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/huss_event.dart';
import 'package:huss/domain/models/user_profile.dart';

const _p = UserProfile(
  uid: 'b',
  username: 'bob',
  displayName: 'Bob',
  hussCode: '111111',
);
HussEvent _e(bool mine, DateTime at) => HussEvent(
  id: '${at.microsecondsSinceEpoch}$mine',
  other: _p,
  sentByMe: mine,
  createdAt: at,
);

void main() {
  group('double HUSS', () {
    test('send then receive inside the window is a double', () {
      final t = DateTime.utc(2026, 1, 1, 12);
      final d = DoubleHussTracker();
      expect(d.noteSent('b', t), isFalse);
      expect(d.noteReceived('b', t.add(const Duration(seconds: 20))), isTrue);
    });
    test('receive then send inside the window is a double', () {
      final t = DateTime.utc(2026, 1, 1, 12);
      final d = DoubleHussTracker();
      expect(d.noteReceived('b', t), isFalse);
      expect(d.noteSent('b', t.add(const Duration(seconds: 5))), isTrue);
    });
    test('too slow, or a different person, is not a double', () {
      final t = DateTime.utc(2026, 1, 1, 12);
      final d = DoubleHussTracker();
      d.noteSent('b', t);
      expect(d.noteReceived('b', t.add(const Duration(seconds: 31))), isFalse);
      expect(d.noteReceived('c', t.add(const Duration(seconds: 1))), isFalse);
    });
  });

  group('streaks', () {
    final now = DateTime.utc(2026, 3, 10, 15);
    DateTime day(int d) => DateTime.utc(2026, 3, d, 9);

    test('both people on consecutive days build a streak', () {
      final s = computeStreak([
        for (final d in [8, 9, 10]) ...[_e(true, day(d)), _e(false, day(d))],
      ], now);
      expect((s.current, s.longest, s.total), (3, 3, 3));
    });
    test('one person spamming never counts', () {
      final s = computeStreak([
        for (var i = 0; i < 20; i++) _e(true, day(10)),
      ], now);
      expect((s.current, s.longest, s.total), (0, 0, 0));
    });
    test('many HUSSes in one day count once', () {
      final s = computeStreak([
        for (var i = 0; i < 5; i++) ...[_e(true, day(10)), _e(false, day(10))],
      ], now);
      expect((s.current, s.total), (1, 1));
    });
    test('streak survives until the end of the next day, then resets', () {
      final events = [
        for (final d in [7, 8, 9]) ...[_e(true, day(d)), _e(false, day(d))],
      ];
      expect(
        computeStreak(events, now).current,
        3,
      ); // yesterday was the last day
      expect(
        computeStreak(events, now.add(const Duration(days: 1))).current,
        0,
      );
      expect(
        computeStreak(events, now.add(const Duration(days: 1))).longest,
        3,
      );
    });
    test('a gap splits the run', () {
      final s = computeStreak([
        for (final d in [1, 2, 3, 6, 7]) ...[
          _e(true, day(d)),
          _e(false, day(d)),
        ],
      ], DateTime.utc(2026, 3, 7, 10));
      expect((s.current, s.longest, s.total), (2, 3, 5));
    });
  });

  group('streak restores', () {
    DateTime day(int d, [int h = 9]) => DateTime.utc(2026, 3, d, h);
    List<HussEvent> both(Iterable<int> days) => [
      for (final d in days) ...[_e(true, day(d)), _e(false, day(d))],
    ];
    const dayOf = dayNumber;

    test('a missed day ends the streak and offers one restore', () {
      final events = both([6, 7, 8]);
      final now = day(10, 15);
      expect(computeStreak(events, now).current, 0);
      final brk = restorableBreak(events, now)!;
      expect((brk.day, brk.lost), (dayOf(day(9)), 3));
    });
    test('nothing to restore while the streak is still alive', () {
      expect(restorableBreak(both([7, 8, 9]), day(10, 15)), isNull);
      expect(restorableBreak(both([8, 9, 10]), day(10, 15)), isNull);
    });
    test('two missed days cannot be restored', () {
      expect(restorableBreak(both([5, 6, 7]), day(10, 15)), isNull);
    });
    test('a run of one day is not worth restoring', () {
      expect(restorableBreak(both([8]), day(10, 15)), isNull);
    });
    test('a restored day bridges the streak and keeps it alive', () {
      final events = both([6, 7, 8]);
      final s = computeStreak(events, day(10, 15), restored: {dayOf(day(9))});
      expect((s.current, s.longest, s.total), (4, 4, 3));
    });
    test('a restored day joins runs on both sides', () {
      final s = computeStreak(
        both([6, 7, 9, 10]),
        day(10, 15),
        restored: {dayOf(day(8))},
      );
      expect((s.current, s.longest), (5, 5));
    });
    test('after restoring, nothing more is offered', () {
      expect(
        restorableBreak(
          both([6, 7, 8]),
          day(10, 15),
          restored: {dayOf(day(9))},
        ),
        isNull,
      );
    });
    test('days are UTC, so a late evening HUSS lands on the same day', () {
      final events = [
        _e(true, DateTime.utc(2026, 3, 8, 23, 59)),
        _e(false, DateTime.utc(2026, 3, 8, 0, 1)),
        _e(true, DateTime.utc(2026, 3, 7, 12)),
        _e(false, DateTime.utc(2026, 3, 7, 13)),
      ];
      expect(computeStreak(events, day(9, 1)).current, 2);
    });
    test('doneToday is true once both have HUSSed today', () {
      expect(computeStreak(both([10]), day(10, 15)).doneToday, isTrue);
      expect(computeStreak(both([9]), day(10, 15)).doneToday, isFalse);
    });
  });
}
