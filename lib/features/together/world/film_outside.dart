part of 'films.dart';

// What is on the other side of the windows. A window is a hole in the wall:
// behind it lies a world of its own, as far away as it would really be, and it
// is only ever seen through the glass.

/// The holes of everything that has one: x0, x1, y0, y1.
const _holes = <String, List<(double, double, double, double)>>{
  'window': [(-.78, .78, 1.45, 3.15)],
  'nightwindow': [(-.95, .95, 1.45, 3.35)],
  'fancywindow': [(-1.55, 1.55, 1.15, 4.05)],
  'daywindow': [(-1.55, 1.55, 1.15, 4.05)],
  'hallwindow': [(-.85, .85, 1.75, 3.65)],
  'factorywindow': [
    (-1.43, -.57, 5.02, 5.84),
    (-.43, .43, 5.02, 5.84),
    (.57, 1.43, 5.02, 5.84),
    (-1.43, -.57, 5.98, 6.8),
    (-.43, .43, 5.98, 6.8),
    (.57, 1.43, 5.98, 6.8),
  ],
  'porthole': [(-.55, .55, 1.9, 2.7)],
};

/// Where the front of the frame is, and how deep the wall behind it.
const _paneFront = .07, _paneDeep = -.36;

/// The wood round a hole, [edge] wide, with bars at [xs] and [ys].
List<Box> _frame(
  (double, double, double, double) hole,
  int c, {
  double edge = .15,
  List<double> xs = const [0],
  List<double> ys = const [],
  double sill = 0,
}) {
  final (x0, x1, y0, y1) = hole;
  final x = (x0 + x1) / 2, w = x1 - x0, h = y1 - y0;
  return [
    _b(x0 - edge / 2, 0, edge, .14, y0 - edge, h + 2 * edge, c),
    _b(x1 + edge / 2, 0, edge, .14, y0 - edge, h + 2 * edge, c),
    _b(x, 0, w, .14, y0 - edge, edge, c),
    _b(x, 0, w, .14, y1, edge, c),
    for (final at in xs) _b(at, 0, .08, .08, y0, h, c),
    for (final at in ys) _b(x, 0, w, .07, at - .04, .08, c),
    if (sill > 0)
      _b(x, .07 + sill / 2, w + 2 * edge + .1, sill, y0 - edge - .1, .1, c),
  ];
}

final _frames = <String, List<Box>>{
  'window': _frame(_holes['window']![0], 0xF3F1EA, ys: [2.3], sill: .2),
  'nightwindow': _frame(_holes['nightwindow']![0], 0xD9DCE6, ys: [2.4]),
  for (final id in ['fancywindow', 'daywindow'])
    id: _frame(_holes[id]![0], 0xFFF4F7, ys: [2.64], sill: .42),
  'hallwindow': _frame(_holes['hallwindow']![0], 0xFFFFFF, ys: [2.7]),
  'factorywindow': [
    for (final x in [-1.5, -.5, .5, 1.5]) _b(x, 0, .14, .1, 4.9, 2.0, 0x3A3032),
    for (final y in [4.9, 5.84, 6.8]) _b(0, 0, 3.0, .1, y, .14, 0x3A3032),
  ],
  'porthole': [
    for (final s in [-1.0, 1.0]) ...[
      _b(s * .68, 0, .26, .14, 1.7, 1.2, 0x4A5162),
      _b(s * .5, .01, .14, .14, 1.86, .12, 0x4A5162),
      _b(s * .5, .01, .14, .14, 2.62, .12, 0x4A5162),
    ],
    _b(0, 0, 1.1, .14, 1.55, .35, 0x4A5162),
    _b(0, 0, 1.1, .14, 2.7, .35, 0x4A5162),
  ],
};

V3 _spot(On o, V3 p) {
  final c = math.cos(o.r), s = math.sin(o.r);
  return V3(
    o.x + (p.x * c + p.z * s) * o.k,
    o.y + p.y * o.k,
    o.z + (-p.x * s + p.z * c) * o.k,
  );
}

/// A window that moves, such as one we run past.
class _Pane extends Body {
  _Pane(this.at) : super(_stand(at));
  final On at;
}

