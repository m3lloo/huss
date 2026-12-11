import '../domain/models/auth_user.dart';
import '../domain/models/avatar_config.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/connection.dart';
import '../domain/models/huss_event.dart';
import '../domain/models/reaction.dart';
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
  }) => Future.error(_notConnected);

  @override
  Stream<HussEvent> watchIncoming(String myUid) => const Stream.empty();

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
  Stream<List<Reaction>> watchReactions(String myUid) => Stream.value(const []);
}
