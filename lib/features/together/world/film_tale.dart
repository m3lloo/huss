part of 'films.dart';

// What the short movies share. Each has its own file, and in it its shots, the
// faces, its own props, its places and its poster.

/// The sky, the ground and the back wall of a kind of scene. [wall] is the id of
/// a prop of the film's own that ends in `wall`, or empty out of doors.
class _Light {
  const _Light(
    this.top,
    this.low,
    this.ground,
    this.ground2, {
    this.wall = '',
    this.wallZ = -3.6,
    this.dark = false,
    this.stars = 0,
  });

  final int top, low;
  final int? ground, ground2;
  final String wall;
  final double wallZ, stars;
  final bool dark;
}

/// A shot of a short movie. [act] is told who is speaking.
FilmShot _taleShot({
  required _Light light,
  required double seconds,
  required Shot from,
  required Shot to,
  required Moment Function(double t, AvatarConfig a, AvatarConfig b, String who)
  act,
  List<On> set = const [],
  List<FilmLine> lines = const [],
  List<FilmLine> chat = const [],
  double gloom = 0,
  double nerves = 0,
  double soft = .7,
  bool rain = false,
  double Function(double t)? shade,
  double Function(double t)? flash,
  _Road? road,
  String title = '',
  String kicker = '',
}) => FilmShot(
  seconds: seconds,
  top: light.top,
  low: light.low,
  ground: light.ground,
  ground2: light.ground2,
  dark: light.dark,
  stars: light.stars,
  set: [if (light.wall.isNotEmpty) On(light.wall, 0, light.wallZ), ...set],
  from: from,
  to: to,
  lines: lines,
  chat: chat,
  gloom: gloom,
  nerves: nerves,
  soft: soft,
  rain: rain,
  shade: shade,
  flash: flash,
  road: road,
  title: title,
  kicker: kicker,
  play: (t, a, b) => act(t, a, b, _lineAt(lines, t)?.who ?? ''),
);

/// The two standing side by side and looking our way, she on his left.
List<Actor> _pairUp(
  AvatarConfig a,
  AvatarConfig b,
  double t,
  String who, {
  double x = 0,
  double z = .4,
  double gap = 1.5,
  double turn = 0,
  double nod = 0,
  double wrap = 0,
}) => [
  _stands(a, x - gap / 2, z, .25, t, talk: who == 'a', turn: turn, nod: nod),
  _stands(
    b,
    x + gap / 2,
    z,
    -.25,
    t,
    talk: who == 'b',
    turn: -turn,
    nod: nod,
    wrap: wrap,
    seed: 2,
  ),
];

/// Letters five dots high, row by row from the top.
const _dots = {
  'A': ['010', '101', '111', '101', '101'],
  'E': ['111', '100', '110', '100', '111'],
  'F': ['111', '100', '110', '100', '100'],
  'I': ['111', '010', '010', '010', '111'],
  'M': ['10001', '11011', '10101', '10001', '10001'],
  'N': ['10001', '11001', '10101', '10011', '10001'],
  'O': ['111', '101', '101', '101', '111'],
  'R': ['110', '101', '110', '101', '101'],
  'S': ['111', '100', '111', '001', '111'],
  'T': ['111', '010', '010', '010', '010'],
  'U': ['101', '101', '101', '101', '111'],
  'Y': ['101', '101', '010', '010', '010'],
  ' ': ['00', '00', '00', '00', '00'],
};

/// [rows] painted on a wall at [z], the first one [y] up, [dot] metres a dot.
/// [shown] from 0 to 1 writes it out, letter after letter.
Body _painted(
  List<String> rows,
  double y,
  double z, {
  double dot = .09,
  double shown = 1,
  Color color = const Color(0xFFB3262E),
}) {
  final polys = <Poly>[];
  var left = (shown * rows.join().length).floor();
  for (final (r, row) in rows.indexed) {
    final letters = [for (var i = 0; i < row.length; i++) _dots[row[i]]!];
    var x = -(letters.fold(-1, (n, l) => n + l.first.length + 1)) * dot / 2;
    for (final letter in letters) {
      if (left-- <= 0) break;
      for (final (down, line) in letter.indexed) {
        for (var n = 0; n < line.length; n++) {
          if (line[n] != '1') continue;
          final px = x + n * dot, py = y - (r * 7 + down) * dot;
          addBox(
            polys,
            V3(px, py, z),
            V3(px + dot, py + dot, z + .03),
            color,
            finish: Finish.flat,
          );
        }
      }
      x += (letter.first.length + 1) * dot;
    }
  }
  return Body(polys);
}

/// The places of the short movies: each answers for its own shots only.
final _talePlaces = <_Place? Function(FilmShot s)>[
  _treasurePlace,
  _percentPlace,
  _housePlace,
  _tablePlace,
  _lettersPlace,
  _passengerPlace,
  _lightPlace,
  _showPlace,
  _leftPlace,
  _distancePlace,
];
