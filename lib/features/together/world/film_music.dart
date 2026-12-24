import 'package:flutter/services.dart';

import 'films.dart';

const _channel = MethodChannel('huss/film');

enum MusicPick { saved, cancelled, wrongLength, failed }

/// Music of one's own for a film: a file from this phone, as long as the film.
/// It is copied into the app's private folder and stays there through updates.
/// Only the person can send it on, and only to their partner.
abstract final class OwnMusic {
  static Future<String?> path(Film film) async {
    try {
      return await _channel.invokeMethod<String>('path', film.id);
    } on Exception {
      return null; // Only Android has it.
    }
  }

  /// Where the music of [film] is kept, whether there is any or not.
  static Future<String?> place(Film film) async {
    try {
      return await _channel.invokeMethod<String>('place', film.id);
    } on Exception {
      return null;
    }
  }

  static Future<MusicPick> pick(Film film) async {
    try {
      final said = await _channel.invokeMethod<String>('pick', {
        'id': film.id,
        'ms': film.length.inMilliseconds,
      });
      return MusicPick.values.asNameMap()[said] ?? MusicPick.failed;
    } on Exception {
      return MusicPick.failed;
    }
  }

  static Future<void> remove(Film film) async {
    try {
      await _channel.invokeMethod<void>('remove', film.id);
    } on Exception {
      // Nothing to take away.
    }
  }
}
