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
    this.note = '',
  });

  final String id;
  final UserProfile other;
  final bool sentByMe;
  final DateTime createdAt;

  /// A short message sent along with the HUSS. Empty when there is none.
  final String note;
}

/// HUSSes that arrived for me since the last time.
@immutable
class HussArrivals {
  const HussArrivals(
    this.events,
    this.upTo, {
    this.missed = false,
    this.more = false,
  });

  /// Oldest first. Empty when it is only about [upTo].
  final List<HussEvent> events;

  /// When the newest one was sent, by the server's clock. Everything up to here
  /// has been told; ask for what comes after it the next time.
  final DateTime upTo;

  /// They came while the app was closed.
  final bool missed;

  /// There were too many to count them all.
  final bool more;
}
