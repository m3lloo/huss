import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session.dart';
import '../../core/utils/shared_clock.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/moments.dart';
import '../../domain/models/space.dart';
import '../../domain/repositories/moments_repository.dart';
import '../../domain/repositories/space_repository.dart';

/// Overridden in `main()` with the real thing.
final spaceRepositoryProvider = Provider<SpaceRepository>(
  (ref) =>
      throw UnimplementedError('spaceRepositoryProvider must be overridden'),
);

/// The id of the space I share with [otherUid].
String pairIdFor(SessionController session, String otherUid) =>
    Connection.pairId(session.user?.uid ?? '', otherUid);

final spaceProvider = StreamProvider.autoDispose.family<Space, String>((
  ref,
  otherUid,
) {
  return ref
      .watch(spaceRepositoryProvider)
      .watchSpace(pairIdFor(ref.read(sessionProvider), otherUid));
});

final datesProvider = StreamProvider.autoDispose.family<List<DatePlan>, String>(
  (ref, otherUid) {
    return ref
        .watch(spaceRepositoryProvider)
        .watchDates(pairIdFor(ref.read(sessionProvider), otherUid));
  },
);

final datePhotosProvider = StreamProvider.autoDispose
    .family<List<DatePhoto>, ({String otherUid, String day})>((ref, key) {
      return ref
          .watch(spaceRepositoryProvider)
          .watchPhotos(
            pairIdFor(ref.read(sessionProvider), key.otherUid),
            key.day,
          );
    });

final syncProvider = StreamProvider.autoDispose.family<SyncSession, String>((
  ref,
  otherUid,
) {
  return ref
      .watch(spaceRepositoryProvider)
      .watchSync(pairIdFor(ref.read(sessionProvider), otherUid));
});

/// Waits a moment until [arrived]. What was just saved comes back a little after
/// the saving is done; without this it would be gone from the screen in between.
Future<void> untilArrived(bool Function() arrived) async {
  for (var i = 0; i < 20 && !arrived(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// Today, on this phone's calendar. Changes at midnight, and when the app is
/// opened again after a night in the background: on the day itself a countdown
/// may not say "Tomorrow" any more.
final todayProvider = Provider.autoDispose<DateTime>((ref) {
  final now = SharedClock.now();
  final next = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(
    next.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  final life = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    life.dispose();
  });
  return DateTime(now.year, now.month, now.day);
});

/// A live game document, kept in step between the two phones.
final liveProvider = StreamProvider.autoDispose
    .family<LiveDoc, ({String otherUid, String game})>((ref, key) {
      return ref
          .watch(spaceRepositoryProvider)
          .watchLive(
            pairIdFor(ref.read(sessionProvider), key.otherUid),
            key.game,
          );
    });

/// Overridden in `main()`. The default saves nothing, so tests need no setup.
final momentsRepositoryProvider = Provider<MomentsRepository>(
  (ref) => NoMomentsRepository(),
);

final countdownsProvider = StreamProvider.autoDispose
    .family<List<Countdown>, String>((ref, otherUid) {
      return ref
          .watch(momentsRepositoryProvider)
          .watchCountdowns(pairIdFor(ref.read(sessionProvider), otherUid));
    });

typedef DailyKey = ({String otherUid, String day});

/// My answer for the day.
final myAnswerProvider = StreamProvider.autoDispose
    .family<DailyAnswer?, DailyKey>((ref, key) {
      final session = ref.read(sessionProvider);
      return ref
          .watch(momentsRepositoryProvider)
          .watchAnswer(
            pairIdFor(session, key.otherUid),
            key.day,
            session.user?.uid ?? '',
          );
    });

/// My partner's answer. Stays empty until I have answered too.
final theirAnswerProvider = StreamProvider.autoDispose
    .family<DailyAnswer?, DailyKey>((ref, key) {
      final mine = ref.watch(myAnswerProvider(key)).value;
      if (mine == null) return Stream.value(null);
      return ref
          .watch(momentsRepositoryProvider)
          .watchAnswer(
            pairIdFor(ref.read(sessionProvider), key.otherUid),
            key.day,
            key.otherUid,
          );
    });
