import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const maxSavedPlaces = 12;

/// A spot the person named (Home, Work...). It stays on this phone only.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.alert = false,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;

  /// Opt-in: say so on the map when someone I am connected to arrives or leaves.
  final bool alert;

  SavedPlace copyWith({bool? alert}) => SavedPlace(
    id: id,
    name: name,
    lat: lat,
    lng: lng,
    alert: alert ?? this.alert,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lng': lng,
    'alert': alert,
  };

  static SavedPlace? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'],
        name = raw['name'],
        lat = raw['lat'],
        lng = raw['lng'];
    if (id is! String || name is! String || lat is! num || lng is! num) {
      return null;
    }
    return SavedPlace(
      id: id,
      name: name,
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      alert: raw['alert'] == true,
    );
  }
}

List<SavedPlace> decodePlaces(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final list = jsonDecode(raw);
    if (list is! List) return const [];
    return [for (final e in list) ?SavedPlace.tryParse(e)];
  } catch (_) {
    return const [];
  }
}

String encodePlaces(List<SavedPlace> places) =>
    jsonEncode([for (final p in places) p.toJson()]);

/// The places saved on this phone.
class SavedPlaces extends Notifier<List<SavedPlace>> {
  static const _key = 'saved_places';

  @override
  List<SavedPlace> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = decodePlaces(prefs.getString(_key));
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, encodePlaces(state));
  }

  /// False when the list is full.
  Future<bool> add(
    String name,
    double lat,
    double lng, {
    bool alert = false,
  }) async {
    if (state.length >= maxSavedPlaces) return false;
    state = [
      ...state,
      SavedPlace(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        lat: lat,
        lng: lng,
        alert: alert,
      ),
    ];
    await _save();
    return true;
  }

  Future<void> setAlert(String id, bool on) async {
    state = [for (final p in state) p.id == id ? p.copyWith(alert: on) : p];
    await _save();
  }

  Future<void> remove(String id) async {
    state = [
      for (final p in state)
        if (p.id != id) p,
    ];
    await _save();
  }
}

final savedPlacesProvider = NotifierProvider<SavedPlaces, List<SavedPlace>>(
  SavedPlaces.new,
);
