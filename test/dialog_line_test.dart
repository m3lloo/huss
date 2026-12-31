import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/widgets/dialog_line.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('dialogs that come by themselves come one after another', (
    tester,
  ) async {
    late BuildContext home;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            home = context;
            return const SizedBox();
          },
        ),
      ),
    );
    Future<void> say(String text) => showDialog<void>(
      context: home,
      builder: (_) => AlertDialog(content: Text(text)),
    );
    Future<void> close() async {
      Navigator.of(home).pop();
      await tester.pumpAndSettle();
    }

    // Somebody opened something, then two want to open by themselves.
    unawaited(say('mine'));
    await tester.pumpAndSettle();
    unawaited(inLine(home, () => say('news')));
    unawaited(inLine(home, () => say('badge')));
    await tester.pumpAndSettle();
    expect(find.text('mine'), findsOneWidget);
    expect(find.text('news'), findsNothing);
    await close();
    expect(find.text('news'), findsOneWidget);
    expect(find.text('badge'), findsNothing);
    await close();
    expect(find.text('badge'), findsOneWidget);
    await close();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
