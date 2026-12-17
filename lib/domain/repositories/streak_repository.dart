import '../huss_logic.dart';

/// The missed days a pair has filled in to keep a streak alive. Shared by both
/// people, so both phones compute the same streak. Implementations throw
/// [AppFailure].
abstract class StreakRepository {
  /// The restored day numbers of [pairId], kept up to date.
  Stream<Set<int>> watchRestores(String pairId);

  /// Fills [day]. Fails once the pair has used all [maxStreakRestores].
  Future<void> restore(String pairId, int day);
}

/// Used until a real repository is provided, and in tests: nothing restored.
class NoStreakRepository implements StreakRepository {
  @override
  Stream<Set<int>> watchRestores(String pairId) => Stream.value(const {});

  @override
  Future<void> restore(String pairId, int day) async {}
}
