import 'package:material_ui/material_ui.dart';

import '../../core/utils/text_limit.dart';
import '../../domain/repositories/huss_repository.dart';

/// Asks for a short note to send with the next HUSS. Returns the text, an
/// empty string to clear it, or `null` if the person backed out.
Future<String?> showHussNoteDialog(BuildContext context, String current) {
  return showDialog<String>(
    context: context,
    builder: (_) => _NoteDialog(current: current),
  );
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.current});

  final String current;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add a note'),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: maxHussNote,
        inputFormatters: const [TextLimit(maxHussNote)],
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
        decoration: const InputDecoration(
          hintText: 'Thinking of you...',
          helperText: 'Sent with your next HUSS',
        ),
      ),
      actions: [
        if (widget.current.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Remove'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => Navigator.pop(context, _text.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
