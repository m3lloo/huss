import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';
import '../together/room/room3d.dart';
import '../together/room/room_choreo.dart';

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

class _DoubleHuss extends ConsumerStatefulWidget {
  const _DoubleHuss({
    required this.mine,
    required this.theirs,
    required this.theirName,
  });

  final AvatarConfig mine;
  final AvatarConfig theirs;
  final String theirName;

  @override
  ConsumerState<_DoubleHuss> createState() => _DoubleHussState();
}

class _DoubleHussState extends ConsumerState<_DoubleHuss>
    with SingleTickerProviderStateMixin {
  late final Interaction _move = doubleHussMoveOf(
    ref.read(appSettingsProvider).doubleHussMove,
  );
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_move.seconds * 1000).round()),
  );
  Timer? _close;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _close = Timer(
      Duration(milliseconds: (_move.seconds * 1000).round() + 700),
      () {
        if (!mounted) return;
        // Another dialog may have opened on top meanwhile: leave that one.
        final mine = ModalRoute.of(context);
        if (mine == null || !mine.isActive) return;
        if (mine.isCurrent) {
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).removeRoute(mine);
        }
      },
    );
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
        label:
            'Double HUSS! You and ${widget.theirName} HUSSed each other and ${_move.verb} each other.',
        child: Material(
          color: Colors.transparent,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = reduce ? 1.0 : _c.value;
              final flash = (1 - t * 3).clamp(0.0, 1.0);
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (!reduce)
                    Positioned.fill(
                      child: ColoredBox(
                        color: AppColors.accent.withValues(alpha: 0.45 * flash),
                      ),
                    ),
                  if (!reduce)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _WavesPainter((t * 3).clamp(0.0, 1.0)),
                      ),
                    ),
                  SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DoubleHussStage(
                          mine: widget.mine,
                          theirs: widget.theirs,
                          move: _move,
                          seconds: reduce
                              ? _move.seconds * 0.5
                              : t * _move.seconds,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'DOUBLE HUSS!',
                          style: displayStyle(42, color: AppColors.accent),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'You and ${widget.theirName} HUSSed each other',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.text, fontSize: 16),
                        ),
                      ],
                    ),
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

/// The saved Double HUSS move for [name], or a hug when it is unknown.
Interaction doubleHussMoveOf(String name) =>
    Interaction.values.where((i) => i.name == name).firstOrNull ??
    Interaction.hug;

/// Both characters doing [move], [seconds] into it, on a clear background.
class DoubleHussStage extends StatelessWidget {
  const DoubleHussStage({
    super.key,
    required this.mine,
    required this.theirs,
    required this.move,
    required this.seconds,
  });

  final AvatarConfig mine;
  final AvatarConfig theirs;
  final Interaction move;
  final double seconds;

  static const _camera = (yaw: 0.0, pitch: 0.32, dist: 4.6);

  @override
  Widget build(BuildContext context) {
    final box = MediaQuery.sizeOf(context);
    final w = math.min(box.width - 24, 520.0);
    final h = math.min(box.height * 0.5, 300.0);
    final poses = posesFor(
      move,
      seconds.clamp(0.0, move.seconds),
      meFrom: const Offset(-2.1, 0.2),
      partnerFrom: const Offset(2.1, 0.2),
      meLeft: true,
      meFacing: 0.35,
      partnerFacing: -0.35,
      room: roomFor(move, mine, theirs),
    );
    final mid = Offset(
      (poses.me.x + poses.partner.x) / 2,
      (poses.me.z + poses.partner.z) / 2,
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: w,
        height: h,
        child: CustomPaint(
          painter: StagePainter(
            camera: RoomCamera(
              yaw: _camera.yaw,
              pitch: _camera.pitch,
              dist: _camera.dist,
            ),
            actors: [actorOf(poses.me, mine), actorOf(poses.partner, theirs)],
            particles: particlesFor(move, seconds, center: mid),
            dark: AppPalette.current.dark,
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
