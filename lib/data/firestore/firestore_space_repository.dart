import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/space.dart';
import '../../domain/repositories/space_repository.dart';

class FirestoreSpaceRepository implements SpaceRepository {
  FirestoreSpaceRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _space(String pairId) =>
      _db.collection('spaces').doc(pairId);

  CollectionReference<Map<String, dynamic>> _dates(String pairId) =>
      _space(pairId).collection('dates');

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Stream<Space> watchSpace(String pairId) =>
      _space(pairId)
          .snapshots()
          .map((s) => Space.fromMap(s.data()))
          .handleError(_rethrow);

  static Never _rethrow(Object e) {
    if (e is FirebaseException) throw AppFailure(_message(e));
    throw e;
  }

  Map<String, dynamic> _write(Space s) => {
    ...s.toMap(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Reads the space (or its starting state), changes it and writes it back.
  Future<void> _edit(String pairId, Space Function(Space) change) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _space(pairId);
      final snap = await tx.get(ref);
      final next = change(Space.fromMap(snap.data()));
      tx.set(ref, _write(next));
    }),
  );

  @override
  Future<void> savePlacement(String pairId, List<PlacedItem> placed) =>
      _edit(pairId, (s) {
        // Only things they own can stand in the room, once each.
        final seen = <String>{};
        final ok = [
          for (final p in placed)
            if (s.owned.contains(p.id) && seen.add(p.id)) p,
        ];
        return s.copyWith(placed: ok);
      });

  @override
  Future<void> buyItem(
    String pairId, {
    required String itemId,
    required int price,
  }) => _edit(pairId, (s) {
    if (s.owned.contains(itemId)) {
      throw const AppFailure('You already have that.');
    }
    if (s.coins < price) {
      throw const AppFailure('Not enough coins yet. Play Cuddle Catch!');
    }
    return s.copyWith(
      coins: s.coins - price,
      owned: [...s.owned, itemId],
      placed: [
        ...s.placed,
        PlacedItem(id: itemId, x: 0.5, y: 0.7),
      ],
    );
  });

  @override
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
    int? teamScore,
  }) => _edit(pairId, (s) {
    return s.copyWith(
      coins: s.coins + coins,
      scores: {...s.scores, myUid: score},
      bestTeam: teamScore != null && teamScore > s.bestTeam
          ? teamScore
          : s.bestTeam,
    );
  });

  DocumentReference<Map<String, dynamic>> _sync(String pairId) =>
      _space(pairId).collection('live').doc('sync');

  @override
  Stream<SyncSession> watchSync(String pairId) =>
      _sync(pairId)
          .snapshots()
          .map((s) => SyncSession.fromMap(s.data()))
          .handleError(_rethrow);

  @override
  Future<void> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  }) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _sync(pairId);
      final cur = SyncSession.fromMap((await tx.get(ref)).data());
      final target = cur.round + 1;
      final startsNow = cur.ready[partnerUid] == target;
      tx.set(ref, {
        'ready': {myUid: target},
        if (startsNow) 'round': target,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }),
  );

  @override
  Future<void> syncFinish(
    String pairId, {
    required String myUid,
    required SyncResult result,
  }) => _guard(
    () => _sync(pairId).set({
      'results': {myUid: result.toMap()},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)),
  );

  @override
  Stream<LiveDoc> watchLive(String pairId, String game) =>
      _space(pairId)
          .collection('live')
          .doc(game)
          .snapshots()
          .map((s) => LiveDoc.fromMap(s.data()))
          .handleError(_rethrow);

  @override
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  ) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _space(pairId).collection('live').doc(game);
      final snap = await tx.get(ref);
      final cur = LiveDoc.fromMap(snap.data());
      final before = snap.exists ? cur.data : null;
      final next = change(before);
      if (next == before) return;
      tx.set(ref, {
        'data': next,
        'v': cur.v + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }),
  );

  @override
  Future<void> submitSolo(
    String pairId, {
    required String scoreKey,
    required int score,
    required int coins,
  }) => _edit(pairId, (s) {
    final best = s.scores[scoreKey] ?? 0;
    return s.copyWith(
      coins: s.coins + coins.clamp(0, 50),
      scores: score > best ? {...s.scores, scoreKey: score} : s.scores,
    );
  });

  @override
  Future<void> addCoins(String pairId, int coins) =>
      _edit(pairId, (s) => s.copyWith(coins: s.coins + coins));

  @override
  Stream<List<DatePlan>> watchDates(String pairId) =>
      _dates(pairId)
          .snapshots()
          .map(
            (q) =>
                [for (final d in q.docs) DatePlan.fromMap(d.id, d.data())]
                  ..sort((a, b) => a.day.compareTo(b.day)),
          )
          .handleError(_rethrow);

  @override
  Future<void> saveDate(
    String pairId,
    DatePlan date, {
    required String myUid,
  }) => _guard(() async {
    final ref = _dates(pairId).doc(date.day);
    await _db.runTransaction((tx) async {
      final existing = await tx.get(ref);
      final data = {
        'title': date.title,
        'place': date.place,
        'time': date.time,
        'notes': date.notes,
        'mood': date.mood,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (existing.exists) {
        tx.update(ref, data);
      } else {
        tx.set(ref, {
          ...data,
          'createdBy': myUid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  });

  @override
  Future<void> deleteDate(String pairId, String day) => _guard(() async {
    final ref = _dates(pairId).doc(day);
    final photos = await ref.collection('photos').get();
    final batch = _db.batch();
    for (final p in photos.docs) {
      batch.delete(p.reference);
    }
    batch.delete(ref);
    await batch.commit();
  });

  @override
  Stream<List<DatePhoto>> watchPhotos(String pairId, String day) =>
      _dates(pairId)
          .doc(day)
          .collection('photos')
          .orderBy('createdAt')
          .snapshots()
          .map(
            (q) => [
              for (final d in q.docs)
                DatePhoto(
                  id: d.id,
                  by: d.data()['by'] as String? ?? '',
                  data: d.data()['data'] as String? ?? '',
                  createdAt: (d.data()['createdAt'] as Timestamp?)?.toDate(),
                ),
            ],
          )
          .handleError(_rethrow);

  @override
  Future<void> addPhoto(
    String pairId,
    String day, {
    required String myUid,
    required String base64Jpeg,
  }) => _guard(
    () => _dates(pairId).doc(day).collection('photos').add({
      'by': myUid,
      'data': base64Jpeg,
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> deletePhoto(String pairId, String day, String photoId) => _guard(
    () => _dates(pairId).doc(day).collection('photos').doc(photoId).delete(),
  );

  static String _message(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'No connection. Check your internet and try again.';
      case 'permission-denied':
        return 'You can only do that while you are connected.';
      default:
        debugPrint('HUSS space: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
