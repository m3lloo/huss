import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/session.dart';
import '../../core/utils/shared_clock.dart';
import '../../core/responsive/responsive.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../settings/sub_screen.dart';

const _scheme = 'huss';

/// Shows my invite as a QR code. It holds only a random token that expires in
/// 10 minutes, never a password, a push token or any private data.
class MyQrScreen extends ConsumerStatefulWidget {
  const MyQrScreen({super.key});

  @override
  ConsumerState<MyQrScreen> createState() => _MyQrScreenState();
}

class _MyQrScreenState extends ConsumerState<MyQrScreen> {
  String? _token;
  DateTime? _expires;
  String? _error;
  bool _busy = true;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Not in initState itself: it sets state, which must wait for the first
    // frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _make());
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final e = _expires;
      if (_token != null && e != null && !e.isAfter(SharedClock.now())) {
        setState(() => _token = null); // expired: stop showing a dead code
      } else if (_token != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _make() async {
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null) return;
    setState(() {
      _error = null;
      _token = null;
      _expires = null;
      _busy = true;
    });
    try {
      final inv = await ref
          .read(connectionRepositoryProvider)
          .createInvite(uid);
      if (mounted) {
        setState(() {
          _token = inv.token;
          _expires = inv.expiresAt;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is AppFailure
              ? e.message
              : 'Could not make your QR code.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionProvider).profile;
    final left = _expires?.difference(SharedClock.now());
    final expired =
        _token == null && !_busy && _error == null && _expires != null;
    final secondsLeft = left == null ? 0 : left.inSeconds.clamp(0, 99999);
    final minutes = secondsLeft ~/ 60;
    final seconds = secondsLeft % 60;
    final online = isOnline(ref);
    return SubScreen(
      title: 'My QR code',
      children: [
        const SizedBox(height: 8),
        Center(
          child: Column(
            children: [
              Container(
                width: context.fluid(280),
                height: context.fluid(280),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.accent, width: 4),
                ),
                child: Center(
                  child: _token != null
                      ? Semantics(
                          label: 'QR code to connect with you on HUSS',
                          child: QrImageView(
                            data: '$_scheme://invite/$_token',
                            backgroundColor: Colors.transparent,
                            padding: const EdgeInsets.all(18),
                            errorCorrectionLevel: QrErrorCorrectLevel.M,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: Color(0xFF1B1F24),
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: Color(0xFF1B1F24),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: _busy
                              ? CircularProgressIndicator(
                                  color: AppColors.accent,
                                )
                              : Text(
                                  _error ??
                                      (expired
                                          ? 'This code expired.'
                                          : 'No code yet.'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF1B1F24),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              if (profile != null) ...[
                Text(profile.displayName, style: displayStyle(24)),
                const SizedBox(height: 2),
                Text(
                  '@${profile.username}',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
              const SizedBox(height: 10),
              if (_token != null)
                Tag(
                  'Expires in $minutes:${seconds.toString().padLeft(2, '0')}',
                  icon: Icons.timer_outlined,
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                onPressed: online && !_busy ? _make : null,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(_token == null ? 'Make a code' : 'New code'),
              ),
              if (!online)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'You are offline. Connect to make a code.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'A friend scans this in HUSS > People > Scan QR. The code stops working '
          'after 10 minutes. You can also give them your HUSS code '
          '${profile == null ? '' : '(${profile.hussCode}) '}to type in.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }
}

/// Scans someone's QR. Pops with their HUSS code so the Add Someone screen can
/// show their profile and the usual Add Connection button.
class ScanQrScreen extends ConsumerStatefulWidget {
  const ScanQrScreen({super.key});

  @override
  ConsumerState<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends ConsumerState<ScanQrScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    // Not [DetectionSpeed.noDuplicates]: a code seen while offline would never
    // be read again. [_refused] keeps the same one from being asked for twice.
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _handling = false;
  String? _message;

  /// The code that did not work, still in view, and from when it may be tried
  /// again. Never, if it is no good at all.
  ({String code, DateTime? again})? _refused;

  void _refuse(String code, {bool forGood = false}) => _refused = (
    code: code,
    again: forGood ? null : DateTime.now().add(const Duration(seconds: 4)),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fail(String message) async {
    if (!mounted) return;
    setState(() => _message = message);
    _handling = false;
    // Look again, so the next code is read as soon as it is in view.
    try {
      await _controller.start();
    } catch (_) {}
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (raw == null) return;
    if (_refused case final r? when r.code == raw) {
      if (r.again?.isAfter(DateTime.now()) ?? true) return;
    }
    final uri = Uri.tryParse(raw.trim());
    if (uri == null ||
        uri.scheme != _scheme ||
        uri.host != 'invite' ||
        uri.pathSegments.isEmpty) {
      _refuse(raw, forGood: true);
      setState(() => _message = 'That is not a HUSS code.');
      return;
    }
    if (!isOnline(ref)) {
      _refuse(raw);
      setState(() => _message = 'You are offline. Connect and try again.');
      return;
    }
    _handling = true;
    setState(() => _message = 'Looking them up...');
    try {
      await _controller.stop();
      final p = await ref
          .read(connectionRepositoryProvider)
          .resolveInvite(uri.pathSegments.first);
      if (!mounted) return;
      if (p == null) {
        _refuse(raw, forGood: true);
        await _fail('That code expired or is not valid. Ask for a new one.');
        return;
      }
      if (p.uid == ref.read(sessionProvider).user?.uid) {
        _refuse(raw, forGood: true);
        await _fail('That is your own QR code.');
        return;
      }
      context.pop(p.hussCode);
    } catch (e) {
      _refuse(raw);
      await _fail(e is AppFailure ? e.message : 'Could not read that code.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Scan QR',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              final on = state.torchState == TorchState.on;
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              return IconButton(
                tooltip: on ? 'Turn the light off' : 'Turn the light on',
                onPressed: _controller.toggleTorch,
                icon: Icon(
                  on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: on ? AppColors.accent : AppColors.textMuted,
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'HUSS needs camera access to scan. Allow it in Android Settings > Apps > HUSS > '
                  'Permissions, or type their HUSS code instead.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.text),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: context.fluid(250),
                height: context.fluid(250),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: AppColors.accent, width: 4),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: 24,
            child: IgnorePointer(
              child: Text(
                'Point at a HUSS QR code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_message != null)
            Positioned(
              left: 24,
              right: 24,
              bottom: 32,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
