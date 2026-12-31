import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/couple_games.dart';
import '../../../domain/models/space.dart';
import '../together_providers.dart';
import 'game_frame.dart';

const _slice = <Color>[
  Color(0xFFFF6B8B),
  Color(0xFFFFC857),
  Color(0xFF5CE8C0),
  Color(0xFF6CCBFF),
  Color(0xFFB69CFF),
  Color(0xFFFF8F7A),
];

/// The next day on the calendar. A day later by the clock can still be the same
/// date, or one too far, when the clocks change.
DateTime dayAfter(DateTime d) => DateTime(d.year, d.month, d.day + 1);

/// Date Roulette: spin for a date idea, then plan it in your calendar. With
/// both of you here it is one wheel: whoever spins it, it turns on both phones
/// and stops at the same date.
class RouletteScreen extends ConsumerStatefulWidget {
  const RouletteScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<RouletteScreen> createState() => _RouletteScreenState();
}

class _RouletteScreenState extends ConsumerState<RouletteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  double _from = 0;
  double _to = 0;
  int? _picked;

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  double get _angle =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_spin.value);

  /// When the wheel was last spun, on the shared clock, and by whom.
  int _at = 0;
  bool _theirs = false;

  void _go(LiveGame live) {
    if (_spin.isAnimating) return;
    final pick = math.Random().nextInt(dateIdeas.length);
    final turns = 5 + math.Random().nextInt(3);
    final at = SharedClock.ms;
    _turn(pick, turns, at, theirs: false);
    unawaited(
      live.edit(
        context,
        'room',
        (cur) => jsonEncode({
          'k': 'spin',
          'i': pick,
          't': turns,
          'l': '',
          'by': live.me,
          'n': at,
          'gifts': ?_giftsIn(cur),
        }),
      ),
    );
  }

  /// What was given in our little world goes along, as with every other message
  /// there: a phone only hears the last one, and would miss the gift.
  static List<Object?>? _giftsIn(String? data) {
    try {
      final m = jsonDecode(data!) as Map;
      final all = [
        if (m['gifts'] case final List before) ...before,
        if (m['k'] == 'give') [m['by'], m['n'], m['d']],
      ];
      return all.isEmpty ? null : all.sublist(math.max(0, all.length - 6));
    } catch (_) {
      return null;
    }
  }

  /// My partner spun it. When we both did, the last one counts, on both phones.
  void _hear(LiveDoc doc) {
    try {
      final m = jsonDecode(doc.data) as Map<String, dynamic>;
      if (m['k'] != 'spin' || m['by'] != widget.uid) return;
      final at = (m['n'] as num).toInt();
      final pick = (m['i'] as num).toInt(), turns = (m['t'] as num).toInt();
      if (at <= _at || SharedClock.ms - at > 60000) return;
      if (pick < 0 || pick >= dateIdeas.length || turns < 1 || turns > 20) {
        return;
      }
      _turn(pick, turns, at, theirs: true);
    } catch (_) {
      // Something else that went on between us.
    }
  }

  void _turn(int pick, int turns, int at, {required bool theirs}) {
    // The pointer is at the top. Slice i spans i*step .. (i+1)*step, drawn from
    // the top, so spin until the middle of slice [pick] sits under the pointer.
    final step = 2 * math.pi / dateIdeas.length;
    final target = -(pick + 0.5) * step;
    _from = _angle % (2 * math.pi);
    _to = _from + turns * 2 * math.pi + ((target - _from) % (2 * math.pi));
    setState(() {
      _picked = null;
      _at = at;
      _theirs = theirs;
    });
    final gone = (SharedClock.ms - at) / _spin.duration!.inMilliseconds;
    // Heard of it when it was over already: the same date, at once.
    _spin.forward(from: gone >= 1 ? 1 : gone.clamp(0.0, .9)).whenComplete(() {
      if (mounted && _at == at) setState(() => _picked = pick);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(liveProvider((otherUid: widget.uid, game: 'room')), (_, next) {
      if (next.value case final doc?) _hear(doc);
    });
    return GameFrame(
      uid: widget.uid,
      title: 'Date Roulette',
      builder: (context, c, live) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text(
              'Spin the wheel and let fate plan your next date with ${c.other.displayName}.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 300,
                height: context.fluid(320),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 20,
                      child: AnimatedBuilder(
                        animation: _spin,
                        builder: (context, _) => Transform.rotate(
                          angle: _angle,
                          child: CustomPaint(
                            size: const Size(300, 300),
                            painter: _WheelPainter(AppColors.text),
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 56,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_theirs)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _picked == null
                      ? '${c.other.displayName} is spinning the wheel...'
                      : '${c.other.displayName} spun:',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            if (_picked != null) ...[
              Center(
                child: Text(
                  dateIdeas[_picked!],
                  textAlign: TextAlign.center,
                  style: displayStyle(26),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.push(
                  '${Routes.together}/${widget.uid}/dates/${DatePlan.dayKey(dayAfter(DateTime.now()))}'
                  '?idea=${Uri.encodeQueryComponent(dateIdeas[_picked!])}',
                ),
                icon: const Icon(Icons.event_rounded),
                label: const Text('Plan it for tomorrow'),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => _go(live),
              icon: const Icon(Icons.casino_rounded),
              label: Text(_picked == null ? 'Spin' : 'Spin again'),
            ),
          ],
        );
      },
    );
  }
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.text);

  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final n = dateIdeas.length;
    final step = 2 * math.pi / n;
    for (var i = 0; i < n; i++) {
      // Slice 0 starts at the top and runs clockwise.
      final start = -math.pi / 2 + i * step;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        start,
        step,
        true,
        Paint()..color = _slice[i % _slice.length],
      );
      final mid = start + step / 2;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(mid);
      final tp = TextPainter(
        text: TextSpan(
          text: dateIdeas[i].split(' ').take(2).join(' '),
          style: const TextStyle(
            color: Color(0xFF2B2B33),
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: r * 0.62);
      tp.paint(canvas, Offset(r * 0.3, -tp.height / 2));
      canvas.restore();
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = text.withValues(alpha: 0.15),
    );
    canvas.drawCircle(c, 14, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(_WheelPainter old) => false;
}
