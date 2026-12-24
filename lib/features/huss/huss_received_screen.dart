import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/motion/motion.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/reaction.dart';
import '../../domain/models/user_profile.dart';

/// Opened when someone taps a HUSS notification: the sender's character in a
/// startled shake, and one-tap ways to HUSS back.
class HussReceivedScreen extends ConsumerStatefulWidget {
  const HussReceivedScreen({super.key, required this.fromUid});

  final String fromUid;

  @override
  ConsumerState<HussReceivedScreen> createState() => _HussReceivedScreenState();
}

class _HussReceivedScreenState extends ConsumerState<HussReceivedScreen> {
  late Future<UserProfile?> _profile = _load();

  Future<UserProfile?> _load() =>
      ref.read(profileRepositoryProvider).getProfile(widget.fromUid);

  @override
  void didUpdateWidget(HussReceivedScreen old) {
    super.didUpdateWidget(old);
    if (old.fromUid != widget.fromUid) _profile = _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: FutureBuilder<UserProfile?>(
        future: _profile,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const LoadingState(hero: true);
          }
          if (snap.hasError) {
            return ErrorState(
              message:
                  'Someone HUSSed you! Could not load who it was. '
                  'Check your connection.',
              onRetry: () => setState(() {
                _profile = _load();
              }),
            );
          }
          final p = snap.data;
          if (p == null) {
            return const EmptyState(
              title: 'HUSS!',
              message: 'Someone HUSSed you, but their profile is no longer available.',
            );
          }
          return _Received(profile: p);
        },
      ),
    );
  }
}

class _Received extends StatefulWidget {
  const _Received({required this.profile});

  final UserProfile profile;

  @override
  State<_Received> createState() => _ReceivedState();
}

class _ReceivedState extends State<_Received>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect reduced motion: show the character still instead of shaking.
    if (reducedMotion(context)) {
      _shake.value = 1;
    } else if (!_shake.isAnimating && _shake.value == 0) {
      _shake.forward();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final pad = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        fit: StackFit.expand,
        children: [
          // The whole screen shouts: their colour, with waves bursting out.
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ShoutPainter(
                  _shake,
                  AppColors.accent,
                  AppColors.onAccent,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, pad.top + 24, 24, pad.bottom + 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (box.maxHeight - pad.vertical - 48).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (context, child) {
                      final t = _shake.value;
                      final dx = (1 - t) * 16 * (t * 14 % 2 < 1 ? 1 : -1);
                      return Transform.translate(
                        offset: Offset(dx, 0),
                        child: child,
                      );
                    },
                    child: IdleBlockyCharacter(
                      height: (box.maxHeight * 0.45).clamp(140.0, 280.0),
                      config: p.avatar,
                      interactive: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'HUSS HUSS HUSS',
                      style: displayStyle(42, color: AppColors.onAccent),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${p.displayName} HUSSed you',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.onAccent,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _LatestNote(from: p.uid),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(240, 60),
                      backgroundColor: AppColors.surfaceHigh,
                      foregroundColor: AppColors.text,
                      shape: BlockBorder(edge: edgeOf(AppColors.surfaceHigh)),
                    ),
                    onPressed: () => context.go('${Routes.home}?to=${p.uid}'),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('HUSS back'),
                  ),
                  const SizedBox(height: 16),
                  _QuickReactions(from: p),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rings of sound flying out from the character, then resting.
class _ShoutPainter extends CustomPainter {
  _ShoutPainter(this.burst, this.color, this.ink) : super(repaint: burst);

  final Animation<double> burst;
  final Color color, ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final c = Offset(size.width / 2, size.height * 0.36);
    final t = Curves.easeOutCubic.transform(burst.value);
    final step = size.longestSide * 0.14;
    for (var i = 6; i >= 1; i--) {
      canvas.drawCircle(
        c,
        step * i * (0.35 + 0.65 * t),
        Paint()..color = ink.withValues(alpha: 0.045),
      );
    }
  }

  @override
  bool shouldRepaint(_ShoutPainter old) => old.color != color || old.ink != ink;
}

/// The note that came with the latest HUSS from [from], if there is one.
class _LatestNote extends ConsumerWidget {
  const _LatestNote({required this.from});

  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(recentEventsProvider).value ?? const <HussEvent>[];
    final note = events
        .where((e) => !e.sentByMe && e.other.uid == from)
        .firstOrNull
        ?.note;
    if (note == null || note.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Semantics(
        label: 'Note: $note',
        child: ExcludeSemantics(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              note,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.3),
            ),
          ),
        ),
      ),
    );
  }
}

/// One-tap answers to the HUSS that just arrived, so you can reply without
/// opening Activity. The notification itself has no reply buttons: that needs
/// native Android code.
class _QuickReactions extends ConsumerStatefulWidget {
  const _QuickReactions({required this.from});

  final UserProfile from;

  @override
  ConsumerState<_QuickReactions> createState() => _QuickReactionsState();
}

class _QuickReactionsState extends ConsumerState<_QuickReactions> {
  /// My answer, and the HUSS it was for: another one may come in meanwhile.
  ({String huss, ReactionKind kind})? _sent;
  bool _busy = false;
  String? _error;

  Future<void> _react(HussEvent e, ReactionKind kind) async {
    final me = ref.read(sessionProvider).user?.uid;
    if (me == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(hussRepositoryProvider)
          .react(myUid: me, toUid: widget.from.uid, hussId: e.id, kind: kind);
      if (mounted) setState(() => _sent = (huss: e.id, kind: kind));
    } catch (err) {
      if (mounted) {
        setState(
          () => _error = err is AppFailure
              ? err.message
              : 'Could not send that. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(recentEventsProvider).value ?? const <HussEvent>[];
    final latest = events
        .where((e) => !e.sentByMe && e.other.uid == widget.from.uid)
        .firstOrNull;
    final reactions = ref.watch(reactionsProvider).value ?? const <Reaction>[];
    final me = ref.watch(sessionProvider).user?.uid;
    final already = latest == null
        ? null
        : reactions
              .where((r) => r.hussId == latest.id && r.fromUid == me)
              .firstOrNull
              ?.kind;
    if (latest == null) return const SizedBox.shrink();
    final done = _sent?.huss == latest.id ? _sent!.kind : already;
    if (done != null) {
      return Text(
        'You answered: ${done.label}',
        style: TextStyle(
          color: AppColors.onAccent,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    final online = isOnline(ref);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in ReactionKind.values)
              if (k != ReactionKind.hussBack)
                ActionChip(
                  avatar: Icon(k.icon, size: 18),
                  label: Text(k.label),
                  tooltip: 'Answer with ${k.label}',
                  onPressed: online && !_busy ? () => _react(latest, k) : null,
                ),
          ],
        ),
        if (!online)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Reconnect to answer.',
              style: TextStyle(
                color: AppColors.onAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(
                color: AppColors.onAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
