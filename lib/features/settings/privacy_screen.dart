import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../map/location_sharing.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';

import '../../domain/models/auth_user.dart';
import '../../core/widgets/ui.dart';
import 'data_export.dart';
import 'sub_screen.dart';

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final user = ref.read(sessionProvider).user;
    final password = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This permanently removes your profile, username, HUSS code, connections, blocks '
              'and settings. HUSSes you already sent stay in the other person\'s history without '
              'your name. This cannot be undone.',
            ),
            if (user?.hasPassword ?? true) ...[
              const SizedBox(height: 16),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm your password',
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              const Text(
                'You will be asked to sign in with Google again to confirm.',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep my account'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete forever'),
          ),
        ],
      ),
    );
    final pw = password.text;
    password.dispose();
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(authRepositoryProvider).deleteAccount(password: pw);
      // The session notices the sign-out and the router returns to Welcome.
    } on AppFailure catch (e) {
      if (context.mounted) showSnack(context, e.message);
    } catch (_) {
      if (context.mounted) {
        showSnack(context, 'Something went wrong. Please try again.');
      }
    }
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider);
    final user = session.user, profile = session.profile;
    if (user == null || profile == null) return;
    try {
      final connections = await ref.read(connectionsProvider.future);
      final events = await ref
          .read(hussRepositoryProvider)
          .watchEvents(user.uid, limit: 5000)
          .first
          .timeout(const Duration(seconds: 20));
      final json = buildDataExport(
        user: user,
        profile: profile,
        connections: connections,
        events: events,
        now: DateTime.now(),
      );
      await SharePlus.instance.share(
        ShareParams(
          subject: 'My HUSS data',
          files: [
            XFile.fromData(
              utf8.encode(json),
              mimeType: 'application/json',
              name: 'huss-data.json',
            ),
          ],
          fileNameOverrides: const ['huss-data.json'],
        ),
      );
    } catch (_) {
      if (context.mounted) {
        showSnack(
          context,
          'Could not export your data. Check your connection and try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SubScreen(
      title: 'Privacy',
      children: [
        const SectionLabel('Who can reach you'),
        const InfoRow(
          leading: IconBubble(Icons.lock_rounded),
          title: 'Only people you accept',
          subtitle: 'Nobody can HUSS you unless you are connected. Your email is never shown to anyone.',
        ),
        ListenableBuilder(
          listenable: ref.watch(appSettingsProvider),
          builder: (context, _) {
            final settings = ref.read(appSettingsProvider);
            return InfoRow(
              leading: const IconBubble(Icons.visibility_rounded),
              title: 'Show when I am online',
              subtitle: settings.showOnline
                  ? 'Friends see a green dot while the app is open, and how long ago you were last here.'
                  : 'Friends cannot tell if you are online. You will not see theirs either.',
              trailing: LabeledSwitch(
                label: 'Show when I am online',
                value: settings.showOnline,
                onChanged: settings.setShowOnline,
              ),
              onTap: () => settings.setShowOnline(!settings.showOnline),
            );
          },
        ),
        ListenableBuilder(
          listenable: ref.watch(appSettingsProvider),
          builder: (context, _) {
            final settings = ref.read(appSettingsProvider);
            Future<void> toggle(bool on) async {
              if (on) {
                await turnOnLocationSharing(context, ref);
              } else {
                await turnOffLocationSharing(ref);
              }
            }

            return Column(
              children: [
                InfoRow(
                  leading: const IconBubble(Icons.location_on_rounded),
                  title: 'Share my location',
                  subtitle: settings.shareLocation
                      ? 'Your connections can see you on the map while HUSS is open.'
                      : 'Off. Nobody can see where you are. You choose when to turn it on.',
                  trailing: LabeledSwitch(
                    label: 'Share my location',
                    value: settings.shareLocation,
                    onChanged: toggle,
                  ),
                  onTap: () => toggle(!settings.shareLocation),
                ),
                if (settings.shareLocation)
                  InfoRow(
                    leading: IconBubble(
                      Icons.my_location_rounded,
                      color: AppColors.textMuted,
                    ),
                    title: 'Exact spot',
                    subtitle: settings.preciseLocation
                        ? 'They see exactly where you are.'
                        : 'They only see the area, about 1 km wide. Turn this on for a more accurate dot.',
                    trailing: LabeledSwitch(
                      label: 'Share my exact spot',
                      value: settings.preciseLocation,
                      onChanged: settings.setPreciseLocation,
                    ),
                    onTap: () =>
                        settings.setPreciseLocation(!settings.preciseLocation),
                  ),
              ],
            );
          },
        ),
        InfoRow(
          leading: IconBubble(Icons.block_rounded, color: AppColors.textMuted),
          title: 'Blocked people',
          trailing: chevron,
          divider: false,
          onTap: () => context.push(Routes.blocked),
        ),
        const SectionLabel('Your data'),
        InfoRow(
          leading: const IconBubble(Icons.download_rounded),
          title: 'Export my data',
          subtitle: isOnline(ref)
              ? 'Saves your profile, connections and HUSS history as a file you choose where to send. No passwords.'
              : 'Needs a connection',
          trailing: isOnline(ref) ? chevron : null,
          onTap: isOnline(ref) ? () => _export(context, ref) : null,
        ),
        InfoRow(
          leading: IconBubble(
            Icons.delete_forever_rounded,
            color: AppColors.error,
          ),
          title: 'Delete my account',
          titleColor: AppColors.error,
          subtitle: isOnline(ref)
              ? 'Removes your profile, connections and settings for good'
              : 'Needs a connection',
          divider: false,
          onTap: isOnline(ref) ? () => _delete(context, ref) : null,
        ),
      ],
    );
  }
}
