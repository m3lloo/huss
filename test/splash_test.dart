// The opening: it is the user's own character that shouts, on every screen, and
// the shots are cut to the sound.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/repositories/auth_repository.dart';
import 'package:huss/features/onboarding/splash_screen.dart';
import 'package:huss/features/onboarding/splash_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

const _mine = AvatarConfig(skin: 2, hair: 3, hairColor: 4, shirt: 5, body: 1);
const _phone = Size(393, 851);

SplashStage _stage(WidgetTester tester) =>
    tester.widget(find.byType(SplashStage));

/// The saved sign-in is still being read.
class _Slow extends Fake implements AuthRepository {
  @override
  Stream<AuthUser?> authChanges() => StreamController<AuthUser?>().stream;
}

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  group('who shouts', () {
    testWidgets('the character that was remembered, from the first frame', (
      tester,
    ) async {
      final session = SessionController(
        auth: _Slow(),
        profiles: FakeProfileRepository(),
      );
      addTearDown(session.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sessionProvider.overrideWithValue(session),
            appSettingsProvider.overrideWithValue(AppSettings()..look = _mine),
          ],
          child: const MaterialApp(home: SplashScreen()),
        ),
      );
      expect(session.status, SessionStatus.loading);
      expect(_stage(tester).look, _mine);
      await tester.pumpWidget(const SizedBox());
      tester.takeException(); // there is no player to stop here
    });

    testWidgets('nobody remembered yet: whoever is signed in', (tester) async {
      await openApp(tester, '/', _phone, opening: true);
      await tester.pump(const Duration(milliseconds: 100));
      final app = ProviderScope.containerOf(
        tester.element(find.byType(SplashStage)),
      );
      expect(_stage(tester).look, app.read(sessionProvider).profile!.avatar);
      await tester.pumpWidget(const SizedBox());
    });

    test('is kept on the phone, and forgotten after signing out', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await AppSettings.load()).look, isNull);
      (await AppSettings.load()).rememberLook(_mine);
      await Future<void>.delayed(Duration.zero);
      expect((await AppSettings.load()).look, _mine);
      (await AppSettings.load()).rememberLook(null);
      await Future<void>.delayed(Duration.zero);
      expect((await AppSettings.load()).look, isNull);
    });

    test('something unreadable is nobody', () async {
      for (final bad in ['', 'x', '[]', jsonEncode('no')]) {
        SharedPreferences.setMockInitialValues({'look': bad});
        expect((await AppSettings.load()).look, isNull, reason: bad);
      }
    });
  });

  testWidgets('every shot fits every screen, and every character', (
    tester,
  ) async {
    final r = math.Random(7);
    final moments = [
      -.5,
      -.1,
      for (final h in SplashStage.hits) ...[h, h + .1],
      SplashStage.closeAt + .2,
      2.8,
      4.0,
    ];
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final size in const [
      Size(280, 520),
      Size(320, 568),
      _phone,
      Size(640, 320),
      Size(851, 393),
      Size(800, 1280),
      Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      for (final text in [1.0, 1.6]) {
        final look = AvatarConfig.random(r);
        for (final still in [false, true]) {
          for (final t in still ? [0.0] : moments) {
            await tester.pumpWidget(
              MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(text),
                  ),
                  child: SplashStage(
                    wall: t + .92,
                    audio: t,
                    look: look,
                    still: still,
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: '$size $text $t');
            for (final words in ['psst', 'Make some noise.']) {
              final found = find.textContaining(words);
              if (found.evaluate().isEmpty) continue;
              final box = tester.getRect(found);
              expect(box.left, greaterThanOrEqualTo(0), reason: '$size $t');
              expect(
                box.right,
                lessThanOrEqualTo(size.width + .5),
                reason: '$size $t',
              );
            }
          }
        }
        expect(find.text('Make some noise.'), findsOneWidget);
      }
    }
  });
}
