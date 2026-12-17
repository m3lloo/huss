import 'dart:async';

import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/moments.dart';
import 'package:huss/domain/repositories/moments_repository.dart';

/// In-memory moments with the same lock as the rules: a partner's answer stays
/// hidden until I have answered the same day.
class FakeMomentsRepository implements MomentsRepository {
  final answers = <String, DailyAnswer>{};
  final countdowns = <String, Countdown>{};
  final _changes = StreamController<void>.broadcast();
  String? _viewer;
  var _next = 0;

  /// Who is looking, for the lock. Set to the signed-in uid in a test.
  set viewer(String uid) => _viewer = uid;

  @override
  Stream<DailyAnswer?> watchAnswer(
    String pairId,
    String day,
    String uid,
  ) async* {
    DailyAnswer? now() {
      final a = answers['${day}_$uid'];
      if (a == null) return null;
      if (uid == _viewer || answers.containsKey('${day}_$_viewer')) return a;
      return null;
    }

    yield now();
    await for (final _ in _changes.stream) {
      yield now();
    }
  }

  @override
  Future<void> answer(
    String pairId,
    String day, {
    required String myUid,
    required String text,
  }) async {
    final key = '${day}_$myUid';
    if (answers.containsKey(key)) {
      throw const AppFailure('An answer cannot be changed.');
    }
    answers[key] = DailyAnswer(day: day, by: myUid, text: text.trim());
    _changes.add(null);
  }

  @override
  Stream<List<Countdown>> watchCountdowns(String pairId) async* {
    List<Countdown> snap() => countdowns.values.toList();
    yield snap();
    await for (final _ in _changes.stream) {
      yield snap();
    }
  }

  @override
  Future<void> saveCountdown(
    String pairId,
    Countdown countdown, {
    required String myUid,
  }) async {
    final id = countdown.id.isEmpty ? 'c${_next++}' : countdown.id;
    countdowns[id] = Countdown(
      id: id,
      title: countdown.title,
      day: countdown.day,
      kind: countdown.kind,
      yearly: countdown.yearly,
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteCountdown(String pairId, String id) async {
    countdowns.remove(id);
    _changes.add(null);
  }
}
