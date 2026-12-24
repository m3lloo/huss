import 'package:material_ui/material_ui.dart';

import 'space.dart';

/// Longest daily answer and countdown title, mirrored by the Firestore rules.
const maxDailyAnswer = 280;
const maxCountdownTitle = 40;
const maxCountdowns = 20;

/// One person's answer to a day's question (`spaces/{pairId}/daily/{day}_{uid}`).
@immutable
class DailyAnswer {
  const DailyAnswer({required this.day, required this.by, required this.text});

  final String day;
  final String by;
  final String text;

  static DailyAnswer? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    final day = map['day'];
    final by = map['by'];
    final text = map['answer'];
    if (day is! String || by is! String || text is! String) return null;
    return DailyAnswer(day: day, by: by, text: text);
  }
}

enum CountdownKind {
  anniversary('anniversary', 'Anniversary', Icons.favorite_rounded, true),
  birthday('birthday', 'Birthday', Icons.cake_rounded, true),
  meeting('meeting', 'Meeting up', Icons.flight_land_rounded, false),
  other('other', 'Other', Icons.star_rounded, false);

  const CountdownKind(this.id, this.label, this.icon, this.repeatsYearly);

  final String id;
  final String label;
  final IconData icon;

  /// Whether new countdowns of this kind start out repeating every year.
  final bool repeatsYearly;

  static CountdownKind fromId(String? id) =>
      values.firstWhere((k) => k.id == id, orElse: () => CountdownKind.other);
}

/// A day the two of you count down to (`spaces/{pairId}/countdowns/{id}`).
@immutable
class Countdown {
  const Countdown({
    required this.id,
    required this.title,
    required this.day,
    this.kind = CountdownKind.other,
    this.yearly = false,
  });

  final String id;
  final String title;

  /// `yyyy-MM-dd`.
  final String day;
  final CountdownKind kind;

  /// Comes round again every year (anniversaries, birthdays).
  final bool yearly;

  DateTime get date => DatePlan.parseDay(day) ?? DateTime(1970);

  /// The day this counts down to: the next occurrence if it repeats yearly
  /// (today counts), otherwise the date itself.
  DateTime nextDate(DateTime now) {
    final d = date;
    final today = DateTime(now.year, now.month, now.day);
    if (!yearly || !d.isBefore(today)) return d;
    var next = DateTime(today.year, d.month, d.day);
    if (next.isBefore(today)) next = DateTime(today.year + 1, d.month, d.day);
    return next;
  }

  /// Whole days from today to [nextDate]. Negative once a one-off date passed.
  int daysUntil(DateTime now) {
    final a = DateTime.utc(now.year, now.month, now.day);
    final n = nextDate(now);
    return DateTime.utc(n.year, n.month, n.day).difference(a).inDays;
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'date': day,
    'kind': kind.id,
    'yearly': yearly,
  };

  static Countdown? fromMap(String id, Map<String, dynamic> map) {
    final title = map['title'];
    final day = map['date'];
    if (title is! String || day is! String || DatePlan.parseDay(day) == null) {
      return null;
    }
    return Countdown(
      id: id,
      title: title,
      day: day,
      kind: CountdownKind.fromId(map['kind'] as String?),
      yearly: map['yearly'] == true,
    );
  }

  /// Soonest first; one-off dates that already passed go last.
  static int bySoonest(Countdown a, Countdown b, DateTime now) {
    final x = a.daysUntil(now);
    final y = b.daysUntil(now);
    if ((x < 0) != (y < 0)) return x < 0 ? 1 : -1;
    return x.abs().compareTo(y.abs());
  }
}
