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
import '../huss/missed_huss_dialog.dart';
import '../together/world/whereabouts.dart';
import '../../domain/milestones.dart';
import 'milestone_ui.dart';
import 'new_year_card.dart';
import 'huss_note_dialog.dart';
import 'streak_restore_dialog.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/new_year.dart';
import '../../core/widgets/dialog_line.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../../core/settings/app_settings.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/ui.dart';
import '../../domain/huss_logic.dart';
import '../../domain/models/auth_user.dart';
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

  /// Who is really on the screen: somebody else than [_selectedUid] when that
  /// friend is gone, or nobody was chosen yet.
  String? _shown;
  int _burst = 0;

  @override
  void initState() {
    super.initState();
    _selectedUid = widget.initialTo;
    _life;
    _waitForMidnight();
    unawaited(_startWithWidget());
  }

  /// Whether it is known whose name is on the home-screen widget. Until then
  /// nothing is written on it.
  bool _widgetRead = false;

  /// Nobody was chosen yet since HUSS started: begin with whoever was chosen
  /// the last time, or the widget would change to somebody else by itself.
  Future<void> _startWithWidget() async {
    final uid = await HussWidget.target();
    if (!mounted) return;
    setState(() {
      _widgetRead = true;
      _selectedUid ??= uid;
    });
  }

  /// A timer stands still while the phone sleeps, and the app can stay open for
  /// days: so it is set again every time somebody comes back.
  late final _life = AppLifecycleListener(
    onResume: () {
      HussWidget.opened();
      if (mounted) setState(_waitForMidnight);
    },
  );
  Timer? _midnight;

  /// Up late? Then the new year begins right here. The nights left are counted
  /// at midnight too.
  void _waitForMidnight([Duration? sooner]) {
    _midnight?.cancel();
    if (!NewYear.season()) return;
    final now = NewYear.now;
    final next = DateTime(now.year, now.month, now.day + 1).difference(now);
    _midnight = Timer(sooner ?? next, () {
      if (mounted) setState(_waitForMidnight);
    });
  }

  /// Whether Home is what is seen, and not a page on top of it.
  bool get _onTop {
    final router = GoRouter.maybeOf(context);
    if (router == null) return true;
    final now = router.routerDelegate.currentConfiguration;
    return now.isEmpty || now.last.matchedLocation == Routes.home;
  }

  /// The first time HUSS is opened in the new year.
  void _wish(AvatarConfig mine, AvatarConfig? theirs) {
    if (!NewYear.season() || !NewYear.here()) return;
    final settings = ref.read(appSettingsProvider);
    final key = 'newYear:${NewYear.year()}';
    if (settings.seenScenes.contains(key)) return;
    if (!_onTop) {
      // In our little world or at the cinema: as soon as they are back.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _waitForMidnight(const Duration(seconds: 5));
      });
      return;
    }
    settings.markSeen(key);
    // Waiting for midnight under the fireworks: they say it themselves.
    if (newYearOpen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await missedHussesTold();
      if (!mounted) return;
      await inLine(
        context,
        () => showNewYear(context, mine: mine, theirs: theirs),
      );
    });
  }

  @override
  void didUpdateWidget(HomeScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialTo != null && widget.initialTo != old.initialTo) {
      _selectedUid = widget.initialTo;
    }
  }

  bool _sending = false;

  /// What goes with the next HUSS, for each person: a note for one must not
  /// reach another.
  final _notes = <String, String>{};
  String? _message;
  bool _messageIsError = false;
  final _cooldownEnds = <String, DateTime>{};
  Timer? _ticker;
  final _offeredRestore = <String>{};
  final _random = math.Random.secure();

  @override
  void dispose() {
    _ticker?.cancel();
    _midnight?.cancel();
    _life.dispose();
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

  Future<void> _editNote(String uid) async {
    final text = await showHussNoteDialog(context, _notes[uid] ?? '');
    if (text != null && mounted) setState(() => _notes[uid] = text);
  }

  /// What came of the HUSS to [to]. Somebody else may be on the screen by now,
  /// and must not seem to be who it was for.
  void _tell(UserProfile to, String text, {required bool isError}) {
    setState(() {
      _message = _shown == to.uid ? text : 'To ${to.displayName}: $text';
      _messageIsError = isError;
    });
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
          .send(
            myUid: me,
            toUid: to.uid,
            key: _newKey(),
            note: _notes[to.uid] ?? '',
          );
      if (!mounted) return;
      _notes.remove(to.uid);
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
      _tell(to, 'HUSS SENT! You just made some noise.', isError: false);
    } catch (e) {
      if (!mounted) return;
      _tell(
        to,
        e is AppFailure ? e.message : 'Something went wrong. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Offers the restore dialog once per missed day and person.
  void _offerRestore(Connection c, StreakBreak brk, int restoresLeft) {
    final key = '${c.id}:${brk.day}';
    if (!_offeredRestore.add(key)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await missedHussesTold();
      if (!mounted) return;
      final restored = await inLine(
        context,
        () => showStreakRestore(
          context,
          name: c.other.displayName,
          lost: brk.lost,
          restoresLeft: restoresLeft,
          online: isOnline(ref),
          onRestore: () {
            // While this was open: then there is nothing left to bring back,
            // and it would cost one of the three.
            final now = ref.read(
              pairStatsProvider((pairId: c.id, otherUid: c.other.uid)),
            );
            if (now.ready && now.brk?.day != brk.day) {
              throw const AppFailure(
                'You two have already started a new streak today.',
              );
            }
            return ref.read(streakRepositoryProvider).restore(c.id, brk.day);
          },
        ),
      );
      if (!mounted) return;
      if (restored ?? false) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await missedHussesTold();
      if (!mounted) return;
      await inLine(
        context,
        () => showMilestoneCelebration(
          context,
          name: c.other.displayName,
          milestone: m,
        ),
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
        _shown = selected?.other.uid;
        if (profile != null && !loading) {
          _wish(profile.avatar, selected?.other.avatar);
        }
        // Keep the home-screen widget pointed at the person shown here.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (BackgroundMusic.instance.disabledForTests) return;
          // Signing out has just taken the name off the widget.
          if (!mounted || ref.read(sessionProvider).user == null) return;
          // Not known yet who there is: the widget keeps the name it has.
          if (!_widgetRead || !ref.read(connectionsProvider).hasValue) return;
          HussWidget.setTarget(
            uid: selected?.other.uid,
            name: selected?.other.displayName,
          );
        });
        var streak = const StreakStats();
        if (selected != null) {
          final stats = ref.watch(
            pairStatsProvider((
              pairId: selected.id,
              otherUid: selected.other.uid,
            )),
          );
          streak = stats.streak;
          final brk = stats.brk;
          if (brk != null) {
            _offerRestore(selected, brk, stats.restoresLeft);
          } else if (stats.ready && stats.hussCount > 0) {
            _celebrate(
              selected,
              reachedMilestones(streak: streak, hussCount: stats.hussCount),
            );
          }
        }

        final card = NewYear.season() && profile != null
            ? NewYearCard(mine: profile.avatar, theirs: selected?.other.avatar)
            : null;
        // On a phone on its side it scrolls along with the buttons.
        final low = context.screen.height < 480 && connected.isNotEmpty;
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
            if (card != null && !low) card,
            InTheWorld(people: connected),
            Expanded(
              child: loading && connected.isEmpty
                  ? const LoadingState(hero: true)
                  : connected.isEmpty
                  ? _EmptyHome(avatar: profile?.avatar ?? AvatarConfig.defaults)
                  : _Sender(
                      card: low ? card : null,
                      connected: connected,
                      selected: selected,
                      favorites: settings,
                      onSelect: (c) {
                        setState(() {
                          _selectedUid = c.other.uid;
                          _message = null;
                        });
                        // Keep the address in step, or "HUSS them" for the
                        // person who was in it before would change nothing.
                        GoRouter.maybeOf(context)
                            ?.go('${Routes.home}?to=${c.other.uid}');
                      },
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
                      note: _notes[selected?.other.uid] ?? '',
                      onNote: () {
                        final to = selected?.other.uid;
                        if (to != null) unawaited(_editNote(to));
                      },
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
        padding: EdgeInsets.fromLTRB(20, 0, 20, navClearance(context)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: box.maxHeight - navClearance(context),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: (box.maxHeight * 0.45).clamp(180.0, 340.0),
                width: double.infinity,
                child: Scene(
                  child: Align(
                    alignment: const Alignment(0, 0.8),
                    child: IdleBlockyCharacter(
                      height: (box.maxHeight * 0.36).clamp(150.0, 280.0),
                      config: avatar,
                      interactive: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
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

/// The chosen person in their scene, everyone else in a strip below it, and the
/// HUSS button within reach of a thumb. Short screens scroll, and wide ones put
/// the controls beside the scene.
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
    this.card,
  });

  /// Something to say above the buttons.
  final Widget? card;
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
        final beside = box.maxWidth >= 480 && avail < 520;
        final compact = avail < 520;
        final people = SizedBox(
          height: 90 + (MediaQuery.textScalerOf(context).scale(1) - 1) * 22,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: connected.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 4),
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
        final stage = _Stage(selected: selected, streak: streak);
        final actions = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              if (onNote != null && selected != null) ...[
                _SideKey(
                  tooltip: note.isEmpty ? 'Add a note' : 'Edit note: $note',
                  icon: note.isEmpty
                      ? Icons.edit_note_rounded
                      : Icons.sticky_note_2_rounded,
                  marked: note.isNotEmpty,
                  onPressed: sending ? null : onNote,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _HussButton(
                  height: compact ? 76 : (avail * 0.13).clamp(80.0, 100.0),
                  label: label,
                  enabled: enabled,
                  sending: sending,
                  burst: burst,
                  semanticLabel: selected == null
                      ? 'HUSS button, pick someone first'
                      : 'Send a HUSS to ${selected!.other.displayName}',
                  onTap: onSend,
                ),
              ),
              if (selected != null) ...[
                const SizedBox(width: 10),
                _SideKey(
                  tooltip: 'Our space',
                  icon: Icons.favorite_rounded,
                  onPressed: () =>
                      context.push('${Routes.together}/${selected!.other.uid}'),
                ),
              ],
            ],
          ),
        );
        final status = _Status(
          message: message,
          isError: messageIsError,
          offline: offline,
          secondsLeft: secondsLeft,
          selected: selected,
          streak: streak,
        );
        final controls = [
          ?card,
          const SizedBox(height: 14),
          people,
          const SizedBox(height: 8),
          actions,
          status,
        ];

        if (beside) {
          return Padding(
            padding: EdgeInsets.only(bottom: clear),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: stage,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(children: controls),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final framed = Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: stage,
        );
        if (compact) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(bottom: clear),
            child: Column(
              children: [
                SizedBox(height: context.fluid(320), child: framed),
                ...controls,
              ],
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(bottom: clear),
          child: Column(
            children: [
              Expanded(child: framed),
              ...controls,
            ],
          ),
        );
      },
    );
  }
}

/// A square key beside the HUSS button.
class _SideKey extends StatelessWidget {
  const _SideKey({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.marked = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool marked;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: const EdgeInsets.only(bottom: 4),
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(56, 60)),
      backgroundColor: WidgetStatePropertyAll(AppColors.card),
      foregroundColor: WidgetStatePropertyAll(
        marked ? AppColors.accent : AppColors.text,
      ),
      shape: WidgetStateProperty.resolveWith(
        (s) => BlockBorder(
          edge: edgeOf(AppColors.card),
          depth: s.contains(WidgetState.pressed) ? 1 : 4,
        ),
      ),
    ),
    icon: Badge(
      isLabelVisible: marked,
      smallSize: 8,
      backgroundColor: AppColors.accent,
      child: Icon(icon, size: 26),
    ),
  );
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
          width: 72,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.0 : 0.86,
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
                const SizedBox(height: 5),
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
          width: 72,
          child: ExcludeSemantics(
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: AppColors.surface,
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

/// The chosen person at home in their scene, with who they are above them and
/// the streak you share in the corner.
class _Stage extends StatelessWidget {
  const _Stage({required this.selected, required this.streak});

  final Connection? selected;
  final StreakStats streak;

  @override
  Widget build(BuildContext context) {
    final p = selected?.other;
    return Scene(
      child: p == null
          ? Center(
              child: Text(
                'Choose who to HUSS.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 16),
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 0),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          transitionBuilder: fadeSwitch,
                          duration: Motion.base,
                          layoutBuilder: (now, before) =>
                              Stack(children: [...before, ?now]),
                          child: _Who(key: ValueKey(p.uid), person: p),
                        ),
                      ),
                      if (streak.total > 0) ...[
                        const SizedBox(width: 12),
                        _StreakPanel(name: p.displayName, streak: streak),
                      ],
                    ],
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: Motion.page,
                      // The bounce goes past 1, so only the size may use it:
                      // a fade must stay between 0 and 1.
                      transitionBuilder: (child, a) => FadeTransition(
                        opacity: a.drive(CurveTween(curve: Curves.easeOut)),
                        child: ScaleTransition(
                          scale: a.drive(
                            Tween(
                              begin: 0.8,
                              end: 1.0,
                            ).chain(CurveTween(curve: Curves.easeOutBack)),
                          ),
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                      ),
                      child: LayoutBuilder(
                        key: ValueKey(p.uid),
                        builder: (context, area) => Align(
                          alignment: const Alignment(0, 0.85),
                          child: IdleBlockyCharacter(
                            height: math.min(area.maxHeight, 460),
                            config: p.avatar,
                            interactive: true,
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

class _Who extends StatelessWidget {
  const _Who({super.key, required this.person});

  final UserProfile person;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          person.displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: displayStyle(32),
        ),
        const SizedBox(height: 3),
        PresenceText(uid: person.uid, showDot: true, fontSize: 14),
        Text(
          person.status.isEmpty ? '@${person.username}' : person.status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: AppColors.textMuted, fontSize: 14.5),
        ),
      ],
    ),
  );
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
            transitionBuilder: fadeSwitch,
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
        ],
      ),
    );
  }
}

