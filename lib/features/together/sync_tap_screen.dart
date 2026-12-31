import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/space.dart';
import '../../domain/sync_logic.dart';
import '../settings/sub_screen.dart' show showSnack;
import 'together_providers.dart';
import 'together_screen.dart';

enum _Phase { lobby, playing, done }

/// Sync Tap: you both press ready, a heartbeat starts on both phones, and you
/// each tap to the beat. The closer you both stay on the beat, the more your
/// characters glow, and every round earns coins for the room.
class SyncTapScreen extends ConsumerStatefulWidget {
  const SyncTapScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<SyncTapScreen> createState() => _SyncTapScreenState();
}

class _SyncTapScreenState extends ConsumerState<SyncTapScreen>
    with SingleTickerProviderStateMixin {
  _Phase _phase = _Phase.lobby;

  /// The round I pressed ready for, until it starts.
  int? _awaiting;

  /// The round being played or just played.
  int _round = 0;
  SyncRound _rules = SyncRound();
  final Stopwatch _clock = Stopwatch();
  final ValueNotifier<double> _t = ValueNotifier(0);
  late final Ticker _ticker;
  int _lastBuzz = -1;
  TapJudge? _judge;

  /// The last one, still to be read while its word fades out.
  TapJudge _said = TapJudge.miss;
  Timer? _judgeTimer;
  SyncResult? _mine;
  bool _submitted = false;
  bool _teamSaved = false;
  bool _busy = false;

  /// Takes my "ready" back, while I am waiting.
  VoidCallback? _unready;
  late final AppLifecycleListener _lifecycle;

  /// In another app: then nobody here is ready, also when the server only says
  /// so now.
  bool _away = false;

  /// Whoever leaves is not ready any more, or the other one would start alone.
  void _giveUp() {
    if (_awaiting == null || _phase != _Phase.lobby) return;
    _awaiting = null;
    _unready?.call();
    _unready = null;
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _away = true;
        if (mounted) setState(_giveUp);
      },
      onResume: () => _away = false,
    );
    _ticker = createTicker((_) {
      final t = _clock.elapsedMicroseconds / 1000;
      _t.value = t;
      final beat = (t / _rules.intervalMs).round();
      if (beat != _lastBuzz &&
          (t - _rules.beatTime(beat)).abs() < 25 &&
          beat >= 0 &&
          beat < _rules.totalBeats) {
        _lastBuzz = beat;
        HapticFeedback.selectionClick();
      }
      if (t >= _rules.endMs) _finish();
    });
  }

  @override
  void dispose() {
    _giveUp();
    _lifecycle.dispose();
    _ticker.dispose();
    _judgeTimer?.cancel();
    _t.dispose();
    super.dispose();
  }

  String get _pair => pairIdFor(ref.read(sessionProvider), widget.uid);
  String get _me => ref.read(sessionProvider).user?.uid ?? '';

  void _fail(Object e) {
    if (!mounted) return;
    showSnack(
      context,
      e is AppFailure ? e.message : 'Something went wrong. Please try again.',
    );
  }

  Future<void> _ready() async {
    setState(() => _busy = true);
    final repo = ref.read(spaceRepositoryProvider), pair = _pair, me = _me;
    try {
      // The server says which round it is: what this phone last heard may be
      // an old one, and that would start right away and alone.
      final round = await repo.syncReady(
        pair,
        myUid: me,
        partnerUid: widget.uid,
      );
      void unready() => unawaited(
        repo
            .syncUnready(pair, myUid: me, round: round)
            .catchError((Object e) => debugPrint('HUSS sync: $e')),
      );
      if (!mounted || _away || _phase != _Phase.lobby) return unready();
      _unready = unready;
      setState(() => _awaiting = round);
    } catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _begin(int round) {
    _round = round;
    _rules = SyncRound();
    _lastBuzz = -1;
    _judge = null;
    _mine = null;
    _submitted = false;
    _teamSaved = false;
    _awaiting = null;
    _unready = null;
    _clock
      ..reset()
      ..start();
    _t.value = 0;
    setState(() => _phase = _Phase.playing);
    _ticker
      ..stop()
      ..start();
  }

  void _tap() {
    if (_phase != _Phase.playing) return;
    final j = _rules.tap(_clock.elapsedMicroseconds / 1000);
    HapticFeedback.lightImpact();
    _judgeTimer?.cancel();
    setState(() => _judge = _said = j);
    _judgeTimer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _judge = null);
    });
  }

  Future<void> _finish() async {
    if (_phase != _Phase.playing) return;
    _ticker.stop();
    _clock.stop();
    final result = SyncResult(
      round: _round,
      hits: _rules.hits,
      perfect: _rules.perfect,
      beats: _rules.beats,
    );
    setState(() {
      _phase = _Phase.done;
      _mine = result;
    });
    try {
      await ref
          .read(spaceRepositoryProvider)
          .syncFinish(_pair, myUid: _me, result: result);
    } catch (e) {
      _fail(e);
    }
  }

  /// Once both results of the round are in, whichever phone was quicker: the
  /// team score. Saving it from both phones is harmless.
  Future<void> _saveTeam(SyncResult mine, SyncResult theirs) async {
    if (_teamSaved) return;
    _teamSaved = true;
    try {
      await ref
          .read(spaceRepositoryProvider)
          .saveTeamScore(
            _pair,
            SyncRound.teamPercent(mine.percent, theirs.percent),
          );
    } catch (_) {
      _teamSaved = false; // tried again when anything changes
    }
  }

  /// Once, after my round: save my score and coins.
  Future<void> _submit(SyncResult mine) async {
    if (_submitted) return;
    _submitted = true;
    try {
      await ref
          .read(spaceRepositoryProvider)
          .submitRound(
            _pair,
            myUid: _me,
            score: mine.percent,
            coins: SyncRound.coinsFor(mine.hits),
          );
    } catch (e) {
      _submitted = false;
      _fail(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session =
        ref.watch(syncProvider(widget.uid)).value ?? const SyncSession();
    // A round I was waiting for has started.
    if (_phase == _Phase.lobby &&
        _awaiting != null &&
        session.round >= _awaiting!) {
      final r = session.round;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _phase == _Phase.lobby && _awaiting != null) _begin(r);
      });
    }
    // A finished round: save once the data is in.
    final theirs = session.results[widget.uid];
    final theirsThisRound = theirs != null && theirs.round == _round
        ? theirs
        : null;
    if (_phase == _Phase.done && _mine != null && !_submitted) {
      final mine = _mine!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _submit(mine));
    }
    if (_phase == _Phase.done &&
        _mine != null &&
        theirsThisRound != null &&
        !_teamSaved) {
      final mine = _mine!;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _saveTeam(mine, theirsThisRound),
      );
    }
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(child: Text('Sync Tap', style: displayStyle(24))),
                  ],
                ),
              ),
              Expanded(
                child: switch (_phase) {
                  _Phase.lobby => _lobby(c, session),
                  _Phase.playing => _playing(c),
                  _Phase.done => _done(c, theirsThisRound),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- lobby ----------------------------------------------------------------

  Widget _pair2(Connection c, {bool glow = false, bool animate = true}) {
    final me =
        ref.watch(sessionProvider).profile?.avatar ?? AvatarConfig.defaults;
    return SizedBox(
      height: 190,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IdleBlockyCharacter(height: 170, config: me, animate: animate),
            Padding(
              padding: const EdgeInsets.only(bottom: 70),
              child: Icon(
                Icons.favorite_rounded,
                size: glow ? 44 : 30,
                color: glow ? const Color(0xFFFF6B8B) : AppColors.textMuted,
              ),
            ),
            IdleBlockyCharacter(
              height: 170,
              config: c.other.avatar,
              animate: animate,
            ),
          ],
        ),
      ),
    );
  }

  Widget _lobby(Connection c, SyncSession session) {
    final theyAreReady = session.ready[widget.uid] == session.round + 1;
    final iAmReady = _awaiting != null;
    final s = watchPresence(ref, widget.uid);
    final online = s.presence?.isOnline(s.now) ?? false;
    final space = ref.watch(spaceProvider(widget.uid)).value ?? const Space();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        _pair2(c),
        Center(child: PresenceText(uid: widget.uid, showDot: true)),
        const SizedBox(height: 16),
        Text(
          'Tap to the heartbeat at the same time as ${c.other.displayName}. '
          'You both press ready, a 3 beat count-in plays on both phones, then '
          'tap on each of the ${_rules.beats} beats.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, height: 1.4),
        ),
        if (space.bestTeam > 0) ...[
          const SizedBox(height: 12),
          Center(
            child: Tag(
              'Best sync ${space.bestTeam}%',
              icon: Icons.favorite_rounded,
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: (iAmReady || _busy) ? null : _ready,
          icon: Icon(
            iAmReady ? Icons.hourglass_top_rounded : Icons.play_arrow_rounded,
          ),
          label: Text(
            iAmReady
                ? 'Waiting for ${c.other.displayName}...'
                : theyAreReady
                ? '${c.other.displayName} is ready, start!'
                : "I'm ready",
          ),
        ),
        const SizedBox(height: 12),
        Text(
          theyAreReady && !iAmReady
              ? '${c.other.displayName} is waiting for you.'
              : online
              ? '${c.other.displayName} has the app open. Ask them to open Sync Tap too.'
              : '${c.other.displayName} is offline right now. They need to open Sync Tap at the same time.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 13.5),
        ),
      ],
    );
  }

  // --- playing --------------------------------------------------------------

  Widget _playing(Connection c) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _tap(),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BeatPainter(_t, _rules, AppColors.accent),
            ),
          ),
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _t,
              builder: (context, t, _) {
                final beat = (t / _rules.intervalMs).floor();
                final inCountIn = beat < _rules.countIn;
                final shown = inCountIn
                    ? 'Get ready... ${_rules.countIn - beat}'
                    : '${math.min(_rules.beats, beat - _rules.countIn + 1)} / ${_rules.beats}';
                return Center(child: Text(shown, style: displayStyle(28)));
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 36,
            child: Center(
              child: AnimatedOpacity(
                opacity: _judge == null ? 0 : 1,
                duration: const Duration(milliseconds: 120),
                child: Text(
                  switch (_said) {
                    TapJudge.perfect => 'Perfect!',
                    TapJudge.good => 'Good',
                    _ => 'Miss',
                  },
                  style: displayStyle(
                    30,
                    color: switch (_said) {
                      TapJudge.perfect => AppColors.accent,
                      TapJudge.good => AppColors.success,
                      _ => AppColors.textMuted,
                    },
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: Text(
                'Tap anywhere on the beat',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- done -----------------------------------------------------------------

  Widget _done(Connection c, SyncResult? theirs) {
    final mine = _mine!;
    final team = theirs == null
        ? null
        : SyncRound.teamPercent(mine.percent, theirs.percent);
    final inSync = team != null && team >= 70;
    final name = c.other.displayName;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        _pair2(c, glow: inSync, animate: inSync),
        const SizedBox(height: 8),
        Center(
          child: Text(
            team == null ? '${mine.percent}%' : '$team% in sync',
            style: displayStyle(40, color: inSync ? AppColors.accent : null),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          team == null
              ? 'Waiting for $name to finish...'
              : inSync
              ? 'You two are in perfect rhythm!'
              : 'Nice try, you can sync even closer next time.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Score(label: 'You', result: mine),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Score(label: name, result: theirs),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Tag(
            '+${SyncRound.coinsFor(mine.hits)} coins for the room',
            icon: Icons.toll_rounded,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => setState(() {
            _phase = _Phase.lobby;
            _awaiting = null;
          }),
          child: const Text('Play again'),
        ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.label, required this.result});

  final String label;
  final SyncResult? result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            result == null ? '...' : '${result!.percent}%',
            style: displayStyle(28),
          ),
          if (result != null)
            Text(
              '${result!.perfect} perfect',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
        ],
      ),
    );
  }
}

/// The heart, and a ring closing in on it for the next beat.
class _BeatPainter extends CustomPainter {
  _BeatPainter(this.t, this.rules, this.accent) : super(repaint: t);

  final ValueNotifier<double> t;
  final SyncRound rules;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.46);
    final base = math.min(size.width, size.height) * 0.16;
    final now = t.value;
    final iv = rules.intervalMs;

    // How close the nearest beat is, for the heartbeat pulse.
    final nearest = (now / iv).round();
    final off = (now - nearest * iv).abs();
    final pulse = nearest >= 0 && nearest < rules.totalBeats
        ? math.max(0.0, 1 - off / 140)
        : 0.0;
    final scale = 1 + 0.22 * pulse;

    // Target ring.
    canvas.drawCircle(
      c,
      base * 1.15,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = accent.withValues(alpha: 0.35),
    );

    // Rings closing in on upcoming beats.
    final next = (now / iv).ceil();
    for (var j = next; j <= next + 1; j++) {
      if (j < 0 || j >= rules.totalBeats) continue;
      final ahead = (rules.beatTime(j) - now) / iv; // 0 = now, 1 = a beat away
      if (ahead < 0 || ahead > 1.4) continue;
      final r = base * 1.15 + base * 2.2 * ahead;
      final counts = j >= rules.countIn;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = (counts ? accent : AppColors.textMuted).withValues(
            alpha: (1 - ahead / 1.4).clamp(0.0, 1.0) * 0.9,
          ),
      );
    }

    // Heart.
    final s = base * scale;
    final heart = Path()
      ..moveTo(c.dx, c.dy + s * 0.75)
      ..cubicTo(
        c.dx - s * 1.4,
        c.dy - s * 0.1,
        c.dx - s * 0.65,
        c.dy - s * 1.0,
        c.dx,
        c.dy - s * 0.32,
      )
      ..cubicTo(
        c.dx + s * 0.65,
        c.dy - s * 1.0,
        c.dx + s * 1.4,
        c.dy - s * 0.1,
        c.dx,
        c.dy + s * 0.75,
      )
      ..close();
    canvas.drawPath(heart, Paint()..color = const Color(0xFFFF6B8B));
  }

  @override
  bool shouldRepaint(_BeatPainter old) => old.accent != accent;
}
