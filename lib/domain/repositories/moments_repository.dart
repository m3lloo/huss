import '../models/auth_user.dart';
import '../models/moments.dart';

/// The small things a couple keeps together: the daily question and their
/// countdowns. Implementations throw [AppFailure].
abstract class MomentsRepository {
  /// [uid]'s answer for [day]. For my partner it stays `null` until I have
  /// answered too, which the Firestore rules enforce.
  Stream<DailyAnswer?> watchAnswer(String pairId, String day, String uid);

  /// Saves my answer. It cannot be changed afterwards.
  Future<void> answer(
    String pairId,
    String day, {
    required String myUid,
    required String text,
  });

  Stream<List<Countdown>> watchCountdowns(String pairId);

  /// Creates the countdown, or updates it when [countdown] has an id.
  Future<void> saveCountdown(
    String pairId,
    Countdown countdown, {
    required String myUid,
  });

  Future<void> deleteCountdown(String pairId, String id);
}

/// The default: nothing saved, nothing shown. `main()` swaps in the real one.
class NoMomentsRepository implements MomentsRepository {
  @override
  Stream<DailyAnswer?> watchAnswer(String pairId, String day, String uid) =>
      Stream.value(null);

  @override
  Future<void> answer(
    String pairId,
    String day, {
    required String myUid,
    required String text,
  }) => Future.error(const AppFailure('Not connected to the server.'));

  @override
  Stream<List<Countdown>> watchCountdowns(String pairId) =>
      Stream.value(const []);

  @override
  Future<void> saveCountdown(
    String pairId,
    Countdown countdown, {
    required String myUid,
  }) => Future.error(const AppFailure('Not connected to the server.'));

  @override
  Future<void> deleteCountdown(String pairId, String id) =>
      Future.error(const AppFailure('Not connected to the server.'));
}