/// The world outside a room.
class _View {
  _View({
    required this.top,
    required this.low,
    required this.ground,
    required this.ground2,
    this.dark = true,
    this.stars = .6,
    this.floor = -.02,
    this.sea = false,
    this.space = false,
    List<Poly> Function(FilmShot like)? far,
    bool bare = false,
  }) : tree = far == null || bare
           ? null
           : SolidTree.build(
               far(
                 FilmShot(
                   seconds: 1,
                   top: top,
                   low: low,
                   ground: ground,
                   dark: dark,
                   from: const Shot(0, 0, 0, 0, 1),
                   to: const Shot(0, 0, 0, 0, 1),
                   play: (_, _, _) => _cut(),
                 ),
               ),
             );

  final int top, low, ground, ground2;
  final bool dark, sea, space;
  final double stars;

  /// How high the ground is out there: lower, seen from upstairs.
  final double floor;
  final SolidTree? tree;

  /// What there is to see from the rooms of [s]. With [bare] there are no
  /// houses: whoever runs past the windows brings their own.
  factory _View.of(
    FilmShot s,
    String? place,
    Iterable<String> windows,
    bool bare,
  ) {
    final night =
        s.dark || windows.any((w) => w == 'nightwindow' || w == 'fancywindow');
    if (windows.contains('porthole')) {
      return _View(
        top: 0x05060F,
        low: 0x1B1840,
        ground: 0,
        ground2: 0,
        stars: 1,
        space: true,
        far: (_) => [
          ..._stand(const On('planet', -26, -8, y: 4, k: 1.4)),
          ..._stand(const On('planet2', 28, -4, y: 1, k: 1.3)),
        ],
      );
    }
    if (place == 'tower' || place == 'kitchen') {
      return _View(
        top: night ? 0x101B3C : 0x7CC4F0,
        low: night ? 0x3A5688 : 0xE4F4FF,
        ground: night ? 0x28507A : 0x4DB2DC,
        ground2: night ? 0x2C5682 : 0x58BAE2,
        dark: night,
        stars: night ? .8 : 0,
        sea: true,
        bare: bare,
        far: (like) => [
          ..._islands(like, const [
            (-22, 6, 1.6),
            (2, 5, 1.2),
            (20, 7, 1.8),
          ], .3),
          if (place == 'kitchen')
            ..._afar(
              const [On('lighthouse', 3.4, -33, y: .8, k: .72)],
              like,
              .2,
            ),
        ],
      );
    }
    if (s.pink > 0) {
      // Upstairs, over roofs and blossoming trees.
      return _View(
        top: night ? 0x24123C : 0xFF9FC6,
        low: night ? 0xA14C86 : 0xFFF1F5,
        ground: night ? 0x8A5A86 : 0xF6D3DD,
        ground2: night ? 0x80527E : 0xF2C8D5,
        dark: night,
        stars: night ? .7 : 0,
        floor: -3.4,
        bare: bare,
        far: (like) => [
          ..._town(
            like,
            at: 25,
            tall: 6.4,
            low: -3.4,
            haze: .26,
            paint: const [0xD890A8, 0xB48AB8, 0xE8A898, 0xA08CC0, 0xD8A8B8],
          ),
          for (final q in _wood(
            like,
            const [0xE59ABA, 0xF2B5CB, 0xD783A8],
            at: 15,
            count: 20,
            haze: .12,
          ))
            _lower(q, 3.4),
        ],
      );
    }
    if (place == 'factory') {
      return _View(
        top: 0x0C1230,
        low: 0x35406E,
        ground: 0x2A2E4A,
        ground2: 0x272B45,
        stars: .9,
        bare: bare,
        far: (like) => _town(like, at: 24, tall: 9),
      );
    }
    return night
        ? _View(
            top: 0x0D1434,
            low: 0x3C4A80,
            ground: 0x4A5478,
            ground2: 0x465072,
            stars: .8,
            bare: bare,
            far: (like) => [
              ..._town(like, at: 23, tall: 5.6, haze: .2, lit: .5),
              ..._afar(
                const [
                  On('hedge', -9.4, -14.6),
                  On('hedge', 1.8, -15.4),
                  On('hedge', 12.4, -14.8),
                  On('lamppost', -6.8, -11.4),
                  On('lamppost', 6.6, -11.4),
                  On('oak', 10.4, -17.4),
                  On('oak', -13.6, -17.0),
                  On('oak', -14.6, 1.6),
                  On('oak', 14.8, 3.0),
                ],
                like,
                .1,
              ),
            ],
          )
        : _View(
            top: 0x6DBBF2,
            low: 0xE8F6FF,
            ground: 0x9CCB8A,
            ground2: 0x95C583,
            dark: false,
            stars: 0,
            bare: bare,
            far: (like) => [
              ..._hills(like, 0x7FAE86, at: 34, high: 4),
              ..._town(like, at: 25, tall: 5, haze: .24),
              ..._wood(
                like,
                const [0x5E9A63, 0x74AE70, 0x8CBF7C],
                at: 16,
                count: 20,
              ),
            ],
          );
  }
}

