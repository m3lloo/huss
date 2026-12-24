import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../core/widgets/states.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/world_life.dart';
import '../settings/sub_screen.dart';
import 'together_providers.dart';
import 'together_screen.dart';
import 'world/photobooth.dart';

/// The strips the two of us took in the photobooth, newest first.
List<StripCard> stripsOf(WidgetRef ref, String uid) => [
  ...WorldLife.decode(
    ref.watch(liveProvider((otherUid: uid, game: 'life'))).value?.data,
  ).gallery.reversed,
];

/// The gallery of the photobooth in Our little world. The strips are drawn from
/// what was remembered about them, for both of you.
class PhotoStripsScreen extends ConsumerWidget {
  const PhotoStripsScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PartnerGate(
    uid: uid,
    builder: (context, c) {
      final live = ref.watch(liveProvider((otherUid: uid, game: 'life')));
      final strips = stripsOf(ref, uid);
      final width = MediaQuery.sizeOf(context).width - 40;
      final across = (width / 150).floor().clamp(2, 6);
      return SubScreen(
        title: 'Photo strips',
        children: [
          if (strips.isEmpty)
            live.isLoading
                ? const Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: LoadingState(),
                  )
                : EmptyState(
                    title: 'No strips yet',
                    message:
                        'Meet ${c.other.displayName} at the photobooth in the '
                        'mall, in Our little world. Every strip you take ends '
                        'up here.',
                    icon: Icons.theaters_rounded,
                  ),
          // A row at a time, so only what is on the screen gets drawn.
          for (var i = 0; i < strips.length; i += across)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = i; j < i + across; j++) ...[
                    if (j > i) const SizedBox(width: 14),
                    Expanded(
                      child: j < strips.length
                          ? _Tile(
                              key: ValueKey(strips[j].at),
                              card: strips[j],
                              onTap: () => _open(context, strips[j]),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );

  void _open(BuildContext context, StripCard card) => showDialog<void>(
    context: context,
    builder: (_) => _StripDialog(uid: uid, card: card),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.card, required this.onTap});

  final StripCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: StripView(card),
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Text(
              stripDay(card),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}

/// One strip, large, with what can be done with it.
class _StripDialog extends ConsumerStatefulWidget {
  const _StripDialog({required this.uid, required this.card});

  final String uid;
  final StripCard card;

  @override
  ConsumerState<_StripDialog> createState() => _StripDialogState();
}

class _StripDialogState extends ConsumerState<_StripDialog> {
  bool _busy = false, _saved = false, _sure = false;
  String? _note;

  Future<void> _run(Future<String?> Function() what) async {
    if (_busy) return;
    setState(() => _busy = true);
    final note = await what();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = note;
    });
  }

  Future<String?> _save() async {
    final (:ok, :note) = await saveStrip(ref, widget.card);
    _saved = ok;
    return note;
  }

  /// The first tap asks, the second does it: it is gone for both of you.
  Future<void> _delete() async {
    if (!_sure) {
      setState(() {
        _sure = true;
        _note = 'This takes it away for both of you.';
      });
      return;
    }
    await _run(() async {
      try {
        await ref.read(spaceRepositoryProvider).editLife(
          pairIdFor(ref.read(sessionProvider), widget.uid),
          (cur, _) {
            final o = Life.dropStrip(
              WorldLife.decode(cur),
              todayKey(),
              widget.card.at,
            );
            return (text: o.life.encode(), coins: 0);
          },
        );
        if (mounted) Navigator.of(context).pop();
        return null;
      } catch (e) {
        _sure = false;
        return e is AppFailure
            ? e.message
            : 'Could not delete it. Please try again.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final online = isOnline(ref);
    final size = MediaQuery.sizeOf(context);
    final wide = size.width > size.height;
    final note = _note;
    final strip = InteractiveViewer(
      maxScale: 5,
      child: Center(child: StripView(widget.card)),
    );
    final actions = [
      FilledButton.icon(
        onPressed: _busy || _saved ? null : () => _run(_save),
        icon: Icon(_saved ? Icons.check_rounded : Icons.download_rounded),
        label: Text(_saved ? 'Saved' : 'Save'),
      ),
      FilledButton.tonalIcon(
        onPressed: _busy ? null : () => _run(() => shareStrip(widget.card)),
        icon: const Icon(Icons.share_rounded),
        label: const Text('Share'),
      ),
      TextButton.icon(
        onPressed: _busy || !online ? null : _delete,
        icon: Icon(Icons.delete_outline_rounded, color: AppColors.error),
        label: Text(
          _sure ? 'Yes, delete' : 'Delete',
          style: TextStyle(color: AppColors.error),
        ),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
    ];
    final side = SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (note != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(note, textAlign: TextAlign.center),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: actions,
          ),
        ],
      ),
    );
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: wide
            ? Row(
                children: [
                  Expanded(flex: 3, child: strip),
                  const SizedBox(width: 14),
                  Expanded(flex: 2, child: Center(child: side)),
                ],
              )
            : Column(
                children: [
                  Expanded(child: strip),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(120, size.height * .3),
                    ),
                    child: side,
                  ),
                ],
              ),
      ),
    );
  }
}
