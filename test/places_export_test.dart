import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:huss/core/location/place_watcher.dart';
import 'package:huss/core/location/saved_places.dart';
import 'package:huss/domain/models/auth_user.dart';
import 'package:huss/domain/models/connection.dart';
import 'package:huss/domain/models/huss_event.dart';
import 'package:huss/domain/models/shared_location.dart';
import 'package:huss/domain/models/user_profile.dart';
import 'package:huss/features/settings/data_export.dart';

SharedLocation at(double lat, double lng) =>
    SharedLocation(lat: lat, lng: lng, updatedAt: DateTime(2026));

void main() {
  const home = SavedPlace(id: '1', name: 'Home', lat: 10, lng: 20, alert: true);

  group('PlaceWatcher', () {
    test('says nothing on the first reading, then arrival and leaving', () {
      final w = PlaceWatcher();
      expect(w.update('bob', at(10.05, 20), [home]), isEmpty);
      final arrived = w.update('bob', at(10.001, 20), [home]);
      expect(arrived.single.kind, PlaceEventKind.arrived);
      expect(w.update('bob', at(10.001, 20.001), [home]), isEmpty);
      final left = w.update('bob', at(10.05, 20), [home]);
      expect(left.single.kind, PlaceEventKind.left);
    });

    test('a wobble at the edge does not flap', () {
      final w = PlaceWatcher();
      w.update('bob', at(10.0025, 20), [home]); // 278 m: inside
      // 0.0035 deg is about 390 m: past enter, inside the leave distance.
      expect(w.update('bob', at(10.0035, 20), [home]), isEmpty);
    });

    test('places with alerts off never fire, and people are tracked apart', () {
      final w = PlaceWatcher();
      final quiet = home.copyWith(alert: false);
      w.update('bob', at(10.05, 20), [quiet]);
      expect(w.update('bob', at(10, 20), [quiet]), isEmpty);
      w.update('cy', at(10.05, 20), [home]);
      expect(w.update('bob', at(10, 20), [home]), isEmpty);
      expect(w.update('cy', at(10, 20), [home]), hasLength(1));
    });

    test('no location means no events', () {
      expect(PlaceWatcher().update('bob', null, [home]), isEmpty);
    });
  });

  group('saved places storage', () {
    test('round-trips and ignores junk', () {
      final back = decodePlaces(encodePlaces([home]));
      expect(back.single.name, 'Home');
      expect(back.single.alert, isTrue);
      expect(decodePlaces('not json'), isEmpty);
      expect(decodePlaces('[1, {"id": "x"}]'), isEmpty);
      expect(decodePlaces(null), isEmpty);
    });
  });

  group('data export', () {
    test('has my data and nothing about other people beyond their names', () {
      const bob = UserProfile(
        uid: 'u2',
        username: 'bobby',
        displayName: 'Bobby',
        hussCode: '222222',
      );
      const me = UserProfile(
        uid: 'u1',
        username: 'mello',
        displayName: 'Mello',
        hussCode: '482917',
      );
      final json = buildDataExport(
        user: const AuthUser(uid: 'u1', email: 'm@x.co'),
        profile: me,
        connections: const [
          Connection(
            id: 'u1_u2',
            other: bob,
            status: ConnectionStatus.accepted,
            requestedByMe: true,
          ),
        ],
        events: [
          HussEvent(
            id: 'e1',
            other: bob,
            sentByMe: true,
            createdAt: DateTime.utc(2026, 1, 2),
          ),
        ],
        now: DateTime.utc(2026, 2, 3),
      );
      final map = jsonDecode(json) as Map<String, dynamic>;
      expect(map['account']['email'], 'm@x.co');
      expect(map['profile']['username'], 'mello');
      expect(map['connections'].single['status'], 'accepted');
      expect(map['hussEvents'].single['direction'], 'sent');
      expect(map['hussEvents'].single['at'], '2026-01-02T00:00:00.000Z');
      expect(json.contains('u2'), isFalse);
      expect(json.contains('222222'), isFalse);
    });
  });
}
