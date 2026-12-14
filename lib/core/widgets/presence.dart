import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../domain/models/presence.dart';
import '../theme/app_colors.dart';

/// Someone's status, or `null` while unknown. Only watch people I am connected to.
final presenceProvider = StreamProvider.autoDispose.family<Presence?, String>((
  ref,
  uid,
) {
  return ref.watch(presenceRepositoryProvider).watch(uid);
});

/// Ticks every 15 seconds so a dot disappears soon after someone leaves.
final presenceClockProvider = StreamProvider.autoDispose<DateTime>((
  ref,
) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 15), (_) => DateTime.now());
});

/// [Presence] plus a clock, for the widgets below.
({Presence? presence, DateTime now}) watchPresence(WidgetRef ref, String uid) =>
    (
      presence: ref.watch(presenceProvider(uid)).value,
      now: ref.watch(presenceClockProvider).value ?? DateTime.now(),
    );

/// A small green dot, shown on the corner of an avatar when they are online.
class PresenceDot extends ConsumerWidget {
  const PresenceDot({
    super.key,
    required this.uid,
    this.size = 14,
    this.ringColor,
  });

  final String uid;
  final double size;
  final Color? ringColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = watchPresence(ref, uid);
    final online = s.presence?.isOnline(s.now) ?? false;
    return AnimatedScale(
      scale: online ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
          border: Border.all(
            color: ringColor ?? AppColors.background,
            width: 2.5,
          ),
        ),
      ),
    );
  }
}

/// "Online" in green, or "Offline for 5m" in grey. Empty when unknown or hidden.
class PresenceText extends ConsumerWidget {
  const PresenceText({
    super.key,
    required this.uid,
    this.fontSize = 13,
    this.showDot = false,
  });

  final String uid;
  final double fontSize;
  final bool showDot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = watchPresence(ref, uid);
    final p = s.presence;
    final label = p?.label(s.now);
    if (p == null || label == null) return const SizedBox.shrink();
    final online = p.isOnline(s.now);
    final color = online ? AppColors.success : AppColors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDot) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: online ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
