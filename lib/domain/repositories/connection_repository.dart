import '../models/connection.dart';
import '../models/user_profile.dart';

/// Connection requests and connections. Implementations throw [AppFailure].
abstract class ConnectionRepository {
  /// The profile that owns [code], or `null` if nobody does.
  Future<UserProfile?> findByCode(String code);

  /// All of my connections and requests, kept up to date.
  Stream<List<Connection>> watchConnections(String myUid);

  /// Asks [target] to connect. If they already asked me, this accepts instead.
  Future<void> sendRequest({
    required String myUid,
    required UserProfile target,
  });

  Future<void> accept({required String myUid, required String connectionId});

  /// Decline, cancel and remove are the same operation: delete the link.
  Future<void> remove({required String connectionId});

  /// Makes a short-lived invite for my QR code. Returns the token to encode.
  Future<({String token, DateTime expiresAt})> createInvite(String myUid);

  /// The profile behind a scanned invite, or `null` if it is unknown or expired.
  Future<UserProfile?> resolveInvite(String token);

  /// People I blocked, kept up to date.
  Stream<List<UserProfile>> watchBlocked(String myUid);

  /// Blocks [target] and removes any connection or request with them in one
  /// step. They are never told.
  Future<void> block({required String myUid, required UserProfile target});

  Future<void> unblock({required String myUid, required String targetUid});
}
