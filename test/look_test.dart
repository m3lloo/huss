import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/motion/motion.dart';
import 'package:huss/core/widgets/block.dart';
import 'package:huss/core/widgets/states.dart';
import 'package:material_ui/material_ui.dart';

Widget _tabs(int index, {bool still = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: still),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: FadingBranches(
      currentIndex: index,
      children: const [Text('one'), Text('two'), Text('three')],
    ),
  ),
);

void main() {
  testWidgets('tabs slide across, then the old one leaves the screen', (
    tester,
  ) async {
    await tester.pumpWidget(_tabs(0));
    await tester.pumpWidget(_tabs(2));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('one'), findsOneWidget);
    expect(find.text('three'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('one'), findsNothing);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('tabs change at once with reduced motion', (tester) async {
    await tester.pumpWidget(_tabs(0, still: true));
    await tester.pumpWidget(_tabs(1, still: true));
    expect(find.text('one'), findsNothing);
    expect(find.text('two'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a block responds to a tap and loading shows no spinner', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              BlockCard(onTap: () => taps++, child: const Text('push')),
              const Expanded(child: LoadingState()),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('push'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });
}
