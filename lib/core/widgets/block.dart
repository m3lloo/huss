import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_colors.dart';

/// A rounded rectangle with a darker lip along the bottom, so a surface reads
/// as a solid block you can push down. Used by buttons and cards alike.
class BlockBorder extends OutlinedBorder {
  const BlockBorder({
    required this.edge,
    this.radius = 20,
    this.depth = 4,
    super.side,
  });

  final Color edge;
  final double radius;
  final double depth;

  RRect _shape(Rect rect) => RRect.fromRectAndRadius(
    rect,
    Radius.circular(radius.clamp(0.0, rect.shortestSide / 2)),
  );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_shape(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final outer = _shape(rect);
    if (depth > 0 && edge.a > 0) {
      canvas
        ..save()
        ..clipRRect(outer)
        ..drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(depth + 1))
            ..addRRect(outer.shift(Offset(0, -depth))),
          // Only the strip below the lifted face is the lip; the rest of the
          // even-odd ring lies outside the clip.
          Paint()..color = edge,
        )
        ..restore();
    }
    if (side.style == BorderStyle.solid && side.width > 0) {
      canvas.drawRRect(outer.deflate(side.width / 2), side.toPaint());
    }
  }

  @override
  BlockBorder copyWith({BorderSide? side, double? depth}) => BlockBorder(
    edge: edge,
    radius: radius,
    depth: depth ?? this.depth,
    side: side ?? this.side,
  );

  @override
  ShapeBorder scale(double t) => BlockBorder(
    edge: edge,
    radius: radius * t,
    depth: depth * t,
    side: side.scale(t),
  );

  BlockBorder _mix(BlockBorder a, BlockBorder b, double t) => BlockBorder(
    edge: Color.lerp(a.edge, b.edge, t)!,
    radius: a.radius + (b.radius - a.radius) * t,
    depth: a.depth + (b.depth - a.depth) * t,
    side: BorderSide.lerp(a.side, b.side, t),
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is BlockBorder ? _mix(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is BlockBorder ? _mix(this, b, t) : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is BlockBorder &&
      other.edge == edge &&
      other.radius == radius &&
      other.depth == depth &&
      other.side == side;

  @override
  int get hashCode => Object.hash(edge, radius, depth, side);
}

/// The lip colour that belongs under a face of [color].
Color edgeOf(Color color) => Color.lerp(
  color,
  Colors.black,
  AppPalette.current.dark
      ? 0.45
      : (color.computeLuminance() > 0.8 ? 0.13 : 0.24),
)!;

/// A solid block that holds content. With [onTap] it sinks when pressed.
class BlockCard extends StatefulWidget {
  const BlockCard({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.onLongPress,
    this.radius = 22,
    this.depth = 4,
    this.padding = const EdgeInsets.all(16),
    this.outline,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry padding;

  /// A ring around the block, for a selected one.
  final Color? outline;

  @override
  State<BlockCard> createState() => _BlockState();
}

class _BlockState extends State<BlockCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.card;
    final dur = reducedMotion(context) ? Duration.zero : Motion.quick;
    final depth = _down ? 1.0 : widget.depth;
    final tappable = widget.onTap != null || widget.onLongPress != null;
    return AnimatedSlide(
      // A nudge down as the lip disappears, so it looks pushed in.
      offset: Offset(0, _down ? 0.012 : 0),
      duration: dur,
      child: Material(
        color: color,
        animationDuration: dur,
        clipBehavior: Clip.antiAlias,
        shape: BlockBorder(
          edge: edgeOf(color),
          radius: widget.radius,
          depth: depth,
          side: widget.outline == null
              ? BorderSide.none
              : BorderSide(color: widget.outline!, width: 2.5),
        ),
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onHighlightChanged: tappable
              ? (v) => setState(() => _down = v)
              : null,
          child: Padding(
            padding: widget.padding.add(EdgeInsets.only(bottom: widget.depth)),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
