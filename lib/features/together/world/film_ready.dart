part of 'films.dart';

/// All that stands still in a shot, sorted for drawing.
typedef _Built = ({
  SolidTree? tree,
  List<Poly> far,
  List<_Glow> glows,
  List<Rect> shadows,
});

_Built _buildShot(FilmShot s) {
  final around = _Around.of(s);
  final sight = _Sight(s);
  return (
    tree: SolidTree.build([
      for (final o in s.set)
        for (final q in _stand(o))
          if (sight.sees(q)) q,
      for (final q in around.near)
        if (sight.sees(q)) q,
    ]),
    far: [
      for (final q in around.far)
        if (sight.sees(q)) q,
    ],
    glows: around.glows,
    shadows: around.shadows,
  );
}

/// What the camera gets to see during a shot, with some room to spare. The rest
/// need not be sorted and looked at sixty times a second.
class _Sight {
  _Sight(FilmShot s)
    : _cams = [
        for (var i = 0; i <= _n; i++)
          s.camera(s.seconds * i / _n).at(const Size(3.2, 1)),
      ];

  static const _n = 28;
  final List<SolidCamera> _cams;

  bool sees(Poly q) {
    final p = q.pts;
    for (final c in _cams) {
      final e = c.eye;
      // A camera moves less than this from one look to the next.
      if (q.n.dot(e) - q.d < -.7) continue;
      var left = true, right = true, over = true, under = true, back = true;
      for (var i = 0; i < p.length; i += 3) {
        final v = V3(p[i] - e.x, p[i + 1] - e.y, p[i + 2] - e.z);
        final depth = v.dot(c.forward);
        if (depth > -.6) back = false;
        final x = v.dot(c.right) * c.focal, y = v.dot(c.up) * c.focal;
        final d = math.max(depth, 0) * 1.12 + .8;
        if (x > -c.center.dx * d) left = false;
        if (x < c.center.dx * d) right = false;
        if (y < c.center.dy * d) over = false;
        if (y > -(1 - c.center.dy) * d) under = false;
      }
      if (!(left || right || over || under || back)) return true;
    }
    return false;
  }
}

/// How many faces a shot has, for the tests.
@visibleForTesting
(int still, int far, int moving) weightOf(FilmShot s, AvatarConfig a) {
  final eye = s.camera(s.seconds / 2).eye;
  final m = s.play(s.seconds / 2, a, a);
  var still = 0;
  SolidTree.visit(s._still.tree, eye, (_) => still++);
  return (
    still,
    s._still.far.length,
    m.actors.fold(0, (n, p) => n + p.faces(eye).length) +
        [
          ...m.bodies,
          ...?s._place?.moves?.call(1, s),
        ].fold(0, (n, b) => n + b.polys.length),
  );
}

/// How many of a shot's lines have a face to go with them, for the tests.
@visibleForTesting
int facesOf(FilmShot s) => _script[s]!.length;

/// Keeps the coming shots of a film ready, so a cut never makes the picture
/// stumble. The work is done beside the app, not in it.
class FilmReady {
  FilmReady(this.film);
  final Film film;
  bool _busy = false, _off = false;

  /// Gets the posters ready for the booth, one after the other.
  static Future<void> posters() async {
    for (final f in films) {
      final i = f.shots.indexOf(_posterOf(f));
      if (f.shots[i]._built != null) continue;
      try {
        final made = await _beside(f.id, i);
        f.shots[i]._built ??= made;
      } on Object {
        return;
      }
    }
  }

  static FilmShot _posterOf(Film f) => f.at(posterTime[f.id] ?? 20).$1;

  /// Call now and then with where the film is.
  void tick(double time) {
    if (_busy || _off) return;
    final shots = film.shots;
    final now = shots.indexOf(film.at(time).$1);
    // The photograph that is held up shows an earlier shot.
    final photo = film.told ? film.at(photoTime).$1 : null;
    final poster = _posterOf(film);
    for (final (i, s) in shots.indexed) {
      if (i >= now - 1 && i <= now + 3) continue;
      if (s != photo && s != poster) s._built = null;
    }
    for (var i = now; i <= now + 2 && i < shots.length; i++) {
      if (shots[i]._built == null) {
        _busy = true;
        unawaited(_make(film.id, i));
        return;
      }
    }
  }

  Future<void> _make(String id, int i) async {
    try {
      final made = await _beside(id, i);
      if (!_off) film.shots[i]._built ??= made;
    } on Object {
      // Then it is made when it is drawn, as it would be without this.
      _off = true;
    }
    _busy = false;
  }

  static Future<_Built> _beside(String id, int i) => Isolate.run(
    () => _buildShot(films.firstWhere((f) => f.id == id).shots[i]),
  );

  /// Whether the shot at [time] waits to be drawn.
  @visibleForTesting
  bool has(double time) => film.at(time).$1._built != null;

  void dispose() {
    _off = true;
    final poster = _posterOf(film);
    for (final s in film.shots) {
      if (s != poster) s._built = null;
    }
  }
}
