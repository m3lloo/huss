import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/router.dart';
import '../../core/audio/background_music.dart';
import '../../core/notifications/push_service.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/models/huss_event.dart';
import 'double_huss.dart';

/// While the app is open, a HUSS that arrives plays HUSS HUSS HUSS and shows a
/// banner. When the app is closed the push gateway delivers a notification
/// instead (see `push_worker/`).
class HussReceiver extends ConsumerStatefulWidget {
  const HussReceiver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HussReceiver> createState() => _HussReceiverState();
}

class _HussReceiverState extends ConsumerState<HussReceiver> {
  StreamSubscription<HussEvent>? _sub;
  StreamSubscription<RemoteMessage>? _openSub;

  @override
  void initState() {
    super.initState();
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid != null) {
      _sub = ref
          .read(hussRepositoryProvider)
          .watchIncoming(uid)
          .listen(
            _onHuss,
            onError: (Object e) => debugPrint('HUSS receive error: $e'),
          );
      _setUpPush(uid);
      ref.read(appSettingsProvider).bindAccount(uid);
    }
  }

  /// Registers this phone for pushes and opens Activity when a HUSS
  /// notification is tapped (app in background or fully closed).
  Future<void> _setUpPush(String uid) async {
    if (BackgroundMusic.instance.disabledForTests) return;
    try {
      _openSub = FirebaseMessaging.onMessageOpenedApp.listen(_openFrom);
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _openFrom(initial);
      await PushService.instance.register(uid);
    } catch (e) {
      debugPrint('HUSS push setup failed: $e');
    }
  }

  /// Tapping the notification opens HUSS Received for that sender (or Activity
  /// if the message carries no sender).
  void _openFrom(RemoteMessage m) {
    if (!mounted) return;
    final from = m.data['from'];
    final router = GoRouter.of(context);
    if (m.data['type'] == 'reaction') {
      router.go(Routes.activity);
      return;
    }
    if (m.data['type'] == 'connection') {
      router.go(Routes.connections);
      return;
    }
    if (from is String && from.isNotEmpty) {
      router.go(Routes.activity);
      router.push('${Routes.received}/$from');
    } else {
      router.go(Routes.activity);
    }
  }

  @override
  void dispose() {
    _openSub?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _onHuss(HussEvent e) async {
    if (!mounted) return;
    final settings = ref.read(appSettingsProvider);
    final now = DateTime.now();
    if (settings.shouldVibrate(now)) HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accent,
          duration: const Duration(seconds: 4),
          content: Text(
            e.note.isEmpty
                ? '${e.other.displayName} HUSSed you!'
                : '${e.other.displayName} HUSSed you: ${e.note}',
            style: TextStyle(
              color: AppColors.background,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    final mine = ref.read(sessionProvider).profile?.avatar;
    if (ref.read(doubleHussProvider).noteReceived(e.other.uid, now) &&
        mine != null &&
        mounted) {
      showDoubleHuss(
        context,
        mine: mine,
        theirs: e.other.avatar,
        theirName: e.other.displayName,
      );
    }
    if (BackgroundMusic.instance.disabledForTests ||
        !settings.shouldPlaySound(now)) {
      return;
    }
    try {
      final player = AudioPlayer(
        playerId: 'huss_alert_${DateTime.now().microsecondsSinceEpoch}',
      );
      await player.setReleaseMode(ReleaseMode.release);
      await player.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
      player.onPlayerComplete.first.then((_) => player.dispose());
      await player.play(AssetSource('sounds/huss_huss_huss.mp3'));
    } catch (err) {
      debugPrint('HUSS alert sound failed: $err');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
