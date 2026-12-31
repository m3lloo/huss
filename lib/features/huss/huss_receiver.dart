import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/router.dart';
import '../../core/audio/background_music.dart';
import '../../core/audio/huss_sound.dart';
import '../../core/notifications/push_service.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/models/huss_event.dart';
import 'double_huss.dart';
import 'missed_huss_dialog.dart';

/// While the app is open, a HUSS that arrives plays HUSS HUSS HUSS and shows a
/// banner. When the app is closed the push gateway delivers a notification
/// instead (see `push_worker/`), and the next time it opens all that came in
/// meanwhile are told at once: one sound, and how many there were.
class HussReceiver extends ConsumerStatefulWidget {
  const HussReceiver({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<HussReceiver> createState() => _HussReceiverState();
}

class _HussReceiverState extends ConsumerState<HussReceiver> {
  StreamSubscription<HussArrivals>? _sub;
  StreamSubscription<RemoteMessage>? _openSub;
  Timer? _again;
  late final AppLifecycleListener _life;

  /// What came in behind another app, to be told on the way back.
  final _waiting = <HussEvent>[];
  bool _waitingMore = false;

  /// What the open dialog is counting.
  ValueNotifier<MissedHusses>? _counting;

  /// Whose notification opened the app, and when.
  (String, DateTime)? _opened;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _onResume);
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid != null) {
      _listen(uid);
      _setUpPush(uid);
      ref.read(appSettingsProvider).bindAccount(uid);
    }
  }

  void _listen(String uid) {
    _sub?.cancel();
    _sub = ref
        .read(hussRepositoryProvider)
        .watchIncoming(uid, since: ref.read(appSettingsProvider).lastHuss(uid))
        .listen(
          (a) => _onArrivals(uid, a),
          onError: (Object e) {
            debugPrint('HUSS receive error: $e');
            _again?.cancel();
            _again = Timer(const Duration(seconds: 30), () {
              if (mounted) _listen(uid);
            });
          },
        );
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

  void _onResume() {
    _tellWaiting();
    // Notifications may just have been allowed in the settings of Android.
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null || BackgroundMusic.instance.disabledForTests) return;
    unawaited(PushService.instance.registerIfAllowed(uid));
  }

  /// Tapping the notification opens HUSS Received for that sender (or Activity
  /// if the message carries no sender).
  void _openFrom(RemoteMessage m) {
    if (!mounted) return;
    final from = m.data['sender'];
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
      _opened = (from, DateTime.now());
      router.go(Routes.activity);
      router.push('${Routes.received}/$from');
    } else {
      router.go(Routes.activity);
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _again?.cancel();
    _openSub?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  void _onArrivals(String uid, HussArrivals a) {
    if (!mounted) return;
    ref.read(appSettingsProvider).toldHuss(uid, a.upTo);
    if (a.events.isEmpty) return;
    // Behind another app the notification says it; do not say it twice.
    final life = WidgetsBinding.instance.lifecycleState;
    if (life == AppLifecycleState.paused || life == AppLifecycleState.hidden) {
      _waiting.addAll(a.events);
      _waitingMore = _waitingMore || a.more;
      return;
    }
    _tell(a.events, more: a.more, live: !a.missed);
  }

  void _tellWaiting() {
    if (!mounted || _waiting.isEmpty) return;
    final events = [..._waiting], more = _waitingMore;
    _waiting.clear();
    _waitingMore = false;
    _tell(events, more: more, live: false);
  }

  /// Says it once, however many there are.
  void _tell(List<HussEvent> events, {required bool more, required bool live}) {
    final now = DateTime.now();
    final one = events.length == 1 ? events.single : null;
    final opened = _opened;
    if (one != null &&
        opened != null &&
        opened.$1 == one.other.uid &&
        now.difference(opened.$2) < const Duration(seconds: 20)) {
      // Its notification was tapped: the screen it opened is all about it.
      _opened = null;
      return;
    }
    final settings = ref.read(appSettingsProvider);
    if (settings.shouldVibrate(now)) HapticFeedback.heavyImpact();
    if (settings.shouldPlaySound(now)) unawaited(HussSound.instance.play());

    final counting = _counting;
    if (counting != null) {
      counting.value = counting.value.and(events, more: more);
    } else if (one == null) {
      unawaited(_showCount(MissedHusses(events, more: more)));
    } else {
      _showBanner(one);
      if (live) _checkDouble(one, now);
    }
  }

  Future<void> _showCount(MissedHusses missed) async {
    final counting = _counting = ValueNotifier(missed);
    final told = Completer<void>();
    tellingMissed = told.future;
    String? to;
    try {
      // It can be there before the first screen is.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      to = await showMissedHusses(context, counting);
    } finally {
      _counting = null;
      tellingMissed = null;
      told.complete();
    }
    if (to == null || !mounted) return;
    unawaited(GoRouter.of(context).push(to));
  }

  void _showBanner(HussEvent e) {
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
  }

  void _checkDouble(HussEvent e, DateTime now) {
    final mine = ref.read(sessionProvider).profile?.avatar;
    if (!ref.read(doubleHussProvider).noteReceived(e.other.uid, now) ||
        mine == null) {
      return;
    }
    showDoubleHuss(
      context,
      mine: mine,
      theirs: e.other.avatar,
      theirName: e.other.displayName,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
