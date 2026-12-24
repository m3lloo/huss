import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:huss/app/firebase_bootstrap.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/audio/background_music.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/daily_questions.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/moments.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/together/countdowns_section.dart';
import 'package:huss/features/together/together_providers.dart';
import 'package:huss/main.dart';
import 'package:material_ui/material_ui.dart' show Scaffold, TextField;

import 'fakes/fake_moments.dart';
import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'me_x',
  displayName: 'Me',
  hussCode: '111111',
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bob_x',
  displayName: 'Bob',
  hussCode: '222222',
);

Future<FakeMomentsRepository> _open(
  WidgetTester tester,
  String route, {
  FakeMomentsRepository? moments,
  FakeHussRepository Function(FakeProfileRepository, FakeConnectionRepository)?
  makeHuss,
}) async {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = (moments ?? FakeMomentsRepository())..viewer = 'u1';
  final auth = FakeAuthRepository(
    signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: false),
  );
  final profiles = FakeProfileRepository(existing: [_me, _bob]);
  final conns = FakeConnectionRepository(profiles);
  await conns.sendRequest(myUid: 'u2', target: _me);
  await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
  final session = SessionController(auth: auth, profiles: profiles);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        firebaseStatusProvider.overrideWithValue(FirebaseStatus.ready),
        authRepositoryProvider.overrideWithValue(auth),
        profileRepositoryProvider.overrideWithValue(profiles),
        connectionRepositoryProvider.overrideWithValue(conns),
        hussRepositoryProvider.overrideWithValue(
          makeHuss?.call(profiles, conns) ??
              FakeHussRepository(profiles, conns),
        ),
        spaceRepositoryProvider.overrideWithValue(FakeSpaceRepository()),
        momentsRepositoryProvider.overrideWithValue(repo),
        sessionProvider.overrideWithValue(session),
        appSettingsProvider.overrideWithValue(AppSettings()),
      ],
      child: const HussApp(),
    ),
  );
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return repo;
}

