import 'package:material_ui/material_ui.dart';

/// One game for the two of you, as the arcade sees it.
class TogetherGame {
  const TogetherGame(this.path, this.title, this.blurb, this.icon, this.color);

  /// Where it is, after `/together/<uid>/`.
  final String path;
  final String title, blurb;
  final IconData icon;
  final Color color;
}

const togetherGames = [
  TogetherGame(
    'sync',
    'Sync Tap',
    'Tap to the heartbeat, both at once',
    Icons.favorite_rounded,
    Color(0xFFFF5C84),
  ),
  TogetherGame(
    'ttt',
    'Hearts & Stars',
    'Tic-tac-toe, a turn each',
    Icons.grid_3x3_rounded,
    Color(0xFFF2A93B),
  ),
  TogetherGame(
    'memory',
    'Memory Match',
    'Find the pairs',
    Icons.style_rounded,
    Color(0xFF4FBF82),
  ),
  TogetherGame(
    'doodle',
    'Draw Together',
    'One shared page',
    Icons.brush_rounded,
    Color(0xFF4FB6F0),
  ),
  TogetherGame(
    'quiz',
    'Match Me',
    'Do your answers match?',
    Icons.quiz_rounded,
    Color(0xFF9B7BEA),
  ),
  TogetherGame(
    'roulette',
    'Date Roulette',
    'Spin for a date idea',
    Icons.casino_rounded,
    Color(0xFFFF8F7A),
  ),
];
