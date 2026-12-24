import 'package:material_ui/material_ui.dart';

import '../../core/location/saved_places.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui.dart';

/// Asks for a name and whether to say when someone arrives or leaves.
/// Returns null when cancelled.
Future<({String name, bool alert})?> askPlace(BuildContext context) {
  final name = TextEditingController();
  var alert = true, nameless = false;
  return showDialog<({String name, bool alert})>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: const Text('Save this place'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'Home, Work, Cafe...',
                errorText: nameless ? 'Give it a name first' : null,
              ),
              onChanged: (_) {
                if (nameless) setState(() => nameless = false);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tell me when they arrive or leave'),
              subtitle: const Text(
                'Only while the map is open, and only if they share their location.',
              ),
              value: alert,
              onChanged: (v) => setState(() => alert = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = name.text.trim();
              if (n.isEmpty) return setState(() => nameless = true);
              Navigator.pop(context, (name: n, alert: alert));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}

/// The saved places in the map sheet, with the alert switch and a delete.
class SavedPlaceRows extends StatelessWidget {
  const SavedPlaceRows({
    super.key,
    required this.places,
    required this.onFocus,
    required this.onAlert,
    required this.onDelete,
  });

  final List<SavedPlace> places;
  final void Function(SavedPlace) onFocus;
  final void Function(SavedPlace, bool) onAlert;
  final void Function(SavedPlace) onDelete;

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 8),
        child: Text('Press and hold the map to save a place.'),
      );
    }
    return Column(
      children: [
        for (final p in places)
          InfoRow(
            leading: const IconBubble(Icons.place_rounded),
            title: p.name,
            subtitle: p.alert ? 'Alerts on' : 'Alerts off',
            onTap: () => onFocus(p),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LabeledSwitch(
                  label: 'Alerts for ${p.name}',
                  value: p.alert,
                  onChanged: (v) => onAlert(p, v),
                ),
                IconButton(
                  tooltip: 'Delete ${p.name}',
                  onPressed: () => onDelete(p),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