void main() {
  setUpAll(() => BackgroundMusic.instance.disabledForTests = true);

  group('daily question', () {
    test('there are plenty, all different', () {
      expect(dailyQuestions.length, greaterThanOrEqualTo(60));
      expect(dailyQuestions.toSet().length, dailyQuestions.length);
    });

    test('the same day gives the same question, the next day another', () {
      expect(dailyQuestionFor('2026-03-01'), dailyQuestionFor('2026-03-01'));
      expect(
        dailyQuestionFor('2026-03-01'),
        isNot(dailyQuestionFor('2026-03-02')),
      );
      expect(dailyQuestionFor('garbage'), isNotEmpty);
    });

    test('every question comes round once per cycle', () {
      final seen = {
        for (var i = 0; i < dailyQuestions.length; i++)
          dailyQuestionFor(dailyDayKey(DateTime.utc(2026, 1, 1 + i))),
      };
      expect(seen.length, dailyQuestions.length);
    });

    test('the day is the UTC day', () {
      expect(dailyDayKey(DateTime.utc(2026, 2, 4, 23, 59)), '2026-02-04');
      expect(dailyDayKey(DateTime.utc(2026, 2, 5)), '2026-02-05');
    });
  });

  group('countdowns', () {
    final now = DateTime(2026, 6, 10, 15);

    test('a one-off date counts days, today and past', () {
      Countdown at(String d) => Countdown(id: 'x', title: 't', day: d);
      expect(at('2026-06-10').daysUntil(now), 0);
      expect(at('2026-06-11').daysUntil(now), 1);
      expect(at('2026-07-10').daysUntil(now), 30);
      expect(at('2026-06-08').daysUntil(now), -2);
    });

    test('a yearly date rolls to next year once it has passed', () {
      const c = Countdown(id: 'x', title: 't', day: '2020-03-01', yearly: true);
      expect(c.nextDate(now), DateTime(2027, 3, 1));
      expect(c.daysUntil(now), 264);
      const today = Countdown(
        id: 'y',
        title: 't',
        day: '2020-06-10',
        yearly: true,
      );
      expect(today.daysUntil(now), 0);
      const first = Countdown(
        id: 'z',
        title: 't',
        day: '2028-06-11',
        yearly: true,
      );
      expect(first.nextDate(now), DateTime(2028, 6, 11), reason: 'not yet');
    });

    test('labels read naturally', () {
      Countdown at(String d) => Countdown(id: 'x', title: 't', day: d);
      expect(countdownLabel(at('2026-06-10'), now), 'Today!');
      expect(countdownLabel(at('2026-06-11'), now), 'Tomorrow');
      expect(countdownLabel(at('2026-06-22'), now), 'in 12 days');
      expect(countdownLabel(at('2026-06-07'), now), '3 days ago');
    });

    test('soonest first, passed one-offs last, next skips them', () {
      final list = [
        const Countdown(id: 'a', title: 'old', day: '2026-01-01'),
        const Countdown(id: 'b', title: 'far', day: '2026-12-25'),
        const Countdown(id: 'c', title: 'near', day: '2026-06-12'),
      ]..sort((a, b) => Countdown.bySoonest(a, b, now));
      expect(list.map((c) => c.id), ['c', 'b', 'a']);
      expect(nextCountdown(list, now)!.id, 'c');
      expect(nextCountdown([list.last], now), isNull);
    });

    test('junk documents are ignored', () {
      expect(
        Countdown.fromMap('x', {'title': 3, 'date': '2026-01-01'}),
        isNull,
      );
      expect(Countdown.fromMap('x', {'title': 'a', 'date': 'soon'}), isNull);
      final ok = Countdown.fromMap('x', {
        'title': 'Us',
        'date': '2026-01-01',
        'kind': 'birthday',
        'yearly': true,
      })!;
      expect(ok.kind, CountdownKind.birthday);
      expect(ok.yearly, isTrue);
    });
  });

  group('fake lock', () {
    test('their answer is hidden until I answered', () async {
      final repo = FakeMomentsRepository()..viewer = 'u1';
      await repo.answer('p', '2026-01-01', myUid: 'u2', text: 'hi');
      expect(await repo.watchAnswer('p', '2026-01-01', 'u2').first, isNull);
      await repo.answer('p', '2026-01-01', myUid: 'u1', text: 'yo');
      expect(
        (await repo.watchAnswer('p', '2026-01-01', 'u2').first)!.text,
        'hi',
      );
    });
  });

  testWidgets('daily question: answer, wait, then both show', (tester) async {
    final repo = await _open(tester, '/together/u2/daily');
    expect(tester.takeException(), isNull);
    expect(find.text(dailyQuestionFor(dailyDayKey(DateTime.now()))), findsOne);

    await tester.enterText(find.byType(TextField), 'Your laugh');
    await tester.tap(find.text('Send my answer'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your laugh'), findsOne);
    expect(find.textContaining('Waiting for Bob'), findsOne);

    final day = dailyDayKey(DateTime.now());
    await repo.answer('u1_u2', day, myUid: 'u2', text: 'Your hugs');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your hugs'), findsOne);
    expect(find.textContaining('Waiting for Bob'), findsNothing);
  });

  testWidgets('a note typed on Home goes out with the HUSS', (tester) async {
    late FakeHussRepository huss;
    await _open(
      tester,
      '/home',
      makeHuss: (p, c) => huss = FakeHussRepository(p, c),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Add a note'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField), 'Thinking of you');
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byTooltip('Edit note: Thinking of you'), findsOne);
    await tester.tap(find.text('HUSS'));
    await tester.pump(const Duration(milliseconds: 500));
    final sent = (await huss.watchEvents('u1').first).single;
    expect(sent.note, 'Thinking of you');
    expect(find.byTooltip('Add a note'), findsOne, reason: 'note is cleared');
    await tester.pump(const Duration(seconds: 12));
  });

  testWidgets('calendar lists countdowns and adds one', (tester) async {
    final repo = FakeMomentsRepository();
    final day = DateTime.now().add(const Duration(days: 5));
    await repo.saveCountdown(
      'u1_u2',
      Countdown(
        id: '',
        title: 'Beach trip',
        day:
            '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
      ),
      myUid: 'u1',
    );
    await _open(tester, '/together/u2/dates', moments: repo);
    expect(tester.takeException(), isNull);
    expect(find.text('Beach trip'), findsOne);
    expect(find.text('in 5 days'), findsOne);
    expect(find.text('Add a countdown'), findsOne);
  });
}