/// How many days you have kept it going. The full numbers are on their page.
class _StreakPanel extends StatelessWidget {
  const _StreakPanel({required this.name, required this.streak});

  final String name;
  final StreakStats streak;

  @override
  Widget build(BuildContext context) {
    final hot = streak.current > 0;
    final fg = hot ? AppColors.onAccent : AppColors.textMuted;
    return Semantics(
      label:
          'Streak with $name: ${streak.current} days, best ${streak.longest}, ${streak.total} days in total',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 11),
        decoration: ShapeDecoration(
          color: hot ? AppColors.accent : AppColors.card,
          shape: BlockBorder(
            edge: edgeOf(hot ? AppColors.accent : AppColors.card),
            radius: 18,
            depth: 3,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, size: 20, color: fg),
                const SizedBox(width: 3),
                CountingText(
                  value: streak.current,
                  style: displayStyle(24, color: fg),
                ),
              ],
            ),
            Text(
              'day streak',
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The big HUSS key: a soft idle pulse while it is ready, a real press down,
/// a soundwave burst when a HUSS is confirmed, and a cross-fading label.
class _HussButton extends StatefulWidget {
  const _HussButton({
    required this.height,
    required this.label,
    required this.enabled,
    required this.sending,
    required this.burst,
    required this.semanticLabel,
    required this.onTap,
  });

  final double height;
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
    final height = widget.height;
    final enabled = widget.enabled;
    final face = enabled ? AppColors.accent : AppColors.surface;
    final fg = enabled ? AppColors.onAccent : AppColors.textMuted;
    final pressed = widget.sending || _down;
    final dur = reducedMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 90);
    const depth = 8.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: SizedBox(
        height: height,
        child: Stack(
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
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled ? widget.onTap : null,
              onTapDown: enabled ? (_) => setState(() => _down = true) : null,
              onTapUp: (_) => setState(() => _down = false),
              onTapCancel: () => setState(() => _down = false),
              child: Stack(
                children: [
                  // The body of the key stays; the face travels down into it.
                  Positioned.fill(
                    top: depth,
                    child: AnimatedContainer(
                      duration: Motion.base,
                      decoration: BoxDecoration(
                        color: edgeOf(face),
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: dur,
                    curve: Curves.easeOut,
                    left: 0,
                    right: 0,
                    top: pressed || !enabled ? depth - 2 : 0,
                    height: height - depth,
                    child: AnimatedContainer(
                      duration: Motion.base,
                      curve: Motion.curve,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: face,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: AnimatedSwitcher(
                        transitionBuilder: fadeSwitch,
                        duration: Motion.quick,
                        child: widget.sending
                            ? SizedBox(
                                key: const ValueKey('sending'),
                                width: 30,
                                height: 30,
                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  color: AppColors.textMuted,
                                ),
                              )
                            : FittedBox(
                                key: ValueKey(widget.label),
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.graphic_eq_rounded,
                                      size: height * 0.4,
                                      color: fg,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      widget.label,
                                      style: displayStyle(
                                        height * 0.42,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A slow breathing outline while the button is ready, and two soundwaves that
/// fly outward when a HUSS goes through.
class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.idle, required this.burst, required this.active})
    : super(repaint: Listenable.merge([idle, burst]));

  final Animation<double> idle;
  final Animation<double> burst;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    void ring(double grow, double width, double alpha) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(grow),
        Radius.circular(26 + grow),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = AppColors.accent.withValues(alpha: alpha),
    );
    if (active && idle.isAnimating) {
      final t = idle.value;
      ring(9 * Curves.easeOut.transform(t), 2.5, 0.45 * (1 - t));
    }
    if (burst.isAnimating) {
      for (final delay in [0.0, 0.2]) {
        final p = ((burst.value - delay) / (1 - delay)).clamp(0.0, 1.0);
        if (p <= 0) continue;
        ring(70 * Curves.easeOut.transform(p), 6 * (1 - p) + 1, 0.8 * (1 - p));
      }
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.active != active;
}
