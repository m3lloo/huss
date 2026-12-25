import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart';
import '../../../core/theme/new_year.dart';

// The weather in our little world. It is picked by the time alone, so it is the
// same on both phones without anybody having to say so.

/// One look of the sky and everything that comes out of it.
class Sky {
  const Sky(
    this.colors, {
    this.hills = const [0xA9CFC4, 0x86BE93],
    this.night = false,
    this.tint = 0xFFFFFF,
    this.cloud = 0xFFFFFF,
    this.clouds = 0,
    this.wind = 1,
    this.sun,
    this.moon,
    this.stars = 0,
    this.rain = 0,
    this.snow = 0,
    this.petals = 0,
    this.leaves = 0,
    this.fog = 0,
    this.lightning = false,
    this.rainbow = false,
    this.aurora = false,
    this.shooting = false,
    this.fireworks = false,
  });

  /// From straight up down to the horizon, and the hills there, the far ones
  /// first.
  final List<int> colors, hills;

  /// Dark outside, with the lamps on.
  final bool night;

  /// What colour the light gives to everything.
  final int tint;
  final int cloud;

  /// How much of each there is, 0 to 1.
  final double clouds, stars, rain, snow, petals, leaves, fog;
  final double wind;

  /// Where they stand: which way (0 is north), how high, and how big.
  final (double, double, double)? sun, moon;
  final bool lightning, rainbow, aurora, shooting, fireworks;
}

