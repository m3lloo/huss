import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart' show showSnack;

/// Stays well inside the 1 MB limit of a database document.
const maxPhotoBytes = 480000;

/// Opens the camera or gallery, shrinks the picture and returns it as base64,
/// or null (with a short message) when nothing usable was picked.
Future<String?> pickPhotoBase64(
  BuildContext context,
  ImageSource source,
) async {
  final XFile? file;
  try {
    file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 70,
    );
  } catch (_) {
    if (context.mounted) showSnack(context, 'Could not open the camera.');
    return null;
  }
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > maxPhotoBytes) {
    if (context.mounted) {
      showSnack(context, 'That photo is too large. Try another.');
    }
    return null;
  }
  return base64Encode(bytes);
}

final _decoded = <String, Uint8List>{};

Uint8List decodePhoto(String data) {
  // Photos are small, but decoding on every rebuild is still wasteful.
  if (_decoded.length > 60) _decoded.clear();
  return _decoded.putIfAbsent(data, () {
    try {
      return base64Decode(data);
    } on FormatException {
      return Uint8List(0);
    }
  });
}

class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.photo, required this.onTap});

  final DatePhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Open photo',
      child: InkWell(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            decodePhoto(photo.data),
            fit: BoxFit.cover,
            cacheWidth: 360,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => ColoredBox(
              color: AppColors.surface,
              child: const Icon(Icons.broken_image_rounded),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a photo full size. [onDelete] is given only for my own photos.
void showPhotoDialog(
  BuildContext context,
  DatePhoto p, {
  VoidCallback? onDelete,
}) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InteractiveViewer(
              child: Image.memory(
                decodePhoto(p.data),
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onDelete != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  label: Text(
                    'Delete',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
