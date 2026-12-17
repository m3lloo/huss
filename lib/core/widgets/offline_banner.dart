import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_colors.dart';

/// True while the phone has a network connection. Defaults to true if the
/// connectivity check is unavailable (for example in tests).
final onlineProvider = StreamProvider<bool>((ref) async* {
  bool online(List<ConnectivityResult> r) =>
      r.any((c) => c != ConnectivityResult.none);
  try {
    final c = Connectivity();
    yield online(await c.checkConnectivity());
    yield* c.onConnectivityChanged.map(online);
  } catch (_) {
    yield true;
  }
});

/// Shows "You are offline" above the app while there is no connection, so a
/// failed HUSS is never a mystery.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    // The same widgets in the same places whether online or not, so the app
    // underneath keeps its state when the banner appears.
    return Column(
      children: [
        AnimatedSize(
          duration: reducedMotion(context) ? Duration.zero : Motion.base,
          curve: Motion.curve,
          alignment: Alignment.topCenter,
          child: online
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: AppColors.warning,
                  child: SafeArea(
                    bottom: false,
                    child: Semantics(
                      liveRegion: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 16,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              size: 16,
                              color: AppColors.background,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'You are offline. HUSSing is paused.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.background,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !online,
            child: child,
          ),
        ),
      ],
    );
  }
}

/// Whether the phone has a connection right now (true while unknown).
bool isOnline(WidgetRef ref) => ref.watch(onlineProvider).value ?? true;

/// A quiet line that explains why something is switched off.
class OfflineHint extends StatelessWidget {
  const OfflineHint({
    super.key,
    this.text = 'No connection. Reconnect to continue.',
    this.center = true,
  });

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      mainAxisAlignment: center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.warning),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.warning,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
