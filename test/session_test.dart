import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/router.dart';
import 'package:huss/app/session.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/user_profile.dart';

import 'fakes/fakes.dart';

const _profile = UserProfile(
  uid: 'u1',
  username: 'mello',
  displayName: 'Mello',
  hussCode: '482917',
);

Future<void> settle() => Future<void>.delayed(Duration.zero);

/// Says who is signed in again, as happens every hour.
class _Renewing extends FakeAuthRepository {
  _Renewing(this.user) : super(signedIn: user);
  final AuthUser user;
  final again = StreamController<AuthUser?>();

  @override
  Stream<AuthUser?> authChanges() async* {
    yield user;
    yield* again.stream;
  }
}

void main() {
  test('starts loading, then signed out when nobody is signed in', () async {
    final s = SessionController(
      auth: FakeAuthRepository(),
      profiles: FakeProfileRepository(),
    );
    expect(s.status, SessionStatus.loading);
    await settle();
    expect(s.status, SessionStatus.signedOut);
    s.dispose();
  });

  test('a saved session with a profile restores straight to ready', () async {
    final s = SessionController(
      auth: FakeAuthRepository(
        signedIn: const AuthUser(uid: 'u1', email: 'm@x.co'),
      ),
      profiles: FakeProfileRepository(existing: [_profile]),
    );
    await settle();
    await settle();
    expect(s.status, SessionStatus.ready);
    expect(s.profile?.hussCode, '482917');
    s.dispose();
  });

  test('a renewed sign-in keeps the profile on the screen', () async {
    const user = AuthUser(uid: 'u1', email: 'm@x.co');
    final auth = _Renewing(user);
    final s = SessionController(
      auth: auth,
      profiles: FakeProfileRepository(existing: [_profile]),
    );
    await settle();
    await settle();
    final seen = <SessionStatus>[];
    s.addListener(() => seen.add(s.status));
    auth.again.add(user);
    await settle();
    expect(seen, isNot(contains(SessionStatus.loading)));
    expect(s.profile, isNotNull);
    s.dispose();
  });

  test('signed in without a profile needs setup, then becomes ready', () async {
    final auth = FakeAuthRepository();
    final profiles = FakeProfileRepository();
    final s = SessionController(auth: auth, profiles: profiles);
    await settle();
    await auth.signUp(email: 'a@b.co', password: 'abc12345');
    await settle();
    await settle();
    expect(s.status, SessionStatus.needsProfile);

    await profiles.createProfile(
      uid: s.user!.uid,
      username: 'newbie',
      displayName: 'Newbie',
      status: '',
      avatar: AvatarConfig.defaults,
    );
    await settle();
    await settle();
    expect(s.status, SessionStatus.ready);
    expect(s.profile?.username, 'newbie');

    await auth.signOut();
    await settle();
    expect(s.status, SessionStatus.signedOut);
    expect(s.profile, isNull);
    s.dispose();
  });

  test('usernames are unique and codes are unique', () async {
    final profiles = FakeProfileRepository(existing: [_profile]);
    expect(await profiles.isUsernameAvailable('mello'), isFalse);
    expect(await profiles.isUsernameAvailable('someone'), isTrue);
    await expectLater(
      profiles.createProfile(
        uid: 'u2',
        username: 'mello',
        displayName: 'Dup',
        status: '',
        avatar: AvatarConfig.defaults,
      ),
      throwsA(isA<AppFailure>()),
    );
    final a = await profiles.createProfile(
      uid: 'u2',
      username: 'a',
      displayName: 'A',
      status: '',
      avatar: AvatarConfig.defaults,
    );
    final b = await profiles.createProfile(
      uid: 'u3',
      username: 'b',
      displayName: 'B',
      status: '',
      avatar: AvatarConfig.defaults,
    );
    expect(a.hussCode, isNot(b.hussCode));
  });

  test(
    'whenResolved returns promptly once resolved and times out when stuck',
    () async {
      final stuck = SessionController(
        auth: _NeverAuth(),
        profiles: FakeProfileRepository(),
      );
      final sw = Stopwatch()..start();
      await stuck.whenResolved(timeout: const Duration(milliseconds: 200));
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(150));
      expect(stuck.status, SessionStatus.loading);
      stuck.dispose();
    },
  );

  group('router redirects', () {
    SessionController at(SessionStatus status) {
      final s = _FixedSession(status);
      return s;
    }

    test('the splash always plays', () {
      for (final st in SessionStatus.values) {
        expect(sessionRedirect(at(st), Routes.splash), isNull);
      }
    });
    test('signed out users are kept on the public screens', () {
      final s = at(SessionStatus.signedOut);
      expect(sessionRedirect(s, Routes.welcome), isNull);
      expect(sessionRedirect(s, Routes.signIn), isNull);
      expect(sessionRedirect(s, Routes.home), Routes.welcome);
      expect(sessionRedirect(s, Routes.settings), Routes.welcome);
      expect(sessionRedirect(s, Routes.profileSetup), Routes.welcome);
    });
    test('users without a profile are sent to setup from everywhere', () {
      final s = at(SessionStatus.needsProfile);
      expect(sessionRedirect(s, Routes.profileSetup), isNull);
      expect(sessionRedirect(s, Routes.home), Routes.profileSetup);
      expect(sessionRedirect(s, Routes.welcome), Routes.profileSetup);
    });
    test('finished users skip sign-in and setup', () {
      final s = at(SessionStatus.ready);
      expect(sessionRedirect(s, Routes.home), isNull);
      expect(sessionRedirect(s, Routes.connections), isNull);
      expect(sessionRedirect(s, Routes.welcome), Routes.home);
      expect(sessionRedirect(s, Routes.signIn), Routes.home);
      expect(sessionRedirect(s, Routes.profileSetup), Routes.home);
    });
    test('nothing moves while loading', () {
      final s = at(SessionStatus.loading);
      expect(sessionRedirect(s, Routes.home), isNull);
      expect(sessionRedirect(s, Routes.welcome), isNull);
    });
  });
}

class _NeverAuth extends FakeAuthRepository {
  @override
  Stream<AuthUser?> authChanges() => const Stream.empty();
}

/// A session pinned to one status, for testing the redirect rules.
class _FixedSession extends SessionController {
  _FixedSession(this._fixed)
    : super(auth: _NeverAuth(), profiles: FakeProfileRepository());

  final SessionStatus _fixed;

  @override
  SessionStatus get status => _fixed;
}
