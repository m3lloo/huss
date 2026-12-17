import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/core/responsive/responsive.dart';

void main() {
  test('the room and the map are full bleed, other screens are not', () {
    expect(isFullBleedPath('/together/u1/home'), isTrue);
    expect(isFullBleedPath('/map'), isTrue);
    expect(isFullBleedPath('/together/u1'), isFalse);
    expect(isFullBleedPath('/home'), isFalse);
  });

  testWidgets('a room opened with push is seen as the top route', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/together/u1',
      routes: [
        GoRoute(path: '/together/:uid', builder: (_, _) => const SizedBox()),
        GoRoute(
          path: '/together/:uid/home',
          builder: (_, _) => const SizedBox(),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/together/u1/home');
    await tester.pumpAndSettle();
    String? seen;
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => TopRouteBuilder(
          router: router,
          builder: (_, path) {
            seen = path;
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(isFullBleedPath(seen!), isTrue);
  });
}
