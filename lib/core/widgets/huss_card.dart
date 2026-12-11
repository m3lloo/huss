import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// An open section: no fill, no border, no corners. Content sits directly on
/// the page, separated from what follows by a hairline.
class HussCard extends StatelessWidget {
  const HussCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 14),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
          ),
        ),
        child: child,
      ),
    );
  }
}
