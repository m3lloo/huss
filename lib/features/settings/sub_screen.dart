import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui.dart';

export '../../core/widgets/ui.dart' show SectionLabel;

/// Frame for the screens opened from Settings: a back button, a title and a
/// scrolling body.
class SubScreen extends StatelessWidget {
  const SubScreen({
    super.key,
    required this.title,
    required this.children,
    this.padding = true,
  });

  final String title;
  final List<Widget> children;
  final bool padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom + 32,
        ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              8,
              MediaQuery.paddingOf(context).top + 4,
              24,
              0,
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
          ),
          for (final c in _grouped(children))
            padding && c is! SectionLabel && c is! RowGroup
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: c,
                  )
                : c,
        ],
      ),
    );
  }
}

/// Puts rows that follow each other into one block.
List<Widget> _grouped(List<Widget> all) {
  final out = <Widget>[];
  var run = <Widget>[];
  void close() {
    if (run.isNotEmpty) out.add(RowGroup(children: run));
    run = [];
  }

  for (final w in all) {
    if (w is InfoRow) {
      run.add(w);
    } else {
      close();
      out.add(w);
    }
  }
  close();
  return out;
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}
