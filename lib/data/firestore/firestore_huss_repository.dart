import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/newest.dart';
import '../../core/utils/shared_clock.dart';
import '../../domain/huss_logic.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/reaction.dart';
import '../../domain/models/user_profile.dart';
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

  /// The push for the last HUSS sent, for a caller that will not stay around.
  Future<void> lastPush = Future.value();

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
        SharedClock.now().toUtc().millisecondsSinceEpoch ~/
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
      unawaited(lastPush = _push.notifyHuss(key));
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'permission-denied':
          if (await _isThere(key)) {
            unawaited(lastPush = _push.notifyHuss(key));
            return;
          }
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

  /// Whether the HUSS [key] went out after all. When the answer to the first
  /// try gets lost, it is tried again, and refused because it exists by then.
  Future<bool> _isThere(String key) async {
    try {
      final d = await _db
          .collection('huss')
          .doc(key)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));
      return d.exists;
    } catch (_) {
      return false; // nobody may read one that does not exist
    }
  }

  static DateTime? _sentAt(DocumentSnapshot<Map<String, dynamic>> d) =>
      switch (d.data()?['createdAt']) {
        final Timestamp t => t.toDate(),
        _ => null,
      };

  @override
  Stream<HussArrivals> watchIncoming(String myUid, {DateTime? since}) async* {
    final toMe = _db.collection('huss').where('to', isEqualTo: myUid);
    var upTo = since ?? await _newestAt(toMe);
    if (since == null) yield HussArrivals(const [], upTo);
    final newer = toMe
        .where('createdAt', isGreaterThan: Timestamp.fromDate(upTo))
        .orderBy('createdAt', descending: true)
        .limit(incomingWindow);
    var first = true;
    await for (final snap in _orElse(newer, () => toMe, metadata: true)) {
      // What this phone still had is not all there is: wait for the server, or
      // the rest would come right after it as if it were just sent.
      if (snap.metadata.isFromCache) continue;
      final fresh = [
        for (final d in snap.docs)
          if (_sentAt(d) case final at? when at.isAfter(upTo)) (d, at),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      if (fresh.isNotEmpty) upTo = fresh.last.$2;
      final people = <String, UserProfile?>{};
      final events = <HussEvent>[];
      for (final (d, at) in fresh) {
        final data = d.data(), from = data['from'] as String;
        if (!people.containsKey(from)) people[from] = await _whoIs(from);
        final other = people[from];
        if (other == null) continue;
        events.add(
          HussEvent(
            id: d.id,
            other: other,
            sentByMe: false,
            createdAt: at,
            note: data['note'] is String ? data['note'] as String : '',
          ),
        );
      }
      if (fresh.isNotEmpty || (first && since != null)) {
        yield HussArrivals(
          events,
          upTo,
          missed: first,
          more: fresh.length >= incomingWindow,
        );
      }
      first = false;
    }
  }

  /// When the newest HUSS to me was sent, or long ago when there is none.
  static Future<DateTime> _newestAt(Query<Map<String, dynamic>> toMe) async {
    final newest = toMe.orderBy('createdAt', descending: true).limit(1);
    await for (final s in _orElse(newest, () => toMe, metadata: true)) {
      if (s.metadata.isFromCache) continue;
      return s.docs
          .map(_sentAt)
          .nonNulls
          .fold<DateTime>(
            DateTime.fromMicrosecondsSinceEpoch(0),
            (a, b) => b.isAfter(a) ? b : a,
          );
    }
    throw StateError('the HUSS stream closed');
  }

  /// [query], or [plain] if the index [query] needs is not deployed yet. With
  /// [metadata] also when only where the data came from has changed.
  static Stream<QuerySnapshot<Map<String, dynamic>>> _orElse(
    Query<Map<String, dynamic>> query,
    Query<Map<String, dynamic>> Function() plain, {
    bool metadata = false,
  }) async* {
    // Not `yield*`: that would hand the error on instead of throwing it here.
    try {
      await for (final s in query.snapshots(includeMetadataChanges: metadata)) {
        yield s;
      }
    } on FirebaseException catch (e) {
      if (e.code != 'failed-precondition') rethrow;
      debugPrint('HUSS: index missing, reading without it');
      yield* plain().snapshots(includeMetadataChanges: metadata);
    }
  }

  Query<Map<String, dynamic>> _between(String from, String to) => _db
      .collection('huss')
      .where('from', isEqualTo: from)
      .where('to', isEqualTo: to);

  @override
  Future<List<HussEvent>> history(String myUid) async {
    const server = GetOptions(source: Source.server);
    final huss = _db.collection('huss');
    final both = await Future.wait([
      huss.where('from', isEqualTo: myUid).get(server),
      huss.where('to', isEqualTo: myUid).get(server),
    ]);
    return _toEvents([for (final q in both) ...q.docs], myUid);
  }

  @override
  Future<int> countWith(String myUid, String otherUid) async {
    final both = await Future.wait([
      _between(myUid, otherUid).count().get(),
      _between(otherUid, myUid).count().get(),
    ]);
    return both.fold<int>(0, (n, c) => n + (c.count ?? 0));
  }

  @override
  Future<Set<int>> mutualDaysWith(String myUid, String otherUid) async {
    // From the server: what this phone still has may be a part of it, and the
    // streak made of that would be saved for both.
    const server = GetOptions(source: Source.server);
    final both = await Future.wait([
      _between(myUid, otherUid).get(server),
      _between(otherUid, myUid).get(server),
    ]);
    Set<int> days(QuerySnapshot<Map<String, dynamic>> q) => {
      for (final d in q.docs)
        if (d.data()['createdAt'] case final Timestamp t) dayNumber(t.toDate()),
    };
    return days(both[0]).intersection(days(both[1]));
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

  /// Reactions belong to HUSSes on screen, and nobody scrolls back further
  /// than this in one go.
  static const _reactionWindow = 150;

  @override
  Stream<List<Reaction>> watchReactions(String myUid) {
    final all = _db.collection('reactions');
    late final StreamController<List<Reaction>> out;
    final subs = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
    final parts = <String, List<Reaction>>{};
    out = StreamController<List<Reaction>>(
      onListen: () {
        for (final side in const ['from', 'to']) {
          final mine = all.where(side, isEqualTo: myUid);
          final newest = mine
              .orderBy('createdAt', descending: true)
              .limit(_reactionWindow);
          subs.add(
            _orElse(newest, () => mine).listen((snap) {
              parts[side] = [
                for (final d in snap.docs)
                  if (ReactionKind.fromId(d.data()['emoji'] as String?)
                      case final kind?)
                    Reaction(
                      hussId: d.data()['hussId'] as String,
                      fromUid: d.data()['from'] as String,
                      toUid: d.data()['to'] as String,
                      kind: kind,
                    ),
              ];
              if (parts.length == 2 && !out.isClosed) {
                out.add([...parts['from']!, ...parts['to']!]);
              }
            }, onError: out.addError),
          );
        }
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  /// The profile of [uid], or null when there is none or it cannot be read now
  /// (offline, for an account that is gone). One of those must not take the
  /// whole list, or the listener, down with it.
  Future<UserProfile?> _whoIs(String uid) async {
    try {
      return await _profiles.getProfile(uid);
    } catch (e) {
      debugPrint('HUSS profile not read: $e');
      return null;
    }
  }

  Future<List<HussEvent>> _toEvents(
    Iterable<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String myUid,
  ) async {
    final out = <HussEvent>[];
    // Each person is asked for once. Somebody whose account is gone is not
    // remembered by the profiles, and would be asked for with every HUSS.
    final people = <String, UserProfile?>{};
    for (final d in docs) {
      final data = d.data();
      final sentByMe = data['from'] == myUid;
      final otherUid = (sentByMe ? data['to'] : data['from']) as String;
      if (!people.containsKey(otherUid)) {
        people[otherUid] = await _whoIs(otherUid);
      }
      final other = people[otherUid];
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

    final lists = Newest();
    Future<void> emit() async {
      if (sent == null || received == null || controller.isClosed) return;
      await lists.run(() => _toEvents([...sent!, ...received!], myUid), (all) {
        if (!controller.isClosed) controller.add(all.take(limit).toList());
      });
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
