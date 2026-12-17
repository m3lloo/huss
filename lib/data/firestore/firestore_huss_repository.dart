import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/reaction.dart';
import '../../domain/repositories/huss_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../push/push_gateway.dart';

class FirestoreHussRepository implements HussRepository {
  FirestoreHussRepository(
    this._profiles, [
    FirebaseFirestore? db,
    this._push = const PushGateway(),
  ]) : _db = db ?? FirebaseFirestore.instance;

  final ProfileRepository _profiles;
  final FirebaseFirestore _db;
  final PushGateway _push;

  @override
  Future<void> send({
    required String myUid,
    required String toUid,
    required String key,
    String? note,
  }) async {
    final text = note?.trim() ?? '';
    final stamp = FieldValue.serverTimestamp();
    final quota = _db.collection('hussQuota').doc(myUid);
    final today =
        DateTime.now().toUtc().millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    try {
      // One transaction: the event, the cooldown marker and today's counter are
      // written together, and the rules refuse the lot if any limit is broken.
      await _db.runTransaction((tx) async {
        final q = (await tx.get(quota)).data();
        final sameDay = q != null && q['day'] == today;
        final count = sameDay ? (q['count'] as int) : 0;
        if (count >= hussDailyLimit) {
          throw const AppFailure(
            'You reached today\'s HUSS limit. It resets at midnight UTC. Take a breather!',
          );
        }
        tx
          ..set(_db.collection('huss').doc(key), {
            'from': myUid,
            'to': toUid,
            'createdAt': stamp,
            if (text.isNotEmpty)
              'note': text.length > maxHussNote
                  ? text.substring(0, maxHussNote)
                  : text,
          })
          ..set(_db.collection('hussCooldowns').doc('${myUid}_$toUid'), {
            'lastAt': stamp,
          })
          ..set(quota, {'day': today, 'count': count + 1});
      });
      // Server confirmed: now wake the other phone. Not awaited, never fails the send.
      unawaited(_push.notifyHuss(key));
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          throw const AppFailure(
            'WAIT A LITTLE! You can HUSS them again in a few seconds, and only people you are connected to.',
          );
        case 'unavailable':
        case 'network-request-failed':
          throw const AppFailure(
            'You are offline. Connect to the internet to send a HUSS.',
          );
        default:
          debugPrint('HUSS send: unmapped error ${e.code}');
          throw const AppFailure('Something went wrong. Please try again.');
      }
    }
  }

  @override
  Stream<HussEvent> watchIncoming(String myUid) async* {
    final seen = <String>{};
    var baseline = true;
    await for (final snap
        in _db.collection('huss').where('to', isEqualTo: myUid).snapshots()) {
      final fresh = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
      for (final d in snap.docs) {
        if (seen.add(d.id) && !baseline) fresh.add(d);
      }
      baseline = false; // the first snapshot is history, not news
      for (final d in fresh) {
        final data = d.data();
        final other = await _profiles.getProfile(data['from'] as String);
        if (other == null) continue;
        final ts = data['createdAt'];
        yield HussEvent(
          id: d.id,
          other: other,
          sentByMe: false,
          createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
          note: data['note'] is String ? data['note'] as String : '',
        );
      }
    }
  }

  @override
  Future<void> react({
    required String myUid,
    required String toUid,
    required String hussId,
    required ReactionKind kind,
  }) async {
    try {
      await _db.collection('reactions').doc('${hussId}_$myUid').set({
        'from': myUid,
        'to': toUid,
        'hussId': hussId,
        'emoji': kind.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
      unawaited(_push.notifyReaction(hussId));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AppFailure('You already reacted to this HUSS.');
      }
      if (e.code == 'unavailable' || e.code == 'network-request-failed') {
        throw const AppFailure(
          'You are offline. Connect to the internet to react.',
        );
      }
      throw const AppFailure('Something went wrong. Please try again.');
    }
  }

  @override
  Stream<List<Reaction>> watchReactions(String myUid) {
    final query = _db
        .collection('reactions')
        .where(
          Filter.or(
            Filter('from', isEqualTo: myUid),
            Filter('to', isEqualTo: myUid),
          ),
        );
    return query.snapshots().map(
      (snap) => [
        for (final d in snap.docs)
          if (ReactionKind.fromId(d.data()['emoji'] as String?)
              case final kind?)
            Reaction(
              hussId: d.data()['hussId'] as String,
              fromUid: d.data()['from'] as String,
              toUid: d.data()['to'] as String,
              kind: kind,
            ),
      ],
    );
  }

  Future<List<HussEvent>> _toEvents(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String myUid,
  ) async {
    final out = <HussEvent>[];
    for (final d in docs) {
      final data = d.data();
      final sentByMe = data['from'] == myUid;
      final otherUid = (sentByMe ? data['to'] : data['from']) as String;
      final other = await _profiles.getProfile(otherUid);
      if (other == null) continue;
      final ts = data['createdAt'];
      out.add(
        HussEvent(
          id: d.id,
          other: other,
          sentByMe: sentByMe,
          // A just-sent event has no server time until the write is confirmed.
          createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
          note: data['note'] is String ? data['note'] as String : '',
        ),
      );
    }
    out.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return out;
  }

  /// Every event, no paging. Used when no [limit] is given, and as the
  /// fallback if the paged query's index is not deployed yet.
  Stream<List<HussEvent>> _watchAll(String myUid) {
    final query = _db
        .collection('huss')
        .where(
          Filter.or(
            Filter('from', isEqualTo: myUid),
            Filter('to', isEqualTo: myUid),
          ),
        );
    return query.snapshots().asyncMap((snap) => _toEvents(snap.docs, myUid));
  }

  @override
  Stream<List<HussEvent>> watchEvents(String myUid, {int? limit}) {
    if (limit == null) return _watchAll(myUid);
    // Newest [limit] sent plus newest [limit] received, merged. Needs the
    // composite indexes in firestore.indexes.json; until they are deployed the
    // stream falls back to loading everything, so the screen never breaks.
    Query<Map<String, dynamic>> newest(String field) => _db
        .collection('huss')
        .where(field, isEqualTo: myUid)
        .orderBy('createdAt', descending: true)
        .limit(limit);
    late final StreamController<List<HussEvent>> controller;
    StreamSubscription<List<HussEvent>>? fallback;
    final subs = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
    List<QueryDocumentSnapshot<Map<String, dynamic>>>? sent, received;

    Future<void> emit() async {
      if (sent == null || received == null || controller.isClosed) return;
      final all = await _toEvents([...sent!, ...received!], myUid);
      if (!controller.isClosed) controller.add(all.take(limit).toList());
    }

    void useFallback(Object e) {
      debugPrint('HUSS activity: paged query unavailable ($e), loading all');
      for (final s in subs) {
        s.cancel();
      }
      subs.clear();
      fallback ??= _watchAll(myUid).listen(
        (v) => controller.add(v.take(limit).toList()),
        onError: controller.addError,
      );
    }

    controller = StreamController<List<HussEvent>>(
      onListen: () {
        subs.add(
          newest('from').snapshots().listen((s) {
            sent = s.docs;
            emit();
          }, onError: useFallback),
        );
        subs.add(
          newest('to').snapshots().listen((s) {
            received = s.docs;
            emit();
          }, onError: useFallback),
        );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
        await fallback?.cancel();
      },
    );
    return controller.stream;
  }
}
