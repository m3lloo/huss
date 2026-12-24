import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/session.dart';
import 'package:huss/data/push/push_gateway.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/shared_location.dart';
import 'package:huss/domain/models/user_profile.dart';

import 'fakes/fake_streak.dart';
import 'fakes/fakes.dart';

const _me = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
);
const _bob = UserProfile(
  uid: 'u2',
  username: 'bobby',
  displayName: 'Bobby',
  hussCode: '222222',
);
const PairKey _key = (pairId: 'u1_u2', otherUid: 'u2');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('folding the same days twice changes nothing', () {
    final once = PairStreak.none.fold({5, 6, 7}, {8});
    expect(once, const PairStreak(last: 8, run: 4, best: 4, total: 3));
    expect(once.fold({5, 6, 7}, {8}), once);
    expect(once.fold({10}).run, 1);
    expect(once.fold({10}).best, 4);
  });

  test('a year of five HUSSes a day each is a 365 day streak', () async {
    final auth = FakeAuthRepository(
      signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
    );
    final profiles = FakeProfileRepository(existing: [_me, _bob]);
    final conns = FakeConnectionRepository(profiles);
    await conns.sendRequest(myUid: 'u2', target: _me);
    await conns.accept(myUid: 'u1', connectionId: 'u1_u2');
    final today = DateTime.now().toUtc();
    var clock = today;
    final huss = FakeHussRepository(profiles, conns, clock: () => clock);
    for (var d = 364; d >= 0; d--) {
      for (var i = 0; i < 5; i++) {
        clock = DateTime.utc(
          today.year,
          today.month,
          today.day,
        ).subtract(Duration(days: d)).add(Duration(seconds: i * 11));
        await huss.send(myUid: 'u1', toUid: 'u2', key: 'a$d-$i');
        await huss.send(myUid: 'u2', toUid: 'u1', key: 'b$d-$i');
      }
    }
    final session = SessionController(auth: auth, profiles: profiles);
    addTearDown(session.dispose);
    await session.whenResolved();
    final streaks = FakeStreakRepository();
    ProviderContainer phone() => ProviderContainer.test(
      overrides: [
        sessionProvider.overrideWithValue(session),
        hussRepositoryProvider.overrideWithValue(huss),
        streakRepositoryProvider.overrideWithValue(streaks),
      ],
    );
    Future<PairStats> read(ProviderContainer c) async {
      final sub = c.listen(pairStatsProvider(_key), (_, _) {});
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return sub.read();
    }

    final first = await read(phone());
    expect(first.streak.current, 365);
    expect(first.streak.longest, 365);
    expect(first.hussCount, 3650);
    expect(streaks.saved['u1_u2']?.run, 365);
    expect(huss.historyReads, 1);

    // Saved now, so the next start does not read the history again.
    final second = await read(phone());
    expect(second.streak.current, 365);
    expect(huss.historyReads, 1);
  });

  test(
    'a push is retried when the server is down, not when it says no',
    () async {
      var calls = 0;
      const quick = [Duration.zero, Duration.zero];
      expect(
        await pushWithRetry(() async => ++calls < 3 ? 503 : 200, waits: quick),
        isTrue,
      );
      expect(calls, 3);
      calls = 0;
      expect(
        await pushWithRetry(() async {
          calls++;
          return 403;
        }, waits: quick),
        isFalse,
      );
      expect(calls, 1);
    },
  );

  test('old locations are not shown, and small wobbles are not sent', () {
    final now = DateTime(2026, 12, 23, 12);
    SharedLocation at(double lat, int minute) => SharedLocation(
      lat: lat,
      lng: 121,
      updatedAt: now.add(Duration(minutes: minute)),
    );
    expect(at(14, -16).isFresh(now), isFalse);
    expect(at(14, -2).isFresh(now), isTrue);
    expect(at(14, 0).worthReplacing(at(14.00001, 1)), isFalse);
    expect(at(14, 0).worthReplacing(at(14.001, 1)), isTrue);
    expect(at(14, 0).worthReplacing(at(14, 6)), isTrue);
  });
}
