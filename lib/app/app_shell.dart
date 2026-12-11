import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/audio/background_music.dart';
import '../core/motion/motion.dart';
import '../core/settings/app_settings.dart';
import '../core/update/update_checker.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/offline_banner.dart';
import '../features/huss/huss_receiver.dart';
import 'session.dart';

/// The four-tab frame around Home, Connections, Activity and Settings, with a
/// floating pill navigation bar.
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
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('HUSS ${info.version} is out'),
        content: SingleChildScrollView(
          child: Text(
            info.notes.isEmpty
                ? 'A new version is ready to install.'
                : info.notes,
            maxLines: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Later'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (go == true) {
      await downloadUpdate(info);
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

  void _startBeating() {
    _beat?.cancel();
    _report();
    // Hidden people send nothing more after the first "hidden" report.
    _beat = Timer.periodic(const Duration(seconds: 45), (_) {
      if (_visible) _report();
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
    (
      label: 'Home',
      icon: Icons.graphic_eq_rounded,
      selected: Icons.graphic_eq_rounded,
    ),
    (
      label: 'People',
      icon: Icons.people_outline_rounded,
      selected: Icons.people_alt_rounded,
    ),
    (
      label: 'Activity',
      icon: Icons.timeline_rounded,
      selected: Icons.timeline_rounded,
    ),
    (label: 'Settings', icon: Icons.tune_rounded, selected: Icons.tune_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen(onlineProvider, (prev, next) {
      if (next.value == true && prev?.value == false) _report();
    });
    final requests =
        ref
            .watch(connectionsProvider)
            .value
            ?.where((c) => c.isIncomingRequest)
            .length ??
        0;
    return Scaffold(
      extendBody: true,
      body: HussReceiver(child: OfflineBanner(child: widget.shell)),
      bottomNavigationBar: _FloatingNav(
        index: widget.shell.currentIndex,
        badges: {1: requests},
        onSelect: (i) {
          HapticFeedback.selectionClick();
          widget.shell.goBranch(
            i,
            initialLocation: i == widget.shell.currentIndex,
          );
        },
        tabs: _tabs,
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  const _FloatingNav({
    required this.index,
    required this.onSelect,
    required this.tabs,
    required this.badges,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<({String label, IconData icon, IconData selected})> tabs;
  final Map<int, int> badges;

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    final dur = reduce ? Duration.zero : Motion.base;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Container(
        height: 68,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: AppPalette.current.dark ? 0.55 : 0.12,
              ),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            const small = 52.0;
            final big = box.maxWidth - small * (tabs.length - 1);
            return Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Semantics(
                    button: true,
                    selected: i == index,
                    label: tabs[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: AnimatedContainer(
                        duration: dur,
                        curve: Motion.curve,
                        width: i == index ? big : small,
                        height: 52,
                        decoration: BoxDecoration(
                          color: i == index
                              ? AppColors.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: ExcludeSemantics(
                          child: Stack(
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    i == index
                                        ? tabs[i].selected
                                        : tabs[i].icon,
                                    size: 24,
                                    color: i == index
                                        ? AppColors.onAccent
                                        : AppColors.textMuted,
                                  ),
                                  if (i == index && big > 110)
                                    Flexible(
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 8),
                                        child: Text(
                                          tabs[i].label,
                                          maxLines: 1,
                                          overflow: TextOverflow.clip,
                                          style: TextStyle(
                                            color: AppColors.onAccent,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if ((badges[i] ?? 0) > 0 && i != index)
                                Positioned(
                                  right: 8,
                                  top: 6,
                                  child: Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.surfaceHigh,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
