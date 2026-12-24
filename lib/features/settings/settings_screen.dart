import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/firebase_bootstrap.dart';
import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/responsive/responsive.dart';
import '../../core/audio/background_music.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/update/update_checker.dart';
import '../../core/update/update_installer.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/user_profile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firebase = ref.watch(firebaseStatusProvider);
    final session = ref.watch(sessionProvider);
    final theme = ref.watch(themeControllerProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([session, theme]),
      builder: (context, _) {
        final profile = session.profile;
        return ListView(
          padding: EdgeInsets.only(bottom: navClearance(context)),
          children: [
            const TabHeader(eyebrow: 'Make it yours', title: 'Settings'),
            if (profile != null) ...[
              _ProfileHero(profile: profile),
              _CodeCard(profile: profile),
            ],
            const SectionLabel('Appearance'),
            _Appearance(theme: theme),
            const SectionLabel('Preferences'),
            RowGroup(
              children: [
                InfoRow(
                  leading: const IconBubble(Icons.notifications_active_rounded),
                  title: 'Notifications and sound',
                  subtitle: 'Alerts, quiet hours, vibration',
                  trailing: chevron,
                  onTap: () => context.push(Routes.notifications),
                ),
                InfoRow(
                  leading: const IconBubble(Icons.lock_rounded),
                  title: 'Privacy',
                  subtitle: 'Blocked people, your data',
                  trailing: chevron,
                  onTap: () => context.push(Routes.privacy),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: BackgroundMusic.instance.muted,
                  builder: (context, muted, _) => InfoRow(
                    leading: const IconBubble(Icons.music_note_rounded),
                    title: 'Background music',
                    subtitle: 'The HUSS theme and five more songs',
                    trailing: LabeledSwitch(
                      label: 'Background music',
                      value: !muted,
                      onChanged: (_) => BackgroundMusic.instance.toggleMute(),
                    ),
                    onTap: BackgroundMusic.instance.toggleMute,
                    divider: false,
                  ),
                ),
              ],
            ),
            if (profile != null) ...[
              const SectionLabel('Account'),
              _AccountCard(session: session),
            ],
            const SectionLabel('About'),
            RowGroup(
              children: [
                const _UpdateRow(),
                InfoRow(
                  leading: IconBubble(
                    Icons.info_rounded,
                    color: AppColors.textMuted,
                  ),
                  title: 'About HUSS',
                  trailing: chevron,
                  onTap: () => context.push(Routes.about),
                ),
                InfoRow(
                  leading: IconBubble(
                    firebase == FirebaseStatus.ready
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    color: firebase == FirebaseStatus.ready
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                  title: 'Backend',
                  subtitle: firebase == FirebaseStatus.ready
                      ? 'Connected to Firebase'
                      : 'Not connected yet (Firebase setup pending)',
                  divider: false,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// You, at home in your scene, with your name and a way to change your look.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: AppColors.textMuted,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Scene(
        floor: 0.17,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(30),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${profile.username}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (profile.status.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        profile.status,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      profile.connectionCount == 1
                          ? '1 connection'
                          : '${profile.connectionCount} connections',
                      style: muted,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                      onPressed: () => context.push(Routes.editProfile),
                      icon: const Icon(Icons.checkroom_rounded, size: 18),
                      label: const Text('Edit look'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: context.fluid(136),
                height: context.fluid(210),
                child: IdleBlockyCharacter(
                  height: context.fluid(205),
                  config: profile.avatar,
                  interactive: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Light, dark or system, and the accent colour. Applies instantly.
class _Appearance extends StatelessWidget {
  const _Appearance({required this.theme});

  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedPills<ThemeMode>(
            value: theme.mode,
            onChanged: theme.setMode,
            options: const [
              (ThemeMode.system, 'Auto', Icons.brightness_auto_rounded),
              (ThemeMode.light, 'Light', Icons.light_mode_rounded),
              (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Theme colour',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            children: [
              for (var i = 0; i < accentOptions.length; i++)
                Semantics(
                  button: true,
                  selected: theme.accent == i,
                  label: '${accentOptions[i].name} theme colour',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      theme.setAccent(i);
                    },
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: Center(
                        child: AnimatedContainer(
                          duration: reducedMotion(context)
                              ? Duration.zero
                              : Motion.base,
                          curve: Motion.curve,
                          width: theme.accent == i ? 42 : 34,
                          height: theme.accent == i ? 42 : 34,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              theme.accent == i ? 15 : 12,
                            ),
                            color: AppPalette.current.dark
                                ? accentOptions[i].dark
                                : accentOptions[i].light,
                            border: Border.all(
                              color: AppColors.text,
                              width: theme.accent == i ? 2.5 : 0,
                            ),
                          ),
                          child: theme.accent == i
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 22,
                                  color:
                                      ThemeData.estimateBrightnessForColor(
                                            AppPalette.current.dark
                                                ? accentOptions[i].dark
                                                : accentOptions[i].light,
                                          ) ==
                                          Brightness.dark
                                      ? Colors.white
                                      : const Color(0xFF0B0D0D),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CodeCard extends ConsumerStatefulWidget {
  const _CodeCard({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_CodeCard> createState() => _CodeCardState();
}

class _CodeCardState extends ConsumerState<_CodeCard> {
  bool _busy = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.profile.hussCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('HUSS code copied')));
  }

  void _share() {
    SharePlus.instance.share(
      ShareParams(
        text:
            'Add me on HUSS! My HUSS code is ${widget.profile.hussCode}. Make some noise.',
      ),
    );
  }

  Future<void> _regenerate() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Get a new HUSS code?'),
        content: const Text(
          'Your old code stops working right away, so anyone who has it can no longer add you with it. '
          'People you are already connected to stay connected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep my code'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Get new code'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    String message;
    try {
      await ref
          .read(profileRepositoryProvider)
          .regenerateCode(
            uid: widget.profile.uid,
            oldCode: widget.profile.hussCode,
          );
      message = 'New HUSS code ready';
    } on AppFailure catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.profile.hussCode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlockCard(
        radius: 28,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your HUSS code',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Semantics(
                label: 'Your HUSS code is ${code.split('').join(' ')}',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    code.length == 6
                        ? '${code.substring(0, 3)} ${code.substring(3)}'
                        : code,
                    style: displayStyle(
                      56,
                      color: AppColors.accent,
                    ).copyWith(letterSpacing: 5),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.fromLTRB(12, 0, 14, 4),
                      backgroundColor: AppColors.background,
                    ),
                    onPressed: _copy,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.fromLTRB(12, 0, 14, 4),
                      backgroundColor: AppColors.background,
                    ),
                    onPressed: _share,
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: const Text('Share'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: _busy || !isOnline(ref) ? null : _regenerate,
                    icon: _busy
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.accent,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('New code'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({required this.session});

  final SessionController session;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(authRepositoryProvider).signOut();
  }

  Future<void> _resend(BuildContext context, WidgetRef ref) async {
    String message;
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification();
      message = 'Verification email sent';
    } on AppFailure catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Something went wrong. Please try again.';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = session.user;
    final verified = user?.emailVerified ?? true;
    return RowGroup(
      children: [
        if (user?.email != null)
          InfoRow(
            leading: IconBubble(
              Icons.alternate_email_rounded,
              color: AppColors.textMuted,
            ),
            title: 'Email',
            subtitle: user!.email!,
            trailing: verified
                ? Icon(Icons.verified_rounded, color: AppColors.success)
                : TextButton(
                    onPressed: isOnline(ref)
                        ? () => _resend(context, ref)
                        : null,
                    child: const Text('Verify'),
                  ),
          ),
        InfoRow(
          leading: IconBubble(Icons.logout_rounded, color: AppColors.error),
          title: 'Sign out',
          titleColor: AppColors.error,
          divider: false,
          onTap: () => _signOut(context, ref),
        ),
      ],
    );
  }
}

/// "Version 1.0.2", with a way to check for and download a newer release.
class _UpdateRow extends ConsumerWidget {
  const _UpdateRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(updateCheckerProvider).enabled) {
      return const SizedBox.shrink();
    }
    final status = ref.watch(updateStatusProvider);
    final online = isOnline(ref);
    final info = status.value?.available;
    final current = status.value?.current;

    String title = 'Check for updates';
    String subtitle = current == null
        ? 'Looking for a new version'
        : 'Version $current';
    IconData icon = Icons.system_update_rounded;
    Color color = AppColors.textMuted;
    Widget? trailing;
    VoidCallback? onTap = online
        ? () => ref.invalidate(updateStatusProvider)
        : null;

    if (status.isLoading) {
      title = 'Checking for updates';
      onTap = null;
      trailing = const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else if (status.hasError) {
      subtitle = 'Could not check. Tap to try again';
    } else if (info != null) {
      title = 'Update to ${info.version}';
      subtitle = 'You have $current. Tap to update';
      icon = Icons.download_rounded;
      color = AppColors.accent;
      onTap = () => runUpdate(context, info);
      trailing = const Tag('New', icon: Icons.auto_awesome_rounded);
    } else if (current != null) {
      subtitle = 'Version $current. You are up to date';
    }
    if (!online && info == null) {
      subtitle =
          '${current == null ? '' : 'Version $current. '}Needs a connection';
    }

    return InfoRow(
      leading: IconBubble(icon, color: color),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
