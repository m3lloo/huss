import 'dart:async';

import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/repositories/streak_repository.dart';

class FakeStreakRepository implements StreakRepository {
  FakeStreakRepository([Map<String, Set<int>>? start])
    : _days = {
        for (final e in (start ?? {}).entries) e.key: {...e.value},
      };

  final Map<String, Set<int>> _days;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Set<int>> watchRestores(String pairId) async* {
    yield {...?_days[pairId]};
    await for (final _ in _changes.stream) {
      yield {...?_days[pairId]};
    }
  }

  final saved = <String, PairStreak>{};

  @override
  Stream<PairStreak?> watchStreak(String pairId) async* {
    yield saved[pairId];
    await for (final _ in _changes.stream) {
      yield saved[pairId];
    }
  }

  @override
  Future<void> saveStreak(String pairId, PairStreak streak) async {
    final cur = saved[pairId];
    if (cur != null && cur.last >= streak.last) return;
    saved[pairId] = streak;
    _changes.add(null);
  }

  @override
  Future<void> restore(String pairId, int day) async {
    final days = _days.putIfAbsent(pairId, () => {});
    if (days.contains(day)) return;
    if (days.length >= maxStreakRestores) {
      throw const AppFailure('You have used all 3 streak restores.');
    }
    days.add(day);
    _changes.add(null);
  }
}
