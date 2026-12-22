import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';

import '../../core/responsive/responsive.dart';
import '../../core/audio/background_music.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/scene.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';
import '../../core/widgets/blocky_character.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // The piano theme belongs to the app, not the splash: whichever screen
    // shows first after the splash makes sure it is playing. Idempotent.
    unawaited(BackgroundMusic.instance.start());
  }

  static const _boy = AvatarConfig(
    skin: 2,
    hair: 8,
    hairColor: 6,
    shirt: 2,
    top: 1,
    body: 0,
    face: 1,
    accessory: 3,
  );
  static const _girl = AvatarConfig(
    skin: 1,
    hair: 5,
    hairColor: 3,
    shirt: 10,
    top: 5,
    body: 1,
    face: 5,
    shoes: 3,
    accessory: 7,
  );
  static const _neutral = AvatarConfig(
    skin: 5,
    hair: 7,
    hairColor: 1,
    shirt: 0,
    top: 3,
    bottom: 1,
    body: 2,
    face: 3,
    accessory: 5,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final h = box.maxHeight;
                final compact = h < 720;
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: h),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: BackgroundMusic.instance.muted,
                                builder: (context, muted, _) => IconButton(
                                  tooltip: muted
                                      ? 'Unmute music'
                                      : 'Mute music',
                                  onPressed:
                                      BackgroundMusic.instance.toggleMute,
                                  icon: Icon(
                                    muted
                                        ? Icons.volume_off_rounded
                                        : Icons.volume_up_rounded,
                                    color: muted
                                        ? AppColors.textMuted
                                        : AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            FadeSlideIn(
                              child: SizedBox(
                                height: compact ? 190 : math.min(340, h * 0.42),
                                child: Scene(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      16,
                                      12,
                                      18,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            alignment: Alignment.bottomCenter,
                                            child: IdleBlockyCharacter(
                                              height: context.fluid(240),
                                              config: _girl,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 4,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            alignment: Alignment.bottomCenter,
                                            child: IdleBlockyCharacter(
                                              height: context.fluid(300),
                                              config: _boy,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: FittedBox(
                                            fit: BoxFit.contain,
                                            alignment: Alignment.bottomCenter,
                                            child: IdleBlockyCharacter(
                                              height: context.fluid(240),
                                              config: _neutral,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FadeSlideIn(
                              index: 1,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'HUSS.',
                                  style: displayStyle(
                                    88,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                            FadeSlideIn(
                              index: 2,
                              child: Text(
                                'Make some noise.',
                                style: displayStyle(28),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeSlideIn(
                              index: 3,
                              child: Text(
                                'One tap and your favorite people hear it. No texts, no typing. Just HUSS.',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 20),
                            FadeSlideIn(
                              index: 4,
                              child: FilledButton(
                                onPressed: () => context.push(Routes.register),
                                child: const Text('Get started'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FadeSlideIn(
                              index: 5,
                              child: OutlinedButton(
                                onPressed: () => context.push(Routes.signIn),
                                child: const Text('I already have an account'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
