import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:huss/domain/models/shared_location.dart';
import 'package:huss/core/location/location_service.dart';
import 'package:huss/core/widgets/ui.dart';
import 'package:material_ui/material_ui.dart';

Position _at(int second, double accuracy) => Position(
  latitude: 14,
  longitude: 121,
  timestamp: DateTime(2026, 1, 1, 12).add(Duration(seconds: second)),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('distances read right on both sides of a kilometre', () {
    expect(distanceText(.004), '0 m');
    expect(distanceText(.35), '350 m');
    expect(distanceText(.9), '900 m');
    expect(distanceText(.997), '1.0 km');
    expect(distanceText(4.24), '4.2 km');
    expect(distanceText(120.4), '120 km');
  });

  test('an old sharp position loses to a fresh one', () {
    final old = _at(0, 5), fresh = _at(600, 25);
    expect(LocationService.better(old, fresh), fresh);
  });

  test('of two recent positions the sharper one wins', () {
    final sharp = _at(0, 5), rough = _at(5, 60);
    expect(LocationService.better(sharp, rough), sharp);
    expect(LocationService.better(rough, _at(8, 10)).accuracy, 10);
  });

  test('asks Android again when only approximate is allowed', () async {
    var exact = false, asked = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter.baseflow.com/geolocator'),
          (c) async {
            if (c.method == 'getLocationAccuracy') return exact ? 1 : 0;
            if (c.method == 'requestPermission') {
              asked++;
              exact = true;
              return 2;
            }
            return null;
          },
        );
    expect(await LocationService.requestPrecise(), isTrue);
    expect(await LocationService.requestPrecise(), isTrue);
    expect(asked, 1);
  });

  // A phone with three navigation buttons: the tab bar is taller there, and
  // the last Settings row was hidden behind it.
  testWidgets('lists end above the tab bar on phones with buttons', (
    tester,
  ) async {
    const bar = Key('bar');
    late double clear;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: const Size(384, 832),
            padding: const EdgeInsets.only(bottom: 48),
            viewPadding: const EdgeInsets.only(bottom: 48),
          ),
          child: child!,
        ),
        home: Scaffold(
          extendBody: true,
          body: Builder(
            builder: (context) {
              clear = navClearance(context);
              return const SizedBox.expand();
            },
          ),
          bottomNavigationBar: const SizedBox(key: bar, height: 126),
        ),
      ),
    );
    expect(clear, greaterThan(tester.getSize(find.byKey(bar)).height));
  });
}
