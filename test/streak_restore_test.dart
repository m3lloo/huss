import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/features/home/streak_restore_dialog.dart';

import 'fakes/fake_streak.dart';

Future<void> _open(
  WidgetTester tester, {
  int left = 3,
  bool online = true,
  Future<void> Function()? onRestore,
  void Function(bool)? onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final r = await showStreakRestore(
              context,
              name: 'Bob',
              lost: 5,
              restoresLeft: left,
              online: online,
              onRestore: onRestore ?? () async {},
            );
            onResult?.call(r);
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the lost streak and how many restores are left', (
    tester,
  ) async {
    await _open(tester, left: 2);
    expect(find.text('Your 5 day streak ended'), findsOneWidget);
    expect(find.text('2 of 3 restores left'), findsOneWidget);
    expect(find.text('Restore streak'), findsOneWidget);
    expect(find.text('Let it go'), findsOneWidget);
  });

  testWidgets('Restore streak runs the restore and closes with true', (
    tester,
  ) async {
    var restored = 0;
    bool? result;
    await _open(
      tester,
      onRestore: () async => restored++,
      onResult: (r) => result = r,
    );
    await tester.tap(find.text('Restore streak'));
    await tester.pumpAndSettle();
    expect(restored, 1);
    expect(result, isTrue);
    expect(find.text('Your 5 day streak ended'), findsNothing);
  });

  testWidgets('fits a phone on its side, with large text', (tester) async {
    tester.view.physicalSize = const Size(640, 320);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester);
    expect(tester.takeException(), isNull);
    final save = tester.getRect(find.text('Restore streak'));
    expect(save.bottom, lessThan(320));
  });

  testWidgets('Let it go closes with false and restores nothing', (
    tester,
  ) async {
    var restored = 0;
    bool? result;
    await _open(
      tester,
      onRestore: () async => restored++,
      onResult: (r) => result = r,
    );
    await tester.tap(find.text('Let it go'));
    await tester.pumpAndSettle();
    expect(restored, 0);
    expect(result, isFalse);
  });

  testWidgets('no restores left disables the button and says why', (
    tester,
  ) async {
    await _open(tester, left: 0);
    expect(find.text('0 of 3 restores left'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('offline disables the button with a reason', (tester) async {
    await _open(tester, online: false);
    expect(find.text('You are offline. Reconnect to restore.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('a failed restore shows the error and stays open', (
    tester,
  ) async {
    await _open(
      tester,
      onRestore: () async => throw const AppFailure('No connection.'),
    );
    await tester.tap(find.text('Restore streak'));
    await tester.pumpAndSettle();
    expect(find.text('No connection.'), findsOneWidget);
    expect(find.text('Restore streak'), findsOneWidget);
  });

  test('the repository allows only three restores per pair', () async {
    final repo = FakeStreakRepository();
    await repo.restore('a_b', 1);
    await repo.restore('a_b', 2);
    await repo.restore('a_b', 2);
    await repo.restore('a_b', 3);
    expect(await repo.watchRestores('a_b').first, {1, 2, 3});
    expect(() => repo.restore('a_b', 4), throwsA(isA<AppFailure>()));
    await repo.restore('c_d', 9);
    expect(await repo.watchRestores('c_d').first, {9});
    expect(maxStreakRestores, 3);
  });
}
