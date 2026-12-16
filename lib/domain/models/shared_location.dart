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
  if (km < 1) return '${(km * 10).round() * 100 ~/ 10} m';
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${km.round()} km';
}
