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
  static (String, String)? _last;

  /// Whose name was left on it the last time, if any.
  static Future<String?> target() async {
    try {
      final t = await _channel.invokeMapMethod<String, String>('getTarget');
      final uid = t?['uid'] ?? '';
      return uid.isEmpty ? null : uid;
    } catch (_) {
      return null;
    }
  }

  /// HUSS was opened again. The widget may have written something on itself
  /// meanwhile ("Open HUSS to check"), so the next [setTarget] goes through also
  /// when it is for the same person, and wipes that away.
  static void opened() => _last = null;

  /// Called when the person selected on Home changes (and on sign-out with null).
  static Future<void> setTarget({String? uid, String? name}) async {
    final now = (uid ?? '', name ?? '');
    if (_last == now) return;
    try {
      await _channel.invokeMethod<void>('setTarget', {
        'uid': now.$1,
        'name': now.$2,
      });
      _last = now;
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
    final repo = FirestoreHussRepository(FirestoreProfileRepository());
    await repo.send(myUid: me.uid, toUid: uid, key: key);
    await _status('Sent!');
    // The engine is stopped after this: let the push get out first. The
    // message stays long enough to read either way.
    await Future.wait([
      repo.lastPush.timeout(const Duration(seconds: 4), onTimeout: () {}),
      Future<void>.delayed(const Duration(milliseconds: 1500)),
    ]);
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
