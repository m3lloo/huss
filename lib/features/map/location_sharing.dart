import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session.dart';
import '../../core/location/location_service.dart';
import '../../core/settings/app_settings.dart';
import '../settings/sub_screen.dart' show showSnack;

/// Turns location sharing on: asks the phone for permission (this is where the
/// system "Allow HUSS to access this device's location?" box appears), then
/// publishes where I am. Returns whether sharing is now on.
Future<bool> turnOnLocationSharing(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(appSettingsProvider);
  final uid = ref.read(sessionProvider).user?.uid;
  final access = await LocationService.request();
  if (!context.mounted) return false;
  if (access != LocationAccess.granted) {
    showSnack(
      context,
      access == LocationAccess.serviceOff
          ? 'Location is switched off on your phone. Turn it on, then try again.'
          : access == LocationAccess.deniedForever
          ? 'Location is blocked for HUSS. Allow it in the app settings.'
          : 'HUSS needs location permission to share where you are.',
    );
    if (access == LocationAccess.deniedForever) {
      await LocationService.openSettings();
    } else if (access == LocationAccess.serviceOff) {
      await LocationService.openLocationSettings();
    }
    return false;
  }
  // Sharing the exact spot needs Android's "Precise" choice as well.
  if (settings.preciseLocation) await LocationService.requestPrecise();
  settings.setShareLocation(true);
  final here = await LocationService.current(precise: settings.preciseLocation);
  if (here != null && uid != null) {
    try {
      await ref.read(locationRepositoryProvider).share(uid: uid, where: here);
    } catch (_) {
      if (context.mounted) {
        showSnack(context, 'Could not share your location. Try again soon.');
      }
    }
  }
  return true;
}

/// Turns sharing off and removes what was shared.
Future<void> turnOffLocationSharing(WidgetRef ref) async {
  ref.read(appSettingsProvider).setShareLocation(false);
  final uid = ref.read(sessionProvider).user?.uid;
  if (uid == null) return;
  try {
    await ref.read(locationRepositoryProvider).stop(uid);
  } catch (_) {}
}
