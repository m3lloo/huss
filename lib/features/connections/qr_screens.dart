import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';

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
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _make();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final e = _expires;
      if (e != null && !e.isAfter(DateTime.now())) {
        setState(() => _token = null); // expired: stop showing a dead code
      } else {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final left = _expires?.difference(DateTime.now());
    final minutes = left == null ? 0 : left.inMinutes;
    final seconds = left == null ? 0 : left.inSeconds % 60;
    return SubScreen(
      title: 'My QR code',
      children: [
        const SizedBox(height: 8),
        Center(
          child: Column(
            children: [
              SizedBox(
                width: 260,
                height: 260,
                child: _token == null
                    ? Center(
                        child: _error != null
                            ? Text(_error!, textAlign: TextAlign.center)
                            : left != null && left.isNegative
                            ? const Text(
                                'This code expired.',
                                textAlign: TextAlign.center,
                              )
                            : CircularProgressIndicator(
                                color: AppColors.accent,
                              ),
                      )
                    : Semantics(
                        label: 'QR code to connect with you on HUSS',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: QrImageView(
                            data: '$_scheme://invite/$_token',
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.all(18),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                _token == null
                    ? ''
                    : 'Expires in $minutes:${seconds.toString().padLeft(2, '0')}',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: isOnline(ref) ? _make : null,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('New code'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'A friend scans this in HUSS > People > Scan QR. The code stops working after '
          '10 minutes.',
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
  bool _handling = false;
  String? _message;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handling) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (raw == null) return;
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != _scheme ||
        uri.host != 'invite' ||
        uri.pathSegments.isEmpty) {
      setState(() => _message = 'That is not a HUSS code.');
      return;
    }
    _handling = true;
    try {
      final p = await ref
          .read(connectionRepositoryProvider)
          .resolveInvite(uri.pathSegments.first);
      if (!mounted) return;
      if (p == null) {
        setState(
          () => _message =
              'That code expired or is not valid. Ask for a new one.',
        );
        _handling = false;
        return;
      }
      context.pop(p.hussCode);
    } catch (e) {
      if (mounted) {
        setState(
          () => _message = e is AppFailure
              ? e.message
              : 'Could not read that code.',
        );
      }
      _handling = false;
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
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: _onDetect,
            errorBuilder: (context, error) => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'HUSS needs camera access to scan. Allow it in Android Settings > Apps > HUSS > '
                  'Permissions, or type their HUSS code instead.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: AppColors.accent, width: 4),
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
