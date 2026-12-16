import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class _UsernameTaken implements Exception {}

class _CodeTaken implements Exception {}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository([FirebaseFirestore? db, math.Random? random])
    : _db = db ?? FirebaseFirestore.instance,
      _random = random ?? math.Random.secure();

  final FirebaseFirestore _db;
  final math.Random _random;

  static const _maxCodeAttempts = 10;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.collection('users').doc(uid);
  DocumentReference<Map<String, dynamic>> _name(String n) =>
      _db.collection('usernames').doc(n);
  DocumentReference<Map<String, dynamic>> _code(String c) =>
      _db.collection('userCodes').doc(c);

  /// A random 6-digit code. Not sequential, never starts with 0.
  String _newCode() => (100000 + _random.nextInt(900000)).toString();

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _user(uid)
        .snapshots(includeMetadataChanges: true)
        // A missing document seen only in the local cache may just mean "not
        // downloaded yet", so wait for the server before deciding there is no
        // profile.
        .where((s) => s.exists || !s.metadata.isFromCache)
        .map((s) => s.exists ? _toProfile(s.data()!) : null);
  }

  static const _cacheFor = Duration(seconds: 45);
  final _cache = <String, ({UserProfile profile, DateTime at})>{};

  @override
  Future<UserProfile?> getProfile(String uid) async {
    // Lists ask for the same few profiles over and over, so keep them for a
    // short while instead of reading Firestore each time.
    final hit = _cache[uid];
    if (hit != null && DateTime.now().difference(hit.at) < _cacheFor) {
      return hit.profile;
    }
    try {
      final s = await _user(uid).get();
      if (!s.exists) return null;
      final profile = _toProfile(s.data()!);
      _cache[uid] = (profile: profile, at: DateTime.now());
      return profile;
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final snap = await _name(username)
          .get(const GetOptions(source: Source.server));
      return !snap.exists;
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<UserProfile> createProfile({
    required String uid,
    required String username,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) async {
    for (var attempt = 0; attempt < _maxCodeAttempts; attempt++) {
      final code = _newCode();
      try {
        await _db.runTransaction((tx) async {
          if ((await tx.get(_name(username))).exists) throw _UsernameTaken();
          if ((await tx.get(_code(code))).exists) throw _CodeTaken();
          final stamp = FieldValue.serverTimestamp();
          tx.set(_name(username), {'uid': uid, 'createdAt': stamp});
          tx.set(_code(code), {'uid': uid, 'createdAt': stamp});
          tx.set(_user(uid), {
            'uid': uid,
            'username': username,
            'displayName': displayName,
            'status': status,
            'hussCode': code,
            'avatar': avatar.toMap(),
            'isActive': true,
            'createdAt': stamp,
            'updatedAt': stamp,
          });
        });
        return UserProfile(
          uid: uid,
          username: username,
          displayName: displayName,
          hussCode: code,
          status: status,
          avatar: avatar,
        );
      } on _UsernameTaken {
        throw const AppFailure('That username was just taken. Try another.');
      } on _CodeTaken {
        continue; // Astronomically rare; roll a new code.
      } on FirebaseException catch (e) {
        throw AppFailure(_message(e));
      }
    }
    throw const AppFailure(
      'Could not create your HUSS code. Please try again.',
    );
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) async {
    _cache.remove(uid);
    try {
      await _user(uid).update({
        'displayName': displayName,
        'status': status,
        'avatar': avatar.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  /// Turns Firestore's timestamp into a plain date before building the model.
  static UserProfile _toProfile(Map<String, dynamic> data) {
    final made = data['createdAt'];
    return UserProfile.fromMap({
      ...data,
      'createdAt': made is Timestamp ? made.toDate() : null,
    });
  }

  @override
  Future<void> updateConnectionCount({
    required String uid,
    required int count,
  }) async {
    _cache.remove(uid);
    try {
      await _user(uid).update({
        'connectionCount': count,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<String> regenerateCode({
    required String uid,
    required String oldCode,
  }) async {
    for (var attempt = 0; attempt < _maxCodeAttempts; attempt++) {
      final code = _newCode();
      try {
        await _db.runTransaction((tx) async {
          if ((await tx.get(_code(code))).exists) throw _CodeTaken();
          final stamp = FieldValue.serverTimestamp();
          tx.set(_code(code), {'uid': uid, 'createdAt': stamp});
          tx.delete(_code(oldCode));
          tx.update(_user(uid), {'hussCode': code, 'updatedAt': stamp});
        });
        return code;
      } on _CodeTaken {
        continue;
      } on FirebaseException catch (e) {
        throw AppFailure(_message(e));
      }
    }
    throw const AppFailure('Could not make a new code. Please try again.');
  }

  static String _message(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-request-failed':
        return 'No connection. Check your internet and try again.';
      case 'permission-denied':
        return 'You do not have permission to do that.';
      default:
        debugPrint('HUSS firestore: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
