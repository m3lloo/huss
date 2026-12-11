import '../../core/notifications/push_service.dart';
import '../../core/widget/home_widget_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  static AuthUser? _map(User? u) => u == null
      ? null
      : AuthUser(
          uid: u.uid,
          email: u.email,
          emailVerified: u.emailVerified,
          hasPassword: u.providerData.any((p) => p.providerId == 'password'),
        );

  @override
  Stream<AuthUser?> authChanges() => _auth.userChanges().map(_map);

  @override
  Future<void> signUp({required String email, required String password}) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Best effort: a failed email must not block account creation.
      try {
        await cred.user?.sendEmailVerification();
      } catch (e) {
        debugPrint('HUSS auth: verification email not sent ($e)');
      }
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _auth.signInWithProvider(GoogleAuthProvider());
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // Do not reveal whether an address has an account.
      if (e.code == 'user-not-found') return;
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_message(e));
    }
  }

  @override
  Future<void> signOut() async {
    await PushService.instance.unregister();
    await HussWidget.setTarget(); // do not leave a friend's name on the home screen
    await _auth.signOut();
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      // Deleting an account is a sensitive action: prove who you are first.
      if (user.providerData.any((p) => p.providerId == 'password')) {
        if (password == null || password.isEmpty) {
          throw const AppFailure('Enter your password to delete your account.');
        }
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: user.email!, password: password),
        );
      } else {
        await user.reauthenticateWithProvider(GoogleAuthProvider());
      }
      await PushService.instance.unregister();
      await HussWidget.setTarget();
      await _deleteUserData(user.uid);
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AppFailure(_message(e));
    } on FirebaseException catch (e) {
      debugPrint('HUSS delete account: ${e.code}');
      throw const AppFailure('Could not delete your data. Please try again.');
    }
  }

  /// Removes everything that belongs to [uid]. HUSS events stay (the other
  /// person's history) but show no profile once the account is gone.
  Future<void> _deleteUserData(String uid) async {
    final db = FirebaseFirestore.instance;
    final userDoc = await db.collection('users').doc(uid).get();
    final batch = db.batch();
    for (final d
        in (await db
                .collection('connections')
                .where('members', arrayContains: uid)
                .get())
            .docs) {
      batch.delete(d.reference);
    }
    for (final d
        in (await db
                .collection('blocks')
                .where('blocker', isEqualTo: uid)
                .get())
            .docs) {
      batch.delete(d.reference);
    }
    batch.delete(db.collection('userSettings').doc(uid));
    final data = userDoc.data();
    if (data != null) {
      batch.delete(db.collection('usernames').doc(data['username'] as String));
      batch.delete(db.collection('userCodes').doc(data['hussCode'] as String));
      batch.delete(userDoc.reference);
    }
    await batch.commit();
  }

  /// Friendly, non-revealing messages. Wrong password and unknown email read
  /// the same on purpose.
  static String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with that email already exists. Try signing in.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email or password is incorrect.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'No connection. Check your internet and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method is not turned on yet.';
      case 'canceled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
        return 'Sign-in was cancelled.';
      default:
        debugPrint('HUSS auth: unmapped error ${e.code}');
        return 'Something went wrong. Please try again.';
    }
  }
}
