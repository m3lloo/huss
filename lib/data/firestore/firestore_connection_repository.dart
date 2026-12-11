import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/connection_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../push/push_gateway.dart';

class FirestoreConnectionRepository implements ConnectionRepository {
  FirestoreConnectionRepository(
    this._profiles, [
    FirebaseFirestore? db,
    this._push = const PushGateway(),
  ]) : _db = db ?? FirebaseFirestore.instance;

  final PushGateway _push;

  final ProfileRepository _profiles;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _connections =>
      _db.collection('connections');

  @override
  Future<UserProfile?> findByCode(String code) async {
    try {
      final c = await _db.collection('userCodes').doc(code).get();
      final uid = c.data()?['uid'] as String?;
      return uid == null ? null : await _profiles.getProfile(uid);
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Stream<List<Connection>> watchConnections(String myUid) {
    return _connections
        .where('members', arrayContains: myUid)
        .snapshots()
        .asyncMap((snap) async {
          final out = <Connection>[];
          for (final d in snap.docs) {
            final data = d.data();
            final members = (data['members'] as List).cast<String>();
            final otherUid = members.firstWhere(
              (m) => m != myUid,
              orElse: () => '',
            );
            if (otherUid.isEmpty) continue;
            final other = await _profiles.getProfile(otherUid);
            if (other == null) continue;
            out.add(
              Connection(
                id: d.id,
                other: other,
                status: data['status'] == 'accepted'
                    ? ConnectionStatus.accepted
                    : ConnectionStatus.pending,
                requestedByMe: data['requesterId'] == myUid,
              ),
            );
          }
          return out;
        });
  }

  @override
  Future<void> sendRequest({
    required String myUid,
    required UserProfile target,
  }) async {
    if (target.uid == myUid) {
      throw const AppFailure('That is your own HUSS code.');
    }
    final id = Connection.pairId(myUid, target.uid);
    final ref = _connections.doc(id);
    var accepted = false;
    try {
      await _db.runTransaction((tx) async {
        final existing = await tx.get(ref);
        if (existing.exists) {
          final d = existing.data()!;
          if (d['status'] == 'accepted') {
            throw const AppFailure('You are already connected.');
          }
          if (d['requesterId'] == myUid) {
            throw const AppFailure('You already sent them a request.');
          }
          // They asked me first, so a request back means yes.
          tx.update(ref, {
            'status': 'accepted',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          accepted = true;
          return;
        }
        final members = [myUid, target.uid]..sort();
        tx.set(ref, {
          'members': members,
          'requesterId': myUid,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      unawaited(_push.notifyConnection(id, accepted ? 'accepted' : 'request'));
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> accept({
    required String myUid,
    required String connectionId,
  }) async {
    try {
      await _connections.doc(connectionId).update({
        'status': 'accepted',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      unawaited(_push.notifyConnection(connectionId, 'accepted'));
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> remove({required String connectionId}) async {
    try {
      await _connections.doc(connectionId).delete();
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  static const inviteLifetime = Duration(minutes: 10);

  @override
  Future<({String token, DateTime expiresAt})> createInvite(
    String myUid,
  ) async {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';
    final rng = math.Random.secure();
    final token = List.generate(
      28,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    final expiresAt = DateTime.now().add(inviteLifetime);
    try {
      await _db.collection('invites').doc(token).set({
        'uid': myUid,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
    return (token: token, expiresAt: expiresAt);
  }

  @override
  Future<UserProfile?> resolveInvite(String token) async {
    if (!RegExp(r'^[A-Za-z0-9]{24,40}$').hasMatch(token)) return null;
    try {
      final d = await _db.collection('invites').doc(token).get();
      final uid = d.data()?['uid'] as String?;
      return uid == null ? null : await _profiles.getProfile(uid);
    } on FirebaseException catch (e) {
      // An expired or unknown token is refused by the rules: same as "not found".
      if (e.code == 'permission-denied') return null;
      throw AppFailure(_message(e));
    }
  }

  @override
  Stream<List<UserProfile>> watchBlocked(String myUid) {
    return _db
        .collection('blocks')
        .where('blocker', isEqualTo: myUid)
        .snapshots()
        .asyncMap((snap) async {
          final out = <UserProfile>[];
          for (final d in snap.docs) {
            final p = await _profiles.getProfile(d.data()['blocked'] as String);
            if (p != null) out.add(p);
          }
          return out;
        });
  }

  @override
  Future<void> block({
    required String myUid,
    required UserProfile target,
  }) async {
    if (target.uid == myUid) {
      throw const AppFailure('You cannot block yourself.');
    }
    try {
      final batch = _db.batch()
        ..set(_db.collection('blocks').doc('${myUid}_${target.uid}'), {
          'blocker': myUid,
          'blocked': target.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      final link = _connections.doc(Connection.pairId(myUid, target.uid));
      // Only delete a link that exists, so the batch cannot fail on a missing one.
      if ((await link.get()).exists) batch.delete(link);
      await batch.commit();
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> unblock({
    required String myUid,
    required String targetUid,
  }) async {
    try {
      await _db.collection('blocks').doc('${myUid}_$targetUid').delete();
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
        return 'You do not have permission to do that.';
      default:
        debugPrint('HUSS connections: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