Poly _lower(Poly q, double by) =>
    Poly.from(
      [
        for (var i = 0; i < q.pts.length; i += 3)
          V3(q.pts[i], q.pts[i + 1] - by, q.pts[i + 2]),
      ],
      V3(q.pts[0] - q.n.x, q.pts[1] - by - q.n.y, q.pts[2] - q.n.z),
      Color(q.argb),
      q.finish,
    ) ??
    q;

/// The hole [h] of [o] in the picture, or null when it is seen from behind or
/// not at all.
List<Offset>? _seenHole(
  On o,
  (double, double, double, double) h,
  SolidCamera cam,
) {
  final (x0, x1, y0, y1) = h;
  final front = _spot(o, V3((x0 + x1) / 2, (y0 + y1) / 2, _paneFront + 1));
  final mid = _spot(o, V3((x0 + x1) / 2, (y0 + y1) / 2, _paneFront));
  if ((front - mid).dot(cam.eye - mid) <= 0) return null;
  final at = [
    _spot(o, V3(x0, y0, _paneFront)),
    _spot(o, V3(x0, y1, _paneFront)),
    _spot(o, V3(x1, y1, _paneFront)),
    _spot(o, V3(x1, y0, _paneFront)),
  ];
  // What is behind the camera is cut off.
  const near = .2;
  final cut = <V3>[];
  for (var i = 0; i < 4; i++) {
    final p = at[i], q = at[(i + 1) % 4];
    final dp = cam.depthOf(p) - near, dq = cam.depthOf(q) - near;
    if (dp >= 0) cut.add(p);
    if ((dp < 0) != (dq < 0)) cut.add(p + (q - p) * (dp / (dp - dq)));
  }
  return cut.length < 3 ? null : [for (final p in cut) cam.project(p)];
}

/// The sides of the hole [h] of [o], as thick as the wall is.
List<Poly> _reveal(On o, (double, double, double, double) h) {
  final (x0, x1, y0, y1) = h;
  final c = switch (o.id) {
    'factorywindow' => 0x2C2526,
    'porthole' => 0x363C4A,
    'nightwindow' => 0xAEB4C8,
    _ => 0xF1E6EA,
  };
  final x = (x0 + x1) / 2, y = (y0 + y1) / 2;
  Poly? side(double ax, double ay, double bx, double by, V3 behind, double k) =>
      Poly.from(
        [
          _spot(o, V3(ax, ay, _paneFront)),
          _spot(o, V3(bx, by, _paneFront)),
          _spot(o, V3(bx, by, _paneDeep)),
          _spot(o, V3(ax, ay, _paneDeep)),
        ],
        _spot(o, behind),
        Color(FilmPainter._tone(c, k)),
      );
  return [
    ?side(x0, y0, x1, y0, V3(x, y0 - 1, -.1), 1),
    ?side(x0, y1, x1, y1, V3(x, y1 + 1, -.1), .8),
    ?side(x0, y0, x0, y1, V3(x0 - 1, y, -.1), .92),
    ?side(x1, y0, x1, y1, V3(x1 + 1, y, -.1), .92),
  ];
}
