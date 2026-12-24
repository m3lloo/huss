import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../domain/models/shared_location.dart';

enum LocationAccess { granted, denied, deniedForever, serviceOff }

/// Reads the phone's position. Permission is only ever asked for here, and
/// only when the person turns on sharing or opens the map with sharing on.
abstract final class LocationService {
  /// The current permission, without asking.
  static Future<LocationAccess> check() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    return _map(await Geolocator.checkPermission());
  }

  /// Asks the person for permission if it is not decided yet.
  static Future<LocationAccess> request() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceOff;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return _map(p);
  }

  static LocationAccess _map(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationAccess.granted,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    _ => LocationAccess.denied,
  };

  /// Whether the person gave only an approximate location to the app (the
  /// Android 12+ "Approximate" choice). The map cannot be accurate then.
  static Future<bool> approximateOnly() async {
    try {
      return await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
    } catch (_) {
      return false;
    }
  }

  /// Asks Android to go from "Approximate" to "Precise". Shows the system box;
  /// if Android no longer shows it, opens the app's settings instead. Returns
  /// whether the location is exact now.
  static Future<bool> requestPrecise() async {
    if (!await approximateOnly()) return true;
    final asked = DateTime.now();
    try {
      await Geolocator.requestPermission();
    } catch (_) {
      return false;
    }
    if (!await approximateOnly()) return true;
    // Answered faster than a person can: the box was never shown.
    if (DateTime.now().difference(asked).inMilliseconds < 600) {
      await openSettings();
    }
    return false;
  }

  /// Which of two positions to believe. A sharper one wins, unless it is old:
  /// where the phone was minutes ago is not where it is now.
  static Position better(Position? old, Position fresh) {
    if (old == null) return fresh;
    final age = fresh.timestamp.difference(old.timestamp);
    if (age > const Duration(seconds: 30)) return fresh;
    return fresh.accuracy <= old.accuracy ? fresh : old;
  }

  /// A live stream of the phone's position, best accuracy the phone has (GPS
  /// with Wi-Fi and mobile help), updating about every 3 seconds or 4 metres.
  static Stream<Position> stream() => Geolocator.getPositionStream(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 4,
      intervalDuration: const Duration(seconds: 3),
    ),
  );

  /// The phone's position with how far off it might be, in metres. It starts
  /// from the last known spot and waits up to [wait] for a sharp GPS fix
  /// (within about 30 m) instead of taking the first rough guess. Never asks
  /// for permission.
  static Future<({double lat, double lng, double accuracy})?> fix({
    Duration wait = const Duration(seconds: 15),
  }) async {
    if (await check() != LocationAccess.granted) return null;
    Position? best;
    try {
      best = await Geolocator.getLastKnownPosition();
    } catch (_) {}
    try {
      // The timeout is for silence; rough fixes that keep coming end here too.
      final waited = Stopwatch()..start();
      await for (final p in stream().timeout(wait)) {
        best = better(best, p);
        if (p.accuracy <= 30 || waited.elapsed >= wait) break;
      }
    } catch (_) {
      // Timed out: keep the best fix seen so far.
    }
    if (best == null) return null;
    return (lat: best.latitude, lng: best.longitude, accuracy: best.accuracy);
  }

  /// The spot to share. With [precise] it is the sharp fix; otherwise it is
  /// rounded to about 1 km so a street or house is never given away.
  static Future<SharedLocation?> current({required bool precise}) async {
    final f = precise
        ? await fix()
        : await fix(wait: const Duration(seconds: 6));
    if (f == null) return null;
    final here = SharedLocation(
      lat: f.lat,
      lng: f.lng,
      updatedAt: DateTime.now(),
    );
    return precise ? here : here.approximate();
  }

  static Future<void> openSettings() => Geolocator.openAppSettings();

  static Future<void> openLocationSettings() =>
      Geolocator.openLocationSettings();
}
