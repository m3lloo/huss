import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/ui.dart';
import '../../domain/huss_logic.dart';
import '../../domain/models/huss_event.dart';

/// The HUSSes that came in while nobody was looking.
class MissedHusses {
  const MissedHusses(this.events, {this.more = false});

  final List<HussEvent> events;

  /// There were even more than these.
  final bool more;

  MissedHusses and(List<HussEvent> others, {bool more = false}) =>
      MissedHusses([...events, ...others], more: more || this.more);

  String times(int n) => more ? '$n+' : '$n';
}

/// Somebody is being told how many HUSSes came in, until this is done.
Future<void>? tellingMissed;

/// Other dialogs wait for this, so the count is never covered up.
Future<void> missedHussesTold() async {
  if (tellingMissed case final telling?) await telling;
}

/// "Mia HUSSed you 50x!", once, instead of fifty sounds and banners. Counts on
/// while it is open. Resolves to the page to open next, if any.
Future<String?> showMissedHusses(
  BuildContext context,
  ValueNotifier<MissedHusses> missed,
) => showDialog<String>(
  context: context,
  builder: (context) => ValueListenableBuilder(
    valueListenable: missed,
    builder: (context, m, _) => _MissedDialog(m),
  ),
);

class _MissedDialog extends StatelessWidget {
  const _MissedDialog(this.missed);

  final MissedHusses missed;

  @override
  Widget build(BuildContext context) {
    final people = tallyHusses(missed.events);
    final top = people.first;
    final alone = people.length == 1;
    final title = alone
        ? '${top.from.displayName} HUSSed you ${missed.times(top.count)}x!'
        : 'You got ${missed.times(missed.events.length)} HUSSes!';
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (alone)
                ExcludeSemantics(
                  child: IdleBlockyCharacter(
                    height: 150,
                    config: top.from.avatar,
                  ),
                ),
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: displayStyle(26),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                alone && top.note.isNotEmpty
                    ? '"${top.note}"'
                    : 'While you were away',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 15),
              ),
              if (!alone) ...[
                const SizedBox(height: 14),
                for (final p in people.take(5))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        AvatarBadge(config: p.from.avatar, size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            p.from.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${p.count}x',
                          style: displayStyle(20, color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: () => Navigator.pop(
                    context,
                    alone
                        ? '${Routes.received}/${top.from.uid}'
                        : Routes.activity,
                  ),
                  child: Text(alone ? 'HUSS back' : 'See them all'),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
