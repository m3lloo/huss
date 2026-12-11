/// Input validation shared by the forms. Each returns an error message, or
/// `null` when the value is fine.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _username = RegExp(r'^[a-z0-9_]{3,20}$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(v)) return 'That does not look like an email';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter a password';
    if (v.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Mix letters and numbers';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Repeat your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Usernames are lower case letters, numbers and underscores, 3-20 long.
  static String normalizeUsername(String value) => value.trim().toLowerCase();

  static String? username(String? value) {
    final v = normalizeUsername(value ?? '');
    if (v.isEmpty) return 'Pick a username';
    if (v.length < 3) return 'At least 3 characters';
    if (v.length > 20) return 'At most 20 characters';
    if (!_username.hasMatch(v)) return 'Use letters, numbers and _ only';
    return null;
  }

  static String? displayName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter a display name';
    if (v.length > 30) return 'At most 30 characters';
    return null;
  }

  static String? status(String? value) {
    if ((value ?? '').trim().length > 60) return 'At most 60 characters';
    return null;
  }
}
