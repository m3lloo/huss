import '../models/presence.dart';

/// Who has the app open. Only people I am connected to can read my status.
abstract class PresenceRepository {
  /// I am here right now (or hidden, when [visible] is false).
  Future<void> report({
    required String uid,
    required bool online,
    required bool visible,
  });

  /// Their status, `null` when it is unknown.
  Stream<Presence?> watch(String uid);
}

/// Used until the real one is wired in (and by tests): nobody ever shows.
class NoPresenceRepository implements PresenceRepository {
  @override
  Future<void> report({
    required String uid,
    required bool online,
    required bool visible,
  }) async {}

  @override
  Stream<Presence?> watch(String uid) => Stream.value(null);
}
