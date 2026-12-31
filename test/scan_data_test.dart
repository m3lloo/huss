// A small stand-in for the database has to be one of its classes.
// ignore_for_file: subtype_of_sealed_class
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huss/app/session.dart';
import 'package:huss/core/utils/shared_clock.dart';
import 'package:huss/data/auth/firebase_auth_repository.dart';
import 'package:huss/data/firestore/firestore_connection_repository.dart';
import 'package:huss/data/firestore/firestore_huss_repository.dart';
import 'package:huss/data/push/push_gateway.dart';
import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/activity/activity_screen.dart' show timeAgo;
import 'package:huss/features/connections/connections_screen.dart';
import 'package:huss/features/profile/character_builder.dart';
import 'package:huss/features/profile/profile_setup_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes/fakes.dart';
import 'fakes/open_app.dart';

// Found in the scan of the data and the people, 2026-12-31.
void main() {
  setUpAll(loadFonts);

  group('sending a HUSS', () {
    late _Db db;
    late _Push push;
    late FirestoreHussRepository repo;
    setUp(() {
      db = _Db();
      push = _Push();
      repo = FirestoreHussRepository(
        FakeProfileRepository(existing: [mello, bobby]),
        db,
        push,
      );
    });

    // The answer to the first try got lost, and the second is refused because
    // the HUSS is there by then.
    test('one that went out after all is sent, and pushed', () async {
      db.onTransaction = () {
        db.docs['huss/key_0001'] = {'from': 'u1', 'to': 'u2'};
        throw _refused();
      };
      await repo.send(myUid: 'u1', toUid: 'u2', key: 'key_0001');
      expect(push.asked, ['huss key_0001']);
    });

    test('one that is refused says so, and rings nowhere', () async {
      db.onTransaction = () => throw _refused();
      await expectLater(
        repo.send(myUid: 'u1', toUid: 'u2', key: 'key_0001'),
        throwsA(isA<AppFailure>()),
      );
      expect(push.asked, isEmpty);
    });
  });

  test('a streak is never worked out from half of the history', () async {
    final day = DateTime.utc(2026, 12, 30);
    Map<String, dynamic> huss(String from, String to) => {
      'from': from,
      'to': to,
      'createdAt': Timestamp.fromDate(day),
    };
    final db = _Db()
      ..docs['huss/a'] = huss('u1', 'u2')
      ..docs['huss/b'] = huss('u2', 'u1');
    final repo = FirestoreHussRepository(FakeProfileRepository(), db, _Push());
    expect(await repo.mutualDaysWith('u1', 'u2'), {dayNumber(day)});
    // Without a connection there is only what this phone still had.
    db.offline = true;
    await expectLater(
      repo.mutualDaysWith('u1', 'u2'),
      throwsA(isA<FirebaseException>()),
    );
  });

  test('somebody whose account is gone is looked up once, not for every HUSS '
      'they ever sent', () async {
    final db = _Db();
    for (var i = 0; i < 40; i++) {
      db.docs['huss/h$i'] = {
        'from': i.isEven ? 'gone' : 'u2',
        'to': 'u1',
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(i * 1000),
      };
    }
    final people = _Counting([mello, bobby]);
    final repo = FirestoreHussRepository(people, db, _Push());
    expect(await repo.history('u1'), hasLength(20));
    expect(people.asked, ['gone', 'u2']);
  });

  test('somebody I blocked has to be unblocked before I ask them', () async {
    final push = _Push();
    final db = _Db()..docs['blocks/u1_u2'] = {'blocker': 'u1', 'blocked': 'u2'};
    final repo = FirestoreConnectionRepository(
      FakeProfileRepository(existing: [mello, bobby]),
      db,
      push,
    );
    // Connected, but no HUSS of theirs would ever get through.
    await expectLater(
      repo.sendRequest(myUid: 'u1', target: bobby),
      throwsA(
        isA<AppFailure>().having(
          (e) => e.message,
          'message',
          contains('Unblock'),
        ),
      ),
    );
    expect(db.docs.keys, isNot(contains('connections/u1_u2')));
    db.docs.remove('blocks/u1_u2');
    await repo.sendRequest(myUid: 'u1', target: bobby);
    expect(db.docs['connections/u1_u2']?['status'], 'pending');
    expect(push.asked, ['request u1_u2']);
  });

  group('the email is verified in another app', () {
    testWidgets('and HUSS knows as soon as it is opened again', (tester) async {
      final auth = _Auth();
      FirebaseAuthRepository(auth);
      Future<void> away() async {
        for (final s in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
        await tester.pump();
      }

      // Without a connection it is simply not known yet.
      auth.offline = true;
      await away();
      expect(auth.currentUser!.emailVerified, isFalse);
      auth
        ..offline = false
        ..opened = true;
      await away();
      expect(auth.currentUser!.emailVerified, isTrue);
      // Then there is nothing left to ask.
      final asked = auth.asked;
      await away();
      expect(auth.asked, asked);
    });

    testWidgets('and Verify does not send another email', (tester) async {
      final auth = _Auth();
      final repo = FirebaseAuthRepository(auth);
      await repo.sendEmailVerification();
      expect(auth.sent, 1);
      auth.opened = true;
      await expectLater(
        repo.sendEmailVerification(),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            contains('ver'),
          ),
        ),
      );
      expect(auth.sent, 1);
    });
  });

  test('how long ago is told by the clock that wrote it down', () {
    addTearDown(() => SharedClock.skew = Duration.zero);
    // This phone is ten minutes ahead of everybody else.
    SharedClock.skew = const Duration(minutes: -10);
    final justNow = DateTime.now().subtract(const Duration(minutes: 10));
    expect(timeAgo(justNow), 'just now');
  });

  Future<void> show(
    WidgetTester tester,
    Widget screen,
    FakeConnectionRepository Function(FakeProfileRepository) people,
  ) async {
    fakePhone();
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final profiles = FakeProfileRepository(existing: [mello, bobby]);
    final auth = FakeAuthRepository(
      signedIn: const AuthUser(uid: 'u1', email: 'm@x.co', emailVerified: true),
    );
    final session = SessionController(auth: auth, profiles: profiles);
    addTearDown(session.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profiles),
          connectionRepositoryProvider.overrideWithValue(people(profiles)),
          sessionProvider.overrideWithValue(session),
        ],
        child: MaterialApp(home: Scaffold(body: screen)),
      ),
    );
    await wait(tester, 1);
  }

  testWidgets('a code typed over does not bring the person of the old one', (
    tester,
  ) async {
    late _Slow slow;
    await show(tester, const ConnectionsScreen(), (p) => slow = _Slow(p));
    await tester.tap(find.text('Add someone'));
    await wait(tester, 1);
    final code = find.byType(TextField);
    await tester.enterText(code, bobby.hussCode);
    await tester.pump();
    await tester.tap(find.text('Find them'));
    await tester.pump();
    await tester.enterText(code, '333333');
    slow.answer.complete();
    await wait(tester, 1);
    expect(find.text('Bobby'), findsNothing);
    // Asked again, it is about what is there now.
    await tester.enterText(code, bobby.hussCode);
    await tester.pump();
    await tester.tap(find.text('Find them'));
    await wait(tester, 1);
    expect(find.text('Bobby'), findsOneWidget);
    // Nor does a pasted one leave them there, ready to be asked.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async => c.method == 'Clipboard.getData' ? {'text': '444444'} : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.text('Paste'));
    await wait(tester, 1);
    expect(find.text('444444'), findsOneWidget);
    expect(find.text('Bobby'), findsNothing);
  });

  testWidgets('Back in the first set-up goes one step back, not out of HUSS', (
    tester,
  ) async {
    await show(
      tester,
      const ProfileSetupScreen(),
      FakeConnectionRepository.new,
    );
    await tester.tap(find.text('Continue'));
    await wait(tester, 1);
    expect(find.byType(CharacterBuilder), findsOneWidget);
    await tester.tap(find.text('Looks good'));
    await wait(tester, 1);
    expect(find.text('Almost there'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await wait(tester, 1);
    expect(find.text('Make your character'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await wait(tester, 1);
    expect(find.text('First, who are you?'), findsOneWidget);
    // From the first step Back leaves, as everywhere.
    expect(await tester.binding.handlePopRoute(), isFalse);
  });
}

FirebaseException _refused() =>
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');

class _Push extends PushGateway {
  final asked = <String>[];

  @override
  Future<void> notifyHuss(String eventId) async => asked.add('huss $eventId');

  @override
  Future<void> notifyConnection(String connectionId, String kind) async =>
      asked.add('$kind $connectionId');
}

class _Counting extends FakeProfileRepository {
  _Counting(Iterable<UserProfile> people) : super(existing: people);

  final asked = <String>[];

  @override
  Future<UserProfile?> getProfile(String uid) {
    asked.add(uid);
    return super.getProfile(uid);
  }
}

/// Answers the first search only when [answer] is done.
class _Slow extends FakeConnectionRepository {
  _Slow(super.profiles);

  final answer = Completer<void>();

  @override
  Future<UserProfile?> findByCode(String code) async {
    await answer.future;
    return super.findByCode(code);
  }
}

/// As Firebase does it: whether the email is verified is only looked up when
/// the user is loaded again.
class _Auth implements FirebaseAuth {
  bool opened = false, offline = false;
  int sent = 0, asked = 0;
  late _User _now = _User(this, emailVerified: false);

  @override
  User? get currentUser => _now;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _User implements User {
  _User(this.auth, {required this.emailVerified});
  final _Auth auth;

  @override
  final bool emailVerified;

  @override
  Future<void> reload() async {
    auth.asked++;
    if (auth.offline) {
      throw FirebaseException(plugin: 'auth', code: 'network-request-failed');
    }
    auth._now = _User(auth, emailVerified: auth.opened);
  }

  @override
  Future<void> sendEmailVerification([Object? settings]) async => auth.sent++;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

// --- As much of Firestore as is needed here ---------------------------------

class _Db implements FirebaseFirestore {
  /// By path.
  final docs = <String, Map<String, dynamic>>{};
  bool offline = false;

  /// Happens in place of the next transactions.
  void Function()? onTransaction;

  /// Reads from the server fail offline; others give what the phone has.
  void reach(GetOptions? o) {
    if (offline && o?.source == Source.server) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
  }

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Query(this, path);

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> handler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    onTransaction?.call();
    return handler(_Transaction(this));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Transaction implements Transaction {
  _Transaction(this.db);
  final _Db db;

  @override
  Future<DocumentSnapshot<T>> get<T extends Object?>(
    DocumentReference<T> ref,
  ) => ref.get();

  @override
  Transaction set<T>(DocumentReference<T> ref, T data, [SetOptions? options]) {
    db.docs[ref.path] = data as Map<String, dynamic>;
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Query implements CollectionReference<Map<String, dynamic>> {
  _Query(this.db, this.path, [this.tests = const []]);
  final _Db db;
  @override
  final String path;
  final List<bool Function(Map<String, dynamic>)> tests;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Ref(db, '$path/$id');

  @override
  Query<Map<String, dynamic>> where(
    Object field, {
    Object? isEqualTo,
    Object? isNotEqualTo,
    Object? isLessThan,
    Object? isLessThanOrEqualTo,
    Object? isGreaterThan,
    Object? isGreaterThanOrEqualTo,
    Object? arrayContains,
    Iterable<Object?>? arrayContainsAny,
    Iterable<Object?>? whereIn,
    Iterable<Object?>? whereNotIn,
    bool? isNull,
  }) => _Query(db, path, [...tests, (d) => d[field] == isEqualTo]);

  @override
  Query<Map<String, dynamic>> limit(int limit) => this;

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    db.reach(options);
    return _Found([
      for (final e in db.docs.entries)
        if (e.key.startsWith('$path/') && tests.every((t) => t(e.value)))
          _Doc(e.key, e.value),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Ref implements DocumentReference<Map<String, dynamic>> {
  _Ref(this.db, this.path);
  final _Db db;
  @override
  final String path;

  /// As the rules have it: a HUSS that is not there cannot be read either.
  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async {
    db.reach(options);
    final data = db.docs[path];
    if (data == null && path.startsWith('huss/')) throw _refused();
    return _Doc(path, data);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Found implements QuerySnapshot<Map<String, dynamic>> {
  _Found(this.docs);
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Doc implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _Doc(this.path, this._data);
  final String path;
  final Map<String, dynamic>? _data;

  @override
  String get id => path.split('/').last;
  @override
  bool get exists => _data != null;
  @override
  Map<String, dynamic> data() => _data!;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
