import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

/// Registers this phone's FCM token under `userDevices/{uid}/tokens/{token}` so
/// the push gateway can reach it when the app is closed. Tokens are never
/// logged and the rules do not let anyone read them back.
class PushService {
  PushService._();
  static final instance = PushService._();

  String? _uid;
  String? _token;
  StreamSubscription<String>? _refreshSub;

  /// Asks for notification permission (Android 13+) and registers the token.
  /// Safe to call repeatedly. Denied permission is not an error: HUSSes still
  /// arrive while the app is open.
  Future<void> register(String uid) async {
    if (_uid == uid && _token != null) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('HUSS push: notification permission denied');
        return;
      }
      _uid = uid;
      final token = await messaging.getToken();
      if (token == null) return;
      await _save(uid, token);
      _refreshSub?.cancel();
      _refreshSub = messaging.onTokenRefresh.listen((t) {
        final current = _uid;
        if (current != null) _save(current, t);
      });
    } catch (e) {
      debugPrint('HUSS push: register failed: $e');
    }
  }

  Future<void> _save(String uid, String token) async {
    final old = _token;
    _token = token;
    final tokens = FirebaseFirestore.instance
        .collection('userDevices')
        .doc(uid)
        .collection('tokens');
    await tokens.doc(token).set({
      'token': token,
      'platform': 'android',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (old != null && old != token) {
      unawaited(tokens.doc(old).delete().catchError((Object _) {}));
    }
  }

  /// Call while still signed in: removes this phone from the account so the
  /// next person to use it does not receive the previous user's HUSSes.
  Future<void> unregister() async {
    final uid = _uid;
    final token = _token;
    _refreshSub?.cancel();
    _refreshSub = null;
    _uid = null;
    _token = null;
    if (uid == null || token == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('userDevices')
          .doc(uid)
          .collection('tokens')
          .doc(token)
          .delete()
          .timeout(const Duration(seconds: 4));
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('HUSS push: unregister failed: $e');
    }
  }
}
