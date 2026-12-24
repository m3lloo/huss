import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/auth_user.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/couple_games.dart';
import '../../settings/sub_screen.dart' show showSnack;
import '../together_providers.dart';
import 'game_frame.dart';

const _paper = Color(0xFFFFF8EF);
const _inks = <Color>[
  Color(0xFF2B2B33),
  Color(0xFFFF5C84),
  Color(0xFFFF9F1C),
  Color(0xFFFFC857),
  Color(0xFF4FBF82),
  Color(0xFF3AA7FF),
  Color(0xFF9B7BE8),
  _paper, // the eraser
];
const _widths = [3, 6, 12];

/// Draw Together: one shared page. A stroke shows up on your partner's phone as
/// soon as you lift your finger, and the page is always there to come back to.
class DoodleScreen extends ConsumerStatefulWidget {
  const DoodleScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<DoodleScreen> createState() => _DoodleScreenState();
}

class _DoodleScreenState extends ConsumerState<DoodleScreen> {
  int _ink = 1;
  int _width = 1;
  final List<int> _current = [];

  /// Drawn, but not on the shared page yet.
  final List<Stroke> _pending = [];
  Future<void> _saving = Future.value();
  final ValueNotifier<int> _repaint = ValueNotifier(0);

  @override
  void dispose() {
    _repaint.dispose();
    super.dispose();
  }

  void _add(Offset p, Size size) {
    final x = (p.dx / size.width * 1000).round().clamp(0, 1000);
    final y = (p.dy / size.height * 1000).round().clamp(0, 1000);
    if (_current.length >= 2) {
      final dx = x - _current[_current.length - 2];
      final dy = y - _current[_current.length - 1];
      if (dx * dx + dy * dy < 9) return;
    }
    _current
      ..add(x)
      ..add(y);
    _repaint.value++;
  }

  Future<void> _commit(LiveGame live) async {
    if (_current.isEmpty) return;
    var pts = List<int>.of(_current);
    if (pts.length == 2) pts = [...pts, pts[0] + 1, pts[1] + 1];
    final stroke = Stroke(
      color: _ink,
      width: _widths[_width],
      by: live.me,
      points: pts,
    );
    _current.clear();
    setState(() => _pending.add(stroke));
    _repaint.value++;
    // One after the other: strokes drawn quickly would only get in each
    // other's way. They are saved even if the page is closed meanwhile.
    final repo = ref.read(spaceRepositoryProvider), pair = live.pair;
    final before = _saving;
    var full = false;
    String? wrong;
    final mine = () async {
      await before;
      try {
        await repo.editLive(pair, 'doodle', (cur) {
          final next = DoodleState.decode(cur).withStroke(stroke);
          full = next == null;
          return next ?? (cur ?? '');
        });
      } catch (e) {
        wrong = e is AppFailure
            ? e.message
            : 'Something went wrong. Please try again.';
      }
    }();
    _saving = mine;
    await mine;
    if (full) wrong = 'The page is full. Clear it to keep drawing.';
    if (wrong == null) {
      await untilArrived(
        () =>
            !mounted ||
            DoodleState.decode(
              ref
                  .read(liveProvider((otherUid: widget.uid, game: 'doodle')))
                  .value
                  ?.data,
            ).strokes.any(
              (s) => s.by == stroke.by && listEquals(s.points, stroke.points),
            ),
      );
    }
    if (!mounted) return;
    setState(() => _pending.remove(stroke));
    if (wrong != null) showSnack(context, wrong!);
  }

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      uid: widget.uid,
      title: 'Draw Together',
      builder: (context, c, live) {
        final async = ref.watch(
          liveProvider((otherUid: widget.uid, game: 'doodle')),
        );
        final state = DoodleState.decode(async.value?.data);
        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final size = Size(box.maxWidth, box.maxHeight);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: GestureDetector(
                            onPanStart: (d) {
                              _current.clear();
                              _add(d.localPosition, size);
                            },
                            onPanUpdate: (d) => _add(d.localPosition, size),
                            onPanEnd: (_) => _commit(live),
                            onTapDown: (d) {
                              _current.clear();
                              _add(d.localPosition, size);
                            },
                            onTapUp: (_) => _commit(live),
                            child: CustomPaint(
                              size: size,
                              painter: _PagePainter(
                                [...state.strokes, ..._pending],
                                _current,
                                _ink,
                                _widths[_width],
                                _repaint,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _inks.length; i++)
                    Semantics(
                      button: true,
                      selected: i == _ink,
                      label: i == _inks.length - 1
                          ? 'Eraser'
                          : 'Colour ${i + 1}',
                      child: GestureDetector(
                        onTap: () => setState(() => _ink = i),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _inks[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: i == _ink
                                  ? AppColors.accent
                                  : AppColors.border,
                              width: i == _ink ? 3.5 : 1.5,
                            ),
                          ),
                          child: i == _inks.length - 1
                              ? const Icon(
                                  Icons.auto_fix_normal_rounded,
                                  size: 18,
                                  color: Color(0xFF2B2B33),
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (var i = 0; i < _widths.length; i++)
                    IconButton(
                      tooltip: 'Brush ${i + 1}',
                      onPressed: () => setState(() => _width = i),
                      icon: Icon(
                        Icons.circle,
                        size: 10.0 + i * 7,
                        color: i == _width
                            ? AppColors.accent
                            : AppColors.textMuted,
                      ),
                    ),
                  const SizedBox(width: 12, height: 48),
                  IconButton.filledTonal(
                    tooltip: 'Undo my last stroke',
                    onPressed: () async {
                      // What was just drawn has to be there to be undone.
                      await _saving;
                      if (!context.mounted) return;
                      await live.edit(context, 'doodle', (cur) {
                        final st = DoodleState.decode(cur);
                        final n = st.undoBy(live.me);
                        return identical(n, st) ? (cur ?? '') : n.encode();
                      });
                    },
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Clear the page',
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Clear the page?'),
                          content: Text(
                            'This wipes the drawing for you and ${c.other.displayName}.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 48),
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) await _saving;
                      if (ok == true && context.mounted) {
                        await live.edit(
                          context,
                          'doodle',
                          (_) => const DoodleState().encode(),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            ),
            if (state.fullness > 0.8)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'The page is almost full.',
                  style: TextStyle(color: AppColors.warning, fontSize: 13),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PagePainter extends CustomPainter {
  _PagePainter(this.strokes, this.current, this.ink, this.width, Listenable l)
    : super(repaint: l);

  final List<Stroke> strokes;
  final List<int> current;
  final int ink;
  final int width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _paper);
    for (final s in strokes) {
      _draw(
        canvas,
        size,
        s.points,
        _inks[s.color.clamp(0, _inks.length - 1)],
        s.width,
      );
    }
    if (current.isNotEmpty) {
      _draw(canvas, size, current, _inks[ink], width);
    }
  }

  void _draw(Canvas canvas, Size size, List<int> pts, Color color, int w) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * size.width / 400
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset at(int i) => Offset(
      pts[i * 2] / 1000 * size.width,
      pts[i * 2 + 1] / 1000 * size.height,
    );
    final n = pts.length ~/ 2;
    if (n == 1) {
      canvas.drawCircle(
        at(0),
        paint.strokeWidth / 2,
        paint..style = PaintingStyle.fill,
      );
      return;
    }
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < n - 1; i++) {
      final mid = (at(i) + at(i + 1)) / 2;
      path.quadraticBezierTo(at(i).dx, at(i).dy, mid.dx, mid.dy);
    }
    path.lineTo(at(n - 1).dx, at(n - 1).dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PagePainter old) => true;
}
