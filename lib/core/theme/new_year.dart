import 'package:flutter/foundation.dart';

/// The days around New Year: when they are, and which year it is about.
abstract final class NewYear {
  /// Another day than today, for pictures and tests.
  @visibleForTesting
  static DateTime? today;

  static DateTime get now => today ?? DateTime.now();

  /// From a few days before Christmas until everybody is back at work.
  static bool season([DateTime? at]) {
    final d = at ?? now;
    return d.month == 12 && d.day >= 20 || d.month == 1 && d.day <= 10;
  }

  /// The year to wish somebody: the next one while it is still December.
  static int year([DateTime? at]) {
    final d = at ?? now;
    return d.month == 12 ? d.year + 1 : d.year;
  }

  /// Whether it has begun.
  static bool here([DateTime? at]) => (at ?? now).month == 1;

  /// How many nights are left until it begins, 0 when it has.
  static int nights([DateTime? at]) {
    final d = at ?? now;
    if (d.month != 12) return 0;
    return DateTime.utc(d.year + 1)
        .difference(DateTime.utc(d.year, d.month, d.day))
        .inDays;
  }

  /// The night itself, from two hours before midnight to two hours after.
  static bool midnight([DateTime? at]) {
    final d = at ?? now;
    return d.month == 12 && d.day == 31 && d.hour >= 22 ||
        d.month == 1 && d.day == 1 && d.hour < 2;
  }

  static String greeting([DateTime? at]) => 'Happy New Year! ${year(at)}';
}
