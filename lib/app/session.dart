import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models/auth_user.dart';
import '../domain/models/user_profile.dart';
import '../domain/models/connection.dart';
import '../domain/huss_logic.dart';
import '../domain/models/huss_event.dart';
import '../domain/models/reaction.dart';
import '../domain/repositories/huss_repository.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/connection_repository.dart';
import '../domain/repositories/presence_repository.dart';
import '../domain/repositories/streak_repository.dart';
import '../domain/models/shared_location.dart';
import '../domain/repositories/location_repository.dart';
import '../domain/repositories/profile_repository.dart';

/// Where the signed-in state of the app currently stands.
enum SessionStatus {
  /// Still restoring the saved session or loading the profile.
  loading,

  /// Nobody is signed in.
  signedOut,

  /// Signed in, but the profile (username, character, HUSS code) is not set up.
  needsProfile,

  /// Signed in with a complete profile.
  ready,
}

/// Single source of truth for "who is using the app", used by the router to
/// pick the right screen after launch, sign-in and sign-out.
class SessionController extends ChangeNotifier {
  SessionController({required this._auth, required this._profiles}) {
    _authSub = _auth.authChanges().listen(
      _onAuth,
      onError: (Object e) {
        debugPrint('HUSS session: auth stream error $e');
        _set(SessionStatus.signedOut, user: null, profile: null);
      },
    );
  }

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;
  Timer? _again;

  SessionStatus _status = SessionStatus.loading;
  AuthUser? _user;
  UserProfile? _profile;

  SessionStatus get status => _status;
  AuthUser? get user => _user;
  UserProfile? get profile => _profile;

  void _set(SessionStatus status, {AuthUser? user, UserProfile? profile}) {
    _status = status;
    _user = user;
    _profile = profile;
    notifyListeners();
  }

  void _onAuth(AuthUser? user) {
    if (user != null && user.uid == _user?.uid && _profileSub != null) {
      // The same person: the sign-in was only renewed, as happens every hour.
      _user = user;
      notifyListeners();
      return;
    }
    _again?.cancel();
    _profileSub?.cancel();
    _profileSub = null;
    if (user == null) {
      _set(SessionStatus.signedOut);
      return;
    }
    _set(SessionStatus.loading, user: user);
    _follow(user.uid);
  }

  void _follow(String uid) {
    _profileSub?.cancel();
    _profileSub = _profiles
        .watchProfile(uid)
        .listen(
          (profile) => _set(
            profile == null ? SessionStatus.needsProfile : SessionStatus.ready,
            user: _user,
            profile: profile,
          ),
          onError: (Object e) {
            // Do not guess: stay put and let the user retry rather than sending an
            // existing user to profile setup because of a read error.
            debugPrint('HUSS session: profile stream error $e');
            // The stream is over after an error: listen again in a while.
            _again?.cancel();
            _again = Timer(const Duration(seconds: 10), () {
              if (_user?.uid == uid) _follow(uid);
            });
          },
        );
  }

  /// Completes once the session is no longer [SessionStatus.loading], or after
  /// [timeout] so a slow network never traps the splash screen.
  Future<void> whenResolved({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (_status != SessionStatus.loading) return;
    final done = Completer<void>();
    void check() {
      if (_status != SessionStatus.loading && !done.isCompleted) {
        done.complete();
      }
    }

    addListener(check);
    try {
      await done.future.timeout(timeout, onTimeout: () {});
    } finally {
      removeListener(check);
    }
  }

  @override
  void dispose() {
    _again?.cancel();
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}

/// Overridden in `main()` with the real thing, and in tests with fakes.
final sessionProvider = Provider<SessionController>(
  (ref) => throw UnimplementedError('sessionProvider must be overridden'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      throw UnimplementedError('authRepositoryProvider must be overridden'),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) =>
      throw UnimplementedError('profileRepositoryProvider must be overridden'),
);

final connectionRepositoryProvider = Provider<ConnectionRepository>(
  (ref) => throw UnimplementedError(
    'connectionRepositoryProvider must be overridden',
  ),
);

/// Shared locations. The default shares and shows nobody.
final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => NoLocationRepository(),
);

/// Where [uid] is, if they share with me. Only watch people I am connected to.
final locationProvider = StreamProvider.autoDispose
    .family<SharedLocation?, String>(
      (ref, uid) => ref.watch(locationRepositoryProvider).watch(uid),
    );

/// Overridden in `main()`. The default shows nobody, so tests need no setup.
final presenceRepositoryProvider = Provider<PresenceRepository>(
  (ref) => NoPresenceRepository(),
);

/// My connections and requests. Disposed when nobody is watching, so a
/// different account signing in never sees the previous one's list.
final connectionsProvider = StreamProvider.autoDispose<List<Connection>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <Connection>[]);
  return ref.watch(connectionRepositoryProvider).watchConnections(uid);
});

