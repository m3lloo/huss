import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'update_checker.dart';
import 'update_dialogs.dart';

const _channel = MethodChannel('huss/updater');

enum UpdateOutcome {
  /// The system installer is open: the person only has to tap Update.
  installerOpened,

  /// Android has to be told once that HUSS may install updates.
  needsPermission,

  /// The download or the check of it failed.
  failed,
}

/// Downloads the new APK inside the app and opens Android's installer for it,
/// so there is no browser and no Downloads folder in between. Android always
/// asks for one confirmation tap before it replaces an app; that cannot be
/// skipped for apps that are not installed from a store.
Future<UpdateOutcome> installUpdate(
  UpdateInfo info, {
  required ValueChanged<double?> onProgress,
  http.Client? client,
  Duration answerWithin = const Duration(seconds: 20),
}) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return UpdateOutcome.failed;
  }
  final http_ = client ?? http.Client();
  try {
    if (await _channel.invokeMethod<bool>('canInstall') != true) {
      return UpdateOutcome.needsPermission;
    }
    final dir = await _channel.invokeMethod<String>('updatesDir');
    if (dir == null) return UpdateOutcome.failed;
    final file = File('$dir/huss-update.apk');
    if (await file.exists()) await file.delete();

    // A weak signal or a login page may never answer, and the dialog of this
    // cannot be closed by hand.
    final res = await http_
        .send(http.Request('GET', Uri.parse(info.apkUrl)))
        .timeout(answerWithin);
    if (res.statusCode != 200) return UpdateOutcome.failed;
    final total = res.contentLength;
    var got = 0;
    onProgress(total == null || total <= 0 ? null : 0);
    final sink = file.openWrite();
    try {
      await for (final chunk in res.stream.timeout(
        const Duration(seconds: 30),
      )) {
        sink.add(chunk);
        got += chunk.length;
        if (total != null && total > 0) onProgress(got / total);
      }
    } finally {
      await sink.close();
    }

    // Compare with the checksum published next to the APK, when there is one,
    // so a damaged or swapped download is never installed.
    if (info.shaUrl.isNotEmpty) {
      final expected = await _expectedHash(http_, info.shaUrl);
      if (expected != null) {
        final actual = (await sha256.bind(file.openRead()).first).toString();
        if (actual != expected) {
          await file.delete();
          return UpdateOutcome.failed;
        }
      }
    }
    onProgress(1);
    await _channel.invokeMethod<bool>('install', {'path': file.path});
    return UpdateOutcome.installerOpened;
  } catch (e) {
    debugPrint('HUSS update: $e');
    return UpdateOutcome.failed;
  } finally {
    if (client == null) http_.close();
  }
}

Future<String?> _expectedHash(http.Client c, String url) async {
  try {
    final r = await c.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) return null;
    final hash = r.body.trim().split(RegExp(r'\s+')).first.toLowerCase();
    return RegExp(r'^[0-9a-f]{64}$').hasMatch(hash) ? hash : null;
  } catch (_) {
    return null;
  }
}

/// Sends the person to the Android screen where they allow HUSS to install.
Future<void> openInstallSettings() async {
  try {
    await _channel.invokeMethod<bool>('openInstallSettings');
  } catch (_) {}
}

/// The whole update flow with its dialogs: allow-installing prompt, a progress
/// dialog while downloading, then the system installer. Falls back to the
/// browser download if anything goes wrong.
Future<void> runUpdate(BuildContext context, UpdateInfo info) async {
  final progress = ValueNotifier<double?>(null);
  final navigator = Navigator.of(context, rootNavigator: true);
  final dialog = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) =>
        UpdateProgressDialog(version: info.version, progress: progress),
  );
  unawaited(navigator.push(dialog));

  final outcome = await installUpdate(
    info,
    onProgress: (v) => progress.value = v,
  );
  // Exactly this one: something else may have opened on top meanwhile.
  if (navigator.mounted && dialog.isActive) navigator.removeRoute(dialog);
  // It goes with the next frame.
  WidgetsBinding.instance.addPostFrameCallback((_) => progress.dispose());
  if (!context.mounted) return;

  switch (outcome) {
    case UpdateOutcome.installerOpened:
      break;
    case UpdateOutcome.needsPermission:
      if (await showAllowUpdatesPrompt(context) == true) {
        await openInstallSettings();
      }
    case UpdateOutcome.failed:
      final ok = await downloadUpdate(info);
      if (!ok && context.mounted) await showUpdateFailed(context);
  }
}
