// Many HUSSes at once are told once, with how many there were.
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/huss_event.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/open_app.dart';

const ana = UserProfile(
  uid: 'u3',
  username: 'ana',
  displayName: 'Ana',
  hussCode: '333333',
  avatar: AvatarConfig(skin: 1, hair: 6),
);
const phone = Size(400, 860);
final long = DateTime(2026, 5, 1, 12);

void main() {
  setUp(fakePhone);
  setUpAll(loadFonts);

  /// [n] HUSSes from [from], a minute apart, after the last time I looked.
  Future<void> send(Huss h, int n, {String from = 'u2', String? note}) async {
    for (var i = 0; i < n; i++) {
      h.now = (h.now ?? long).add(const Duration(minutes: 1));
      await h.huss.send(
        myUid: from,
        toUid: 'u1',
        key: '$from-${h.now!.microsecondsSinceEpoch}',
        note: note,
      );
    }
  }

  testWidgets('fifty while the app was closed: one dialog', (tester) async {
    final h = await openApp(
      tester,
      '/home',
      phone,
      before: (h) async {
        h.settings.toldHuss('u1', long);
        await send(h, 50, note: 'miss you');
      },
    );
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Bobby HUSSed you 50x!'), findsOneWidget);
    expect(find.text('"miss you"'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await shot(tester, 'missed_one');

    // Another one comes in: the same dialog counts on.
    await send(h, 1);
    await wait(tester, .5);
    expect(find.text('Bobby HUSSed you 51x!'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);

    // Fifty is worth a badge too, but only after this.
    expect(find.textContaining('New badge'), findsNothing);
    await tester.tap(find.text('Close'));
    await wait(tester, 1);
    expect(find.text('Bobby HUSSed you 51x!'), findsNothing);
    expect(find.textContaining('New badge'), findsOneWidget);
    // They were told: the next time the app opens there is nothing to say.
    expect(h.settings.lastHuss('u1'), h.now);
  });

  testWidgets('several people are listed in it', (tester) async {
    await openApp(
      tester,
      '/home',
      phone,
      before: (h) async {
        h.profiles.add(ana);
        await h.conns.sendRequest(myUid: 'u3', target: mello);
        await h.conns.accept(myUid: 'u1', connectionId: 'u1_u3');
        h.settings.toldHuss('u1', long);
        await send(h, 3);
        await send(h, 9, from: 'u3');
      },
    );
    expect(find.text('You got 12 HUSSes!'), findsOneWidget);
    expect(find.text('9x'), findsOneWidget);
    expect(find.text('3x'), findsOneWidget);
    await shot(tester, 'missed_many');
    await tester.tap(find.text('Close'));
    await wait(tester, 1);
  });

  testWidgets('a single one is only a banner', (tester) async {
    final h = await openApp(tester, '/home', phone);
    await send(h, 1);
    await wait(tester, .5);
    expect(find.text('Bobby HUSSed you!'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    await wait(tester, 5);
  });

  testWidgets('what came in behind another app is told on the way back', (
    tester,
  ) async {
    final h = await openApp(tester, '/home', phone);
    final b = tester.binding;
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      b.handleAppLifecycleStateChanged(s);
    }
    await send(h, 4);
    await tester.idle();
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      b.handleAppLifecycleStateChanged(s);
    }
    await wait(tester, 1);
    expect(find.text('Bobby HUSSed you 4x!'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await wait(tester, 1);
  });

  testWidgets('"HUSS back" opens that person', (tester) async {
    await openApp(
      tester,
      '/home',
      phone,
      before: (h) async {
        h.settings.toldHuss('u1', long);
        await send(h, 2);
      },
    );
    await tester.tap(find.text('HUSS back'));
    await wait(tester, 1.5);
    expect(find.text('HUSS HUSS HUSS'), findsOneWidget);
  });

  test('HUSSes are counted for each person, whoever sent most first', () {
    HussEvent e(UserProfile p, int i, [String note = '']) => HussEvent(
      id: '$i',
      other: p,
      sentByMe: false,
      createdAt: long.add(Duration(minutes: i)),
      note: note,
    );
    final t = tallyHusses([e(bobby, 1), e(ana, 2, 'hi'), e(ana, 3)]);
    expect(
      [for (final x in t) (x.from.uid, x.count, x.note)],
      [('u3', 2, 'hi'), ('u2', 1, '')],
    );
  });
}
