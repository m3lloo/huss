import '../../domain/models/shared_location.dart';
import 'saved_places.dart';

enum PlaceEventKind { arrived, left }

class PlaceEvent {
  const PlaceEvent(this.place, this.kind);

  final SavedPlace place;
  final PlaceEventKind kind;
}

/// Spots when someone moves into or out of a saved place. It needs two
/// readings to say anything, so opening the map never announces where someone
/// already is. Coming in counts inside [enterKm]; leaving only past [leaveKm],
/// so a wobbly fix at the edge does not flap.
class PlaceWatcher {
  PlaceWatcher({this.enterKm = 0.3, this.leaveKm = 0.45});

  final double enterKm;
  final double leaveKm;
  final _inside = <String, bool>{};

  List<PlaceEvent> update(
    String who,
    SharedLocation? spot,
    List<SavedPlace> places,
  ) {
    if (spot == null) return const [];
    final events = <PlaceEvent>[];
    for (final p in places) {
      final key = '$who|${p.id}';
      final km = spot.kmTo(p.lat, p.lng);
      final was = _inside[key];
      final now = was == true ? km <= leaveKm : km <= enterKm;
      _inside[key] = now;
      if (!p.alert || was == null || was == now) continue;
      events.add(
        PlaceEvent(p, now ? PlaceEventKind.arrived : PlaceEventKind.left),
      );
    }
    return events;
  }
}
