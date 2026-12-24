import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/activity/activity_screen.dart' show timeAgo;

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
  late FakeConnectionRepository conns;
  late FakeHussRepository huss;
  var now = DateTime(2026, 1, 1, 12);

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    conns = FakeConnectionRepository(FakeProfileRepository(existing: [_a, _b]));
    huss = FakeHussRepository(
      FakeProfileRepository(existing: [_a, _b]),
      conns,
      clock: () => now,
    );
  });

  Future<void> connect() async {
    await conns.sendRequest(myUid: 'a', target: _b);
    await conns.accept(myUid: 'b', connectionId: 'a_b');
  }

  test('you cannot HUSS someone you are not connected to', () async {
    await expectLater(
      huss.send(myUid: 'a', toUid: 'b', key: 'k1'),
      throwsA(isA<AppFailure>()),
    );
    expect(await huss.watchEvents('a').first, isEmpty);
  });

  test('a HUSS shows as sent for me and received for them', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'k1');
    final mine = (await huss.watchEvents('a').first).single;
    final theirs = (await huss.watchEvents('b').first).single;
    expect(mine.sentByMe, isTrue);
    expect(mine.other.username, 'bob');
    expect(theirs.sentByMe, isFalse);
    expect(theirs.other.username, 'alice');
  });

  test('a note travels with the HUSS and is trimmed', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'k1', note: '  miss you  ');
    now = now.add(const Duration(seconds: 20));
    await huss.send(myUid: 'a', toUid: 'b', key: 'k2');
    final theirs = await huss.watchEvents('b').first;
    expect(theirs.map((e) => e.note).toSet(), {'miss you', ''});
    expect((await huss.watchEvents('a').first).first.sentByMe, isTrue);
  });

  test('cooldown blocks a second HUSS until 10 seconds pass', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'k1');
    now = now.add(const Duration(seconds: 5));
    await expectLater(
      huss.send(myUid: 'a', toUid: 'b', key: 'k2'),
      throwsA(isA<AppFailure>()),
    );
    now = now.add(const Duration(seconds: 6));
    await huss.send(myUid: 'a', toUid: 'b', key: 'k3');
    expect((await huss.watchEvents('a').first).length, 2);
  });

  test('retrying the same press never creates a duplicate', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'same');
    await huss.send(myUid: 'a', toUid: 'b', key: 'same');
    expect((await huss.watchEvents('a').first).length, 1);
  });

  test('the other direction has its own cooldown', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'k1');
    await huss.send(myUid: 'b', toUid: 'a', key: 'k2');
    expect((await huss.watchEvents('a').first).length, 2);
  });

  test('the receiver is told about a new HUSS, not about history', () async {
    await connect();
    await huss.send(myUid: 'a', toUid: 'b', key: 'old');
    now = now.add(const Duration(seconds: 20));
    final got = <String>[];
    final sub = huss
        .watchIncoming('b')
        .listen(
          (a) => got.addAll([for (final e in a.events) e.other.username]),
        );
    // It first says up to when there is no news.
    await Future<void>.delayed(Duration.zero);
    await huss.send(myUid: 'a', toUid: 'b', key: 'new');
    await Future<void>.delayed(Duration.zero);
    expect(got, ['alice']);
    await sub.cancel();
  });

  test('timeAgo', () {
    final n = DateTime(2026, 1, 1, 12);
    expect(timeAgo(n.subtract(const Duration(seconds: 10)), n), 'just now');
    expect(timeAgo(n.subtract(const Duration(minutes: 5)), n), '5 min ago');
    expect(timeAgo(n.subtract(const Duration(hours: 3)), n), '3 h ago');
    expect(timeAgo(n.subtract(const Duration(days: 2)), n), '2 d ago');
  });
}
