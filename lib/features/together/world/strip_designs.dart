import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// What a photo strip can look like: the curtain behind the two of you and the
// paper it is printed on. Strips in the gallery remember both by name, so a name
// must never change.

enum Weave {
  stripes,
  dots,
  hearts,
  checks,
  stars,
  sunset,
  clouds,
  petals,
  confetti,
}

/// The curtain in the booth.
class Backdrop {
  const Backdrop(
    this.name,
    this.a,
    this.b,
    this.paper, {
    this.weave = Weave.stripes,
    this.dark = false,
  });
  final String name;

  /// The cloth and what is on it, and the colour that goes with it on paper.
  final Color a, b, paper;
  final Weave weave;

  /// Whether the light is dimmed too.
  final bool dark;
}

const backdrops = [
  Backdrop(
    'Bubblegum',
    Color(0xFFFFB3D1),
    Color(0xFFFFD6E6),
    Color(0xFFFF6FA8),
  ),
  Backdrop('Sky', Color(0xFFA9DCF7), Color(0xFFD9F1FD), Color(0xFF3F8FD0)),
  Backdrop('Honey', Color(0xFFFFDD8A), Color(0xFFFFF0C4), Color(0xFFE39A1F)),
  Backdrop('Mint', Color(0xFFA8E6CF), Color(0xFFDDF6EB), Color(0xFF2F9E77)),
  Backdrop(
    'Midnight',
    Color(0xFF2B2F66),
    Color(0xFF453C86),
    Color(0xFF15183A),
    dark: true,
  ),
  Backdrop(
    'Sweethearts',
    Color(0xFFFFE9EF),
    Color(0xFFFF9DB8),
    Color(0xFFE0457B),
    weave: Weave.hearts,
  ),
  Backdrop(
    'Polka dots',
    Color(0xFFC9B6F5),
    Color(0xFFF1EAFF),
    Color(0xFF7A55D0),
    weave: Weave.dots,
  ),
  Backdrop(
    'Picnic',
    Color(0xFFFFF7F2),
    Color(0xFFE8505B),
    Color(0xFFC9323E),
    weave: Weave.checks,
  ),
  Backdrop(
    'Clouds',
    Color(0xFF8CCBF2),
    Color(0xFFFFFFFF),
    Color(0xFF3F8FD0),
    weave: Weave.clouds,
  ),
  Backdrop(
    'Blossoms',
    Color(0xFFDDEFF7),
    Color(0xFFFFA9C6),
    Color(0xFFD9578A),
    weave: Weave.petals,
  ),
  Backdrop(
    'Sunset',
    Color(0xFFFFA45E),
    Color(0xFF8A4FA8),
    Color(0xFFB8458A),
    weave: Weave.sunset,
  ),
  Backdrop(
    'Starry night',
    Color(0xFF141A44),
    Color(0xFFFFE08A),
    Color(0xFF26307A),
    weave: Weave.stars,
    dark: true,
  ),
  Backdrop(
    'Party',
    Color(0xFFFFF4D6),
    Color(0xFFFF8FC8),
    Color(0xFFE07A1F),
    weave: Weave.confetti,
  ),
];

Backdrop curtainNamed(String name) =>
    backdrops.firstWhere((b) => b.name == name, orElse: () => backdrops.first);

const _mix = [
  Color(0xFFFF6FA8),
  Color(0xFF4FB6F0),
  Color(0xFFFFC23D),
  Color(0xFF5CC98F),
  Color(0xFF9B7BEA),
];

Paint _ink(Color c) => Paint()..color = c;

void _heart(Canvas canvas, Offset at, double size, Color c, [double turn = 0]) {
  final s = size / 2;
  final p = Path()
    ..moveTo(0, s * .95)
    ..cubicTo(-s * 1.5, -s * .1, -s * .9, -s * 1.15, 0, -s * .4)
    ..cubicTo(s * .9, -s * 1.15, s * 1.5, -s * .1, 0, s * .95)
    ..close();
  _turned(canvas, at, turn, () => canvas.drawPath(p, _ink(c)));
}

