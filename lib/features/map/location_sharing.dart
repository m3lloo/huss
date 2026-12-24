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
  // Asked for now: the screen may be closed while the phone is looking.
  final shared = ref.read(locationRepositoryProvider);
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
  final precise = settings.preciseLocation;
  final here = await LocationService.current(precise: precise);
  // It may have been turned off again while the phone was looking.
  if (!settings.shareLocation) return false;
  // HUSS was left meanwhile: friends only see me while it is open.
  final app = WidgetsBinding.instance.lifecycleState;
  if (app == AppLifecycleState.paused || app == AppLifecycleState.detached) {
    return true;
  }
  // With another choice of how exact, the app shell has sent it by now.
  if (here != null && uid != null && settings.preciseLocation == precise) {
    try {
      await shared.share(uid: uid, where: here);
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
