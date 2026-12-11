import 'package:material_ui/material_ui.dart';

import 'user_profile.dart';

enum ConnectionStatus { pending, accepted }

/// One link between the signed-in user and another user, seen from my side.
@immutable
class Connection {
  const Connection({
    required this.id,
    required this.other,
    required this.status,
    required this.requestedByMe,
  });

  /// `smallerUid_largerUid`, so a pair can only ever have one document.
  final String id;
  final UserProfile other;
  final ConnectionStatus status;
  final bool requestedByMe;

  bool get isIncomingRequest =>
      status == ConnectionStatus.pending && !requestedByMe;
  bool get isSentRequest => status == ConnectionStatus.pending && requestedByMe;
  bool get isConnected => status == ConnectionStatus.accepted;

  static String pairId(String a, String b) =>
      a.compareTo(b) < 0 ? '${a}_$b' : '${b}_$a';
}
