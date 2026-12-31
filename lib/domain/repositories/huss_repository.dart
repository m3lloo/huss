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

  /// The HUSSes for me that arrived after [since], and then each one as it
  /// arrives. All that came in while this phone was not listening come
  /// together. Without [since] the ones already there are history: they are not
  /// given, only where they end.
  Stream<HussArrivals> watchIncoming(String myUid, {DateTime? since});

  /// My sent and received HUSSes, newest first. With [limit], only the newest
  /// [limit] events (the Activity list pages by raising it).
  Stream<List<HussEvent>> watchEvents(String myUid, {int? limit});

  /// Every HUSS I ever sent or received, newest first, asked from the server:
  /// what this phone happens to have may not be all. Throws when offline.
  Future<List<HussEvent>> history(String myUid);

  /// How many HUSSes the two of us ever sent each other.
  Future<int> countWith(String myUid, String otherUid);

  /// Every UTC day number on which both of us sent one. Reads the whole
  /// history of the pair, so it is only for filling in a missing streak.
  /// Throws when offline.
  Future<Set<int>> mutualDaysWith(String myUid, String otherUid);

  /// Reacts to a HUSS I received. One reaction per HUSS. Throws [AppFailure].
  Future<void> react({
    required String myUid,
    required String toUid,
    required String hussId,
    required ReactionKind kind,
  });

  /// The latest reactions I sent or received.
  Stream<List<Reaction>> watchReactions(String myUid);
}

/// Most HUSSes that are counted after being away. More than that is "500+".
const incomingWindow = 500;

/// Longest note that can go with a HUSS. Enforced by the Firestore rules.
const maxHussNote = 80;

/// Minimum time between two HUSSes to the same person. Enforced by the
/// Firestore rules; the app only mirrors it for the countdown.
const hussCooldown = Duration(seconds: 10);

/// Most HUSSes one account can send per UTC day. Enforced by the rules.
const hussDailyLimit = 300;
