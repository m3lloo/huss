import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../app/push_config.dart';

/// Asks the push gateway to deliver the notification for a HUSS that is already
/// saved in Firestore. The gateway checks the sender's sign-in token and the
/// event itself, so this call cannot be used to notify anyone arbitrarily.
/// Best effort: a failure never turns a successful HUSS into an error.
class PushGateway {
  const PushGateway();

  Future<void> notifyHuss(String eventId) =>
      _post('/huss', {'eventId': eventId});

  Future<void> notifyReaction(String hussId) =>
      _post('/reaction', {'hussId': hussId});

  /// [kind] is `request` (I asked) or `accepted` (I said yes).
  Future<void> notifyConnection(String connectionId, String kind) =>
      _post('/connection', {'connectionId': connectionId, 'kind': kind});

  Future<void> _post(String path, Map<String, String> payload) async {
    if (hussPushUrl.isEmpty) return;
    // The gateway pushes each event once and refuses old ones, so asking again
    // is harmless and only useful for a short while.
    await pushWithRetry(() async {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) return 200;
      final res = await http
          .post(
            Uri.parse('$hussPushUrl$path'),
            headers: {
              'authorization': 'Bearer $token',
              'content-type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));
      return res.statusCode;
    });
  }
}

/// Runs [post] until it gets an answer that will not change, waiting a little
/// longer each time. Never throws.
Future<bool> pushWithRetry(
  Future<int> Function() post, {
  List<Duration> waits = const [Duration(seconds: 2), Duration(seconds: 6)],
}) async {
  for (var i = 0; ; i++) {
    try {
      final status = await post();
      if (status == 200) return true;
      debugPrint('HUSS push gateway: $status');
      if (status < 500 && status != 429) return false;
    } catch (e) {
      debugPrint('HUSS push gateway failed: $e');
    }
    if (i >= waits.length) return false;
    await Future<void>.delayed(waits[i]);
  }
}
