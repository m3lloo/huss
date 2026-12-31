import 'package:huss/domain/models/space.dart';
import 'package:huss/domain/repositories/space_repository.dart';

import 'dart:async';

import 'package:huss/domain/huss_logic.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/avatar_config.dart';
import 'package:huss/domain/models/connection.dart';
import 'package:huss/domain/models/huss_event.dart';
import 'package:huss/domain/models/reaction.dart';
import 'package:huss/domain/repositories/huss_repository.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/domain/repositories/auth_repository.dart';
import 'package:huss/domain/repositories/connection_repository.dart';
import 'package:huss/domain/repositories/profile_repository.dart';

/// In-memory stand-in for Firebase Auth, for tests only.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? signedIn}) : _user = signedIn;

  final _controller = StreamController<AuthUser?>.broadcast();
  final _accounts = <String, String>{}; // email -> password
  AuthUser? _user;
  int _next = 1;
  int verificationsSent = 0;
  String? lastResetEmail;

  void _emit(AuthUser? u) {
    _user = u;
    _controller.add(u);
  }

  @override
  Stream<AuthUser?> authChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    if (_accounts.containsKey(email)) {
      throw const AppFailure(
        'An account with that email already exists. Try signing in.',
      );
    }
    _accounts[email] = password;
    verificationsSent++;
    _emit(AuthUser(uid: 'u${_next++}', email: email));
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (_accounts[email] != password) {
      throw const AppFailure('Email or password is incorrect.');
    }
    _emit(AuthUser(uid: 'u-$email', email: email, emailVerified: true));
  }

  @override
  Future<void> signInWithGoogle() async => _emit(
    const AuthUser(uid: 'g1', email: 'g@example.com', emailVerified: true),
  );

  @override
  Future<void> sendPasswordReset(String email) async => lastResetEmail = email;

  @override
  Future<void> sendEmailVerification() async => verificationsSent++;

  @override
  Future<void> signOut() async => _emit(null);

  bool deleted = false;

  @override
  Future<void> deleteAccount({String? password}) async {
    deleted = true;
    _emit(null);
  }
}

/// In-memory stand-in for the profile / username / code collections.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({Iterable<UserProfile> existing = const []}) {
    for (final p in existing) {
      _profiles[p.uid] = p;
      _usernames.add(p.username);
      _codes.add(p.hussCode);
    }
  }

  final _profiles = <String, UserProfile>{};
  final _usernames = <String>{};
  final _codes = <String>{};
  final _controller = StreamController<String>.broadcast();
  int _codeCounter = 100000;

  Set<String> get codes => _codes;
  Iterable<UserProfile> get all => _profiles.values;
  void add(UserProfile p) => _profiles[p.uid] = p;
  UserProfile? byUid(String uid) => _profiles[uid];

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    yield _profiles[uid];
    await for (final changed in _controller.stream) {
      if (changed == uid) yield _profiles[uid];
    }
  }

  @override
  Future<UserProfile?> getProfile(String uid) async => _profiles[uid];

  @override
  Future<void> updateConnectionCount({
    required String uid,
    required int count,
  }) async {
    final p = _profiles[uid];
    if (p == null) return;
    _profiles[uid] = p.copyWith(connectionCount: count);
    _controller.add(uid);
  }

  @override
  Future<bool> isUsernameAvailable(String username) async =>
      !_usernames.contains(username);

  @override
  Future<UserProfile> createProfile({
    required String uid,
    required String username,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) async {
    if (_usernames.contains(username)) {
      throw const AppFailure('That username was just taken. Try another.');
    }
    final code = '${_codeCounter++}';
    _usernames.add(username);
    _codes.add(code);
    final p = UserProfile(
      uid: uid,
      username: username,
      displayName: displayName,
      hussCode: code,
      status: status,
      avatar: avatar,
    );
    _profiles[uid] = p;
    _controller.add(uid);
    return p;
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String status,
    required AvatarConfig avatar,
  }) async {
    _profiles[uid] = _profiles[uid]!.copyWith(
      displayName: displayName,
      status: status,
      avatar: avatar,
    );
    _controller.add(uid);
  }

  @override
  Future<String> regenerateCode({
    required String uid,
    required String oldCode,
  }) async {
    final code = '${_codeCounter++}';
    _codes
      ..remove(oldCode)
      ..add(code);
    _profiles[uid] = _profiles[uid]!.copyWith(hussCode: code);
    _controller.add(uid);
    return code;
  }
}

/// In-memory connections between fake users.
class FakeConnectionRepository implements ConnectionRepository {
  FakeConnectionRepository(this._profiles);

