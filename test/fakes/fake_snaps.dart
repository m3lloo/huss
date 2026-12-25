import 'dart:typed_data';

import 'package:huss/features/together/world/snaps.dart';

/// Pictures that are only remembered.
class FakeSnaps implements SnapStore {
  final kept = <int, Uint8List>{};

  @override
  Future<List<int>> all(String uid) async =>
      kept.keys.toList()..sort((a, b) => b.compareTo(a));

  @override
  Future<Uint8List?> read(String uid, int at) async => kept[at];

  @override
  Future<void> add(String uid, Snap snap) async => kept[snap.at] = snap.png;

  @override
  Future<void> remove(String uid, int at) async => kept.remove(at);
}
