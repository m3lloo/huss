import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How much room the screen has. Decided from the width the app is given, so
/// it follows a phone turning sideways, a folded or unfolded foldable, and
/// split screen, not just the kind of device.
enum ScreenSize {
  /// Narrow phones and foldables folded shut, under 360.
  tiny,

  /// Normal phones in portrait, under 600.
  compact,

  /// Big phones sideways, small tablets, unfolded foldables, under 840.
  medium,

  /// Tablets and desktop windows.
  expanded;

  static ScreenSize of(double width) {
    if (width < 360) return tiny;
    if (width < 600) return compact;
    if (width < 840) return medium;
    return expanded;
  }
}

extension ResponsiveContext on BuildContext {
  Size get screen => MediaQuery.sizeOf(this);

  ScreenSize get screenSize => ScreenSize.of(screen.width);

  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  /// The shorter side of the screen. Sizes that should track "how big is this
  /// phone", whichever way it is held, are best based on this.
  double get shortSide => screen.shortestSide;

  /// [base] scaled for the screen: 1x on a 400 wide phone, smaller on tiny
  /// ones, a little larger on tablets, never beyond [min] and [max] times.
  double fluid(double base, {double min = 0.8, double max = 1.35}) {
    final k = (shortSide / 400).clamp(min, max);
    return base * k;
  }
}

/// How wide the app's content may be. Phones use all of it up to 600; tablets
/// get a wider column so lists are not stretched across the whole screen.
double maxContentWidth(double width) => switch (ScreenSize.of(width)) {
  ScreenSize.tiny || ScreenSize.compact => double.infinity,
  ScreenSize.medium => 640,
  ScreenSize.expanded => 760,
};

/// Screens that want the whole display (the 3D room, the map) instead of a
/// centred column.
bool isFullBleedPath(String path) =>
    path == '/map' || (path.startsWith('/together/') && path.endsWith('/home'));

/// Keeps content to a readable column in the middle of wide screens.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final max = maxContentWidth(w);
    if (max.isInfinite) return child;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: math.min(max, w)),
        child: child,
      ),
    );
  }
}

/// Rebuilds with the path of the top route, also when it was opened with
/// `push` (the router's own location then still shows the screen below).
class TopRouteBuilder extends StatefulWidget {
  const TopRouteBuilder({
    super.key,
    required this.router,
    required this.builder,
  });

  final GoRouter router;
  final Widget Function(BuildContext context, String path) builder;

  @override
  State<TopRouteBuilder> createState() => _TopRouteBuilderState();
}

class _TopRouteBuilderState extends State<TopRouteBuilder> {
  String _path = '';

  String _read() {
    final matches = widget.router.routerDelegate.currentConfiguration;
    return matches.isEmpty ? '' : matches.last.matchedLocation;
  }

  void _changed() {
    final next = _read();
    if (next == _path) return;
    // The router can notify while the framework is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && next != _path) setState(() => _path = next);
    });
  }

  @override
  void initState() {
    super.initState();
    _path = _read();
    widget.router.routerDelegate.addListener(_changed);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _path);
}
