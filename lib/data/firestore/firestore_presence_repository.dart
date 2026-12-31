import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/shared_clock.dart';
import '../../domain/models/presence.dart';
import '../../domain/repositories/presence_repository.dart';

class FirestorePresenceRepository implements PresenceRepository {
  FirestorePresenceRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// When [SharedClock.skew] was last measured. A report is stamped with server
  /// time, so without it a phone whose clock is a couple of minutes off would
  /// show every friend as offline (or online for too long).
  DateTime? _skewAt;
  static const _skewFor = Duration(minutes: 10);

  /// The report that is up now was sent at [before] and there at [after].
  Future<void> _measureSkew(
    DocumentReference<Map<String, dynamic>> ref,
    DateTime before,
    DateTime after,
  ) async {
    final last = _skewAt;
    // abs: the phone's clock may have been put back since.
    if (last != null && DateTime.now().difference(last).abs() < _skewFor) {
      return;
    }
    _skewAt = DateTime.now();
    try {
      final snap = await ref.get(const GetOptions(source: Source.server));
      final ts = snap.data()?['lastSeen'];
      if (ts is Timestamp) {
        final skew = SharedClock.measured(
          ts.toDate(),
          before: before,
          after: after,
        );
        if (skew == null) {
          _skewAt = null; // too slow to tell: with the next report
        } else {
          SharedClock.skew = skew;
        }
      }
    } catch (_) {
      _skewAt = null; // try again with the next report
    }
  }

  @override
  Future<void> report({
    required String uid,
    required bool online,
    required bool visible,
  }) async {
    final ref = _db.collection('presence').doc(uid);
    final before = DateTime.now();
    await ref.set({
      'online': online && visible,
      'hidden': !visible,
      'lastSeen': FieldValue.serverTimestamp(),
    });
    await _measureSkew(ref, before, DateTime.now());
  }

  @override
  Stream<Presence?> watch(String uid) async* {
    // If a read fails (just connected, rules still catching up, no network)
    // try again later instead of showing "unknown" for the rest of the session.
    while (true) {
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
            // Server time, moved onto this phone's clock. A write that has
            // not reached the server yet has no time: it is "now".
            lastSeen: ts is Timestamp
                ? ts.toDate().subtract(SharedClock.skew)
                : DateTime.now(),
          );
        }
        return;
      } catch (_) {
        yield null;
        await Future<void>.delayed(const Duration(seconds: 15));
      }
    }
  }
}
