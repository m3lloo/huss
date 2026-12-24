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
  Future<void> savePlacement(
    String pairId,
    List<PlacedItem> all, {
    String? only,
  }) => _edit(pairId, (s) {
    // One piece was touched here; the others stay how the server has them,
    // since the other person may be decorating too.
    final placed = only == null
        ? all
        : [
            for (final p in s.placed)
              if (p.id != only) p,
            for (final p in all)
              if (p.id == only) p,
          ];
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
    PlacedItem? at,
  }) => _edit(pairId, (s) {
    if (s.owned.contains(itemId)) {
      throw const AppFailure('You already have that.');
    }
    if (s.coins < price) {
      throw const AppFailure('Not enough coins yet. Play a game to earn some!');
    }
    return s.copyWith(
      coins: s.coins - price,
      owned: [...s.owned, itemId],
      placed: [
        ...s.placed,
        at ?? PlacedItem(id: itemId, x: 0.5, y: 0.7),
      ],
    );
  });

  @override
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
  }) => _edit(pairId, (s) {
    return s.copyWith(
      coins: s.coins + coins,
      scores: {...s.scores, myUid: score},
    );
  });

  @override
  Future<void> saveTeamScore(String pairId, int teamScore) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _space(pairId);
      final s = Space.fromMap((await tx.get(ref)).data());
      if (teamScore <= s.bestTeam) return;
      tx.set(ref, _write(s.copyWith(bestTeam: teamScore)));
    }),
  );

  @override
  Future<void> editLife(
    String pairId,
    ({String text, int coins}) Function(String? current, int coins) change,
  ) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _space(pairId);
      final life = ref.collection('live').doc('life');
      final space = Space.fromMap((await tx.get(ref)).data());
      final snap = await tx.get(life);
      final cur = LiveDoc.fromMap(snap.data());
      final before = snap.exists ? cur.data : null;
      final next = change(before, space.coins);
      if (space.coins + next.coins < 0) {
        throw const AppFailure(
          'Not enough coins yet. Play a game to earn some!',
        );
      }
      if (next.coins != 0) {
        tx.set(ref, _write(space.copyWith(coins: space.coins + next.coins)));
      }
      if (next.text != before) {
        tx.set(life, {
          'data': next.text,
          'v': cur.v + 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }),
  );

  DocumentReference<Map<String, dynamic>> _sync(String pairId) =>
      _space(pairId).collection('live').doc('sync');

  @override
  Stream<SyncSession> watchSync(String pairId) =>
      _sync(pairId)
          .snapshots()
          .map((s) => SyncSession.fromMap(s.data()))
          .handleError(_rethrow);

  @override
  Future<int> syncReady(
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
      return target;
    }),
  );

  @override
  Future<void> syncUnready(
    String pairId, {
    required String myUid,
    required int round,
  }) => _guard(
    () => _db.runTransaction((tx) async {
      final ref = _sync(pairId);
      final cur = SyncSession.fromMap((await tx.get(ref)).data());
      if (cur.round >= round || cur.ready[myUid] != round) return;
      tx.set(ref, {
        'ready': {myUid: 0},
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

  int _writes = 0;

  @override
  Future<void> setLive(String pairId, String game, String data) => _guard(
    () => _space(pairId).collection('live').doc(game).set({
      'data': data,
      'v': ++_writes % 1000000,
      'updatedAt': FieldValue.serverTimestamp(),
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
    DatePlan? from,
  }) => _guard(() async {
    final ref = _dates(pairId).doc(date.day);
    final was = from ?? DatePlan(day: date.day);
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
        tx.update(ref, {
          if (date.title != was.title) 'title': date.title,
          if (date.place != was.place) 'place': date.place,
          if (date.time != was.time) 'time': date.time,
          if (date.notes != was.notes) 'notes': date.notes,
          if (date.mood != was.mood) 'mood': date.mood,
          'updatedAt': FieldValue.serverTimestamp(),
        });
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
    // A few at a time: more than 10 MB in one go is refused. The date itself
    // goes last, so what is cut off can be done again.
    final gone = [for (final p in photos.docs) p.reference, ref];
    for (var i = 0; i < gone.length; i += 10) {
      final batch = _db.batch();
      gone.skip(i).take(10).forEach(batch.delete);
      await batch.commit();
    }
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
