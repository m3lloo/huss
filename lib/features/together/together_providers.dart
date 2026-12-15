import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/space.dart';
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
