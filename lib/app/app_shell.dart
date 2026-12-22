import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/background_music.dart';
import '../core/location/location_service.dart';
import '../core/motion/motion.dart';
import '../core/settings/app_settings.dart';
import '../core/update/update_checker.dart';
import '../core/update/update_dialogs.dart';
import '../core/update/update_installer.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/block.dart';
import '../core/widgets/offline_banner.dart';
import '../core/widgets/ui.dart';
import '../domain/models/connection.dart';
import '../features/huss/huss_receiver.dart';
import 'session.dart';

/// The four-tab frame around Home, Connections, Activity and Settings.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  Timer? _beat;
  late final AppSettings _settings;
  bool? _lastVisible;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings = ref.read(appSettingsProvider);
    _settings.addListener(_settingsChanged);
    _startBeating();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerUpdate());
    // Idempotent: makes sure the theme plays whichever screen came first.
    unawaited(BackgroundMusic.instance.start());
  }

  // --- updates: tell people when a newer release is out --------------------

  Future<void> _offerUpdate() async {
    if (!ref.read(updateCheckerProvider).enabled) return;
    if (!(ref.read(onlineProvider).value ?? true)) return;
    UpdateStatus status;
    try {
      status = await ref.read(updateStatusProvider.future);
    } catch (_) {
      return; // Not an error worth showing: the Settings row can retry.
    }
    final info = status.available;
    if (!mounted || info == null || _settings.dismissedUpdate == info.version) {
      return;
    }
    final go = await showUpdatePrompt(context, info);
    if (go == true) {
      if (mounted) await runUpdate(context, info);
    } else {
      _settings.dismissUpdate(info.version);
    }
  }

  // --- presence: friends see me online while the app is open ----------------

  bool get _visible => _settings.showOnline;

  void _settingsChanged() {
    if (_lastVisible != _visible) _report();
  }

  void _report([bool online = true]) {
    _lastVisible = _visible;
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null) return;
    // No connection: do not pile up queued writes. Friends see me as offline
    // once my last report goes stale, and the first beat after reconnecting
    // brings me back.
    if (!(ref.read(onlineProvider).value ?? true)) return;
    unawaited(
      ref
          .read(presenceRepositoryProvider)
          .report(uid: uid, online: online, visible: _visible)
          .catchError((Object e) => debugPrint('HUSS presence: $e')),
    );
  }

  int? _countSent;

  void _syncCount(List<Connection>? all) {
    if (all == null) return;
    final session = ref.read(sessionProvider);
    final profile = session.profile;
    if (profile == null) return;
    final n = all.where((c) => c.isConnected).length;
    if (n == profile.connectionCount || n == _countSent) return;
    if (!(ref.read(onlineProvider).value ?? true)) return;
    _countSent = n;
    unawaited(
      ref
          .read(profileRepositoryProvider)
          .updateConnectionCount(uid: profile.uid, count: n)
          .catchError((Object e) {
            _countSent = null;
            debugPrint('HUSS connection count: $e');
          }),
    );
  }

  /// While sharing is on, publish where I am. Only runs while the app is open.
  Future<void> _shareLocation() async {
    if (!_settings.shareLocation) return;
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null || !(ref.read(onlineProvider).value ?? true)) return;
    final here = await LocationService.current(
      precise: _settings.preciseLocation,
    );
    if (here == null || !mounted) return;
    try {
      await ref.read(locationRepositoryProvider).share(uid: uid, where: here);
    } catch (e) {
      debugPrint('HUSS location: $e');
    }
  }

  void _startBeating() {
    _beat?.cancel();
    _report();
    unawaited(_shareLocation());
    // Hidden people send nothing more after the first "hidden" report.
    _beat = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_visible) _report();
      unawaited(_shareLocation());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startBeating();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _beat?.cancel();
      _report(false);
    }
  }

  @override
  void dispose() {
    _beat?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_settingsChanged);
    super.dispose();
  }

  static const _tabs = [
    (label: 'Home', icon: Icons.home_rounded, selected: Icons.home_rounded),
    (
      label: 'People',
      icon: Icons.people_outline_rounded,
      selected: Icons.people_alt_rounded,
    ),
    (label: 'Activity', icon: Icons.bolt_rounded, selected: Icons.bolt_rounded),
    (label: 'Settings', icon: Icons.tune_rounded, selected: Icons.tune_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen(onlineProvider, (prev, next) {
      if (next.value == true && prev?.value == false) _report();
    });
    // Keep my public "connections" number in step with the real list.
    ref.listen(connectionsProvider, (_, next) => _syncCount(next.value));
    final requests =
        ref
            .watch(connectionsProvider)
            .value
            ?.where((c) => c.isIncomingRequest)
            .length ??
        0;
    final rail = usesRail(context);
    final nav = _Tabs(
      index: widget.shell.currentIndex,
      badges: {1: requests},
      rail: rail,
      onSelect: (i) {
        HapticFeedback.selectionClick();
        widget.shell.goBranch(
          i,
          initialLocation: i == widget.shell.currentIndex,
        );
      },
      tabs: _tabs,
    );
    // The page keeps its place in the tree when the phone turns, so nothing
    // typed or scrolled is lost.
    return Scaffold(
      extendBody: true,
      body: Row(
        children: [
          if (rail) nav,
          Expanded(
            key: const ValueKey('page'),
            child: HussReceiver(child: OfflineBanner(child: widget.shell)),
          ),
        ],
      ),
      bottomNavigationBar: rail ? null : nav,
    );
  }
}

