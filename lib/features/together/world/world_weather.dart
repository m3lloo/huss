part of 'world_screen.dart';

// The weather around us: when it changes, and an umbrella when it rains. Close
// together, one of them is enough for two.

extension WorldWeather on WorldScreenState {
  bool get _pouring =>
      _weather.sky.rain > .5 && scene.level.outdoors && !_close;

  /// Every now and then it is something else. Not in the middle of anything.
  Future<void> _newWeather() async {
    final next = _weatherNow;
    if (next == _weather || !_free || _panel != null || _decorating) return;
    if (scene.level.dim) {
      _weather = next;
      return;
    }
    if (!await _blink(() => _weather = next) || !mounted) return;
    _say('${next.title}. ${next.line}');
    final song = next.song;
    if (scene.level.outdoors && song != null) {
      unawaited(BackgroundMusic.instance.suit(song));
    }
  }

  /// Under one umbrella: the same one of us holds it on both phones.
  bool get _sharing =>
      _theirLevel == scene.level.id &&
      _partner != Partner.asleep &&
      me.busy == null &&
      you.busy == null &&
      (me.pos - you.pos).distance < 1.9;

  void _tickUmbrellas(double dt, bool still) {
    final k = still ? 1.0 : 1 - math.exp(-dt * 6);
    final share = _pouring && _sharing;
    for (final w in [me, you]) {
      final hand = w.hands.right == null
          ? 0
          : w.hands.left == null
          ? 1
          : null;
      final mine = (w == me) == (_me.compareTo(widget.uid) < 0);
      final up =
          _pouring &&
          w.busy == null &&
          hand != null &&
          _gift == null &&
          (!share || mine || (w == me ? you : me).hands.full);
      // The hand it is in stays the same while it is up.
      if (up && w.umbrella == null) w.umbrella = hand;
      if (w.umbrella != null && w.hands[w.umbrella!] != null) w.umbrella = hand;
      w.opened += ((up ? 1 : 0) - w.opened) * k;
      if (!up && w.opened < .05) {
        w
          ..opened = 0
          ..umbrella = null;
      }
    }
    _under += ((share ? 1 : 0) - _under) * k;
  }

  List<Body> _umbrellas(Actor a, Actor? b) => [
    for (final (w, who, other, color) in [
      (me, a, b, 0xFFFF6F9C),
      (you, b, a, 0xFF5BB8F0),
    ])
      if (who != null && w.umbrella != null && w.opened > .1)
        umbrella(
          who,
          left: w.umbrella == 1,
          open: w.opened,
          color: Color(color),
          beside: other?.pos,
          share: other == null ? 0 : _under,
        ),
  ];
}

/// An umbrella in a hand of [who], [open] from 0 to 1. With [share] it is held
/// over whoever is [beside] them as well.
Body umbrella(
  Actor who, {
  required bool left,
  required double open,
  required Color color,
  V3? beside,
  double share = 0,
}) {
  final polys = <Poly>[];
  final palm = who.palm(left: left);
  final head = who.pos;
  final mid = beside == null
      ? head
      : head + (beside - head) * (.5 * share.clamp(0.0, 1.0));
  final top = V3(mid.x, who.pos.y + 3.12, mid.z);
  void pole(double w, double from, double to, Color c) => addBox(
    polys,
    V3(-w, from, -w),
    V3(w, to, w),
    c,
    place: (p) {
      final at = palm + (top - palm) * p.y;
      return V3(at.x + p.x, at.y, at.z + p.z);
    },
  );
  pole(.05, -.16, .02, const Color(0xFF6B4A2E));
  pole(.025, .02, 1.05, const Color(0xFFE8E4DA));
  final c = math.cos(who.facing), s = math.sin(who.facing);
  final pale = Color.lerp(color, const Color(0xFFFFFFFF), .55)!;
  // Wider for two, along the line between them.
  final r = (.35 + .8 * open) * (1 + .32 * share);
  for (final (k, y0, y1, tone) in [
    (1.0, 0.0, .13, color),
    (.72, .13, .27, pale),
    (.42, .27, .4, color),
    (.08, .4, .56, pale),
  ]) {
    final e = r * k, drop = (1 - open) * -.5 * k;
    addBox(
      polys,
      V3(-e, y0 + drop, -e),
      V3(e, y1 + drop, e),
      tone,
      bottom: true,
      place: (p) =>
          V3(top.x + p.x * c + p.z * s, top.y + p.y, top.z - p.x * s + p.z * c),
    );
  }
  return Body(polys);
}
