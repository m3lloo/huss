import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui.dart';
import 'sub_screen.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SubScreen(
      title: 'About HUSS',
      children: [
        const SizedBox(height: 8),
        Text('HUSS.', style: displayStyle(72, color: AppColors.accent)),
        Text('Make some noise.', style: displayStyle(22)),
        const SizedBox(height: 8),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snap) => Text(
            snap.hasData
                ? 'Version ${snap.data!.version} (${snap.data!.buildNumber})'
                : '',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
        const SizedBox(height: 16),
        InfoRow(
          leading: const IconBubble(Icons.description_rounded),
          title: 'Terms of Service',
          trailing: chevron,
          onTap: () => context.push('${Routes.legal}/terms'),
        ),
        InfoRow(
          leading: const IconBubble(Icons.shield_rounded),
          title: 'Privacy Policy',
          trailing: chevron,
          divider: false,
          onTap: () => context.push('${Routes.legal}/privacy'),
        ),
        const SizedBox(height: 24),
        Text(
          'HUSS is not affiliated with Roblox. Characters are original artwork.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.doc});

  final String doc;

  static const _terms = [
    (
      'Using HUSS',
      'HUSS lets you connect with people you know and send them a HUSS. Be kind. Do not use HUSS to harass anyone, and do not send HUSSes to people who asked you to stop. You can block anyone at any time.',
    ),
    (
      'Your account',
      'You are responsible for your account. You must be old enough to use online services where you live. We may remove accounts that abuse other people.',
    ),
    (
      'No guarantees',
      'HUSS is provided as is. Notifications depend on your phone, your network and Android settings, and may be delayed or not arrive.',
    ),
    (
      'Ending',
      'You can delete your account in Settings > Privacy at any time.',
    ),
  ];

  static const _privacy = [
    (
      'What we store',
      'Your username, display name, status, character, HUSS code, who you are connected to, the HUSSes you send and receive, who you blocked, your notification preferences, and your phone\'s notification address (a push token).',
    ),
    (
      'Our little world',
      'For each pair we store the coins, furniture, game scores and progress you share, and where each of you is in the little world while you are in it. Only the two of you can read it. Photo strips stay on your phone unless you share them.',
    ),
    (
      'Crash reports',
      'When the app crashes, a report with the error, the phone model and the app version goes to Google\'s Firebase Crashlytics so it can be fixed.',
    ),
    (
      'What we never show',
      'Your email address and push token are never shown to other people. Other people see your character, display name, username and status only if you connect.',
    ),
    (
      'How it is used',
      'To deliver HUSSes and notifications. Notifications go through Google\'s Firebase Cloud Messaging and a small relay that checks your sign-in before sending. We do not sell your data and do not show ads.',
    ),
    (
      'Deleting your data',
      'Settings > Privacy > Delete my account removes your profile, username, code, connections, blocks, settings, devices, location and the photos you added. HUSSes you sent remain in the other person\'s history without your name.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isTerms = doc == 'terms';
    final sections = isTerms ? _terms : _privacy;
    return SubScreen(
      title: isTerms ? 'Terms of Service' : 'Privacy Policy',
      children: [
        for (final (title, body) in sections) ...[
          Text(title, style: displayStyle(20)),
          const SizedBox(height: 6),
          Text(body, style: TextStyle(color: AppColors.textMuted, height: 1.4)),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
