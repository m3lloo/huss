import 'package:material_ui/material_ui.dart';

/// The signed-in account, as far as the UI needs to know.
@immutable
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.emailVerified = false,
    this.hasPassword = true,
  });

  final String uid;
  final String? email;
  final bool emailVerified;

  /// Signed up with email and password (as opposed to Google only).
  final bool hasPassword;
}

/// A problem that can be shown to the user as-is.
class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
