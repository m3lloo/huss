import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Dialogs that open by themselves (what is new, a badge, a streak to bring
/// back, the new year) stand in one line, or they would cover each other. Each
/// is here by its screen; one whose screen is gone holds nobody up.
final _line = <_Turn>[];

/// Shows [show] once the ones before it are closed and nothing is on top of
/// the screen of [context]. Null when that screen is gone by then.
Future<T?> inLine<T>(BuildContext context, Future<T?> Function() show) async {
  final me = _Turn(context);
  _line.add(me);
  try {
    while (context.mounted && !(me.isFirst && _onTop(context))) {
      await _nextFrame();
    }
    return context.mounted ? await show() : null;
  } finally {
    _line.remove(me);
  }
}

class _Turn {
  _Turn(this.context);

  final BuildContext context;

  bool get isFirst =>
      identical(_line.firstWhere((t) => t.context.mounted), this);
}

/// Whether no page or dialog covers [context], in any navigator around it.
bool _onTop(BuildContext context) {
  var at = context;
  while (true) {
    if (!(ModalRoute.of(at)?.isCurrent ?? true)) return false;
    final around = at.findAncestorStateOfType<NavigatorState>();
    if (around == null) return true;
    at = around.context;
  }
}

/// Nothing closes without a frame, so there is no need to ask for one.
Future<void> _nextFrame() {
  final c = Completer<void>();
  WidgetsBinding.instance.addPostFrameCallback((_) => c.complete());
  return c.future;
}
