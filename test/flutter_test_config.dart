import 'dart:async';

import 'package:huss/core/theme/new_year.dart';
import 'package:huss/features/together/world/weather.dart';

/// The same day and the same sky for every test, whenever it runs. Tests about
/// New Year or the weather set their own.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  NewYear.today = DateTime(2026, 6, 15, 12);
  Weather.always = Weather.sunny;
  await testMain();
}