void _star(Canvas canvas, Offset at, double size, Color c, [double turn = 0]) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final r = size / 2 * (i.isEven ? 1 : .45), a = -math.pi / 2 + i * .2 * _pi;
    final q = Offset(math.cos(a) * r, math.sin(a) * r);
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  _turned(canvas, at, turn, () => canvas.drawPath(p..close(), _ink(c)));
}

const _pi = math.pi;

void _flower(
  Canvas canvas,
  Offset at,
  double size,
  Color petal,
  Color heart, [
  double turn = 0,
]) => _turned(canvas, at, turn, () {
  final paint = _ink(petal), r = size * .26;
  for (var i = 0; i < 5; i++) {
    final a = i * .4 * _pi - _pi / 2;
    canvas.drawCircle(Offset(math.cos(a), math.sin(a)) * r, r * .82, paint);
  }
  canvas.drawCircle(Offset.zero, r * .55, _ink(heart));
});

void _turned(Canvas canvas, Offset at, double turn, VoidCallback draw) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn);
  draw();
  canvas.restore();
}

/// Spots all over [size], [step] apart and a little out of line. Always the same
/// ones, so a strip looks the same each time it is opened.
Iterable<(Offset, double)> _scatter(Size size, double step, int seed) sync* {
  final r = math.Random(seed);
  for (var y = step / 2; y < size.height + step / 2; y += step) {
    for (var x = step / 2; x < size.width + step / 2; x += step) {
      yield (
        Offset(
          x + (r.nextDouble() - .5) * step * .7,
          y + (r.nextDouble() - .5) * step * .7,
        ),
        r.nextDouble(),
      );
    }
  }
}

/// Rows of spots, every other row half a step along.
Iterable<Offset> _rows(Size size, double step) sync* {
  for (var j = 0; (j - .5) * step * .8 < size.height; j++) {
    for (var x = j.isEven ? step / 2 : 0.0; x <= size.width + 1; x += step) {
      yield Offset(x, step * .4 + j * step * .8);
    }
  }
}

void _checks(Canvas canvas, Size size, double step, Color c) {
  final half = _ink(c.withValues(alpha: .42));
  for (var x = 0.0; x < size.width; x += step * 2) {
    canvas.drawRect(Rect.fromLTWH(x, 0, step, size.height), half);
  }
  for (var y = 0.0; y < size.height; y += step * 2) {
    canvas.drawRect(Rect.fromLTWH(0, y, size.width, step), half);
  }
}

void _confetti(Canvas canvas, Size size, double step, int seed) {
  for (final (at, k) in _scatter(size, step, seed)) {
    final c = _ink(_mix[(k * 997).floor() % _mix.length]), s = step * .2;
    _turned(canvas, at, k * 6, () {
      k > .5
          ? canvas.drawRect(
              Rect.fromCenter(center: Offset.zero, width: s * 1.5, height: s),
              c,
            )
          : canvas.drawCircle(Offset.zero, s * .6, c);
    });
  }
}

