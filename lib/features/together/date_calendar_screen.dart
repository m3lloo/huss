import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/space.dart';
import 'countdowns_section.dart';
import 'together_providers.dart';
import 'together_screen.dart';

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A month grid. Days with a date get a heart; tap any day to plan or open it.
class DateCalendarScreen extends ConsumerStatefulWidget {
  const DateCalendarScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<DateCalendarScreen> createState() => _DateCalendarScreenState();
}

class _DateCalendarScreenState extends ConsumerState<DateCalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  void _open(String day) =>
      context.push('${Routes.together}/${widget.uid}/dates/$day');

  @override
  Widget build(BuildContext context) {
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) {
        final async = ref.watch(datesProvider(widget.uid));
        return Scaffold(
          backgroundColor: AppColors.background,
          body: async.when(
            loading: () => const LoadingState(),
            error: (e, _) => ErrorState(
              message: e is AppFailure
                  ? e.message
                  : 'Could not load your dates.',
              onRetry: () => ref.invalidate(datesProvider(widget.uid)),
            ),
            data: (dates) {
              final byDay = {for (final d in dates) d.day: d};
              final prefix =
                  '${_month.year.toString().padLeft(4, '0')}-${_month.month.toString().padLeft(2, '0')}-';
              final thisMonth = dates
                  .where((d) => d.day.startsWith(prefix))
                  .toList();
              return ListView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewPaddingOf(context).bottom + 32,
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      8,
                      MediaQuery.paddingOf(context).top + 4,
                      8,
                      0,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                    child: Text(
                      'Date calendar',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous month',
                          onPressed: () => _shift(-1),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Text(
                            '${monthNames[_month.month - 1]} ${_month.year}',
                            textAlign: TextAlign.center,
                            style: displayStyle(22),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next month',
                          onPressed: () => _shift(1),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: MonthGrid(
                      month: _month,
                      marked: byDay.keys.toSet(),
                      today: ref.watch(todayProvider),
                      onTap: (d) => _open(DatePlan.dayKey(d)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: FilledButton.icon(
                      onPressed: () => _open(DatePlan.dayKey(DateTime.now())),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Plan a date'),
                    ),
                  ),
                  CountdownsSection(uid: widget.uid),
                  SectionLabel(
                    thisMonth.isEmpty
                        ? 'No dates this month'
                        : 'Dates in ${monthNames[_month.month - 1]}',
                  ),
                  for (final d in thisMonth)
                    InfoRow(
                      leading: IconBubble(
                        Icons.favorite_rounded,
                        color: AppColors.error,
                      ),
                      title: d.title.isEmpty ? 'Date' : d.title,
                      subtitle: [
                        '${monthNames[d.date.month - 1]} ${d.date.day}',
                        if (d.time.isNotEmpty) d.time,
                        if (d.place.isNotEmpty) d.place,
                      ].join(' · '),
                      trailing: chevron,
                      onTap: () => _open(d.day),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

/// The days of one month as a Monday-first grid.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.marked,
    required this.today,
    required this.onTap,
  });

  final DateTime month;

  /// `yyyy-MM-dd` keys that have a date.
  final Set<String> marked;
  final DateTime today;
  final ValueChanged<DateTime> onTap;

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// How many blank cells come before the 1st (Monday first).
  static int leadingBlanks(DateTime month) =>
      DateTime(month.year, month.month, 1).weekday - 1;

  static int daysIn(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  @override
  Widget build(BuildContext context) {
    final blanks = leadingBlanks(month);
    final days = daysIn(month);
    final cells = blanks + days;
    final rows = (cells / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (final w in _weekdays)
              Expanded(
                child: Center(
                  child: Text(
                    w,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(child: _cell(context, r * 7 + col - blanks + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int day, int days) {
    if (day < 1 || day > days) return const SizedBox(height: 52);
    final date = DateTime(month.year, month.month, day);
    final has = marked.contains(DatePlan.dayKey(date));
    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    return Semantics(
      button: true,
      label:
          '${monthNames[date.month - 1]} $day${has ? ', has a date' : ''}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onTap(date),
        child: SizedBox(
          height: 52,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: has ? AppColors.error.withValues(alpha: 0.16) : null,
                border: isToday
                    ? Border.all(color: AppColors.accent, width: 2)
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          fontWeight: has || isToday
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                  if (has)
                    Positioned(
                      bottom: 4,
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 11,
                        color: AppColors.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
