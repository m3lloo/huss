import '../domain/models/auth_user.dart';
import '../domain/models/avatar_config.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/connection.dart';
import '../domain/models/huss_event.dart';
import '../domain/models/reaction.dart';
import '../domain/models/space.dart';
import '../domain/repositories/space_repository.dart';
import '../domain/repositories/huss_repository.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/connection_repository.dart';
import '../domain/repositories/profile_repository.dart';

const _notConnected = AppFailure(
  'HUSS cannot reach its backend yet. Firebase is not set up for this build.',
);

/// Used when Firebase is not configured, so the app still opens and every
/// action says clearly why it cannot work.
class UnconfiguredAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> authChanges() => Stream.value(null);

  @override
  Future<void> signUp({required String email, required String password}) =>
      Future.error(_notConnected);

  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.error(_notConnected);

  @override
  Future<void> signInWithGoogle() => Future.error(_notConnected);

  @override
  Future<void> sendPasswordReset(String email) => Future.error(_notConnected);

  @override
  Future<void> sendEmailVerification() => Future.error(_notConnected);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount({String? password}) => Future.error(_notConnected);
}

class UnconfiguredProfileRepository implements ProfileRepository {
  @override
  Stream<UserProfile?> watchProfile(String uid) => const Stream.empty();

  @override
  Future<UserProfile?> getProfile(String uid) => Future.error(_notConnected);

  @override
  Future<bool> isUsernameAvailable(String username) =>
      Future.error(_notConnected);

  @override
  Future<UserProfile> createProfile({
    required String uid,
    required String username,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) => Future.error(_notConnected);

  @override
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) => Future.error(_notConnected);

  @override
  Future<void> updateConnectionCount({
    required String uid,
    required int count,
  }) => Future.error(_notConnected);

  @override
  Future<String> regenerateCode({
    required String uid,
    required String oldCode,
  }) => Future.error(_notConnected);
}

class UnconfiguredConnectionRepository implements ConnectionRepository {
  @override
  Future<UserProfile?> findByCode(String code) => Future.error(_notConnected);

  @override
  Stream<List<Connection>> watchConnections(String myUid) =>
      Stream.value(const []);

  @override
  Future<void> sendRequest({
    required String myUid,
    required UserProfile target,
  }) => Future.error(_notConnected);

  @override
  Future<void> accept({required String myUid, required String connectionId}) =>
      Future.error(_notConnected);

  @override
  Future<void> remove({required String connectionId}) =>
      Future.error(_notConnected);

  @override
  Future<({String token, DateTime expiresAt})> createInvite(String myUid) =>
      Future.error(_notConnected);

  @override
  Future<UserProfile?> resolveInvite(String token) =>
      Future.error(_notConnected);

  @override
  Stream<List<UserProfile>> watchBlocked(String myUid) =>
      Stream.value(const []);

  @override
  Future<void> block({required String myUid, required UserProfile target}) =>
      Future.error(_notConnected);

  @override
  Future<void> unblock({required String myUid, required String targetUid}) =>
      Future.error(_notConnected);
}

class UnconfiguredHussRepository implements HussRepository {
  @override
  Future<void> send({
    required String myUid,
    required String toUid,
    required String key,
    String? note,
  }) => Future.error(_notConnected);

  @override
  Stream<HussArrivals> watchIncoming(String myUid, {DateTime? since}) =>
      const Stream.empty();

  @override
  Stream<List<HussEvent>> watchEvents(String myUid, {int? limit}) =>
      Stream.value(const []);

  @override
  Future<void> react({
    required String myUid,
    required String toUid,
    required String hussId,
    required ReactionKind kind,
  }) => Future.error(_notConnected);

  @override
  Future<List<HussEvent>> history(String myUid) async => const [];

  @override
  Future<int> countWith(String myUid, String otherUid) async => 0;

  @override
  Future<Set<int>> mutualDaysWith(String myUid, String otherUid) async =>
      const {};

  @override
  Stream<List<Reaction>> watchReactions(String myUid) => Stream.value(const []);
}

class UnconfiguredSpaceRepository implements SpaceRepository {
  @override
  Future<void> submitSolo(
    String pairId, {
    required String scoreKey,
    required int score,
    required int coins,
  }) => Future.error(_notConnected);
  @override
  Stream<Space> watchSpace(String pairId) => Stream.error(_notConnected);
  @override
  Future<void> savePlacement(
    String pairId,
    List<PlacedItem> placed, {
    String? only,
  }) => Future.error(_notConnected);
  @override
  Future<void> buyItem(
    String pairId, {
    required String itemId,
    required int price,
    PlacedItem? at,
  }) => Future.error(_notConnected);
  @override
  Future<void> editLife(
    String pairId,
    ({String text, int coins}) Function(String? current, int coins) change,
  ) => Future.error(_notConnected);
  @override
  Future<void> saveTeamScore(String pairId, int teamScore) =>
      Future.error(_notConnected);
  @override
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
  }) => Future.error(_notConnected);
  @override
  Stream<SyncSession> watchSync(String pairId) => Stream.error(_notConnected);
  @override
  Future<int> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  }) => Future.error(_notConnected);
  @override
  Future<void> syncUnready(
    String pairId, {
    required String myUid,
    required int round,
  }) => Future.error(_notConnected);
  @override
  Future<void> syncFinish(
    String pairId, {
    required String myUid,
    required SyncResult result,
  }) => Future.error(_notConnected);
  @override
  Stream<LiveDoc> watchLive(String pairId, String game) =>
      Stream.error(_notConnected);
  @override
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  ) => Future.error(_notConnected);
  @override
  Future<void> setLive(String pairId, String game, String data) =>
      Future.error(_notConnected);
  @override
  Future<void> addCoins(String pairId, int coins) =>
      Future.error(_notConnected);
  @override
  Stream<List<DatePlan>> watchDates(String pairId) =>
      Stream.error(_notConnected);
  @override
  Future<void> saveDate(
    String pairId,
    DatePlan date, {
    required String myUid,
    DatePlan? from,
  }) => Future.error(_notConnected);
  @override
  Future<void> deleteDate(String pairId, String day) =>
      Future.error(_notConnected);
  @override
  Stream<List<DatePhoto>> watchPhotos(String pairId, String day) =>
      Stream.error(_notConnected);
  @override
  Future<void> addPhoto(
    String pairId,
    String day, {
    required String myUid,
    required String base64Jpeg,
  }) => Future.error(_notConnected);
  @override
  Future<void> deletePhoto(String pairId, String day, String photoId) =>
      Future.error(_notConnected);
}
