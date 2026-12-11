import 'package:material_ui/material_ui.dart';

import 'user_profile.dart';

/// One HUSS sent from one user to another, seen from my side.
@immutable
class HussEvent {
  const HussEvent({
    required this.id,
    required this.other,
    required this.sentByMe,
    required this.createdAt,
  });

  final String id;
  final UserProfile other;
  final bool sentByMe;
  final DateTime createdAt;
}
