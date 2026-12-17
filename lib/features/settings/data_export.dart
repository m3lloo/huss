import 'dart:convert';

import '../../domain/models/auth_user.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/huss_event.dart';
import '../../domain/models/user_profile.dart';

/// Everything the person can already see about themselves, as readable JSON.
/// It holds no passwords or device tokens, and only the other people's names
/// and usernames, never their email or location.
String buildDataExport({
  required AuthUser user,
  required UserProfile profile,
  required List<Connection> connections,
  required List<HussEvent> events,
  required DateTime now,
}) {
  String? iso(DateTime? t) => t?.toUtc().toIso8601String();
  final data = {
    'exportedAt': iso(now),
    'account': {'uid': user.uid, 'email': user.email},
    'profile': {
      'username': profile.username,
      'displayName': profile.displayName,
      'hussCode': profile.hussCode,
      'status': profile.status,
      'joinedAt': iso(profile.joinedAt),
    },
    'connections': [
      for (final c in connections)
        {
          'username': c.other.username,
          'displayName': c.other.displayName,
          'status': c.status.name,
          'requestedByMe': c.requestedByMe,
        },
    ],
    'hussEvents': [
      for (final e in events)
        {
          'with': e.other.username,
          'direction': e.sentByMe ? 'sent' : 'received',
          'at': iso(e.createdAt),
        },
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(data);
}
