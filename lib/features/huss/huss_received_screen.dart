import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/user_profile.dart';

/// Opened when someone taps a HUSS notification: the sender's character in a
/// startled shake, and one-tap ways to HUSS back.
class HussReceivedScreen extends ConsumerWidget {
  const HussReceivedScreen({super.key, required this.fromUid});

  final String fromUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: FutureBuilder<UserProfile?>(
          future: ref.read(profileRepositoryProvider).getProfile(fromUid),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const LoadingState();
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
    if (!MediaQuery.disableAnimationsOf(context) &&
        !_shake.isAnimating &&
        _shake.value == 0) {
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
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.85,
                  colors: [
                    AppColors.accent.withValues(
                      alpha: AppPalette.current.dark ? 0.32 : 0.25,
                    ),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (box.maxHeight - 48).clamp(0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (context, child) {
                      final t = _shake.value;
                      final dx = (1 - t) * 18 * (t * 14 % 2 < 1 ? 1 : -1);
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
                  Text(
                    'HUSS HUSS HUSS',
                    style: displayStyle(34, color: AppColors.accent),
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${p.displayName} HUSSed you',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(240, 56),
                    ),
                    onPressed: () => context.go('${Routes.home}?to=${p.uid}'),
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('HUSS back'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