final hussRepositoryProvider = Provider<HussRepository>(
  (ref) =>
      throw UnimplementedError('hussRepositoryProvider must be overridden'),
);

/// How many events the Activity list loads. "Load more" raises it by a page.
const activityPageSize = 30;

class ActivityLimit extends Notifier<int> {
  @override
  int build() => activityPageSize;

  void more() => state += activityPageSize;
}

final activityLimitProvider = NotifierProvider.autoDispose<ActivityLimit, int>(
  ActivityLimit.new,
);

/// The paged list shown in Activity.
final hussEventsProvider = StreamProvider.autoDispose<List<HussEvent>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <HussEvent>[]);
  final limit = ref.watch(activityLimitProvider);
  return ref.watch(hussRepositoryProvider).watchEvents(uid, limit: limit);
});

/// How much history [recentEventsProvider] holds.
const recentEventsLimit = 200;

/// The most recent events with everyone. Streaks are remembered separately
/// ([pairStatsProvider]), because this list only goes back so far.
final recentEventsProvider = StreamProvider.autoDispose<List<HussEvent>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <HussEvent>[]);
  return ref
      .watch(hussRepositoryProvider)
      .watchEvents(uid, limit: recentEventsLimit);
});

final reactionsProvider = StreamProvider.autoDispose<List<Reaction>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <Reaction>[]);
  return ref.watch(hussRepositoryProvider).watchReactions(uid);
});

/// Overridden in `main()`. The default restores nothing, so tests need no setup.
final streakRepositoryProvider = Provider<StreakRepository>(
  (ref) => NoStreakRepository(),
);

/// The days a pair has restored, by connection id.
final streakRestoresProvider = StreamProvider.autoDispose
    .family<Set<int>, String>(
      (ref, pairId) =>
          ref.watch(streakRepositoryProvider).watchRestores(pairId),
    );

/// Remembers who I HUSSed and who HUSSed me, to spot a Double HUSS.
final doubleHussProvider = Provider<DoubleHussTracker>(
  (ref) => DoubleHussTracker(),
);

/// A person I am connected to and the id of our connection.
typedef PairKey = ({String pairId, String otherUid});

/// How two people are doing together: their streak, and every HUSS so far.
class PairStats {
  const PairStats({
    this.streak = const StreakStats(),
    this.brk,
    this.hussCount = 0,
    this.restoresLeft = maxStreakRestores,
    this.ready = false,
  });

  final StreakStats streak;

  /// The streak that just ended and can be brought back, if there is one.
  final StreakBreak? brk;
  final int hussCount;
  final int restoresLeft;

  /// Everything is loaded, so it is safe to offer a restore or a badge.
  final bool ready;
}

final _storedStreakProvider = StreamProvider.autoDispose
    .family<PairStreak?, String>(
      (ref, pairId) => ref.watch(streakRepositoryProvider).watchStreak(pairId),
    );

/// Streaks worked out from a pair's whole history, once per run of the app.
final _filledStreaks = Provider<Map<String, PairStreak>>((ref) {
  ref.watch(sessionProvider);
  return {};
});

