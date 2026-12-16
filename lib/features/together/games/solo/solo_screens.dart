import 'package:material_ui/material_ui.dart';

import '../../../../domain/solo_logic.dart';
import 'solo_games.dart';
import 'solo_shell.dart';

/// One solo game as the hub and the router see it.
class SoloEntry {
  const SoloEntry({
    required this.game,
    required this.path,
    required this.icon,
    required this.color,
    required this.blurb,
    required this.howTo,
    required this.play,
  });

  final SoloGame game;
  final String path;
  final IconData icon;
  final Color color;

  /// One line for the list.
  final String blurb;
  final String howTo;
  final Widget Function(SoloRun run) play;

  Widget build(String uid) => SoloShell(
    uid: uid,
    game: game,
    icon: icon,
    color: color,
    howTo: howTo,
    playBuilder: (context, run) => play(run),
  );
}

final soloRoutes = <SoloEntry>[
  SoloEntry(
    game: SoloGame.heartCatch,
    path: 'heart-catch',
    icon: Icons.shopping_basket_rounded,
    color: const Color(0xFFFF5C84),
    blurb: 'Catch falling hearts, dodge the broken ones',
    howTo: 'Drag to slide the basket. Hearts are 1 point, stars are 5. Broken hearts cost a life. 45 seconds.',
    play: (run) => HeartCatchGame(run: run),
  ),
  SoloEntry(
    game: SoloGame.popHearts,
    path: 'pop-hearts',
    icon: Icons.touch_app_rounded,
    color: const Color(0xFFFF8F7A),
    blurb: 'Tap the hearts before they hide',
    howTo: 'Tap hearts as they pop up. Golden ones are worth 5. Storm clouds take 2 points away. 30 seconds.',
    play: (run) => PopHeartsGame(run: run),
  ),
  SoloEntry(
    game: SoloGame.memoryRush,
    path: 'memory-rush',
    icon: Icons.bolt_rounded,
    color: const Color(0xFF4FBF82),
    blurb: 'Six pairs against the clock',
    howTo:
        'Find all six pairs. Fewer flips and a faster time score more points.',
    play: (run) => MemoryRushGame(run: run),
  ),
  SoloEntry(
    game: SoloGame.love2048,
    path: 'love-2048',
    icon: Icons.grid_view_rounded,
    color: const Color(0xFFB69CFF),
    blurb: 'Swipe and merge matching hearts',
    howTo: 'Swipe to slide every tile. Two matching numbers merge into one. Cash out any time to keep your points.',
    play: (run) => Love2048Game(run: run),
  ),
];
