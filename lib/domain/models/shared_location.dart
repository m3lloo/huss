import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Where someone chose to share they are. Only their accepted connections can
/// read it, and only while they have sharing turned on.
@immutable
class SharedLocation {
  const SharedLocation({
    required this.lat,
    required this.lng,
    required this.updatedAt,
  });

  final double lat;
  final double lng;
  final DateTime updatedAt;

  /// Older than this, it is where someone was, not where they are. Phones take
  /// their location down when the app closes; this covers the ones that died.
  static const staleAfter = Duration(minutes: 15);

  bool isFresh(DateTime now) => now.difference(updatedAt) < staleAfter;

  /// Whether [next] is worth sending after this one: they moved, or it is
  /// about to look old.
  bool worthReplacing(SharedLocation next) =>
      kmTo(next.lat, next.lng) > 0.025 ||
      next.updatedAt.difference(updatedAt) > const Duration(minutes: 5);

  /// Rounds to about 1 km (two decimals), so "approximate" sharing never gives
  /// away a street or a house.
  SharedLocation approximate() => SharedLocation(
    lat: (lat * 100).roundToDouble() / 100,
    lng: (lng * 100).roundToDouble() / 100,
    updatedAt: updatedAt,
  );

  /// Straight-line distance to another spot, in kilometres.
  double kmTo(double otherLat, double otherLng) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(otherLat - lat), dLng = rad(otherLng - lng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) *
            math.cos(rad(otherLat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(a)));
  }
}

/// "350 m", "4.2 km", "120 km".
String distanceText(double km) {
  // Rounded to 10 m; what rounds to a whole kilometre is said in kilometres.
  final m = (km * 100).round() * 10;
  if (m < 1000) return '$m m';
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${km.round()} km';
}
