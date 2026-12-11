import '../models/auth_user.dart';

/// Sign-in and account operations. Implementations throw [AppFailure] with a
/// message that is safe to show to the user.
abstract class AuthRepository {
  /// Emits the current user, then every sign-in or sign-out. `null` = signed out.
  Stream<AuthUser?> authChanges();

  Future<void> signUp({required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> sendEmailVerification();
  Future<void> signOut();

  /// Re-checks who you are ([password] for email accounts, the Google prompt
  /// otherwise), removes your profile, connections, blocks, settings and
  /// devices, reserves nothing, and deletes the sign-in account.
  Future<void> deleteAccount({String? password});
}