/// The curtain [b] over all of [size].
void paintCurtain(Canvas canvas, Size size, Backdrop b) {
  final all = Offset.zero & size, u = size.width / 9;
  canvas.drawRect(all, _ink(b.a));
  switch (b.weave) {
    case Weave.stripes:
      for (var i = 0; i < 9; i += 2) {
        canvas.drawRect(Rect.fromLTWH(i * u, 0, u, size.height), _ink(b.b));
      }
    case Weave.dots:
      for (final p in _rows(size, u * 1.1)) {
        canvas.drawCircle(p, u * .24, _ink(b.b));
      }
    case Weave.hearts:
      for (final (i, p) in _rows(size, u * 1.2).indexed) {
        _heart(canvas, p, u * (i.isEven ? .62 : .42), b.b);
      }
    case Weave.checks:
      _checks(canvas, size, u / 2, b.b);
    case Weave.stars:
      for (final (at, k) in _scatter(size, u * .8, 4)) {
        k > .62
            ? _star(canvas, at, u * (.2 + k * .3), b.b, k)
            : canvas.drawCircle(at, u * .04, _ink(const Color(0xB3FFFFFF)));
      }
      final moon = Offset(size.width * .87, size.height * .18);
      canvas
        ..drawCircle(moon, u * .55, _ink(const Color(0xFFFFF3CF)))
        ..drawCircle(moon - Offset(u * .24, u * .12), u * .48, _ink(b.a));
    case Weave.sunset:
      canvas
        ..drawRect(
          all,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [b.b, const Color(0xFFFF7E8A), b.a],
            ).createShader(all),
        )
        ..drawCircle(
          Offset(size.width * .84, size.height * .5),
          u * 1.05,
          _ink(const Color(0xFFFFE3A0)),
        );
      for (var i = 0; i < 4; i++) {
        final y = size.height * (.66 + i * .09);
        canvas.drawRect(
          Rect.fromLTWH(0, y, size.width, size.height * .09),
          _ink(
            Color.lerp(
              const Color(0xFF6C4FA6),
              const Color(0xFFFF8A78),
              i / 4,
            )!,
          ),
        );
      }
    case Weave.clouds:
      for (final (i, (x, y)) in const [
        (.12, .2),
        (.5, .1),
        (.88, .26),
        (.06, .62),
        (.95, .7),
      ].indexed) {
        final at = Offset(size.width * x, size.height * y);
        final s = u * (i.isEven ? .52 : .42), white = _ink(b.b);
        canvas
          ..drawCircle(at, s, white)
          ..drawCircle(at + Offset(-s, s * .3), s * .7, white)
          ..drawCircle(at + Offset(s * 1.05, s * .25), s * .75, white);
      }
    case Weave.petals:
      for (final (at, k) in _scatter(size, u * 1.15, 9)) {
        _flower(
          canvas,
          at,
          u * (.45 + k * .4),
          b.b,
          const Color(0xFFFFE08A),
          k,
        );
      }
    case Weave.confetti:
      _confetti(canvas, size, u * .7, 5);
  }
}

/// The paper of a strip.
class StripPaper {
  const StripPaper(
    this.name,
    this.ground,
    this.soft, {
    this.ink,
    this.under,
    this.mat,
    this.tilt = 0,
    this.panel = false,
    this.tape = false,
  });
  final String name;
  final Color ground;

  /// The colour of the names, else that of the curtain, and of the day.
  final Color? ink;
  final Color soft;

  /// What is printed on it, under the photos.
  final void Function(Canvas canvas, Size size, Backdrop back)? under;

  /// An edge round each photo.
  final Color? mat;

  /// How crooked they are stuck on, and whether with tape.
  final double tilt;
  final bool tape;

  /// Whether the names need a clear patch to stand on.
  final bool panel;
}

