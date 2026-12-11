import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/settings/app_settings.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/reaction.dart';
import 'package:huss/domain/models/user_profile.dart';

import 'fakes/fakes.dart';

const _a = UserProfile(
  uid: 'a',
  username: 'alice',
  displayName: 'Alice',
  hussCode: '111111',
);
const _b = UserProfile(
  uid: 'b',
  username: 'bob',
  displayName: 'Bob',
  hussCode: '222222',
);

void main() {
  late FakeProfileRepository profiles;
  late FakeConnectionRepository conns;
  late FakeHussRepository huss;

  setUp(() {
    profiles = FakeProfileRepository(existing: [_a, _b]);
    conns = FakeConnectionRepository(profiles);
    huss = FakeHussRepository(profiles, conns);
  });

  Future<void> connect() async {
    await conns.sendRequest(myUid: 'a', target: _b);
    await conns.accept(myUid: 'b', connectionId: 'a_b');
  }

  group('blocking', () {
    test('blocking removes the connection and stops their HUSSes', () async {
      await connect();
      await conns.block(myUid: 'b', target: _a);
      expect(await conns.watchConnections('b').first, isEmpty);
      expect((await conns.watchBlocked('b').first).single.uid, 'a');
      await expectLater(
        huss.send(myUid: 'a', toUid: 'b', key: 'k'),
        throwsA(isA<AppFailure>()),
      );
    });
    test('unblocking removes them from the list', () async {
      await conns.block(myUid: 'b', target: _a);
      await conns.unblock(myUid: 'b', targetUid: 'a');
      expect(await conns.watchBlocked('b').first, isEmpty);
    });
  });

  group('QR invites', () {
    test('a fresh invite resolves to its owner', () async {
      final inv = await conns.createInvite('a');
      expect((await conns.resolveInvite(inv.token))?.uid, 'a');
    });
    test('an expired or unknown invite resolves to nobody', () async {
      final inv = await conns.createInvite('a');
      conns.inviteClock = () => DateTime.now().add(const Duration(minutes: 11));
      expect(await conns.resolveInvite(inv.token), isNull);
      expect(await conns.resolveInvite('nope'), isNull);
    });
  });

  group('reactions', () {
    test('one reaction per HUSS, visible to both people', () async {
      await connect();
      await huss.send(myUid: 'a', toUid: 'b', key: 'k1');
      await huss.react(
        myUid: 'b',
        toUid: 'a',
        hussId: 'k1',
        kind: ReactionKind.fire,
      );
      await expectLater(
        huss.react(
          myUid: 'b',
          toUid: 'a',
          hussId: 'k1',
          kind: ReactionKind.laugh,
        ),
        throwsA(isA<AppFailure>()),
      );
      expect(
        (await huss.watchReactions('a').first).single.kind,
        ReactionKind.fire,
      );
    });
  });

  group('profile edits', () {
    test(
      'changes the name, status and character but not the username or code',
      () async {
        await profiles.updateProfile(
          uid: 'a',
          displayName: 'Ally',
          status: 'hi',
          avatar: _a.avatar,
        );
        final p = (await profiles.getProfile('a'))!;
        expect(
          (p.displayName, p.status, p.username, p.hussCode),
          ('Ally', 'hi', 'alice', '111111'),
        );
      },
    );
  });

  group('sound settings', () {
    test('quiet hours that wrap past midnight', () {
      final s = AppSettings()
        ..update(quietEnabled: true, quietStart: 22 * 60, quietEnd: 7 * 60);
      expect(s.isQuiet(DateTime(2026, 1, 1, 23, 30)), isTrue);
      expect(s.isQuiet(DateTime(2026, 1, 2, 6, 59)), isTrue);
      expect(s.isQuiet(DateTime(2026, 1, 2, 7, 0)), isFalse);
      expect(s.isQuiet(DateTime(2026, 1, 1, 12)), isFalse);
    });
    test(
      'muting silences sound but quiet hours off leaves vibration alone',
      () {
        final s = AppSettings()..update(soundEnabled: false);
        final noon = DateTime(2026, 1, 1, 12);
        expect(s.shouldPlaySound(noon), isFalse);
        expect(s.shouldVibrate(noon), isTrue);
      },
    );
    test('quiet hours silence both while they last', () {
      final s = AppSettings()
        ..update(quietEnabled: true, quietStart: 0, quietEnd: 12 * 60);
      expect(s.shouldPlaySound(DateTime(2026, 1, 1, 8)), isFalse);
      expect(s.shouldVibrate(DateTime(2026, 1, 1, 8)), isFalse);
      expect(s.shouldPlaySound(DateTime(2026, 1, 1, 13)), isTrue);
    });
  });
}
