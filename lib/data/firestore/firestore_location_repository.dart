import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/shared_clock.dart';
import '../../domain/models/shared_location.dart';
import '../../domain/repositories/location_repository.dart';

class FirestoreLocationRepository implements LocationRepository {
  FirestoreLocationRepository([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('locations').doc(uid);

  @override
  Future<void> share({required String uid, required SharedLocation where}) =>
      _doc(uid).set({
        'lat': where.lat,
        'lng': where.lng,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> stop(String uid) => _doc(uid).delete();

  @override
  Stream<SharedLocation?> watch(String uid) async* {
    // Keep trying: right after connecting, the rules may need a moment.
    while (true) {
      try {
        await for (final s in _doc(uid).snapshots()) {
          final d = s.data();
          final lat = d?['lat'], lng = d?['lng'];
          if (d == null || lat is! num || lng is! num) {
            yield null;
            continue;
          }
          final ts = d['updatedAt'];
          final spot = SharedLocation(
            lat: lat.toDouble(),
            lng: lng.toDouble(),
            updatedAt: ts is Timestamp ? ts.toDate() : SharedClock.now(),
          );
          yield spot.isFresh(SharedClock.now()) ? spot : null;
        }
        return;
      } catch (_) {
        yield null;
        await Future<void>.delayed(const Duration(seconds: 20));
      }
    }
  }
}
