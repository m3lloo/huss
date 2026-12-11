import 'package:flutter_test/flutter_test.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/connection.dart';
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

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeConnectionRepository repo;
  setUp(
    () => repo = FakeConnectionRepository(
      FakeProfileRepository(existing: [_a, _b]),
    ),
  );

  test('pair ids do not depend on who asks', () {
    expect(Connection.pairId('a', 'b'), 'a_b');
    expect(Connection.pairId('b', 'a'), 'a_b');
  });

  test('lookup by code finds the owner or nothing', () async {
    expect((await repo.findByCode('222222'))?.username, 'bob');
    expect(await repo.findByCode('999999'), isNull);
  });

  test('request, accept: both sides see the connection', () async {
    await repo.sendRequest(myUid: 'a', target: _b);
    var forA = (await repo.watchConnections('a').first).single;
    var forB = (await repo.watchConnections('b').first).single;
    expect(forA.isSentRequest, isTrue);
    expect(forB.isIncomingRequest, isTrue);
    expect(forB.other.username, 'alice');

    await repo.accept(myUid: 'b', connectionId: forB.id);
    forA = (await repo.watchConnections('a').first).single;
    forB = (await repo.watchConnections('b').first).single;
    expect(forA.isConnected, isTrue);
    expect(forB.isConnected, isTrue);
  });

  test('the requester cannot accept their own request', () async {
    await repo.sendRequest(myUid: 'a', target: _b);
    final id = (await repo.watchConnections('a').first).single.id;
    await expectLater(
      repo.accept(myUid: 'a', connectionId: id),
      throwsA(isA<AppFailure>()),
    );
  });

  test('self, duplicate and already-connected requests are refused', () async {
    await expectLater(
      repo.sendRequest(myUid: 'a', target: _a),
      throwsA(isA<AppFailure>()),
    );
    await repo.sendRequest(myUid: 'a', target: _b);
    await expectLater(
      repo.sendRequest(myUid: 'a', target: _b),
      throwsA(isA<AppFailure>()),
    );
  });

  test('asking someone who already asked you connects you', () async {
    await repo.sendRequest(myUid: 'a', target: _b);
    await repo.sendRequest(myUid: 'b', target: _a);
    expect((await repo.watchConnections('a').first).single.isConnected, isTrue);
    await expectLater(
      repo.sendRequest(myUid: 'a', target: _b),
      throwsA(isA<AppFailure>()),
    );
  });

  test('decline, cancel and remove all delete the link', () async {
    await repo.sendRequest(myUid: 'a', target: _b);
    final id = (await repo.watchConnections('a').first).single.id;
    await repo.remove(connectionId: id);
    expect(await repo.watchConnections('a').first, isEmpty);
    expect(await repo.watchConnections('b').first, isEmpty);
    await settle();
    // Can ask again afterwards.
    await repo.sendRequest(myUid: 'b', target: _a);
    expect(
      (await repo.watchConnections('a').first).single.isIncomingRequest,
      isTrue,
    );
  });
}
