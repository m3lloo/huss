import '../models/shared_location.dart';

/// Shared locations. Only people I am connected to can read mine.
abstract class LocationRepository {
  /// Publishes where I am.
  Future<void> share({required String uid, required SharedLocation where});

  /// Stops sharing and deletes what was shared.
  Future<void> stop(String uid);

  /// Where they are, `null` if they are not sharing.
  Stream<SharedLocation?> watch(String uid);
}

/// Used until the real one is wired in (and by tests): nobody shares.
class NoLocationRepository implements LocationRepository {
  @override
  Future<void> share({
    required String uid,
    required SharedLocation where,
  }) async {}

  @override
  Future<void> stop(String uid) async {}

  @override
  Stream<SharedLocation?> watch(String uid) => Stream.value(null);
}
