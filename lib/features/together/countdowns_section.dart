import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/text_limit.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/moments.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart';
import 'date_calendar_screen.dart' show monthNames;
import 'together_providers.dart';

/// "Today!", "Tomorrow", "in 12 days" or "3 days ago".
String countdownLabel(Countdown c, DateTime now) {
  final d = c.daysUntil(now);
  if (d == 0) return 'Today!';
  if (d == 1) return 'Tomorrow';
  if (d == -1) return 'Yesterday';
  return d > 0 ? 'in $d days' : '${-d} days ago';
}

/// The soonest countdown that has not passed, for the Together screen.
Countdown? nextCountdown(List<Countdown> all, DateTime now) {
  final sorted = [...all]..sort((a, b) => Countdown.bySoonest(a, b, now));
  return sorted.where((c) => c.daysUntil(now) >= 0).firstOrNull;
}

String _pretty(DateTime d) => '${monthNames[d.month - 1]} ${d.day}, ${d.year}';

/// The countdowns you share, with add, edit and delete.
class CountdownsSection extends ConsumerWidget {
  const CountdownsSection({super.key, required this.uid});

  final String uid;

  Future<void> _edit(BuildContext context, WidgetRef ref, Countdown? c) async {
    final all = ref.read(countdownsProvider(uid)).value ?? const [];
    if (c == null && all.length >= maxCountdowns) {
      showSnack(context, 'You can keep up to $maxCountdowns countdowns.');
      return;
    }
    final result = await showDialog<_Edit>(
      context: context,
      builder: (_) => _CountdownDialog(existing: c),
    );
    if (result == null || !context.mounted) return;
    final session = ref.read(sessionProvider);
    final repo = ref.read(momentsRepositoryProvider);
    final pair = pairIdFor(session, uid);
    try {
      if (result.delete && c != null) {
        await repo.deleteCountdown(pair, c.id);
      } else if (result.countdown != null) {
        await repo.saveCountdown(
          pair,
          result.countdown!,
          myUid: session.user?.uid ?? '',
        );
      }
    } catch (e) {
      if (context.mounted) {
        showSnack(
          context,
          e is AppFailure
              ? e.message
              : 'Something went wrong. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(todayProvider);
    final all = [...(ref.watch(countdownsProvider(uid)).value ?? const [])]
      ..sort((a, b) => Countdown.bySoonest(a, b, now));
    final online = isOnline(ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Countdowns'),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
            child: Text(
              'Count down to an anniversary, a birthday or the day you meet.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        for (final c in all)
          InfoRow(
            leading: IconBubble(c.kind.icon, color: AppColors.error),
            title: c.title,
            subtitle:
                '${_pretty(c.nextDate(now))}${c.yearly ? ' · every year' : ''}',
            trailing: Text(
              countdownLabel(c, now),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: c.daysUntil(now) < 0
                    ? AppColors.textMuted
                    : AppColors.accent,
              ),
            ),
            onTap: online ? () => _edit(context, ref, c) : null,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: OutlinedButton.icon(
            onPressed: online ? () => _edit(context, ref, null) : null,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a countdown'),
          ),
        ),
        if (!online) const OfflineHint(),
      ],
    );
  }
}

class _Edit {
  const _Edit({this.countdown, this.delete = false});

  final Countdown? countdown;
  final bool delete;
}

class _CountdownDialog extends StatefulWidget {
  const _CountdownDialog({this.existing});

  final Countdown? existing;

  @override
  State<_CountdownDialog> createState() => _CountdownDialogState();
}

class _CountdownDialogState extends State<_CountdownDialog> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late CountdownKind _kind = widget.existing?.kind ?? CountdownKind.anniversary;
  late bool _yearly = widget.existing?.yearly ?? _kind.repeatsYearly;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    final title = _title.text.trim();
    return AlertDialog(
      title: Text(widget.existing == null ? 'New countdown' : 'Edit countdown'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              maxLength: maxCountdownTitle,
              inputFormatters: const [TextLimit(maxCountdownTitle)],
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'What are you counting to?',
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final k in CountdownKind.values)
                  ChoiceChip(
                    label: Text(k.label),
                    selected: _kind == k,
                    onSelected: (_) => setState(() {
                      _kind = k;
                      _yearly = k.repeatsYearly;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(_pretty(_date)),
              onTap: _pickDate,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Repeats every year'),
              value: _yearly,
              onChanged: (v) => setState(() => _yearly = v),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _Edit(delete: true)),
            child: Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: title.isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  _Edit(
                    countdown: Countdown(
                      id: widget.existing?.id ?? '',
                      title: title,
                      day: DatePlan.dayKey(_date),
                      kind: _kind,
                      yearly: _yearly,
                    ),
                  ),
                ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