const stripPapers = [
  StripPaper('Classic', Color(0xFFFFFFFF), Color(0xFF8A8494), under: _classic),
  StripPaper(
    'Film roll',
    Color(0xFF17151C),
    Color(0xFFA9A3B5),
    ink: Color(0xFFFFFFFF),
    under: _film,
  ),
  StripPaper(
    'Hearts',
    Color(0xFFFFE3EE),
    Color(0xFFB0708A),
    ink: Color(0xFFD93A72),
    under: _hearts,
    mat: Color(0xFFFFFFFF),
  ),
  StripPaper(
    'Scrapbook',
    Color(0xFFDDBF93),
    Color(0xFF7A5936),
    ink: Color(0xFF4E3117),
    under: _kraft,
    mat: Color(0xFFFFFFFF),
    tilt: .016,
    tape: true,
  ),
  StripPaper(
    'Starlight',
    Color(0xFF1B2150),
    Color(0xFFB9C0EE),
    ink: Color(0xFFFFE08A),
    under: _starlight,
  ),
  StripPaper(
    'Love letter',
    Color(0xFFFFF8EA),
    Color(0xFF8A7F6C),
    ink: Color(0xFF2F5FA8),
    under: _letter,
  ),
  StripPaper(
    'Garden',
    Color(0xFFE5F6E8),
    Color(0xFF5E8A6C),
    ink: Color(0xFF2B7F55),
    under: _garden,
    mat: Color(0xFFFFFFFF),
  ),
  StripPaper(
    'Rainbow',
    Color(0xFFFFFFFF),
    Color(0xFF7D7492),
    ink: Color(0xFF6A4BC3),
    under: _rainbow,
    mat: Color(0xFFFFFFFF),
    panel: true,
  ),
  StripPaper(
    'Comic',
    Color(0xFFFFD84A),
    Color(0xFF3A3320),
    ink: Color(0xFF17151C),
    under: _comic,
    mat: Color(0xFF17151C),
    panel: true,
  ),
  StripPaper(
    'Seaside',
    Color(0xFFD8F1FA),
    Color(0xFF4C7F98),
    ink: Color(0xFF1F6A8E),
    under: _sea,
    mat: Color(0xFFFFFFFF),
    panel: true,
  ),
  StripPaper(
    'Gingham',
    Color(0xFFFFFBF7),
    Color(0xFF9A6A6E),
    ink: Color(0xFFC9323E),
    under: _gingham,
    mat: Color(0xFFFFFFFF),
    panel: true,
  ),
  StripPaper(
    'Birthday',
    Color(0xFFFFFDF6),
    Color(0xFF8A8494),
    ink: Color(0xFFE0457B),
    under: _birthday,
    panel: true,
  ),
];

StripPaper paperNamed(String name) => stripPapers.firstWhere(
  (p) => p.name == name,
  orElse: () => stripPapers.first,
);

/// Spots down both edges of the strip.
Iterable<(int, Offset)> _edges(Size size, double step, [double x = 18]) sync* {
  var i = 0;
  for (var y = step / 2; y < size.height; y += step) {
    yield (i, Offset(x, y));
    yield (i + 1, Offset(size.width - x, y + step / 2));
    i++;
  }
}

void _classic(Canvas canvas, Size size, Backdrop back) =>
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 14), _ink(back.paper));

void _film(Canvas canvas, Size size, Backdrop back) {
  final hole = _ink(const Color(0xFFEFEAE0));
  for (var y = 14.0; y < size.height - 20; y += 44) {
    for (final x in [8.0, size.width - 28]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 20, 26),
          const Radius.circular(5),
        ),
        hole,
      );
    }
  }
}

void _hearts(Canvas canvas, Size size, Backdrop back) {
  for (final (i, at) in _edges(size, 52)) {
    _heart(
      canvas,
      at,
      i.isEven ? 24 : 15,
      i % 3 == 0 ? const Color(0xFFFF5C8D) : const Color(0xFFFFA3C2),
      i.isEven ? -.25 : .25,
    );
  }
}

void _kraft(Canvas canvas, Size size, Backdrop back) {
  for (final (at, k) in _scatter(size, 26, 3)) {
    _turned(
      canvas,
      at,
      k * 6,
      () => canvas.drawRect(
        const Rect.fromLTWH(-4, 0, 8, 1.4),
        _ink(k > .5 ? const Color(0x33FFFFFF) : const Color(0x335B3A1E)),
      ),
    );
  }
}

void _starlight(Canvas canvas, Size size, Backdrop back) {
  for (final (at, k) in _scatter(size, 34, 8)) {
    canvas.drawCircle(at, 1 + k * 1.6, _ink(const Color(0x99FFFFFF)));
  }
  for (final (i, at) in _edges(size, 74)) {
    _star(canvas, at, i.isEven ? 24 : 14, const Color(0xFFFFD35C), i * .4);
  }
}