enum Weather {
  sunny(
    'Sunny',
    'Not a cloud that means it',
    Icons.wb_sunny_rounded,
    Sky(
      [0x5DB4EE, 0xA9DBF6, 0xE9F6FB],
      clouds: .35,
      sun: (.42, .17, .05),
      tint: 0xFFFDF6,
    ),
  ),
  sunrise(
    'Sunrise',
    'The day is just getting up',
    Icons.wb_twilight_rounded,
    Sky(
      [0x7FA8E0, 0xF8BFC4, 0xFFE9BE],
      hills: [0xC9A9BE, 0x93A88E],
      clouds: .45,
      cloud: 0xFFD9D2,
      sun: (.34, .05, .06),
      tint: 0xFFEBD9,
    ),
    song: 'song_morning',
  ),
  sunset(
    'Sunset',
    'Everything turns to gold',
    Icons.wb_twilight_rounded,
    Sky(
      [0x5C6FBE, 0xF58F7C, 0xFFD48A],
      hills: [0x9A6E92, 0x6F6B7E],
      clouds: .5,
      cloud: 0xFFB59A,
      sun: (-.3, .045, .066),
      tint: 0xFFD9BD,
    ),
    song: 'song_sunset',
  ),
  cloudy(
    'Cloudy',
    'Good weather for a walk',
    Icons.cloud_rounded,
    Sky(
      [0x9DB4C6, 0xC6D3DC, 0xE3E9EC],
      hills: [0xA8BDBB, 0x86AA91],
      clouds: 1,
      cloud: 0xF1F4F6,
      tint: 0xEDF1F5,
    ),
  ),
  rainy(
    'Rainy',
    'Rain on every roof',
    Icons.umbrella_rounded,
    Sky(
      [0x6E8596, 0x93A5B1, 0xB9C6CC],
      hills: [0x84999B, 0x688876],
      clouds: 1,
      cloud: 0xB4C0C9,
      rain: .75,
      tint: 0xCDD8E3,
    ),
    song: 'song_rain',
  ),
  storm(
    'Thunderstorm',
    'Stay close to somebody',
    Icons.thunderstorm_rounded,
    Sky(
      [0x2A3044, 0x444C62, 0x6C7486],
      hills: [0x434D60, 0x37454B],
      night: true,
      clouds: 1,
      cloud: 0x5A6277,
      rain: 1,
      wind: 3,
      lightning: true,
    ),
    song: 'song_rain',
  ),
  snowy(
    'Snowy',
    'Snow, on everything',
    Icons.ac_unit_rounded,
    Sky(
      [0xA9BFD2, 0xCFDCE6, 0xEFF4F7],
      hills: [0xD3DFE8, 0xE4ECF1],
      clouds: .9,
      cloud: 0xEDF2F6,
      snow: .8,
      tint: 0xF1F6FF,
    ),
    song: 'song_snow',
  ),
  foggy(
    'Foggy',
    'The far end of the street is gone',
    Icons.foggy,
    Sky(
      [0xC3CDD2, 0xD7DEE0, 0xE6EAEA],
      hills: [0xC6D0D0, 0xB4C4BE],
      fog: .8,
      tint: 0xF0F2F2,
    ),
  ),
  windy(
    'Windy',
    'Hold on to your hat',
    Icons.air_rounded,
    Sky(
      [0x6AAEDD, 0xB3D8EA, 0xEAF3F2],
      clouds: .8,
      wind: 7,
      leaves: 1,
      sun: (.42, .17, .045),
      tint: 0xFFFBEF,
    ),
  ),
  rainbow(
    'Rainbow',
    'It rained a moment ago',
    Icons.looks_rounded,
    Sky(
      [0x6DB9E8, 0xB9DFF0, 0xF3F6E6],
      clouds: .6,
      rain: .12,
      rainbow: true,
      tint: 0xFFFCF0,
    ),
  ),
  blossom(
    'Blossom rain',
    'Petals in your hair',
    Icons.local_florist_rounded,
    Sky(
      [0x9CC9EE, 0xF3D3E4, 0xFFEFF2],
      hills: [0xE6BFD0, 0x9CC8A0],
      clouds: .4,
      cloud: 0xFFF1F6,
      petals: 1,
      wind: 2,
      tint: 0xFFF3F5,
    ),
  ),
  starry(
    'Starry night',
    'More stars than anyone could count',
    Icons.nights_stay_rounded,
    Sky(
      [0x0A0F2B, 0x1E2350, 0x3F3A6E],
      hills: [0x2B2C55, 0x24284A],
      night: true,
      stars: 1,
      moon: (.5, .19, .032),
    ),
  ),
  fullMoon(
    'Full moon',
    'Bright enough to read by',
    Icons.brightness_2_rounded,
    Sky(
      [0x141B3E, 0x2C3767, 0x5A6596],
      hills: [0x39426E, 0x2C3558],
      night: true,
      stars: .4,
      clouds: .3,
      cloud: 0x6A76A4,
      moon: (.26, .14, .07),
      tint: 0xF2F5FF,
    ),
  ),
  shooting(
    'Shooting stars',
    'Quick, wish for something',
    Icons.auto_awesome_rounded,
    Sky(
      [0x080C26, 0x1A2150, 0x393D78],
      hills: [0x262A58, 0x1F2448],
      night: true,
      stars: 1,
      shooting: true,
    ),
    song: 'song_stars',
  ),
  aurora(
    'Northern lights',
    'The sky is dancing',
    Icons.waves_rounded,
    Sky(
      [0x07132B, 0x123A4E, 0x23565C],
      hills: [0x1D3B4C, 0x182E3E],
      night: true,
      stars: .8,
      aurora: true,
      tint: 0xE4FFF4,
    ),
    song: 'song_stars',
  ),
  rainyNight(
    'Rainy night',
    'Lamps in the puddles',
    Icons.umbrella_rounded,
    Sky(
      [0x10162C, 0x232B47, 0x3C4562],
      hills: [0x252C48, 0x1F2A3A],
      night: true,
      clouds: 1,
      cloud: 0x2F3856,
      rain: .75,
    ),
    song: 'song_rain',
  ),
  snowyNight(
    'Snowy night',
    'So quiet you can hear it land',
    Icons.ac_unit_rounded,
    Sky(
      [0x1B2445, 0x3A4570, 0x6B7599],
      hills: [0x5A658C, 0x6E7AA0],
      night: true,
      clouds: .7,
      cloud: 0x55608A,
      snow: .8,
    ),
    song: 'song_snow',
  ),
  fireworks(
    'Fireworks',
    'Happy New Year, you two',
    Icons.celebration_rounded,
    Sky(
      [0x070A22, 0x171B47, 0x3B3370],
      hills: [0x25264F, 0x1E2145],
      night: true,
      stars: .6,
      fireworks: true,
    ),
    song: 'song_auld',
  );

  const Weather(this.title, this.line, this.icon, this.sky, {this.song});

  final String title;

  /// Said when it comes.
  final String line;
  final IconData icon;
  final Sky sky;

  /// What sounds best with it.
  final String? song;

  bool get white => sky.snow > 0;

  /// How long one kind stays.
  static const slot = Duration(minutes: 15);

  /// Always this one: for pictures and tests.
  @visibleForTesting
  static Weather? always;

