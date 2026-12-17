import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/responsive/responsive.dart';
import '../../core/audio/background_music.dart';
import '../../core/widget/home_widget_service.dart';
import '../huss/double_huss.dart';
import '../../domain/milestones.dart';
import 'milestone_ui.dart';
import 'huss_note_dialog.dart';
import 'streak_restore_dialog.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/settings/app_settings.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/ui.dart';
import '../../domain/huss_logic.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/huss_repository.dart';

/// Home: pick one connection, press the big button. The recipient is always an
/// explicit choice, and success is only shown after the backend confirms.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialTo});

  /// Pre-selects this person (used by HUSS BACK and the profile screen).
  final String? initialTo;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _selectedUid;
  int _burst = 0;

  @override
  void initState() {
    super.initState();
    _selectedUid = widget.initialTo;
  }

  @override
  void didUpdateWidget(HomeScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialTo != null && widget.initialTo != old.initialTo) {
      _selectedUid = widget.initialTo;
    }
  }

  bool _sending = false;
  String _note = '';
  String? _message;
  bool _messageIsError = false;
  final _cooldownEnds = <String, DateTime>{};
  Timer? _ticker;
  final _offeredRestore = <String>{};
  final _random = math.Random.secure();

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int _secondsLeft(String uid) {
    final end = _cooldownEnds[uid];
    if (end == null) return 0;
    final ms = end.difference(DateTime.now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (t) {
      if (!mounted) return;
      final anyLeft = _cooldownEnds.keys.any((u) => _secondsLeft(u) > 0);
      setState(() {});
      if (!anyLeft) t.cancel();
    });
  }

  String _newKey() =>
      '${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1 << 30)}';

  Future<void> _editNote() async {
    final text = await showHussNoteDialog(context, _note);
    if (text != null && mounted) setState(() => _note = text);
  }

  Future<void> _send(UserProfile to) async {
    final me = ref.read(sessionProvider).user?.uid;
    if (me == null || _sending || _secondsLeft(to.uid) > 0) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      await ref
          .read(hussRepositoryProvider)
          .send(myUid: me, toUid: to.uid, key: _newKey(), note: _note);
      if (!mounted) return;
      _note = '';
      _cooldownEnds[to.uid] = DateTime.now().add(hussCooldown);
      _burst++;
      final isDouble = ref
          .read(doubleHussProvider)
          .noteSent(to.uid, DateTime.now());
      final mine = ref.read(sessionProvider).profile?.avatar;
      if (isDouble && mine != null) {
        showDoubleHuss(
          context,
          mine: mine,
          theirs: to.avatar,
          theirName: to.displayName,
        );
      }
      _startTicker();
      setState(() {
        _message = 'HUSS SENT! You just made some noise.';
        _messageIsError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _message = e is AppFailure
            ? e.message
            : 'Something went wrong. Please try again.';
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Offers the restore dialog once per missed day and person.
  void _offerRestore(Connection c, StreakBreak brk, int restoresLeft) {
    final key = '${c.id}:${brk.day}';
    if (!_offeredRestore.add(key)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final restored = await showStreakRestore(
        context,
        name: c.other.displayName,
        lost: brk.lost,
        restoresLeft: restoresLeft,
        online: isOnline(ref),
        onRestore: () =>
            ref.read(streakRepositoryProvider).restore(c.id, brk.day),
      );
      if (!mounted) return;
      if (restored) {
        setState(() {
          _message = 'Streak restored. Keep it going today!';
          _messageIsError = false;
        });
      }
    });
  }

  /// Celebrates the biggest new badge once, then remembers all earned ones.
  void _celebrate(Connection c, List<Milestone> reached) {
    final settings = ref.read(appSettingsProvider);
    final done = {
      for (final k in settings.celebrated)
        if (k.startsWith('${c.id}:')) k.substring(c.id.length + 1),
    };
    final m = milestoneToCelebrate(reached, done);
    if (m == null) return;
    settings.markCelebrated([for (final r in reached) '${c.id}:${r.id}']);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showMilestoneCelebration(
        context,
        name: c.other.displayName,
        milestone: m,
      );
    });
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Still up';
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final settings = ref.watch(appSettingsProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([session, settings]),
      builder: (context, _) {
        final profile = session.profile;
        final all =
            ref
                .watch(connectionsProvider)
                .value
                ?.where((c) => c.isConnected)
                .toList() ??
            const <Connection>[];
        // Pinned people first, then the rest in their usual order.
        final connected = [
          ...all.where((c) => settings.isFavorite(c.other.uid)),
          ...all.where((c) => !settings.isFavorite(c.other.uid)),
        ];
        final loading = ref.watch(connectionsProvider).isLoading;
        Connection? selected;
        for (final c in connected) {
          if (c.other.uid == _selectedUid) selected = c;
        }
        selected ??= connected.isEmpty ? null : connected.first;
        // Keep the home-screen widget pointed at the person shown here.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (BackgroundMusic.instance.disabledForTests) return;
          HussWidget.setTarget(
            uid: selected?.other.uid,
            name: selected?.other.displayName,
          );
        });
        var streak = const StreakStats();
        var restoresLeft = maxStreakRestores;
        if (selected != null) {
          final restoresAsync = ref.watch(streakRestoresProvider(selected.id));
          final restored = restoresAsync.value ?? const <int>{};
          restoresLeft = math.max(0, maxStreakRestores - restored.length);
          final events =
              (ref.watch(recentEventsProvider).value ?? const <HussEvent>[])
                  .where((e) => e.other.uid == selected!.other.uid)
                  .toList();
          final now = DateTime.now();
          streak = computeStreak(events, now, restored: restored);
          final brk = restoresAsync.hasValue
              ? restorableBreak(events, now, restored: restored)
              : null;
          if (brk != null) _offerRestore(selected, brk, restoresLeft);
          if (brk == null && events.isNotEmpty) {
            _celebrate(
              selected,
              reachedMilestones(streak: streak, hussCount: events.length),
            );
          }
        }

        return Column(
          children: [
            TabHeader(
              eyebrow: _greeting(),
              title: profile?.displayName ?? 'HUSS',
              actions: [
                if (profile != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Semantics(
                      button: true,
                      label: 'Your profile and settings',
                      child: GestureDetector(
                        onTap: () => context.go(Routes.settings),
                        child: AvatarBadge(
                          config: profile.avatar,
                          size: 52,
                          ring: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: loading && connected.isEmpty
                  ? const LoadingState()
                  : connected.isEmpty
                  ? _EmptyHome(avatar: profile?.avatar ?? AvatarConfig.defaults)
                  : _Sender(
                      connected: connected,
                      selected: selected,
                      favorites: settings,
                      onSelect: (c) => setState(() {
                        _selectedUid = c.other.uid;
                        _message = null;
                      }),
                      sending: _sending,
                      offline: !isOnline(ref),
                      secondsLeft: selected == null
                          ? 0
                          : _secondsLeft(selected.other.uid),
                      message: _message,
                      messageIsError: _messageIsError,
                      onSend: selected == null
                          ? null
                          : () => _send(selected!.other),
                      note: _note,
                      onNote: _editNote,
                      burst: _burst,
                      streak: streak,
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.avatar});

  final AvatarConfig avatar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(32, 0, 32, navClearance(context)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: box.maxHeight - navClearance(context),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IdleBlockyCharacter(
                height: math.min(260, box.maxHeight * 0.45),
                config: avatar,
              ),
              const SizedBox(height: 8),
              Text(
                'Nobody to HUSS yet',
                textAlign: TextAlign.center,
                style: displayStyle(28),
              ),
              const SizedBox(height: 8),
              Text(
                'Add a friend with their HUSS code or a QR scan, then make some noise together.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go(Routes.connections),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Add someone'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The people row, the selected person on stage, the big button, and a line of
/// streak stats. Short screens scroll instead of overflowing.
class _Sender extends StatelessWidget {
  const _Sender({
    required this.connected,
    required this.selected,
    required this.favorites,
    required this.onSelect,
    required this.sending,
    required this.offline,
    required this.secondsLeft,
    required this.message,
    required this.messageIsError,
    required this.onSend,
    required this.streak,
    this.burst = 0,
    this.note = '',
    this.onNote,
  });

  final List<Connection> connected;
  final Connection? selected;
  final AppSettings favorites;
  final ValueChanged<Connection> onSelect;
  final bool sending;
  final bool offline;
  final int secondsLeft;
  final String? message;
  final bool messageIsError;
  final VoidCallback? onSend;
  final StreakStats streak;

  /// Raised on every confirmed HUSS, to play the soundwave burst.
  final int burst;

  /// The note that goes with the next HUSS, and how to change it.
  final String note;
  final VoidCallback? onNote;

  @override
  Widget build(BuildContext context) {
    final enabled =
        selected != null && !sending && secondsLeft == 0 && !offline;
    final label = offline
        ? 'OFFLINE'
        : selected == null
        ? 'PICK'
        : sending
        ? '...'
        : secondsLeft > 0
        ? '${secondsLeft}s'
        : 'HUSS';
    return LayoutBuilder(
      builder: (context, box) {
        final clear = navClearance(context);
        final avail = box.maxHeight - clear;
        final compact = avail < 520;
        final button = compact
            ? 132.0
            : math.min(168.0, math.max(132.0, avail * 0.24));
        final people = SizedBox(
          height: 100 + (MediaQuery.textScalerOf(context).scale(1) - 1) * 26,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            itemCount: connected.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              if (i == connected.length) {
                return _AddPerson(onTap: () => context.go(Routes.connections));
              }
              final c = connected[i];
              return _PersonChip(
                connection: c,
                selected: c.other.uid == selected?.other.uid,
                pinned: favorites.isFavorite(c.other.uid),
                onTap: () => onSelect(c),
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  favorites.toggleFavorite(c.other.uid);
                },
              );
            },
          ),
        );

        final stage = _Stage(selected: selected, compact: compact);
        final hussButton = Center(
          child: _HussButton(
            size: button,
            label: label,
            enabled: enabled,
            sending: sending,
            burst: burst,
            semanticLabel: selected == null
                ? 'HUSS button, pick someone first'
                : 'Send a HUSS to ${selected!.other.displayName}',
            onTap: onSend,
          ),
        );
        final buttonW = onNote == null || selected == null
            ? hussButton
            : Row(
                children: [
                  const Expanded(child: SizedBox.shrink()),
                  hussButton,
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: IconButton(
                            tooltip: note.isEmpty
                                ? 'Add a note'
                                : 'Edit note: $note',
                            onPressed: sending ? null : onNote,
                            icon: Badge(
                              isLabelVisible: note.isNotEmpty,
                              smallSize: 8,
                              child: Icon(
                                note.isEmpty
                                    ? Icons.edit_note_rounded
                                    : Icons.sticky_note_2_rounded,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
        final status = _Status(
          message: message,
          isError: messageIsError,
          offline: offline,
          secondsLeft: secondsLeft,
          selected: selected,
          streak: streak,
        );

        if (compact) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(bottom: clear),
            child: Column(
              children: [
                people,
                SizedBox(height: context.fluid(300), child: stage),
                const SizedBox(height: 20),
                buttonW,
                status,
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(bottom: clear),
          child: Column(
            children: [
              people,
              Expanded(child: stage),
              const SizedBox(height: 16),
              buttonW,
              status,
            ],
          ),
        );
      },
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({
    required this.connection,
    required this.selected,
    required this.pinned,
    required this.onTap,
    required this.onLongPress,
  });

  final Connection connection;
  final bool selected;
  final bool pinned;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = connection.other;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${p.displayName}${pinned ? ', pinned' : ''}. Hold to ${pinned ? 'unpin' : 'pin'}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          width: 76,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.0 : 0.88,
                      duration: Motion.base,
                      curve: Curves.easeOutBack,
                      child: AvatarBadge(
                        config: p.avatar,
                        size: 60,
                        ring: selected,
                      ),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: PresenceDot(uid: p.uid, size: 15),
                    ),
                    if (pinned)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.background,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.push_pin_rounded,
                            size: 10,
                            color: AppColors.onAccent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  p.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? AppColors.text : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddPerson extends StatelessWidget {
  const _AddPerson({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add someone',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 76,
          child: ExcludeSemantics(
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border, width: 1.5),
                  ),
                  child: Icon(Icons.add_rounded, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The selected person, standing in a pool of accent light.
class _Stage extends StatelessWidget {
  const _Stage({required this.selected, required this.compact});

  final Connection? selected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final p = selected?.other;
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.15),
                      radius: 0.5,
                      colors: [
                        AppColors.accent.withValues(
                          alpha: AppPalette.current.dark ? 0.22 : 0.18,
                        ),
                        AppColors.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (p == null)
              Text(
                'Choose who to HUSS.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 16),
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Motion.base,
                      switchInCurve: Motion.curve,
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(
                          scale: Tween(begin: 0.9, end: 1.0).animate(a),
                          child: child,
                        ),
                      ),
                      child: Center(
                        key: ValueKey(p.uid),
                        child: LayoutBuilder(
                          builder: (context, area) => IdleBlockyCharacter(
                            height: area.maxHeight.clamp(120.0, 440.0),
                            config: p.avatar,
                            interactive: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      p.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(compact ? 22 : 26),
                    ),
                  ),
                  PresenceText(uid: p.uid, showDot: true),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 2, 24, 4),
                    child: Text(
                      p.status.isEmpty
                          ? '@${p.username}'
                          : '@${p.username}  -  ${p.status}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({
    required this.message,
    required this.isError,
    required this.offline,
    required this.secondsLeft,
    required this.selected,
    required this.streak,
  });

  final String? message;
  final bool isError;
  final bool offline;
  final int secondsLeft;
  final Connection? selected;
  final StreakStats streak;

  @override
  Widget build(BuildContext context) {
    final hint = selected == null || streak.total == 0
        ? null
        : streak.current == 0
        ? 'The streak ended after a missed day. HUSS each other to start a new one.'
        : !streak.doneToday
        ? 'Both of you HUSS today to keep it going.'
        : null;
    final text = offline
        ? 'You are offline. Reconnect to send a HUSS.'
        : message ??
              (secondsLeft > 0
                  ? 'Easy there. Your next HUSS is ready in ${secondsLeft}s.'
                  : hint ?? 'Tap to make some noise.');
    final color = offline
        ? AppColors.warning
        : message == null
        ? AppColors.textMuted
        : isError
        ? AppColors.error
        : AppColors.accent;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: Motion.quick,
            child: Row(
              key: ValueKey(text),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (offline) ...[
                  Icon(Icons.wifi_off_rounded, size: 18, color: color),
                  const SizedBox(width: 6),
                ] else if (message != null) ...[
                  Icon(
                    isError
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_rounded,
                    size: 18,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (selected != null && streak.total > 0) ...[
            const SizedBox(height: 8),
            _StreakPanel(name: selected!.other.displayName, streak: streak),
          ],
        ],
      ),
    );
  }
}

/// The streak numbers on one slim line, so the character keeps the space.
class _StreakPanel extends StatelessWidget {
  const _StreakPanel({required this.name, required this.streak});

  final String name;
  final StreakStats streak;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Streak with $name: ${streak.current} days, best ${streak.longest}, ${streak.total} days in total',
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Stat(
            Icons.local_fire_department_rounded,
            '${streak.current}',
            'day streak',
            hot: streak.current > 0,
          ),
          const SizedBox(width: 22),
          _Stat(Icons.emoji_events_rounded, '${streak.longest}', 'best'),
          const SizedBox(width: 22),
          _Stat(Icons.calendar_month_rounded, '${streak.total}', 'days'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label, {this.hot = false});

  final IconData icon;
  final String value;
  final String label;
  final bool hot;

  @override
  Widget build(BuildContext context) {
    final color = hot ? AppColors.accent : AppColors.text;
    return Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Icon(
              icon,
              size: 18,
              color: hot ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: displayStyle(18, color: color, weight: FontWeight.w800),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// The big round HUSS button: a soft idle pulse while it is ready, a press-down
/// scale, a soundwave burst when a HUSS is confirmed, and a cross-fading label.
class _HussButton extends StatefulWidget {
  const _HussButton({
    required this.size,
    required this.label,
    required this.enabled,
    required this.sending,
    required this.burst,
    required this.semanticLabel,
    required this.onTap,
  });

  final double size;
  final String label;
  final bool enabled;
  final bool sending;
  final int burst;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  State<_HussButton> createState() => _HussButtonState();
}

class _HussButtonState extends State<_HussButton>
    with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _down = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncIdle();
  }

  @override
  void didUpdateWidget(_HussButton old) {
    super.didUpdateWidget(old);
    _syncIdle();
    if (widget.burst != old.burst && !reducedMotion(context)) {
      _burst.forward(from: 0);
    }
  }

  void _syncIdle() {
    final run = widget.enabled && !reducedMotion(context);
    if (run && !_idle.isAnimating) {
      _idle.repeat();
    } else if (!run && _idle.isAnimating) {
      _idle.stop();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final enabled = widget.enabled;
    final fg = enabled ? AppColors.onAccent : AppColors.textMuted;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: SizedBox(
        width: size * 1.5,
        height: size * 1.12,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _RingsPainter(
                      idle: _idle,
                      burst: _burst,
                      active: enabled,
                      radius: size / 2,
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: enabled ? widget.onTap : null,
              onTapDown: enabled ? (_) => setState(() => _down = true) : null,
              onTapUp: (_) => setState(() => _down = false),
              onTapCancel: () => setState(() => _down = false),
              child: AnimatedScale(
                scale: widget.sending || _down ? 0.93 : 1,
                duration: Motion.quick,
                curve: Motion.curve,
                child: AnimatedContainer(
                  duration: Motion.base,
                  curve: Motion.curve,
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: enabled
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(AppColors.accent, Colors.white, 0.28)!,
                              AppColors.accent,
                            ],
                          )
                        : null,
                    color: enabled ? null : AppColors.surface,
                    boxShadow: enabled
                        ? [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.4),
                              blurRadius: 36,
                              spreadRadius: 2,
                              offset: const Offset(0, 10),
                            ),
                          ]
                        : null,
                  ),
                  child: AnimatedSwitcher(
                    duration: Motion.quick,
                    child: widget.sending
                        ? SizedBox(
                            key: const ValueKey('sending'),
                            width: 34,
                            height: 34,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              color: AppColors.textMuted,
                            ),
                          )
                        : FittedBox(
                            key: ValueKey(widget.label),
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  size: size * 0.25,
                                  color: fg,
                                ),
                                Text(
                                  widget.label,
                                  style: displayStyle(
                                    widget.label.length > 4
                                        ? size * 0.2
                                        : size * 0.26,
                                    color: fg,
                                    weight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A slow breathing ring while the button is ready, and two soundwave rings
/// that fly outward when a HUSS goes through.
class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.idle,
    required this.burst,
    required this.active,
    required this.radius,
  }) : super(repaint: Listenable.merge([idle, burst]));

  final Animation<double> idle;
  final Animation<double> burst;
  final bool active;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = radius;
    if (active && idle.isAnimating) {
      final t = idle.value;
      canvas.drawCircle(
        c,
        r * (1 + 0.3 * Curves.easeOut.transform(t)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.accent.withValues(alpha: 0.35 * (1 - t)),
      );
    }
    if (burst.isAnimating) {
      for (final delay in [0.0, 0.2]) {
        final p = ((burst.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        if (p <= 0) continue;
        canvas.drawCircle(
          c,
          r * (1 + 0.9 * Curves.easeOut.transform(p)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5 * (1 - p) + 1
            ..color = AppColors.accent.withValues(alpha: 0.8 * (1 - p)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.active != active || old.radius != radius;
}
