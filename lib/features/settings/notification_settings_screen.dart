import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/background_music.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';

import '../../core/widgets/ui.dart';
import 'sub_screen.dart';

/// Sound, vibration and quiet hours. Muting still delivers the notification,
/// silently, so nobody misses a HUSS.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  static String _fmt(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
  }

  Future<void> _pick(
    BuildContext context,
    AppSettings s, {
    required bool start,
  }) async {
    final current = start ? s.quietStart : s.quietEnd;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t == null) return;
    final minutes = t.hour * 60 + t.minute;
    s.update(
      quietStart: start ? minutes : null,
      quietEnd: start ? null : minutes,
    );
  }

  Future<void> _preview() async {
    HapticFeedback.mediumImpact();
    if (BackgroundMusic.instance.disabledForTests) return;
    final player = AudioPlayer();
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    player.onPlayerComplete.first.then((_) => player.dispose());
    await player.play(AssetSource('sounds/huss_huss_huss.mp3'));
  }

  Future<void> _permission(BuildContext context) async {
    try {
      final r = await FirebaseMessaging.instance.requestPermission();
      if (!context.mounted) return;
      showSnack(
        context,
        r.authorizationStatus == AuthorizationStatus.denied
            ? 'Notifications are off. Turn them on in Android Settings > Apps > HUSS.'
            : 'Notifications are on',
      );
    } catch (_) {
      if (context.mounted) {
        showSnack(context, 'Could not check notification permission.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    return SubScreen(
      title: 'Notifications and sound',
      padding: false,
      children: [
        ListenableBuilder(
          listenable: s,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Sound'),
              InfoRow(
                leading: const IconBubble(Icons.volume_up_rounded),
                title: 'HUSS sound',
                subtitle: 'Off = HUSSes still arrive, silently',
                trailing: LabeledSwitch(
                  label: 'HUSS sound',
                  value: s.soundEnabled,
                  onChanged: (v) => s.update(soundEnabled: v),
                ),
                onTap: () => s.update(soundEnabled: !s.soundEnabled),
              ),
              InfoRow(
                leading: const IconBubble(Icons.vibration_rounded),
                title: 'Vibration',
                subtitle: 'While the app is open',
                trailing: LabeledSwitch(
                  label: 'Vibration',
                  value: s.vibrationEnabled,
                  onChanged: (v) => s.update(vibrationEnabled: v),
                ),
                onTap: () => s.update(vibrationEnabled: !s.vibrationEnabled),
              ),
              InfoRow(
                leading: const IconBubble(Icons.play_arrow_rounded),
                title: 'Preview the sound',
                divider: false,
                onTap: _preview,
              ),
              const SectionLabel('Quiet hours'),
              InfoRow(
                leading: const IconBubble(Icons.bedtime_rounded),
                title: 'Quiet hours',
                subtitle: 'HUSSes arrive silently during this time',
                trailing: LabeledSwitch(
                  label: 'Quiet hours',
                  value: s.quietEnabled,
                  onChanged: (v) => s.update(quietEnabled: v),
                ),
                onTap: () => s.update(quietEnabled: !s.quietEnabled),
                divider: s.quietEnabled,
              ),
              if (s.quietEnabled) ...[
                InfoRow(
                  leading: const IconBubble(Icons.schedule_rounded),
                  title: 'From',
                  trailing: Text(
                    _fmt(s.quietStart),
                    style: displayStyle(18, color: AppColors.accent),
                  ),
                  onTap: () => _pick(context, s, start: true),
                ),
                InfoRow(
                  leading: const IconBubble(Icons.alarm_rounded),
                  title: 'Until',
                  divider: false,
                  trailing: Text(
                    _fmt(s.quietEnd),
                    style: displayStyle(18, color: AppColors.accent),
                  ),
                  onTap: () => _pick(context, s, start: false),
                ),
              ],
            ],
          ),
        ),
        const SectionLabel('Permission'),
        InfoRow(
          leading: const IconBubble(Icons.notifications_active_rounded),
          title: 'Check notification permission',
          trailing: chevron,
          divider: false,
          onTap: () => _permission(context),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Text(
            'Good to know: Android decides the volume, and Do Not Disturb and silent mode are '
            'respected. A phone that is off, offline or force-stopped gets the HUSS when it is back, '
            'if at all.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
