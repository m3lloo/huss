// The map, driven the way a person uses it. With SHOTS=1 it also saves pictures
// for design review.
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/open_app.dart';

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  testWidgets('map: says so when Android only gives a rough location', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter.baseflow.com/geolocator'),
          (c) async => switch (c.method) {
            'isLocationServiceEnabled' => true,
            'checkPermission' => 2,
            'getLocationAccuracy' => 0,
            _ => null,
          },
        );
    await openApp(tester, '/map', const Size(384, 832), dark: true);
    await wait(tester, 1);
    expect(find.textContaining('Precise location is off'), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
    await shot(tester, 'map_rough');
  });

  for (final (name, size, dark) in [
    ('map', const Size(393, 851), false),
    ('map_dark', const Size(393, 851), true),
    ('map_small', const Size(280, 653), false),
    ('map_wide', const Size(740, 360), false),
  ]) {
    testWidgets('$name: tapping a face flies to them', (tester) async {
      await openApp(tester, '/map', size, dark: dark);
      MapCamera camera() =>
          MapCamera.of(tester.element(find.byType(MarkerLayer).first));
      await tester.drag(find.byType(FlutterMap), const Offset(60, 90));
      await wait(tester, 1);
      expect((camera().center.latitude - 14.6).abs(), greaterThan(.001));
      await tester.tap(find.bySemanticsLabel(RegExp('^Go to Bobby')));
      await wait(tester, 2);
      expect(camera().center.latitude, closeTo(14.6, .0001));
      expect(camera().zoom, closeTo(16, .01));
      await shot(tester, name);
      expect(tester.takeException(), isNull);
    });
  }
}
