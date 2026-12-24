import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/huss_logic.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/repositories/streak_repository.dart';

class FirestoreStreakRepository implements StreakRepository {
  FirestoreStreakRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String pairId) =>
      _db.collection('streakRestores').doc(pairId);

  static Set<int> _days(Map<String, dynamic>? data) => {
    for (final d in (data?['days'] as List?) ?? const []) (d as num).toInt(),
  };

  @override
  Stream<Set<int>> watchRestores(String pairId) =>
      _doc(pairId)
          .snapshots()
          .map((s) => _days(s.data()))
          .handleError(_rethrow);

  @override
  Future<void> restore(String pairId, int day) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _doc(pairId);
        final days = _days((await tx.get(ref)).data());
        if (days.contains(day)) return;
        if (days.length >= maxStreakRestores) {
          throw const AppFailure('You have used all 3 streak restores.');
        }
        tx.set(ref, {
          'days': [...days, day]..sort(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  DocumentReference<Map<String, dynamic>> _streak(String pairId) =>
      _db.collection('pairStreaks').doc(pairId);

  static PairStreak? _toStreak(Map<String, dynamic>? d) {
    if (d == null) return null;
    int n(String k) => (d[k] as num?)?.toInt() ?? 0;
    return PairStreak(
      last: n('last'),
      run: n('run'),
      best: n('best'),
      total: n('total'),
    );
  }

  @override
  Stream<PairStreak?> watchStreak(String pairId) =>
      _streak(pairId)
          .snapshots()
          .map((s) => _toStreak(s.data()))
          .handleError(_rethrow);

  @override
  Future<void> saveStreak(String pairId, PairStreak streak) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _streak(pairId);
        final cur = _toStreak((await tx.get(ref)).data());
        // The other phone may have been quicker.
        if (cur != null && cur.last >= streak.last) return;
        tx.set(ref, {
          'last': streak.last,
          'run': streak.run,
          'best': streak.best,
          'total': streak.total,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  static Never _rethrow(Object e) {
    if (e is FirebaseException) throw AppFailure(_message(e));
    throw e;
  }

  static String _message(FirebaseException e) => switch (e.code) {
    'unavailable' || 'network-request-failed' =>
      'No connection. Check your internet and try again.',
    'permission-denied' =>
      'That was not allowed. Make sure you are still connected.',
    _ => 'Something went wrong. Please try again.',
  };
}
