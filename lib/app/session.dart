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
    _profileSub?.cancel();
    _profileSub = null;
    if (user == null) {
      _set(SessionStatus.signedOut);
      return;
    }
    _set(SessionStatus.loading, user: user);
    _profileSub = _profiles
        .watchProfile(user.uid)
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

/// The most recent 200 events, for streaks (so Home does not load all history).
final recentEventsProvider = StreamProvider.autoDispose<List<HussEvent>>((ref) {
  final uid = ref.watch(sessionProvider).user?.uid;
  if (uid == null) return Stream.value(const <HussEvent>[]);
  return ref.watch(hussRepositoryProvider).watchEvents(uid, limit: 200);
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
