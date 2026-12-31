import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/huss_logic.dart';
import '../../domain/models/auth_user.dart';

/// Offers to bring a just-ended streak back by filling the one missed day.
/// Returns true if the streak was restored.
Future<bool> showStreakRestore(
  BuildContext context, {
  required String name,
  required int lost,
  required int restoresLeft,
  required bool online,
  required Future<void> Function() onRestore,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => StreakRestoreDialog(
      name: name,
      lost: lost,
      restoresLeft: restoresLeft,
      online: online,
      onRestore: onRestore,
    ),
  );
  return ok ?? false;
}

class StreakRestoreDialog extends StatefulWidget {
  const StreakRestoreDialog({
    super.key,
    required this.name,
    required this.lost,
    required this.restoresLeft,
    required this.online,
    required this.onRestore,
  });

  final String name;
  final int lost;
  final int restoresLeft;
  final bool online;
  final Future<void> Function() onRestore;

  @override
  State<StreakRestoreDialog> createState() => _StreakRestoreDialogState();
}

class _StreakRestoreDialogState extends State<StreakRestoreDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onRestore();
      if (!mounted) return;
      // Tapped away meanwhile: then a page would go with it. And something
      // else may have opened on top: leave that one.
      final mine = ModalRoute.of(context);
      if (mine == null || !mine.isActive) return;
      if (mine.isCurrent) {
        Navigator.pop(context, true);
      } else {
        Navigator.of(context).removeRoute(mine, true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is AppFailure
            ? e.message
            : 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.restoresLeft;
    final canRestore = left > 0 && widget.online && !_busy;
    return AlertDialog(
      scrollable: true,
      icon: Icon(
        Icons.local_fire_department_rounded,
        size: 40,
        color: AppColors.accent,
      ),
      title: Text('Your ${widget.lost} day streak ended'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You and ${widget.name} missed yesterday. Restore it to keep the '
            'streak going, as if you had both HUSSed.',
          ),
          const SizedBox(height: 16),
          Semantics(
            label: '$left of $maxStreakRestores restores left',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < maxStreakRestores; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.history_rounded,
                      size: 24,
                      color: i < left ? AppColors.accent : AppColors.border,
                    ),
                  ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '$left of $maxStreakRestores restores left',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            left == 0
                ? 'You have used all of them, so this streak cannot be restored.'
                : 'Each pair only gets $maxStreakRestores restores, ever. They are shared by you both.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          if (!widget.online && left > 0) ...[
            const SizedBox(height: 10),
            Text(
              'You are offline. Reconnect to restore.',
              style: TextStyle(color: AppColors.warning, fontSize: 13),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Let it go'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: canRestore ? _restore : null,
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Text('Restore streak'),
        ),
      ],
    );
  }
}
