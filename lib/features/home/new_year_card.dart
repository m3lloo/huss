import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/background_music.dart';
import '../../core/theme/new_year.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/fireworks.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';
import '../together/world/world_ui.dart' show Press;

const _night = [Color(0xFF0C1130), Color(0xFF232A63), Color(0xFF4A3A7E)];
const _gold = Color(0xFFFFD76E);

/// What there is left to wait for, or the wish itself.
String newYearLine([DateTime? now]) {
  final left = NewYear.nights(now);
  return switch (left) {
    0 => 'May it be your best one yet',
    1 => 'Tonight at midnight',
    _ => '$left nights to go',
  };
}

/// At the top of Home around New Year. A tap sets off the fireworks.
class NewYearCard extends StatelessWidget {
  const NewYearCard({super.key, required this.mine, this.theirs});

  final AvatarConfig mine;
  final AvatarConfig? theirs;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
    child: Press(
      label: '${NewYear.greeting()}. ${newYearLine()}. Watch the fireworks',
      onTap: () => unawaited(showNewYear(context, mine: mine, theirs: theirs)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: _night),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: Fireworks(count: 3)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            NewYear.greeting(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: displayStyle(19).copyWith(color: _gold),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            newYearLine(),
                            style: const TextStyle(
                              color: Color(0xFFE8E6FF),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.celebration_rounded, color: _gold),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The fireworks are on the screen, however they came there.
bool newYearOpen = false;

/// The whole screen full of fireworks, with the two of us under them.
Future<void> showNewYear(
  BuildContext context, {
  required AvatarConfig mine,
  AvatarConfig? theirs,
}) async {
  if (newYearOpen) return;
  newYearOpen = true;
  HapticFeedback.mediumImpact();
  unawaited(BackgroundMusic.instance.suit('song_auld'));
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close the fireworks',
    pageBuilder: (context, _, _) => _NewYearNight(mine: mine, theirs: theirs),
    transitionBuilder: (context, a, _, child) =>
        FadeTransition(opacity: a, child: child),
  );
}

class _NewYearNight extends StatefulWidget {
  const _NewYearNight({required this.mine, this.theirs});

  final AvatarConfig mine;
  final AvatarConfig? theirs;

  @override
  State<_NewYearNight> createState() => _NewYearNightState();
}

class _NewYearNightState extends State<_NewYearNight> {
  /// Looks again now and then: at midnight it has begun.
  Timer? _look;
  bool _here = NewYear.here();

  @override
  void initState() {
    super.initState();
    _look = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_here == NewYear.here()) return;
      HapticFeedback.mediumImpact();
      setState(() => _here = NewYear.here());
    });
  }

  @override
  void dispose() {
    _look?.cancel();
    newYearOpen = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void close() => Navigator.of(context).pop();
    return Material(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: close,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _night,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Fireworks(count: 8),
              SafeArea(
                minimum: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final tall = (box.maxHeight * .34).clamp(90.0, 280.0);
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Happy New Year!',
                              textAlign: TextAlign.center,
                              style: displayStyle(34).copyWith(color: _gold),
                            ),
                            Text(
                              '${NewYear.year()}',
                              textAlign: TextAlign.center,
                              style: displayStyle(66)
                                  .copyWith(color: Colors.white),
                            ),
                            Text(
                              newYearLine(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFE8E6FF),
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final a in [widget.mine, ?widget.theirs])
                                  Flexible(
                                    child: IdleBlockyCharacter(
                                      height: tall,
                                      config: a,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            FilledButton(
                              onPressed: close,
                              style: FilledButton.styleFrom(
                                backgroundColor: _gold,
                                foregroundColor: const Color(0xFF14173A),
                              ),
                              child: const Text('Happy New Year!'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
