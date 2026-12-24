import 'dart:async';

import 'package:flutter/services.dart';

const _channel = MethodChannel('huss/screen');

/// Keeps the screen on while something is watched without touching it.
abstract final class KeepAwake {
  static final _holders = <Object>{};

  /// Whether [who] needs the screen. It stays on until nobody does.
  static void set(Object who, bool on) {
    final was = _holders.isNotEmpty;
    on ? _holders.add(who) : _holders.remove(who);
    if (_holders.isNotEmpty != was) _tell(!was);
  }

  static void _tell(bool on) => unawaited(
    _channel
        .invokeMethod<void>('keepOn', on)
        // Only Android has it; elsewhere the screen just follows its own rules.
        .catchError((Object _) {}, test: (e) => e is Exception),
  );
}