  final FakeProfileRepository _profiles;
  final _links = <String, _Link>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Future<UserProfile?> findByCode(String code) async {
    for (final p in _profiles.all) {
      if (p.hussCode == code) return p;
    }
    return null;
  }

  @override
  Stream<List<Connection>> watchConnections(String myUid) async* {
    List<Connection> snapshot() => [
      for (final e in _links.entries)
        if (e.value.members.contains(myUid))
          Connection(
            id: e.key,
            other: _profiles.byUid(
              e.value.members.firstWhere((m) => m != myUid),
            )!,
            status: e.value.accepted
                ? ConnectionStatus.accepted
                : ConnectionStatus.pending,
            requestedByMe: e.value.requester == myUid,
          ),
    ];
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Future<void> sendRequest({
    required String myUid,
    required UserProfile target,
  }) async {
    if (target.uid == myUid) {
      throw const AppFailure('That is your own HUSS code.');
    }
    if (isBlocked(myUid, target.uid)) {
      throw AppFailure('You blocked @${target.username}.');
    }
    if (isBlocked(target.uid, myUid)) {
      throw const AppFailure('You do not have permission to do that.');
    }
    final id = Connection.pairId(myUid, target.uid);
    final existing = _links[id];
    if (existing != null) {
      if (existing.accepted) {
        throw const AppFailure('You are already connected.');
      }
      if (existing.requester == myUid) {
        throw const AppFailure('You already sent them a request.');
      }
      existing.accepted = true;
    } else {
      _links[id] = _Link([myUid, target.uid], myUid);
    }
    _changes.add(null);
  }

  @override
  Future<void> accept({
    required String myUid,
    required String connectionId,
  }) async {
    final l = _links[connectionId]!;
    if (l.requester == myUid) {
      throw const AppFailure('You do not have permission to do that.');
    }
    l.accepted = true;
    _changes.add(null);
  }

  /// Removing takes until this is done, when there is one.
  Completer<void>? slow;

  @override
  Future<void> remove({required String connectionId}) async {
    await slow?.future;
    _links.remove(connectionId);
    _changes.add(null);
  }

  final _invites = <String, ({String uid, DateTime expiresAt})>{};
  DateTime Function() inviteClock = DateTime.now;

  @override
  Future<({String token, DateTime expiresAt})> createInvite(
    String myUid,
  ) async {
    final token = 'tok${_invites.length}abcdefghijklmnopqrstuvwxyz';
    final expiresAt = inviteClock().add(const Duration(minutes: 10));
    _invites[token] = (uid: myUid, expiresAt: expiresAt);
    return (token: token, expiresAt: expiresAt);
  }

  @override
  Future<UserProfile?> resolveInvite(String token) async {
    final inv = _invites[token];
    if (inv == null || !inv.expiresAt.isAfter(inviteClock())) return null;
    return _profiles.byUid(inv.uid);
  }

  final _blocks = <String, Set<String>>{}; // blocker -> blocked
  bool isBlocked(String blocker, String blocked) =>
      _blocks[blocker]?.contains(blocked) ?? false;

  @override
  Stream<List<UserProfile>> watchBlocked(String myUid) async* {
    List<UserProfile> snap() => [
      for (final u in _blocks[myUid] ?? <String>{}) _profiles.byUid(u)!,
    ];
    yield snap();
    await for (final _ in _changes.stream) {
      yield snap();
    }
  }

  @override
  Future<void> block({
    required String myUid,
    required UserProfile target,
  }) async {
    _blocks.putIfAbsent(myUid, () => {}).add(target.uid);
    _links.remove(Connection.pairId(myUid, target.uid));
    _changes.add(null);
  }

  @override
  Future<void> unblock({
    required String myUid,
    required String targetUid,
  }) async {
    _blocks[myUid]?.remove(targetUid);
    _changes.add(null);
  }
}

class _Link {
  _Link(this.members, this.requester);
  final List<String> members;
  final String requester;
  bool accepted = false;
}

/// In-memory HUSS events with the same 10 second cooldown the rules enforce.
class FakeHussRepository implements HussRepository {
  FakeHussRepository(
    this._profiles,
    this._connections, {
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final FakeProfileRepository _profiles;
  final FakeConnectionRepository _connections;
  final DateTime Function() _now;
  final _events =
      <({String id, String from, String to, DateTime at, String note})>[];
  final _changes = StreamController<void>.broadcast();
  final _arrivals =
      StreamController<
        ({String id, String from, String to, DateTime at, String note})
      >.broadcast();

  @override
  Future<void> send({
    required String myUid,
    required String toUid,
    required String key,
    String? note,
  }) async {
    if (_events.any((e) => e.id == key)) return; // retry of the same press
    final linked = (await _connections.watchConnections(myUid).first).any(
      (c) => c.other.uid == toUid && c.isConnected,
    );
    final last = _events.where((e) => e.from == myUid && e.to == toUid);
    final tooSoon =
        last.isNotEmpty && _now().difference(last.last.at) < hussCooldown;
    final today = _now();
    final sentToday = _events
        .where(
          (e) =>
              e.from == myUid &&
              e.at.year == today.year &&
              e.at.month == today.month &&
              e.at.day == today.day,
        )
        .length;
    if (sentToday >= hussDailyLimit) {
      throw const AppFailure('You reached today\'s HUSS limit.');
    }
    final blocked = _connections.isBlocked(toUid, myUid);
    if (!linked || tooSoon || blocked) throw const AppFailure('WAIT A LITTLE!');
    final e = (
      id: key,
      from: myUid,
      to: toUid,
      at: _now(),
      note: note?.trim() ?? '',
    );
    _events.add(e);
    _arrivals.add(e);
    _changes.add(null);
  }

  /// Everything after `since` first, in one go, as the real one does.
  @override
  Stream<HussArrivals> watchIncoming(String myUid, {DateTime? since}) async* {
    HussEvent event(
      ({String id, String from, String to, DateTime at, String note}) e,
    ) => HussEvent(
      id: e.id,
      other: _profiles.byUid(e.from)!,
      sentByMe: false,
      createdAt: e.at,
      note: e.note,
    );
    final mine = _events.where((e) => e.to == myUid);
    final last = mine.isEmpty
        ? DateTime.fromMicrosecondsSinceEpoch(0)
        : mine.last.at;
    final missed = [
      if (since != null)
        for (final e in mine)
          if (e.at.isAfter(since)) event(e),
    ];
    yield HussArrivals(missed, last, missed: true);
    yield* _arrivals.stream
        .where((e) => e.to == myUid)
        .map((e) => HussArrivals([event(e)], e.at));
  }

  @override
  Stream<List<HussEvent>> watchEvents(String myUid, {int? limit}) async* {
    List<HussEvent> snap() => [
      for (final e in _events.reversed)
        if (e.from == myUid || e.to == myUid)
          HussEvent(
            id: e.id,
            other: _profiles.byUid(e.from == myUid ? e.to : e.from)!,
            sentByMe: e.from == myUid,
            createdAt: e.at,
            note: e.note,
          ),
    ].take(limit ?? 1 << 30).toList();
    yield snap();
    await for (final _ in _changes.stream) {
      yield snap();
    }
  }

  Iterable<({String id, String from, String to, DateTime at, String note})>
  _between(String a, String b) => _events.where(
    (e) => (e.from == a && e.to == b) || (e.from == b && e.to == a),
  );

  @override
  Future<List<HussEvent>> history(String myUid) => watchEvents(myUid).first;

  @override
  Future<int> countWith(String myUid, String otherUid) async =>
      _between(myUid, otherUid).length;

  int historyReads = 0;

  @override
  Future<Set<int>> mutualDaysWith(String myUid, String otherUid) async {
    historyReads++;
    Set<int> days(String from) => {
      for (final e in _between(myUid, otherUid))
        if (e.from == from) dayNumber(e.at),
    };
    return days(myUid).intersection(days(otherUid));
  }

  final _reactions = <Reaction>[];
  final _reactionChanges = StreamController<void>.broadcast();

  @override
  Future<void> react({
    required String myUid,
    required String toUid,
    required String hussId,
    required ReactionKind kind,
  }) async {
    if (_reactions.any((r) => r.hussId == hussId && r.fromUid == myUid)) {
      throw const AppFailure('You already reacted to this HUSS.');
    }
    _reactions.add(
      Reaction(hussId: hussId, fromUid: myUid, toUid: toUid, kind: kind),
    );
    _reactionChanges.add(null);
  }

  @override
  Stream<List<Reaction>> watchReactions(String myUid) async* {
    List<Reaction> snap() => [
      for (final r in _reactions)
        if (r.fromUid == myUid || r.toUid == myUid) r,
    ];
    yield snap();
    await for (final _ in _reactionChanges.stream) {
      yield snap();
    }
  }
}

/// An in-memory couple space with one date that has a photo, for screen tests.
class FakeSpaceRepository implements SpaceRepository {
  Space space = const Space();

  @override
  Future<void> submitSolo(
    String pairId, {
    required String scoreKey,
    required int score,
    required int coins,
  }) async {
    final best = space.scores[scoreKey] ?? 0;
    space = space.copyWith(
      coins: space.coins + coins,
      scores: score > best ? {...space.scores, scoreKey: score} : space.scores,
    );
  }

  final dates = <String, DatePlan>{
    DatePlan.dayKey(DateTime.now()): DatePlan(
      day: DatePlan.dayKey(DateTime.now()),
      title: 'Sunset picnic with a rather long title for the layout',
      place: 'The hill by the old lighthouse',
      time: '7:30 PM',
      notes: 'Bring blankets',
      mood: 3,
    ),
  };

  @override
  Stream<Space> watchSpace(String pairId) async* {
    yield space;
    yield* _spaceChanges.stream.map((_) => space);
  }

  @override
  Future<void> savePlacement(
    String pairId,
    List<PlacedItem> placed, {
    String? only,
  }) async => space = space.copyWith(placed: placed);
  @override
  Future<void> buyItem(
    String pairId, {
    required String itemId,
    required int price,
    PlacedItem? at,
  }) async {
    space = space.copyWith(
      coins: space.coins - price,
      owned: [...space.owned, itemId],
      placed: [...space.placed, ?at],
    );
    _spaceChanges.add(null);
  }

  final _spaceChanges = StreamController<void>.broadcast();

  @override
  Future<void> editLife(
    String pairId,
    ({String text, int coins}) Function(String? current, int coins) change,
  ) async {
    if (offline) throw const AppFailure('No connection.');
    final cur = live['life'];
    final next = change(cur?.data, space.coins);
    if (space.coins + next.coins < 0) {
      throw const AppFailure('Not enough coins yet.');
    }
    space = space.copyWith(coins: space.coins + next.coins);
    _spaceChanges.add(null);
    if (next.text == cur?.data) return;
    live['life'] = LiveDoc(v: (cur?.v ?? 0) + 1, data: next.text);
    _liveChanges.add('life');
  }

  @override
  Future<void> saveTeamScore(String pairId, int teamScore) async {
    if (teamScore > space.bestTeam) space = space.copyWith(bestTeam: teamScore);
  }

  @override
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
  }) async => space = space.copyWith(coins: space.coins + coins);
  @override
  Stream<SyncSession> watchSync(String pairId) =>
      Stream.value(const SyncSession());
  @override
  Future<int> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  }) async => 1;
  @override
  Future<void> syncUnready(
    String pairId, {
    required String myUid,
    required int round,
  }) async {}
  @override
  Future<void> syncFinish(
    String pairId, {
    required String myUid,
    required SyncResult result,
  }) async {}
  final live = <String, LiveDoc>{};

  /// Whether everything that needs an answer fails.
  bool offline = false;
  @override
  Future<void> setLive(String pairId, String game, String data) async {
    live[game] = LiveDoc(v: (live[game]?.v ?? 0) + 1, data: data);
    _liveChanges.add(game);
  }

  @override
  Stream<LiveDoc> watchLive(String pairId, String game) async* {
    yield live[game] ?? LiveDoc.empty;
    yield* _liveChanges.stream
        .where((g) => g == game)
        .map((g) => live[g] ?? LiveDoc.empty);
  }

  final _liveChanges = StreamController<String>.broadcast();
  @override
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  ) async {
    if (offline) throw const AppFailure('No connection.');
    final cur = live[game];
    final next = change(cur?.data);
    live[game] = LiveDoc(v: (cur?.v ?? 0) + 1, data: next);
    _liveChanges.add(game);
  }

  @override
  Future<void> addCoins(String pairId, int coins) async =>
      space = space.copyWith(coins: space.coins + coins);
  @override
  Stream<List<DatePlan>> watchDates(String pairId) =>
      Stream.value(dates.values.toList());
  @override
  Future<void> saveDate(
    String pairId,
    DatePlan date, {
    required String myUid,
    DatePlan? from,
  }) async => dates[date.day] = date;
  @override
  Future<void> deleteDate(String pairId, String day) async => dates.remove(day);
  @override
  Stream<List<DatePhoto>> watchPhotos(String pairId, String day) =>
      Stream.value(const [
        DatePhoto(
          id: 'p1',
          by: 'u1',
          // A 1x1 transparent PNG.
          data: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        ),
      ]);
  @override
  Future<void> addPhoto(
    String pairId,
    String day, {
    required String myUid,
    required String base64Jpeg,
  }) async {}
  @override
  Future<void> deletePhoto(String pairId, String day, String photoId) async {}
}
