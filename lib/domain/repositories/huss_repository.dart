import '../models/huss_event.dart';
import '../models/reaction.dart';

abstract class HussRepository {
  /// Sends one HUSS, with an optional short [note]. [key] makes a retry of the
  /// same press harmless. Throws [AppFailure] (cooldown, not connected, offline).
  Future<void> send({
    required String myUid,
    required String toUid,
    required String key,
    String? note,
  });

  /// Each HUSS that arrives for me after this is called (the ones already
  /// there are not replayed).
  Stream<HussEvent> watchIncoming(String myUid);

  /// My sent and received HUSSes, newest first. With [limit], only the newest
  /// [limit] events (the Activity list pages by raising it).
  Stream<List<HussEvent>> watchEvents(String myUid, {int? limit});

  /// Reacts to a HUSS I received. One reaction per HUSS. Throws [AppFailure].
  Future<void> react({
    required String myUid,
    required String toUid,
    required String hussId,
    required ReactionKind kind,
  });

  /// Reactions I sent or received.
  Stream<List<Reaction>> watchReactions(String myUid);
}

/// Longest note that can go with a HUSS. Enforced by the Firestore rules.
const maxHussNote = 80;

/// Minimum time between two HUSSes to the same person. Enforced by the
/// Firestore rules; the app only mirrors it for the countdown.
const hussCooldown = Duration(seconds: 10);

/// Most HUSSes one account can send per UTC day. Enforced by the rules.
const hussDailyLimit = 300;
