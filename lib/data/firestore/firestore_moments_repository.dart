import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/moments.dart';
import '../../domain/repositories/moments_repository.dart';

class FirestoreMomentsRepository implements MomentsRepository {
  FirestoreMomentsRepository([
    FirebaseFirestore? db,
    this._retry = const Duration(seconds: 8),
  ]) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// How long to wait before asking again while my partner's answer is locked.
  final Duration _retry;

  DocumentReference<Map<String, dynamic>> _space(String pairId) =>
      _db.collection('spaces').doc(pairId);

  @override
  Stream<DailyAnswer?> watchAnswer(
    String pairId,
    String day,
    String uid,
  ) async* {
    final ref = _space(pairId).collection('daily').doc('${day}_$uid');
    while (true) {
      try {
        await for (final s in ref.snapshots()) {
          yield s.exists ? DailyAnswer.fromMap(s.data()) : null;
        }
        return;
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') throw AppFailure(_message(e));
        // Locked until I have answered too. Ask again in a moment.
        yield null;
        await Future<void>.delayed(_retry);
      }
    }
  }

  @override
  Future<void> answer(
    String pairId,
    String day, {
    required String myUid,
    required String text,
  }) => _guard(
    () => _space(pairId).collection('daily').doc('${day}_$myUid').set({
      'by': myUid,
      'day': day,
      'answer': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  CollectionReference<Map<String, dynamic>> _countdowns(String pairId) =>
      _space(pairId).collection('countdowns');

  @override
  Stream<List<Countdown>> watchCountdowns(String pairId) => _countdowns(pairId)
      .snapshots()
      .map((q) => [for (final d in q.docs) ?Countdown.fromMap(d.id, d.data())])
      .handleError((Object e) {
        if (e is FirebaseException) throw AppFailure(_message(e));
        throw e;
      });

  @override
  Future<void> saveCountdown(
    String pairId,
    Countdown countdown, {
    required String myUid,
  }) => _guard(() async {
    final ref = countdown.id.isEmpty
        ? _countdowns(pairId).doc()
        : _countdowns(pairId).doc(countdown.id);
    await ref.set({
      ...countdown.toMap(),
      'createdBy': myUid,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> deleteCountdown(String pairId, String id) =>
      _guard(() => _countdowns(pairId).doc(id).delete());

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  static String _message(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'No connection. Check your internet and try again.';
      case 'permission-denied':
        return 'You can only do that while you are connected, and an answer cannot be changed.';
      default:
        debugPrint('HUSS moments: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
