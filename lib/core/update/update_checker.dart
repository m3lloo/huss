import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The GitHub repository that publishes releases ("owner/name"). The release
/// workflow sets it with `--dart-define=UPDATE_REPO=...`; local builds leave it
/// empty, which switches update checks off.
const updateRepo = String.fromEnvironment('UPDATE_REPO');

/// A newer version published as a GitHub release.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.notes,
    required this.apkUrl,
    required this.pageUrl,
    this.shaUrl = '',
  });

  final String version;
  final String notes;
  final String apkUrl;
  final String pageUrl;

  /// The `.sha256` file published next to the APK, or empty if there is none.
  final String shaUrl;
}

/// True when [latest] is a higher `major.minor.patch` than [current].
/// A leading `v` and any `+build` suffix are ignored.
bool isNewerVersion(String latest, String current) {
  List<int> parts(String v) {
    final core = v
        .trim()
        .replaceFirst(RegExp(r'^[vV]'), '')
        .split('+')
        .first
        .split('-')
        .first;
    final p = core.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    while (p.length < 3) {
      p.add(0);
    }
    return p;
  }

  final a = parts(latest);
  final b = parts(current);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

class UpdateCheckFailed implements Exception {
  const UpdateCheckFailed();
}

/// Reads the latest release of [repo] from the public GitHub API.
class UpdateChecker {
  UpdateChecker({http.Client? client, this.repo = updateRepo})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String repo;

  bool get enabled => repo.isNotEmpty;

  /// The latest release that has an APK, or `null` if there is none.
  /// Throws [UpdateCheckFailed] when GitHub cannot be reached.
  Future<UpdateInfo?> latest() async {
    if (!enabled) return null;
    final http.Response res;
    try {
      res = await _client
          .get(
            Uri.parse('https://api.github.com/repos/$repo/releases/latest'),
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const UpdateCheckFailed();
    }
    // 404 = no release yet (or a private repository): nothing to offer.
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) throw const UpdateCheckFailed();
    try {
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final assets = (j['assets'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      final apk = assets.where(
        (a) => (a['name'] as String? ?? '').toLowerCase().endsWith('.apk'),
      );
      if (apk.isEmpty) return null;
      final tag = (j['tag_name'] as String? ?? '').replaceFirst(
        RegExp(r'^[vV]'),
        '',
      );
      return UpdateInfo(
        version: tag,
        notes: (j['body'] as String? ?? '').trim(),
        apkUrl: apk.first['browser_download_url'] as String,
        pageUrl: j['html_url'] as String? ?? '',
        shaUrl:
            assets
                .where(
                  (a) => (a['name'] as String? ?? '').toLowerCase().endsWith(
                    '.apk.sha256',
                  ),
                )
                .map((a) => a['browser_download_url'] as String)
                .firstOrNull ??
            '',
      );
    } catch (_) {
      throw const UpdateCheckFailed();
    }
  }
}

/// What the app knows about updates right now.
class UpdateStatus {
  const UpdateStatus({required this.current, this.available});

  /// The installed version, such as "1.0.2".
  final String current;

  /// A newer release, or `null` when this is the latest.
  final UpdateInfo? available;
}

final updateCheckerProvider = Provider<UpdateChecker>((ref) => UpdateChecker());

/// Checks once, then keeps the answer. Refresh with `ref.invalidate`.
final updateStatusProvider = FutureProvider<UpdateStatus>((ref) async {
  final info = await PackageInfo.fromPlatform();
  final latest = await ref.read(updateCheckerProvider).latest();
  return UpdateStatus(
    current: info.version,
    available: latest != null && isNewerVersion(latest.version, info.version)
        ? latest
        : null,
  );
});

/// Fallback: opens the APK in the browser, which downloads it; tapping the
/// download starts the Android installer. The app normally installs updates
/// itself (see update_installer.dart).
Future<bool> downloadUpdate(UpdateInfo info) =>
    launchUrl(Uri.parse(info.apkUrl), mode: LaunchMode.externalApplication);