/// The recent HUSSes with one person.
final _eventsWithProvider = Provider.autoDispose
    .family<List<HussEvent>, String>(
      (ref, uid) => [
        for (final e in ref.watch(recentEventsProvider).value ?? const [])
          if (e.other.uid == uid) e,
      ],
    );

/// What is remembered about the streak, brought up to date and saved for both
/// phones. The recent list is shared by all friends and only goes back so far,
/// so a pair without a saved streak (or with a hole since) is read in full.
final _pairStreakProvider = FutureProvider.autoDispose
    .family<PairStreak, PairKey>((ref, k) async {
      final me = ref.watch(sessionProvider).user?.uid;
      if (me == null) return PairStreak.none;
      final repo = ref.watch(streakRepositoryProvider);
      final huss = ref.watch(hussRepositoryProvider);
      final filled = ref.watch(_filledStreaks);
      final events = ref.watch(_eventsWithProvider(k.otherUid));
      final recent = await ref.watch(recentEventsProvider.future);
      final restored = await ref
          .watch(streakRestoresProvider(k.pairId).future)
          .catchError((Object _) => const <int>{});
      final stored = await ref
          .watch(_storedStreakProvider(k.pairId).future)
          .catchError((Object _) => null);

      PairStreak base = stored ?? PairStreak.none;
      final known = filled[k.pairId];
      if (known != null && known.last > base.last) base = known;
      final full = recent.length >= recentEventsLimit;
      final hole = full && dayNumber(recent.last.createdAt) > base.last + 1;
      if (hole && known == null) {
        base = PairStreak.none.fold(
          await huss.mutualDaysWith(me, k.otherUid),
          restored,
        );
        filled[k.pairId] = base;
      }
      final now = base.fold(mutualDays(events), restored);
      if (now.last > (stored?.last ?? 0)) {
        unawaited(
          repo
              .saveStreak(k.pairId, now)
              .catchError((Object e) => debugPrint('HUSS streak: $e')),
        );
      }
      return now;
    });

/// Every HUSS between us. Asked again when a new one appears.
final _hussCountProvider = FutureProvider.autoDispose.family<int, String>((
  ref,
  uid,
) async {
  final me = ref.watch(sessionProvider).user?.uid;
  if (me == null) return 0;
  ref.watch(_eventsWithProvider(uid).select((e) => e.firstOrNull?.id));
  return ref.watch(hussRepositoryProvider).countWith(me, uid);
});

/// The UTC day streaks are counted in. Changes at midnight, and when the app is
/// opened again after a night in the background.
final _todayProvider = Provider.autoDispose<int>((ref) {
  final now = DateTime.now().toUtc();
  final next = DateTime.utc(now.year, now.month, now.day + 1);
  final timer = Timer(
    next.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  final life = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    life.dispose();
  });
  return dayNumber(now);
});

final pairStatsProvider = Provider.autoDispose.family<PairStats, PairKey>((
  ref,
  k,
) {
  final events = ref.watch(_eventsWithProvider(k.otherUid));
  final restoredNow = ref.watch(streakRestoresProvider(k.pairId));
  final restored = restoredNow.value ?? const <int>{};
  final base = ref.watch(_pairStreakProvider(k));
  final count = ref.watch(_hussCountProvider(k.otherUid)).value ?? 0;
  ref.watch(_todayProvider);
  final now = DateTime.now();
  final known = base.value ?? PairStreak.none;
  return PairStats(
    streak: computeStreak(events, now, restored: restored, base: known),
    brk: base.hasValue && restoredNow.hasValue
        ? restorableBreak(events, now, restored: restored, base: known)
        : null,
    hussCount: count > events.length ? count : events.length,
    restoresLeft: (maxStreakRestores - restored.length).clamp(
      0,
      maxStreakRestores,
    ),
    ready: base.hasValue && restoredNow.hasValue,
  );
});