/// The four tabs: a solid bar along the bottom, or down the left side on wide
/// screens. A marker glides to the open tab and every tab keeps its name.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.index,
    required this.onSelect,
    required this.tabs,
    required this.badges,
    required this.rail,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<({String label, IconData icon, IconData selected})> tabs;
  final Map<int, int> badges;
  final bool rail;

  @override
  Widget build(BuildContext context) {
    final dur = reducedMotion(context) ? Duration.zero : Motion.base;
    final inset = MediaQuery.viewPaddingOf(context);
    final along = index / (tabs.length - 1) * 2 - 1;
    final marker = Positioned.fill(
      child: AnimatedAlign(
        duration: dur,
        curve: Curves.easeOutBack,
        alignment: rail ? Alignment(0, along) : Alignment(along, 0),
        child: FractionallySizedBox(
          widthFactor: rail ? 1 : 1 / tabs.length,
          heightFactor: rail ? 1 / tabs.length : 1,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: AppColors.accent,
              shape: BlockBorder(
                edge: edgeOf(AppColors.accent),
                radius: 20,
                depth: 3,
              ),
            ),
          ),
        ),
      ),
    );
    final items = [
      for (var i = 0; i < tabs.length; i++) Expanded(child: _tab(i, dur)),
    ];
    final bar = Container(
      height: rail ? 288 : 68,
      width: rail ? 72 : null,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
      decoration: ShapeDecoration(
        color: AppColors.surfaceHigh,
        shape: BlockBorder(
          edge: edgeOf(AppColors.surfaceHigh),
          radius: 26,
          side: AppPalette.current.dark
              ? BorderSide.none
              : BorderSide(color: AppColors.border),
        ),
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppPalette.current.dark ? 0.4 : 0.1,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          marker,
          if (rail)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
        ],
      ),
    );
    if (rail) {
      return Padding(
        padding: EdgeInsets.fromLTRB(12 + inset.left, inset.top + 8, 0, 8),
        child: Center(widthFactor: 1, child: bar),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + inset.bottom),
      child: bar,
    );
  }

  Widget _tab(int i, Duration dur) {
    final on = i == index;
    final badge = badges[i] ?? 0;
    return Semantics(
      button: true,
      selected: on,
      label: tabs[i].label,
      value: badge > 0 ? '$badge new' : null,
      excludeSemantics: true,
      onTap: () => onSelect(i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(i),
        child: TweenAnimationBuilder<Color?>(
          duration: dur,
          tween: ColorTween(end: on ? AppColors.onAccent : AppColors.textMuted),
          builder: (context, color, _) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                backgroundColor: AppColors.error,
                smallSize: 10,
                child: Icon(
                  on ? tabs[i].selected : tabs[i].icon,
                  size: 23,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tabs[i].label,
                      maxLines: 1,
                      style: TextStyle(
                        color: color,
                        fontSize: 11.5,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
