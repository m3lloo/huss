import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/firestore/firestore_huss_repository.dart';
import '../../data/firestore/firestore_profile_repository.dart';
import '../../domain/models/auth_user.dart';

const _channel = MethodChannel('huss/widget');

/// Keeps the home-screen widget in step with the person chosen in the app. The
/// widget's HUSS button runs [sendFromWidget] in a headless engine.
abstract final class HussWidget {
  static String? _lastUid;

  /// Called when the person selected on Home changes (and on sign-out with null).
  static Future<void> setTarget({String? uid, String? name}) async {
    if (_lastUid == (uid ?? '')) return;
    try {
      await _channel.invokeMethod<void>('setTarget', {
        'uid': uid ?? '',
        'name': name ?? '',
      });
      _lastUid = uid ?? '';
    } catch (e) {
      debugPrint('HUSS widget: update failed ($e)');
    }
  }
}

Future<void> _status(String text) =>
    _channel.invokeMethod<void>('setStatus', {'text': text});

/// Sends a HUSS to the widget's person through the same repository the app
/// uses, so the Firestore rules (connected, cooldown, blocks, daily cap) apply
/// exactly the same. The widget says "Sent!" only after the server confirmed.
Future<void> sendFromWidget() async {
  try {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    final target =
        (await _channel.invokeMapMethod<String, String>('getTarget')) ??
        const {};
    final uid = target['uid'];
    if (uid == null || uid.isEmpty) return;
    // The saved sign-in is restored asynchronously in a fresh engine.
    final me = await FirebaseAuth.instance.authStateChanges().first.timeout(
      const Duration(seconds: 5),
    );
    if (me == null) {
      await _status('Sign in to HUSS first');
      return;
    }
    await _status('Sending...');
    final key =
        '${DateTime.now().microsecondsSinceEpoch}_w${me.uid.hashCode.abs()}';
    await FirestoreHussRepository(FirestoreProfileRepository())
        .send(myUid: me.uid, toUid: uid, key: key);
    await _status('Sent!');
    // Give the push request a moment to leave before the engine is stopped.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await _status('');
  } on AppFailure catch (e) {
    await _status(
      e.message.length > 30 ? '${e.message.substring(0, 28)}...' : e.message,
    );
  } catch (e) {
    debugPrint('HUSS widget send failed: $e');
    await _status('Could not send');
  } finally {
    try {
      await _channel.invokeMethod<void>('done');
    } catch (_) {}
  }
}
