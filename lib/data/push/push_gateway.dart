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
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) return;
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
      if (res.statusCode != 200) {
        debugPrint('HUSS push gateway: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('HUSS push gateway failed: $e');
    }
  }
}
