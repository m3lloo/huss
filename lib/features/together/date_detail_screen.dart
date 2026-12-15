import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart' show showSnack;
import 'date_calendar_screen.dart' show monthNames;
import 'together_providers.dart';
import 'together_screen.dart';

/// One day: the details of a date (title, place, time, notes, how it went) and
/// the photos you took together.
class DateDetailScreen extends ConsumerStatefulWidget {
  const DateDetailScreen({
    super.key,
    required this.uid,
    required this.day,
    this.idea,
  });

  final String uid;
  final String day;

  /// A suggested title, for a new date (from Date Roulette).
  final String? idea;

  @override
  ConsumerState<DateDetailScreen> createState() => _DateDetailScreenState();
}

class _DateDetailScreenState extends ConsumerState<DateDetailScreen> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _time = TextEditingController();
  final _notes = TextEditingController();
  int _mood = 0;
  bool _filled = false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _time.dispose();
    _notes.dispose();
    super.dispose();
  }

  String get _pair => pairIdFor(ref.read(sessionProvider), widget.uid);

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && done != null) showSnack(context, done);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          e is AppFailure
              ? e.message
              : 'Something went wrong. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _run(() async {
    await ref
        .read(spaceRepositoryProvider)
        .saveDate(
          _pair,
          DatePlan(
            day: widget.day,
            title: _title.text.trim(),
            place: _place.text.trim(),
            time: _time.text.trim(),
            notes: _notes.text.trim(),
            mood: _mood,
          ),
          myUid: ref.read(sessionProvider).user?.uid ?? '',
        );
  }, done: 'Saved');

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this date?'),
        content: const Text(
          'Its details and photos are removed for both of you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      await ref.read(spaceRepositoryProvider).deleteDate(_pair, widget.day);
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  /// Opens the camera (or gallery), shrinks the picture and shares it.
  Future<void> _addPhoto(ImageSource source, bool exists) async {
    if (!exists) {
      showSnack(context, 'Save the date first, then add photos.');
      return;
    }
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 70,
      );
    } catch (_) {
      if (mounted) showSnack(context, 'Could not open the camera.');
      return;
    }
    if (file == null) return;
    final bytes = await file.readAsBytes();
    // Stays well inside the 1 MB limit of a database document.
    if (bytes.length > 480000) {
      if (mounted) showSnack(context, 'That photo is too large. Try another.');
      return;
    }
    if (!mounted) return;
    await _run(
      () => ref
          .read(spaceRepositoryProvider)
          .addPhoto(
            _pair,
            widget.day,
            myUid: ref.read(sessionProvider).user?.uid ?? '',
            base64Jpeg: base64Encode(bytes),
          ),
      done: 'Photo added',
    );
  }

  void _pickSource(bool exists) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceHigh,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InfoRow(
              leading: const IconBubble(Icons.photo_camera_rounded),
              title: 'Take a photo together',
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.camera, exists);
              },
            ),
            InfoRow(
              leading: const IconBubble(Icons.photo_library_rounded),
              title: 'Choose from gallery',
              divider: false,
              onTap: () {
                Navigator.pop(context);
                _addPhoto(ImageSource.gallery, exists);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parsed = DatePlan.parseDay(widget.day);
    if (parsed == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          title: 'Unknown day',
          message: 'That is not a valid date.',
        ),
      );
    }
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) {
        final async = ref.watch(datesProvider(widget.uid));
        final dates = async.value ?? const <DatePlan>[];
        final existing = dates.where((d) => d.day == widget.day).firstOrNull;
        if (!_filled && (existing != null || async.hasValue)) {
          _filled = true;
          if (existing != null) {
            _title.text = existing.title;
            _place.text = existing.place;
            _time.text = existing.time;
            _notes.text = existing.notes;
            _mood = existing.mood;
          } else if (widget.idea != null) {
            _title.text = widget.idea!;
          }
        }
        final photos =
            ref
                .watch(
                  datePhotosProvider((otherUid: widget.uid, day: widget.day)),
                )
                .value ??
            const <DatePhoto>[];
        final past = parsed.isBefore(
          DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
          ),
        );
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
                  8,
                  0,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const Spacer(),
                    if (existing != null)
                      IconButton(
                        tooltip: 'Delete date',
                        onPressed: _busy ? null : _delete,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
                child: Text(
                  '${monthNames[parsed.month - 1]} ${parsed.day}, ${parsed.year}',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Text(
                  existing == null
                      ? 'Plan something with ${c.other.displayName}'
                      : (past ? 'A date to remember' : 'Coming up'),
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
              _field(_title, 'What are we doing?', Icons.favorite_rounded, 80),
              _field(_place, 'Where', Icons.place_rounded, 80),
              _field(
                _time,
                'What time (for example 7:30 PM)',
                Icons.schedule_rounded,
                20,
              ),
              _field(
                _notes,
                'Details, ideas, what to wear...',
                Icons.notes_rounded,
                1000,
                lines: 4,
              ),
              const SectionLabel('How was it?'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '$i of 5 hearts',
                        onPressed: () =>
                            setState(() => _mood = _mood == i ? 0 : i),
                        icon: Icon(
                          i <= _mood
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: AppColors.error,
                          size: 30,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: FilledButton(
                  onPressed: _busy ? null : _save,
                  child: Text(existing == null ? 'Save date' : 'Save changes'),
                ),
              ),
              const SectionLabel('Photos'),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _busy ? null : () => _pickSource(existing != null),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('Take a photo together'),
                ),
              ),
              if (photos.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    existing == null
                        ? 'Save the date to start your photo album.'
                        : 'No photos yet. Both of you can add some.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final p in photos)
                        _PhotoTile(photo: p, onTap: () => _viewPhoto(p)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon,
    int max, {
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: TextField(
        controller: c,
        maxLength: max,
        maxLines: lines,
        minLines: lines,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          counterText: '',
        ),
      ),
    );
  }

  void _viewPhoto(DatePhoto p) {
    final mine = p.by == ref.read(sessionProvider).user?.uid;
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
                  _decode(p.data),
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (mine)
                  TextButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _run(
                        () => ref
                            .read(spaceRepositoryProvider)
                            .deletePhoto(_pair, widget.day, p.id),
                      );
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
}

final _decoded = <String, Uint8List>{};

Uint8List _decode(String data) {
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

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.onTap});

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
            _decode(photo.data),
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
