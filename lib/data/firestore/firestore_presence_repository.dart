import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/presence.dart';
import '../../domain/repositories/presence_repository.dart';

class FirestorePresenceRepository implements PresenceRepository {
  FirestorePresenceRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> report({
    required String uid,
    required bool online,
    required bool visible,
  }) {
    return _db.collection('presence').doc(uid).set({
      'online': online && visible,
      'hidden': !visible,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<Presence?> watch(String uid) async* {
    try {
      await for (final s in _db.collection('presence').doc(uid).snapshots()) {
        final d = s.data();
        if (d == null) {
          yield null;
          continue;
        }
        final ts = d['lastSeen'];
        yield Presence(
          online: d['online'] == true,
          hidden: d['hidden'] == true,
          // A write that has not reached the server yet has no time: it is "now".
          lastSeen: ts is Timestamp ? ts.toDate() : DateTime.now(),
        );
      }
    } catch (_) {
      // Not connected to them (yet) or offline: simply unknown.
      yield null;
    }
  }
}