  /// The weather of the pair [pair] at [now]. Every kind comes once, in an order
  /// of its own, before any of them comes back.
  static Weather at(String pair, DateTime now) {
    final fixed = always;
    if (fixed != null) return fixed;
    // Midnight is when it is midnight here, also when the other phone is far
    // away. All else goes by the same clock on both.
    if (NewYear.midnight(now)) return fireworks;
    final all = [
      for (final w in values)
        if (w != fireworks) w,
      // Around New Year there is a lot more in the air.
      if (NewYear.season(now.toUtc())) ...[
        fireworks,
        snowy,
        fireworks,
        snowyNight,
      ],
    ];
    final n = now.millisecondsSinceEpoch ~/ slot.inMilliseconds;
    List<Weather> round(int r) {
      var h = 7 + r;
      for (final u in pair.codeUnits) {
        h = (h * 31 + u) & 0x3fffffff;
      }
      final random = math.Random(h);
      final left = [...all];
      // The same one twice in a row would look as if nothing happened, also
      // when the first two change places below.
      bool twice() =>
          left[0] == left[2] ||
          [for (var i = 1; i < left.length; i++) left[i] == left[i - 1]]
              .contains(true);
      do {
        left.shuffle(random);
      } while (twice());
      return left;
    }

    final r = n ~/ all.length, today = round(r);
    final i = n % all.length;
    // Nor from one round to the next.
    if (i < 2 && today.first == round(r - 1).last) {
      return today[1 - i];
    }
    return today[i];
  }
}

Color _c(int v, [double a = 1]) =>
    Color(0xFF000000 | v).withValues(alpha: a.clamp(0.0, 1.0));

