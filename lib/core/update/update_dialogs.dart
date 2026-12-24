import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../widgets/ui.dart';
import 'update_checker.dart';

/// One look for every update dialog: a round icon, a display title, a short
/// message and full-width buttons.
class HussDialog extends StatelessWidget {
  const HussDialog({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.child,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconBubble(icon, size: 64),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: displayStyle(26)),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ],
              if (child != null) ...[const SizedBox(height: 20), child!],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 22),
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  SizedBox(width: double.infinity, child: actions[i]),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "HUSS 1.0.3 is ready". Resolves to true for Update, false for Later.
Future<bool?> showUpdatePrompt(BuildContext context, UpdateInfo info) {
  return showDialog<bool>(
    context: context,
    builder: (context) => HussDialog(
      icon: Icons.system_update_rounded,
      title: 'HUSS ${info.version}',
      message: 'New Version!\nYour account and settings stay as they are.',
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Update now'),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Later'),
        ),
      ],
    ),
  );
}

/// Shown while the update downloads. [progress] is 0..1, or null while the size
/// is not known yet.
class UpdateProgressDialog extends StatelessWidget {
  const UpdateProgressDialog({
    super.key,
    required this.version,
    required this.progress,
  });

  final String version;
  final ValueListenable<double?> progress;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: HussDialog(
        icon: Icons.download_rounded,
        title: 'Getting HUSS $version',
        message: 'Keep HUSS open. Android will ask you to confirm in a moment.',
        child: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: value, minHeight: 10),
              ),
              const SizedBox(height: 10),
              Text(
                value == null ? 'Starting...' : '${(value * 100).round()}%',
                style: TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks the person to let HUSS install updates (an Android setting).
Future<bool?> showAllowUpdatesPrompt(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => HussDialog(
      icon: Icons.shield_outlined,
      title: 'Allow updates',
      message:
          'Android needs you to let HUSS install updates, once. Turn it on, '
          'come back, and tap Update again.',
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Open settings'),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Not now'),
        ),
      ],
    ),
  );
}

/// Update could not be downloaded in the app.
Future<void> showUpdateFailed(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => HussDialog(
      icon: Icons.cloud_off_rounded,
      title: 'Could not update',
      message: 'Check your connection and try again from Settings.',
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
