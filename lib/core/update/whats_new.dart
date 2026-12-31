import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'update_checker.dart';
import 'update_dialogs.dart';

/// What one version brought, in words for whoever uses the app.
typedef Release = ({String version, String title, List<String> news});

/// Newest first. Every new version in `pubspec.yaml` gets an entry here:
/// test/whats_new_test.dart fails without it.
const releases = <Release>[
  (
    version: '1.6.0',
    title: 'Ten new movies',
    news: [
      'Ten new short movies in the cinema, starring the two of you.',
      'Scary, romance, drama, thriller, mystery, science fiction, survival '
          'and adventure.',
      'Watch any movie alone, except Jump Then Fall.',
      'A new opening, shouted by your own character.',
      'Films and rides stay together on a slow connection.',
      'From now on, HUSS tells you what is new after every update.',
    ],
  ),
];

/// What to tell somebody who runs [installed] and was last told about [seen]
/// (empty when never). On a [fresh] install nothing is news.
List<Release> newsSince(
  String seen,
  String installed, {
  required bool fresh,
  List<Release> all = releases,
}) => [
  if (seen.isNotEmpty || !fresh)
    for (final r in all)
      if (!isNewerVersion(r.version, installed) &&
          (seen.isEmpty || isNewerVersion(r.version, seen)))
        r,
];

/// Shown once after an update, with everything that came since the last one.
Future<void> showWhatsNew(BuildContext context, List<Release> news) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => HussDialog(
        icon: Icons.auto_awesome_rounded,
        title: "What's new",
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final r in news) ...[
              Text(
                '${r.title} (${r.version})',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final line in r.news)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        size: 14,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          line,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 15,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
