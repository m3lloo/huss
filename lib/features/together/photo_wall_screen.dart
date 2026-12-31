import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart';
import 'date_calendar_screen.dart' show monthNames;
import 'photo_widgets.dart';
import 'together_providers.dart';
import 'together_screen.dart';

/// Every photo from every date you shared, newest day first, plus a quick
/// "photo of the day" that lands on today's date.
class PhotoWallScreen extends ConsumerStatefulWidget {
  const PhotoWallScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<PhotoWallScreen> createState() => _PhotoWallScreenState();
}

class _PhotoWallScreenState extends ConsumerState<PhotoWallScreen> {
  bool _busy = false;

  String get _pair => pairIdFor(ref.read(sessionProvider), widget.uid);

  Future<void> _photoOfTheDay(ImageSource source) async {
    final b64 = await pickPhotoBase64(context, source);
    if (b64 == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(spaceRepositoryProvider);
      final me = ref.read(sessionProvider).user?.uid ?? '';
      final today = DatePlan.dayKey(DateTime.now());
      final dates = ref.read(datesProvider(widget.uid)).value ?? const [];
      if (!dates.any((d) => d.day == today)) {
        final plan = DatePlan(day: today, title: 'Photo of the day');
        // Changes nothing if the day turns out to have a date already.
        await repo.saveDate(_pair, plan, myUid: me, from: plan);
      }
      await repo.addPhoto(_pair, today, myUid: me, base64Jpeg: b64);
      if (mounted) showSnack(context, 'Added to your photo wall');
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

  Future<void> _delete(String day, String id) async {
    try {
      await ref.read(spaceRepositoryProvider).deletePhoto(_pair, day, id);
    } catch (e) {
      if (!mounted) return;
      showSnack(
        context,
        e is AppFailure
            ? e.message
            : 'Could not delete that photo. Please try again.',
      );
    }
  }

  void _pickSource() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InfoRow(
              leading: const IconBubble(Icons.photo_camera_rounded),
              title: 'Take a photo',
              onTap: () {
                Navigator.pop(context);
                _photoOfTheDay(ImageSource.camera);
              },
            ),
            InfoRow(
              leading: const IconBubble(Icons.photo_library_rounded),
              title: 'Choose from your gallery',
              divider: false,
              onTap: () {
                Navigator.pop(context);
                _photoOfTheDay(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) {
        final known = ref.watch(datesProvider(widget.uid));
        final dates = [...?known.value]..sort((a, b) => b.day.compareTo(a.day));
        final online = isOnline(ref);
        return SubScreen(
          title: 'Photo wall',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _busy || !online ? null : _pickSource,
                icon: const Icon(Icons.add_a_photo_rounded),
                label: Text(
                  online
                      ? 'Add a photo of the day'
                      : 'Photos need a connection',
                ),
              ),
            ),
            for (final d in dates)
              _DaySection(
                key: ValueKey(d.day),
                uid: widget.uid,
                date: d,
                onOpen: (p) => showPhotoDialog(
                  context,
                  p,
                  onDelete: p.by == ref.read(sessionProvider).user?.uid
                      ? () => _delete(d.day, p.id)
                      : null,
                ),
              ),
            // Not before the dates are here, or they would seem to be gone.
            if (known.hasValue)
              _NoPhotos(
                uid: widget.uid,
                dates: dates,
                name: c.other.displayName,
              ),
          ],
        );
      },
    );
  }
}

/// Says so when none of the [dates] has a photo. It stops looking at the first
/// one that does.
class _NoPhotos extends ConsumerWidget {
  const _NoPhotos({required this.uid, required this.dates, required this.name});

  final String uid, name;
  final List<DatePlan> dates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    for (final d in dates) {
      final photos = ref.watch(datePhotosProvider((otherUid: uid, day: d.day)));
      if (photos.isLoading || (photos.value?.isNotEmpty ?? false)) {
        return const SizedBox.shrink();
      }
    }
    return EmptyState(
      title: 'No photos yet',
      message: 'Photos you and $name add to your dates show up here.',
      icon: Icons.photo_library_rounded,
    );
  }
}

class _DaySection extends ConsumerWidget {
  const _DaySection({
    super.key,
    required this.uid,
    required this.date,
    required this.onOpen,
  });

  final String uid;
  final DatePlan date;
  final void Function(DatePhoto) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos =
        ref.watch(datePhotosProvider((otherUid: uid, day: date.day))).value ??
        const <DatePhoto>[];
    if (photos.isEmpty) return const SizedBox.shrink();
    final d = date.date;
    final label = '${monthNames[d.month - 1]} ${d.day}, ${d.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(date.title.isEmpty ? label : '$label · ${date.title}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final p in photos)
                PhotoTile(photo: p, onTap: () => onOpen(p)),
            ],
          ),
        ),
      ],
    );
  }
}
