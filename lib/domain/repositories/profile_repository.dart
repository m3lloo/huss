import '../models/avatar_config.dart';
import '../models/user_profile.dart';

/// Profiles, usernames and HUSS codes. Implementations throw [AppFailure].
abstract class ProfileRepository {
  /// Emits the profile for [uid], or `null` once it is known that none exists.
  Stream<UserProfile?> watchProfile(String uid);

  /// One profile by uid, or `null` if it does not exist.
  Future<UserProfile?> getProfile(String uid);

  /// Whether [username] (already normalised to lower case) is free.
  Future<bool> isUsernameAvailable(String username);

  /// Creates the profile, reserving the username and a fresh unique HUSS code
  /// in a single transaction.
  Future<UserProfile> createProfile({
    required String uid,
    required String username,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  });

  /// Changes the editable parts of my profile (never the username or code).
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  });

  /// Publishes how many people I am connected to, shown on my profile.
  Future<void> updateConnectionCount({required String uid, required int count});

  /// Replaces the HUSS code with a new unique one. Returns the new code.
  Future<String> regenerateCode({required String uid, required String oldCode});
}
