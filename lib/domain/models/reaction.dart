import 'package:material_ui/material_ui.dart';

/// The five ways to answer a HUSS. Each has an icon, never an emoji.
enum ReactionKind {
  hussBack('huss_back', 'HUSS back', Icons.replay_rounded),
  laugh('laugh', 'Haha', Icons.sentiment_very_satisfied_rounded),
  eyes('eyes', 'Seen', Icons.visibility_rounded),
  fire('fire', 'Fire', Icons.local_fire_department_rounded),
  bruh('bruh', 'Bruh', Icons.sentiment_dissatisfied_rounded);

  const ReactionKind(this.id, this.label, this.icon);

  /// Stored in Firestore; the rules accept only these ids.
  final String id;
  final String label;
  final IconData icon;

  static ReactionKind? fromId(String? id) {
    for (final k in values) {
      if (k.id == id) return k;
    }
    return null;
  }
}

/// One reaction to one HUSS. A person can react to a given HUSS only once.
@immutable
class Reaction {
  const Reaction({
    required this.hussId,
    required this.fromUid,
    required this.toUid,
    required this.kind,
  });

  final String hussId;
  final String fromUid;
  final String toUid;
  final ReactionKind kind;
}
