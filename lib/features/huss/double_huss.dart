import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/blocky_character.dart';
import '../../domain/models/avatar_config.dart';

/// Celebrates a Double HUSS: a green flash, two expanding sound waves and both
/// characters side by side. Closes itself; tap to dismiss early. With reduced
/// motion it shows the same card without the flash and waves.
Future<void> showDoubleHuss(
  BuildContext context, {
  required AvatarConfig mine,
  required AvatarConfig theirs,
  required String theirName,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss Double HUSS',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) =>
        _DoubleHuss(mine: mine, theirs: theirs, theirName: theirName),
  );
}

class _DoubleHuss extends StatefulWidget {
  const _DoubleHuss({
    required this.mine,
    required this.theirs,
    required this.theirName,
  });

  final AvatarConfig mine;
  final AvatarConfig theirs;
  final String theirName;

  @override
  State<_DoubleHuss> createState() => _DoubleHussState();
}

class _DoubleHussState extends State<_DoubleHuss>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  Timer? _close;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _close = Timer(const Duration(milliseconds: 3200), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void dispose() {
    _close?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Semantics(
        liveRegion: true,
        label: 'Double HUSS! You and ${widget.theirName} HUSSed each other.',
        child: Material(
          color: Colors.transparent,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = reduce ? 1.0 : _c.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (!reduce)
                    Positioned.fill(
                      child: ColoredBox(
                        color: AppColors.accent.withValues(
                          alpha: 0.45 * (1 - t).clamp(0.0, 1.0),
                        ),
                      ),
                    ),
                  if (!reduce)
                    Positioned.fill(
                      child: CustomPaint(painter: _WavesPainter(t)),
                    ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: Offset(
                              0,
                              -math.sin(t * math.pi * 3).abs() * 14 * (1 - t),
                            ),
                            child: IdleBlockyCharacter(
                              height: 190,
                              config: widget.mine,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Transform.translate(
                            offset: Offset(
                              0,
                              -math.sin(t * math.pi * 3).abs() * 14 * (1 - t),
                            ),
                            child: IdleBlockyCharacter(
                              height: 190,
                              config: widget.theirs,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'DOUBLE HUSS!',
                        style: displayStyle(42, color: AppColors.accent),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'You and ${widget.theirName} HUSSed each other',
                        style: TextStyle(color: AppColors.text, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Two soundwave rings that start from the middle one after the other.
class _WavesPainter extends CustomPainter {
  _WavesPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.longestSide * 0.6;
    for (final delay in [0.0, 0.25]) {
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      canvas.drawCircle(
        center,
        maxR * Curves.easeOut.transform(p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - p) + 1
          ..color = AppColors.accent.withValues(alpha: 0.8 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter old) => old.t != t;
}
