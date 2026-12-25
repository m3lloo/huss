import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'photobooth.dart' show savePicture;

/// A picture of the two of us in Our little world, kept on this phone.
@immutable
class Snap {
  const Snap(this.at, this.png);

  /// When it was taken, in milliseconds.
  final int at;
  final Uint8List png;
}

/// Where the pictures are kept. There is no room for them online, so each phone
/// has its own.
abstract class SnapStore {
  /// The times of all pictures taken with [uid], newest first.
  Future<List<int>> all(String uid);
  Future<Uint8List?> read(String uid, int at);
  Future<void> add(String uid, Snap snap);
  Future<void> remove(String uid, int at);
}

class FileSnapStore implements SnapStore {
  const FileSnapStore();

  Future<Directory> _dir(String uid) async {
    final home = await getApplicationDocumentsDirectory();
    final safe = uid.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    return Directory('${home.path}/snaps/$safe').create(recursive: true);
  }

  Future<File> _file(String uid, int at) async =>
      File('${(await _dir(uid)).path}/$at.png');

  @override
  Future<List<int>> all(String uid) async {
    final out = <int>[];
    await for (final f in (await _dir(uid)).list()) {
      final name = f.uri.pathSegments.last;
      if (!name.endsWith('.png')) continue;
      final at = int.tryParse(name.substring(0, name.length - 4));
      if (at != null) out.add(at);
    }
    return out..sort((a, b) => b.compareTo(a));
  }

  @override
  Future<Uint8List?> read(String uid, int at) async {
    final f = await _file(uid, at);
    return await f.exists() ? f.readAsBytes() : null;
  }

  @override
  Future<void> add(String uid, Snap snap) async {
    // Half a picture never shows up: it gets its name when it is whole.
    final f = await _file(uid, snap.at);
    final coming = File('${f.path}.in');
    await coming.writeAsBytes(snap.png, flush: true);
    await coming.rename(f.path);
  }

  @override
  Future<void> remove(String uid, int at) async {
    final f = await _file(uid, at);
    if (await f.exists()) await f.delete();
  }
}

final snapStoreProvider = Provider<SnapStore>((_) => const FileSnapStore());

/// The times of the pictures taken with somebody, newest first.
final snapsProvider = FutureProvider.autoDispose.family<List<int>, String>(
  (ref, uid) => ref.watch(snapStoreProvider).all(uid),
  retry: (_, _) => null,
);

final snapProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String uid, int at})>(
      (ref, s) => ref.watch(snapStoreProvider).read(s.uid, s.at),
      retry: (_, _) => null,
    );

/// What [painter] paints on a screen of [size], as a sharp picture without any
/// buttons on it.
Future<Uint8List> snapOf(CustomPainter painter, Size size) async {
  // 1440 across the short side, whatever the phone.
  final k = (1440 / size.shortestSide).clamp(1.0, 4.0);
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)
    ..clipRect(Offset.zero & size * k)
    ..scale(k);
  painter.paint(canvas, size);
  final picture = rec.endRecording();
  final image = await picture.toImage(
    (size.width * k).round(),
    (size.height * k).round(),
  );
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// Puts a picture in the phone's photos. Says how that went.
Future<({bool ok, String note})> saveSnap(WidgetRef ref, Snap s) =>
    savePicture(ref, () async => s.png, 'huss_world_${s.at}');

/// Shares a picture. Says what went wrong, if anything did.
Future<String?> shareSnap(Snap s) async {
  try {
    final file = 'huss_world_${s.at}.png';
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(s.png, mimeType: 'image/png', name: file)],
        fileNameOverrides: [file],
      ),
    );
    return null;
  } catch (_) {
    return 'Could not share it. Please try again.';
  }
}
