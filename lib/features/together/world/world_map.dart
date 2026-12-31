import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/world_life.dart';
import 'places.dart';
import 'weather.dart';
import 'world_ui.dart';

/// Where each place is on the map, 0 to 1 across and down.
const _spots = <String, Offset>{
  'home2': Offset(.12, .24),
  'home': Offset(.12, .54),
  'cafe': Offset(.31, .27),
  'hiromitsu': Offset(.47, .27),
  'town': Offset(.39, .6),
  'mall': Offset(.65, .4),
  'mall2': Offset(.76, .17),
  'cinema': Offset(.91, .3),
  'fair': Offset(.24, .85),
  'beach': Offset(.78, .8),
};

const _notes = <String, String>{
  'home': 'Kitchen, bedroom, bath and garden',
  'home2': 'Library, studios, gym and terrace',
  'town': 'The street, the park and the pond',
  'cafe': 'Coffee, waffles and Miko',
  'hiromitsu': 'Sushi and ramen by the koi',
  'mall': 'Grocery, clothes, arcade, photobooth',
  'mall2': 'Tickets, toys and books',
  'cinema': 'Films for the two of you',
  'beach': 'Fire, fishing and the pier',
  'fair': 'Nine rides, games and stalls',
};

/// The whole world on one page. Tap a place to go there.
class WorldMap extends StatelessWidget {
  const WorldMap({
    super.key,
    required this.here,
    required this.there,
    required this.mine,
    required this.theirs,
    required this.theirName,
    required this.life,
    required this.weather,
    required this.onGo,
    required this.onClose,
  });

  final String here;

  /// Where my partner is.
  final String there;
  final AvatarConfig mine, theirs;
  final String theirName;
  final WorldLife life;
  final Weather weather;
  final ValueChanged<String> onGo;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final seen = places.where((p) => life.places.contains(p.id)).length;
    return Material(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _MapPainter(dark: AppPalette.current.dark)),
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Glass(
                          radius: 22,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Our little world', style: displayStyle(18)),
                              Text(
                                '${weather.title} · '
                                '$seen of ${places.length} places visited',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundButton(
                      icon: Icons.close_rounded,
                      label: 'Close the map',
                      onTap: onClose,
                    ),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final k = MediaQuery.textScalerOf(context).scale(1);
                      // Small pages and big letters get a list instead.
                      return box.maxWidth < 600 * k || box.maxHeight < 230 * k
                          ? _list()
                          : _pins(box.biggest);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _faces(String id, double size) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (id == here)
        Semantics(
          label: 'You are here',
          child: AvatarBadge(config: mine, size: size, ring: true),
        ),
      if (id == there)
        Semantics(
          label: '$theirName is here',
          child: AvatarBadge(config: theirs, size: size, ring: true),
        ),
    ],
  );

  Widget _list() => ListView(
    padding: const EdgeInsets.only(top: 10),
    children: [
      for (final p in places)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Press(
            label: 'Go to ${p.name}',
            onTap: () => onGo(p.id),
            child: Glass(
              radius: 18,
              padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
              child: Row(
                children: [
                  Icon(p.icon, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          _notes[p.id] ?? '',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _faces(p.id, 34),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  Widget _pins(Size size) {
    final wide = math.min(132.0, size.width * .165);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final p in places)
          Positioned(
            left: (_spots[p.id]!.dx * size.width - wide / 2).clamp(
              0,
              size.width - wide,
            ),
            top: _spots[p.id]!.dy * size.height - 40,
            width: wide,
            child: Press(
              label: 'Go to ${p.name}. ${_notes[p.id]}',
              onTap: () => onGo(p.id),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 44,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.id == here
                                ? AppColors.accent
                                : AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x44000000),
                                blurRadius: 8,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(
                            p.icon,
                            size: 22,
                            color: p.id == here
                                ? AppColors.onAccent
                                : life.places.contains(p.id)
                                ? AppColors.accent
                                : AppColors.textMuted,
                          ),
                        ),
                        Positioned(
                          left: wide / 2 + 12,
                          top: -12,
                          child: _faces(p.id, 28),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      child: Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Fields, the road, the sea and the paths between the places.
class _MapPainter extends CustomPainter {
  _MapPainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    Color c(int v) {
      final x = Color(0xFF000000 | v);
      return dark ? Color.lerp(x, const Color(0xFF171B33), .58)! : x;
    }

    final w = size.width, h = size.height, p = Paint();
    canvas.drawRect(Offset.zero & size, p..color = c(0x9BD39A));
    // Fields in squares, like the ground of the world itself.
    final s = h / 9;
    for (var i = 0; i * s < w; i++) {
      for (var j = 0; j < 9; j++) {
        if ((i * 7 + j * 5) % 3 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(i * s, j * s, s, s),
            p..color = c(0x92CB91),
          );
        }
      }
    }
    // The sea in the south east, with its beach.
    Path shore(double by) => Path()
      ..moveTo(w * .5 - by, h)
      ..lineTo(w * .56 - by, h * .86 - by * .4)
      ..lineTo(w * .68, h * .84 - by)
      ..lineTo(w * .74, h * .68 - by)
      ..lineTo(w, h * .62 - by)
      ..lineTo(w, h)
      ..close();
    canvas
      ..drawPath(shore(h * .055), p..color = c(0xF2DDAE))
      ..drawPath(shore(0), p..color = c(0x5CBCE4))
      ..drawPath(shore(-h * .05), p..color = c(0x4DB2DC));

    // Paths, along the ways out of each place.
    final area = Rect.fromLTRB(12, 60, w - 12, h - 12);
    Offset at(String id) => Offset(
      area.left + _spots[id]!.dx * area.width,
      area.top + _spots[id]!.dy * area.height - 14,
    );
    for (final (width, color) in [(15.0, 0xCDBE9F), (10.0, 0xF1E6CF)]) {
      final line = Paint()
        ..color = c(color)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width;
      for (final a in places) {
        for (final e in a.exits) {
          if (a.id.compareTo(e.to) > 0) continue;
          final f = at(a.id), t = at(e.to);
          canvas.drawPath(
            Path()
              ..moveTo(f.dx, f.dy)
              ..quadraticBezierTo((f.dx + t.dx) / 2, f.dy, t.dx, t.dy),
            line,
          );
        }
      }
    }
    // A few trees, always in the same places.
    for (var i = 0; i < 34; i++) {
      final x = ((i * .618) % 1) * w, y = ((i * .377 + .08) % 1) * h;
      if (x > w * .48 && y > h * .58) continue;
      if (_spots.keys.any((k) => (at(k) - Offset(x, y)).distance < 58)) {
        continue;
      }
      final r = h * .022;
      canvas
        ..drawRect(
          Rect.fromLTWH(x - r * .25, y, r * .5, r * 1.2),
          p..color = c(0x7A4F2E),
        )
        ..drawRect(
          Rect.fromLTWH(x - r, y - r * 1.2, r * 2, r * 1.5),
          p..color = c(i % 5 == 0 ? 0xF2A7C3 : 0x4FA36B),
        )
        ..drawRect(
          Rect.fromLTWH(x - r * .6, y - r * 1.9, r * 1.2, r * .8),
          p..color = c(i % 5 == 0 ? 0xF7BDD2 : 0x5CB478),
        );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.dark != dark;
}
