import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the app could reach a configured Firebase project.
enum FirebaseStatus {
  /// `Firebase.initializeApp` succeeded.
  ready,

  /// No Firebase project is configured for this build yet (for example the
  /// `google-services.json` file has not been added).
  notConfigured,
}

/// Current Firebase status. Overridden in `main()` once initialisation ran.
final firebaseStatusProvider = Provider<FirebaseStatus>(
  (ref) => FirebaseStatus.notConfigured,
);

/// Tries to initialise Firebase and reports the honest result instead of
/// crashing the app when no project is configured.
Future<FirebaseStatus> initFirebase() async {
  try {
    final app = await Firebase.initializeApp().timeout(
      const Duration(seconds: 8),
    );
    debugPrint('HUSS Firebase: ready (project ${app.options.projectId})');
    return FirebaseStatus.ready;
  } catch (e) {
    debugPrint('HUSS Firebase: not configured ($e)');
    return FirebaseStatus.notConfigured;
  }
}