void _letter(Canvas canvas, Size size, Backdrop back) {
  final ring = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRect((Offset.zero & size).deflate(18));
  canvas
    ..save()
    ..clipPath(ring);
  final span = size.width + size.height;
  for (var i = 0; i * 30 < span; i++) {
    if (i.isOdd) continue;
    final x = i * 30.0;
    canvas.drawPath(
      Path()
        ..moveTo(x, 0)
        ..lineTo(x + 30, 0)
        ..lineTo(x + 30 - size.height, size.height)
        ..lineTo(x - size.height, size.height)
        ..close(),
      _ink(i % 4 == 0 ? const Color(0xFFE2525E) : const Color(0xFF3F73BF)),
    );
  }
  canvas.restore();
  // Sealed with a heart.
  final seal = Offset(size.width - 62, size.height - 62);
  canvas.drawCircle(seal, 22, _ink(const Color(0xFFC9323E)));
  _heart(canvas, seal, 22, const Color(0xFFFFD9DD));
}

void _garden(Canvas canvas, Size size, Backdrop back) {
  for (final (i, at) in _edges(size, 58, 17)) {
    if (i.isEven) {
      _flower(
        canvas,
        at,
        30,
        _mix[(i ~/ 2) % _mix.length],
        const Color(0xFFFFF3CF),
        i * .3,
      );
    } else {
      for (final turn in [-.7, .7]) {
        _turned(
          canvas,
          at,
          turn,
          () => canvas.drawOval(
            const Rect.fromLTWH(-5, -20, 10, 20),
            _ink(const Color(0xFF7CC796)),
          ),
        );
      }
    }
  }
}

void _rainbow(Canvas canvas, Size size, Backdrop back) {
  const bands = [
    Color(0xFFFFB3BE),
    Color(0xFFFFD3A6),
    Color(0xFFFFF0A8),
    Color(0xFFBCEBC4),
    Color(0xFFB2DDF9),
    Color(0xFFD5C2F7),
  ];
  const w = 70.0;
  for (var i = 0; i * w < size.width + size.height; i++) {
    final x = i * w;
    canvas.drawPath(
      Path()
        ..moveTo(x, 0)
        ..lineTo(x + w + 1, 0)
        ..lineTo(x + w + 1 - size.height, size.height)
        ..lineTo(x - size.height, size.height)
        ..close(),
      _ink(bands[i % bands.length]),
    );
  }
}

void _comic(Canvas canvas, Size size, Backdrop back) {
  final dot = _ink(const Color(0xFFFF9A3D));
  for (final p in _rows(size, 20)) {
    canvas.drawCircle(p, 1.5 + 6.5 * p.dy / size.height, dot);
  }
}

void _sea(Canvas canvas, Size size, Backdrop back) {
  const r = 26.0;
  for (var j = 0; j * r * .8 < size.height + r; j++) {
    final y = j * r * .8;
    final c = Color.lerp(
      const Color(0xFFC6EAF7),
      const Color(0xFF6FBFDD),
      (y / size.height).clamp(0, 1),
    )!;
    for (var x = j.isEven ? 0.0 : r; x <= size.width + r; x += r * 2) {
      canvas
        ..drawCircle(Offset(x, y + r), r, _ink(c))
        ..drawCircle(
          Offset(x, y + r),
          r - 4,
          Paint()
            ..color = const Color(0x66FFFFFF)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
    }
  }
}

void _gingham(Canvas canvas, Size size, Backdrop back) =>
    _checks(canvas, size, 18, const Color(0xFFE8505B));

void _birthday(Canvas canvas, Size size, Backdrop back) {
  _confetti(canvas, size, 30, 11);
  // A string of flags along the top.
  for (var i = 0; i * 44 < size.width; i++) {
    final x = i * 44.0;
    canvas.drawPath(
      Path()
        ..moveTo(x + 4, 0)
        ..lineTo(x + 40, 0)
        ..lineTo(x + 22, 32)
        ..close(),
      _ink(_mix[i % _mix.length]),
    );
  }
}

/// The strip of tape that holds a photo of [width] by its top edge.
void paintTape(Canvas canvas, double width, int i) => _turned(
  canvas,
  Offset(width * (i.isEven ? .5 : .42), -2),
  i.isEven ? -.05 : .06,
  () => canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: 120, height: 26),
    _ink(const Color(0xB3FFF2B8)),
  ),
);