/// Numbers that look random but never change.
double _dice(int i, int k) {
  final x = math.sin(i * 127.1 + k * 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

/// Draws a [Weather]: first the sky, later what falls through the air.
class WeatherPaint {
  WeatherPaint(
    this.weather,
    this.cam,
    this.size, {
    required this.yaw,
    required this.time,
    this.calm = false,
  }) : line =
           cam.center.dy -
           math.tan(math.asin(-cam.forward.y.clamp(-1.0, 1.0))) * cam.focal;

  final Weather weather;
  final SolidCamera cam;
  final Size size;
  final double yaw, time;

  /// Without flashes and streaks.
  final bool calm;

  /// Where the sky meets the ground.
  final double line;

  Sky get sky => weather.sky;

  /// Where something in the sky is in the picture, or null when it is behind.
  Offset? _up(double way, double high) {
    final d = math.atan2(math.sin(yaw - way), math.cos(yaw - way));
    if (d.abs() > 1.25) return null;
    return Offset(
      cam.center.dx + math.tan(d) * cam.focal,
      line - high * cam.focal,
    );
  }

  /// The colours of the sky, and with [open] all that is up there.
  void behind(Canvas canvas, {required bool open}) {
    final rect = Offset.zero & size;
    final end = (line / size.height).clamp(.02, 1.0);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final c in sky.colors) _c(c)],
          stops: [0, end * .62, end],
        ).createShader(rect),
    );
    if (!open || line < -size.height * .1) return;
    if (sky.stars > 0) _stars(canvas);
    if (sky.aurora) _aurora(canvas);
    for (final (at, light) in [(sky.sun, true), (sky.moon, false)]) {
      if (at != null) _disc(canvas, at, light);
    }
    if (sky.rainbow) _rainbow(canvas);
    if (sky.shooting && !calm) _shooting(canvas);
    if (sky.clouds > 0) _clouds(canvas);
    if (sky.lightning && !calm) _bolt(canvas);
    if (sky.fireworks) _fireworks(canvas);
  }

  void _disc(Canvas canvas, (double, double, double) at, bool light) {
    final p = _up(at.$1, at.$2);
    if (p == null) return;
    final r = at.$3 * cam.focal;
    final c = light ? _c(0xFFF4CE) : _c(0xF1F3FF);
    canvas
      ..drawCircle(
        p,
        r * 5,
        Paint()
          ..shader = RadialGradient(
            colors: [
              c.withValues(alpha: light ? .55 : .28),
              c.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: p, radius: r * 5)),
      )
      // Square, like everything else here.
      ..drawRect(
        Rect.fromCenter(center: p, width: r * 2, height: r * 2),
        Paint()..color = c,
      );
    if (light) return;
    final spot = Paint()..color = _c(0xD3D8EE);
    for (final (x, y, w) in [(-.45, -.3, .5), (.3, .35, .6), (.4, -.5, .32)]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: p + Offset(x * r, y * r),
          width: w * r,
          height: w * r,
        ),
        spot,
      );
    }
  }

  void _stars(Canvas canvas) {
    final n = (260 * sky.stars).round();
    final sets = [<double>[], <double>[], <double>[]];
    for (var i = 0; i < n; i++) {
      final p = _up(_dice(i, 1) * 2 * math.pi, .02 + .4 * _dice(i, 2));
      if (p == null || p.dy < 0 || p.dx < 0 || p.dx > size.width) continue;
      final blink = calm ? 0 : math.sin(time * (1 + _dice(i, 4) * 2) + i);
      sets[(_dice(i, 3) * 2.4 + blink * .5).round().clamp(0, 2)].addAll([
        p.dx,
        p.dy,
      ]);
    }
    final u = cam.focal * .0032;
    for (final (k, s) in sets.indexed) {
      if (s.isEmpty) continue;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(s),
        Paint()
          ..strokeWidth = math.max(1, u * (1 + k * .7))
          ..color = _c(0xFFFFFF, const [.45, .75, 1.0][k]),
      );
    }
  }

  void _shooting(Canvas canvas) {
    // One every few seconds, each somewhere else.
    for (var k = 0; k < 3; k++) {
      final beat = (time + k * 2.3) / 5.1, i = beat.floor() * 3 + k;
      final t = (beat - beat.floor()) * 5.1 / .9;
      if (t > 1) continue;
      final way = (yaw / 1.1).round() * 1.1 + (_dice(i, 7) - .5) * 1.7;
      final from = _up(way, .2 + .2 * _dice(i, 8));
      if (from == null) continue;
      final dir = Offset(_dice(i, 9) < .5 ? -1 : 1, .42) * cam.focal * .3;
      final head = from + dir * t;
      final tail = from + dir * math.max(0, t - .35);
      if (head.dy > line) continue;
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = cam.focal * .005
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(tail, head, [
            _c(0xFFFFFF, 0),
            _c(0xFFFFFF, math.sin(t * math.pi).clamp(0, 1)),
          ]),
      );
    }
  }

  void _aurora(Canvas canvas) {
    final t = calm ? 0.0 : time;
    for (final (k, col) in [0x54F2B0, 0x4FD6E8, 0xB58CF5].indexed) {
      final pos = <Offset>[], cs = <Color>[], ix = <int>[];
      const parts = 30;
      for (var i = 0; i <= parts; i++) {
        final x = size.width * (i / parts * 1.1 - .05);
        final w = yaw - math.atan((x - cam.center.dx) / cam.focal);
        final low =
            .09 +
            k * .05 +
            .035 * math.sin(w * 4 + t * .35 + k * 2) +
            .02 * math.sin(w * 9 - t * .5 + k);
        final high = low + .16 + .06 * math.sin(w * 6 + t * .6 + k * 3);
        final glow =
            (.5 + .5 * math.sin(w * 7 + t * .8 + k * 1.7)) *
            (k == 2 ? .34 : .5);
        pos
          ..add(Offset(x, line - low * cam.focal))
          ..add(Offset(x, line - high * cam.focal));
        cs
          ..add(_c(col, glow))
          ..add(_c(col, 0));
        if (i < parts) {
          final n = i * 2;
          ix.addAll([n, n + 1, n + 2, n + 1, n + 3, n + 2]);
        }
      }
      canvas.drawVertices(
        ui.Vertices(ui.VertexMode.triangles, pos, colors: cs, indices: ix),
        BlendMode.dst,
        Paint()..blendMode = BlendMode.plus,
      );
    }
  }

  void _rainbow(Canvas canvas) {
    final mid = _up(.2, -.17);
    if (mid == null) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, size.width, line));
    final wide = cam.focal * .017;
    for (final (i, c) in [
      0xF2646C,
      0xFFA45C,
      0xFFE066,
      0x7BDC8A,
      0x62B6F2,
      0x9B7BE8,
    ].indexed) {
      canvas.drawCircle(
        mid,
        cam.focal * .41 - i * wide,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = wide + 1
          ..color = _c(c, .5),
      );
    }
    canvas.restore();
  }

  void _clouds(Canvas canvas) {
    final n = (16 * sky.clouds).round() + 2;
    final drift = calm ? 0.0 : time * .0016 * sky.wind;
    final lit = Paint()..color = _c(sky.cloud, .92);
    final under = Paint()
      ..color = Color.lerp(
        _c(sky.cloud),
        _c(sky.colors[1]),
        .38,
      )!.withValues(alpha: .92);
    for (var i = 0; i < n; i++) {
      final p = _up(
        (i + _dice(i, 11) * .7) * 2 * math.pi / n - drift,
        .06 + .22 * _dice(i, 12),
      );
      if (p == null) continue;
      final u = cam.focal * (.018 + .02 * _dice(i, 13)) * (1 + sky.clouds * .4);
      if (p.dx < -u * 9 || p.dx > size.width + u * 9 || p.dy < -u * 4) continue;
      final long = 3.2 + 2.6 * _dice(i, 14);
      canvas
        ..drawRect(
          Rect.fromLTRB(p.dx - u * long, p.dy, p.dx + u * long, p.dy + u),
          under,
        )
        ..drawRect(
          Rect.fromLTRB(
            p.dx - u * long,
            p.dy - u * .7,
            p.dx + u * long,
            p.dy + u * .3,
          ),
          lit,
        )
        ..drawRect(
          Rect.fromLTRB(
            p.dx - u * long * .55,
            p.dy - u * 1.7,
            p.dx + u * long * .35,
            p.dy - u * .6,
          ),
          lit,
        )
        ..drawRect(
          Rect.fromLTRB(
            p.dx - u * long * .2,
            p.dy - u * 2.4,
            p.dx + u * long * .12,
            p.dy - u * 1.6,
          ),
          lit,
        );
    }
  }

  // --- lightning ----------------------------------------------------------------

  /// Seconds since the last stroke of lightning, and which one it was.
  (double, int) get _stroke {
    const every = 12.0;
    final i = (time / every).floor();
    return (time - i * every - 2 - 7 * _dice(i, 21), i);
  }

  void _bolt(Canvas canvas) {
    final (t, i) = _stroke;
    if (t < 0 || t > .35) return;
    final top = _up(yaw + (_dice(i, 22) - .5) * 1.1, .42);
    if (top == null) return;
    final path = Path()..moveTo(top.dx, math.min(top.dy, 0));
    var x = top.dx;
    for (var k = 1; k <= 6; k++) {
      x += (_dice(i * 9 + k, 23) - .5) * cam.focal * .11;
      path.lineTo(x, line * k / 6);
    }
    final a = 1 - t / .35;
    for (final (w, alpha) in [(.016, .3), (.005, 1.0)]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cam.focal * w
          ..color = _c(0xF3EEFF, a * alpha),
      );
    }
  }

  // --- fireworks ----------------------------------------------------------------

  void _fireworks(Canvas canvas) {
    const life = 2.6, every = 3.0;
    const colors = [0xFFD36B, 0xFF7BAC, 0x7FD8FF, 0xB69BFF, 0x8CF0B4, 0xFFFFFF];
    for (var k = 0; k < (calm ? 3 : 7); k++) {
      final beat = calm ? k + .3 : (time + k * every / 7) / every;
      final i = beat.floor() * 7 + k, t = (beat - beat.floor()) * every;
      if (t > life) continue;
      final way = (yaw / 1.2).round() * 1.2 + (_dice(i, 31) - .5) * 1.9;
      final high = .1 + .13 * _dice(i, 32);
      const rise = .55;
      if (t < rise && !calm) {
        // On its way up.
        final p = _up(way, high * t / rise);
        if (p == null) continue;
        canvas.drawLine(
          p,
          p + Offset(0, cam.focal * .03),
          Paint()
            ..strokeWidth = cam.focal * .004
            ..color = _c(0xFFE9B0, .8),
        );
        continue;
      }
      final mid = _up(way, high);
      if (mid == null) continue;
      final age = calm ? .35 : (t - rise) / (life - rise);
      final r =
          cam.focal * (.055 + .06 * _dice(i, 33)) * (1 - math.exp(-age * 5));
      final fall = cam.focal * .05 * age * age;
      final a = 1 - age * age;
      final col = colors[(_dice(i, 34) * 6).floor() % 6];
      final rings = [<double>[], <double>[]];
      const rays = 22;
      for (var j = 0; j < rays; j++) {
        final w = j * 2 * math.pi / rays;
        for (final (ring, s) in [(0, 1.0), (1, .58)]) {
          rings[ring].addAll([
            mid.dx + math.cos(w + ring * .15) * r * s,
            mid.dy + math.sin(w + ring * .15) * r * s + fall,
          ]);
        }
      }
      for (final (ring, pts) in rings.indexed) {
        canvas.drawRawPoints(
          ui.PointMode.points,
          Float32List.fromList(pts),
          Paint()
            ..strokeWidth = cam.focal * (ring == 0 ? .0105 : .0075)
            ..color = _c(ring == 0 ? col : 0xFFF3CF, a),
        );
      }
      if (age < .5) {
        final glow = r * 1.8;
        canvas.drawCircle(
          mid,
          glow,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = RadialGradient(
              colors: [_c(col, .22 * (1 - age * 2)), _c(col, 0)],
            ).createShader(Rect.fromCircle(center: mid, radius: glow)),
        );
      }
    }
  }

  // --- in the air ---------------------------------------------------------------

  /// Everything between here and there. With [outside] only over those parts of
  /// the ground, for a house with a garden.
  void inFront(Canvas canvas, Offset focus, {List<Rect>? outside}) {
    final rect = Offset.zero & size, open = outside == null;
    if (open && sky.tint != 0xFFFFFF) {
      canvas.drawRect(
        rect,
        Paint()
          ..blendMode = BlendMode.multiply
          ..color = _c(sky.tint),
      );
    }
    if (open && sky.fog > 0) _fog(canvas);
    if (!open && outside.isEmpty) return;
    if (sky.rain > 0) {
      _ripples(canvas, focus, outside);
      _fall(
        canvas,
        focus,
        outside,
        count: (330 * sky.rain).round(),
        speed: calm ? 5 : 17,
        streak: calm ? .2 : .62,
        side: sky.wind > 1 ? .22 : .05,
        colors: [_c(0xDCEBFA, .6)],
        wide: .022,
        seed: 40,
      );
    }
    if (sky.snow > 0) {
      _fall(
        canvas,
        focus,
        outside,
        count: (420 * sky.snow).round(),
        speed: calm ? .5 : 1.7,
        sway: .5,
        side: .12,
        colors: [_c(0xFFFFFF, .95), _c(0xF3F8FF, .8)],
        wide: .085,
        seed: 50,
      );
    }
    if (sky.petals > 0) {
      _fall(
        canvas,
        focus,
        outside,
        count: 170,
        speed: calm ? .4 : 1.1,
        sway: .9,
        side: .55,
        colors: [_c(0xFFB9D2, .95), _c(0xFFDCE8, .95), _c(0xF59BBE, .9)],
        wide: .1,
        seed: 60,
      );
    }
    if (sky.leaves > 0) {
      _fall(
        canvas,
        focus,
        outside,
        count: 90,
        speed: calm ? .3 : 1.3,
        sway: 1.1,
        side: calm ? .5 : 5.5,
        colors: [_c(0xE8A33D), _c(0x8DBB55), _c(0xD96F3A)],
        wide: .11,
        seed: 70,
      );
    }
    if (open && sky.lightning && !calm) {
      final (t, _) = _stroke;
      if (t >= 0 && t < .6) {
        canvas.drawRect(
          rect,
          Paint()..color = _c(0xE9E6FF, .3 * math.exp(-t * 6)),
        );
      }
    }
  }

  void _fog(Canvas canvas) {
    final rect = Offset.zero & size;
    final at = (line / size.height).clamp(.0, .9), c = sky.colors.last;
    final a = sky.fog;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_c(c, a * .8), _c(c, a), _c(c, a * .55), _c(c, a * .12)],
          stops: [
            0,
            math.max(.01, at),
            at + (1 - at) * .28,
            at + (1 - at) * .85,
          ],
        ).createShader(rect),
    );
    // Banks of it that drift by.
    final drift = calm ? 0.0 : time * .012;
    for (var i = 0; i < 7; i++) {
      final p = _up(i * 2 * math.pi / 7 + drift, -.03 - .05 * _dice(i, 41));
      if (p == null) continue;
      final w = cam.focal * (.5 + .3 * _dice(i, 42)), h = cam.focal * .07;
      final r = Rect.fromCenter(center: p, width: w, height: h);
      canvas.drawOval(
        r,
        Paint()
          ..shader = RadialGradient(colors: [_c(0xFFFFFF, .4), _c(0xFFFFFF, 0)])
              .createShader(r),
      );
    }
  }

  static const _box = 28.0, _top = 13.0;

  static bool _isOut(List<Rect>? outside, double x, double z) {
    if (outside == null) return true;
    for (final r in outside) {
      if (x > r.left && x < r.right && z > r.top && z < r.bottom) return true;
    }
    return false;
  }

  /// The middle of what is seen of the air: between the camera and [focus].
  Offset _airAt(Offset focus) =>
      focus + (Offset(cam.eye.x, cam.eye.z) - focus) * .22;

  /// [count] little things that fall [speed] a second and go to the side as
  /// well. They hang in the world, not on the screen, so walking goes through
  /// them. With a [streak] they are lines that long.
  void _fall(
    Canvas canvas,
    Offset focus,
    List<Rect>? outside, {
    required int count,
    required double speed,
    required List<Color> colors,
    required double wide,
    required int seed,
    double side = 0,
    double sway = 0,
    double streak = 0,
  }) {
    final mid = _airAt(focus), t = time;
    final e = cam.eye, r = cam.right, u = cam.up, w = cam.forward;
    // By colour, and by how near they are: far ones are smaller.
    const near = 3;
    final sets = [for (var i = 0; i < colors.length * near; i++) <double>[]];
    for (var i = 0; i < count; i++) {
      final pace = .8 + .4 * _dice(i, seed + 3);
      final gone = _dice(i, seed) + t * speed * pace / _top;
      final y = _top * (1 - (gone - gone.floorToDouble()));
      double wrap(double v, double m) =>
          m + ((v - m + _box / 2) % _box) - _box / 2;
      final s = sway == 0 ? 0 : sway * math.sin(t * (1 + pace) + i);
      final x = wrap(
        _dice(i, seed + 1) * _box + side * t * (.7 + pace * .4) + s,
        mid.dx,
      );
      final z = wrap(
        _dice(i, seed + 2) * _box + (sway == 0 ? 0 : s * .6),
        mid.dy,
      );
      if (!_isOut(outside, x, z)) continue;
      final a = x - e.x, b = y - e.y, c = z - e.z;
      final d = a * w.x + b * w.y + c * w.z;
      if (d < 1.2) continue;
      final f = cam.focal / d;
      final sx = cam.center.dx + (a * r.x + b * r.y + c * r.z) * f;
      final sy = cam.center.dy - (a * u.x + b * u.y + c * u.z) * f;
      if (sx < 0 || sx > size.width || sy < -40 || sy > size.height) continue;
      final set =
          sets[i % colors.length * near +
              (d < 9
                  ? 0
                  : d < 16
                  ? 1
                  : 2)];
      set
        ..add(sx)
        ..add(sy);
      if (streak > 0) {
        final lean = side * streak * .5;
        set
          ..add(sx - lean * r.x * f)
          ..add(sy - (streak * u.y + lean * u.x) * f);
      }
    }
    for (final (i, s) in sets.indexed) {
      if (s.isEmpty) continue;
      final d = const [6.5, 12.0, 20.0][i % near];
      canvas.drawRawPoints(
        streak > 0 ? ui.PointMode.lines : ui.PointMode.points,
        Float32List.fromList(s),
        Paint()
          ..strokeWidth = math.max(.8, wide * cam.focal / d)
          ..color = colors[i ~/ near],
      );
    }
  }

  /// Rings where the drops land.
  void _ripples(Canvas canvas, Offset focus, List<Rect>? outside) {
    if (calm) return;
    final mid = _airAt(focus);
    final flat = (-cam.forward.y).clamp(.12, 1.0);
    final n = (46 * sky.rain).round();
    for (var i = 0; i < n; i++) {
      final beat = time * 1.7 + _dice(i, 81) * 5, k = beat.floor();
      final t = beat - k;
      final x = mid.dx + (_dice(i * 31 + k, 82) - .5) * _box * .8;
      final z = mid.dy + (_dice(i * 31 + k, 83) - .5) * _box * .8;
      if (!_isOut(outside, x, z)) continue;
      final p = V3(x, .06, z), d = cam.depthOf(p);
      if (d < 2) continue;
      final r = cam.focal / d * .3 * t;
      canvas.drawOval(
        Rect.fromCenter(
          center: cam.project(p),
          width: r * 2,
          height: r * 2 * flat,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(.6, cam.focal / d * .02)
          ..color = _c(0xFFFFFF, .4 * (1 - t)),
      );
    }
  }
}
