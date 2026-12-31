import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/space.dart';
import '../../../domain/repositories/film_music_repository.dart';
import '../../../domain/world_life.dart';
import '../games/solo/solo_screens.dart';
import '../games/together_games.dart';
import '../room/room3d.dart';
import '../room_catalog.dart';
import 'film_music.dart';
import 'films.dart';
import 'food.dart';
import 'music_transfer.dart';
import 'places.dart';
import 'rides.dart' show rides;
import 'story.dart';
import 'uses.dart' show usesOf;
import 'world_ui.dart';

// Every counter and list of the world: what the side panel shows.

const _bold = TextStyle(fontWeight: FontWeight.w800);
TextStyle get _muted => TextStyle(color: AppColors.textMuted, fontSize: 12.5);

/// A row on a menu: a picture, words, and a button that says what it costs.
class _Line extends StatelessWidget {
  const _Line({
    required this.picture,
    required this.title,
    required this.about,
    required this.action,
    this.onTap,
    this.price,
    this.extra,
  });

  final Widget picture;
  final String title, about, action;
  final int? price;
  final VoidCallback? onTap;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
        child: Row(
          children: [
            SizedBox(width: 64, height: 60, child: picture),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: _bold),
                  if (about.isNotEmpty) Text(about, style: _muted),
                  ?extra,
                ],
              ),
            ),
            const SizedBox(width: 8),
            _Buy(action: action, price: price, what: title, onTap: onTap),
          ],
        ),
      ),
    ),
  );
}

class _Buy extends StatelessWidget {
  const _Buy({
    required this.action,
    required this.what,
    this.price,
    this.onTap,
  });

  final String action, what;
  final int? price;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    final fg = on ? AppColors.onAccent : AppColors.textMuted;
    return Press(
      label: price == null ? '$action $what' : '$action $what, $price coins',
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: on ? AppColors.accent : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: price == null
            ? Text(action, style: _bold.copyWith(color: fg))
            : CoinLabel(price!, color: fg),
      ),
    );
  }
}

Widget _food(String id) => RepaintBoundary(
  child: CustomPaint(
    size: Size.infinite,
    painter: FurniturePainter(
      foodFor(id),
      near: true,
      tree: () => mealFor(id).tree,
    ),
  ),
);

/// Hiromitsu, the cafe and every stall: what there is, group by group, and for
/// what is eaten on the way whether it is for one or for two.
class MenuPanel extends StatefulWidget {
  const MenuPanel({
    super.key,
    required this.title,
    required this.note,
    required this.menu,
    required this.coins,
    required this.busy,
    required this.onOrder,
    required this.onClose,
    this.forTwo = false,
  });

  final String title, note;
  final List<Dish> menu;
  final int coins;
  final bool busy;

  /// What is picked at first: two of everything, or one.
  final bool forTwo;
  final void Function(Dish dish, {required bool two}) onOrder;
  final VoidCallback onClose;

  @override
  State<MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<MenuPanel> {
  late bool _two = widget.forTwo;
  String _group = '';

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final groups = {for (final d in w.menu) d.group};
    final list = [
      for (final d in w.menu)
        if (_group.isEmpty || d.group == _group) d,
    ];
    // Plates are always for two, so there is nothing to choose.
    final choice = list.any((d) => !d.seated);
    return SidePanel(
      title: w.title,
      note: w.note,
      coins: w.coins,
      onClose: w.onClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (groups.length > 1)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final g in ['', ...groups])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(g.isEmpty ? 'All' : g),
                        selected: _group == g,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _group = g);
                        },
                      ),
                    ),
                ],
              ),
            ),
          if (choice)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 4),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.person_rounded),
                    label: Text('Just me'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.group_rounded),
                    label: Text('For two'),
                  ),
                ],
                selected: {_two},
                onSelectionChanged: (v) {
                  HapticFeedback.selectionClick();
                  setState(() => _two = v.first);
                },
              ),
            ),
          Expanded(
            child: ListView.builder(
              // Every group from its top.
              key: ValueKey(_group),
              padding: const EdgeInsets.only(top: 4, bottom: 6),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final d = list[i], price = d.priceFor(two: _two);
                final can = !w.busy && w.coins >= price;
                return _Line(
                  picture: _food(d.id),
                  title: !d.seated && _two ? '${d.name} x2' : d.name,
                  about: d.about,
                  action: 'Order',
                  price: price,
                  onTap: can ? () => w.onOrder(d, two: _two) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The stove at home: recipes, and what is in the pantry for them.
class KitchenPanel extends StatelessWidget {
  const KitchenPanel({
    super.key,
    required this.life,
    required this.busy,
    required this.onCook,
    required this.onShop,
    required this.onClose,
  });

  final WorldLife life;
  final bool busy;
  final ValueChanged<Recipe> onCook;
  final VoidCallback onShop, onClose;

  bool _can(Recipe r) => r.needs.every((n) => (life.pantry[n] ?? 0) > 0);

  @override
  Widget build(BuildContext context) {
    final list = [...recipes]
      ..sort((a, b) => (_can(a) ? 0 : 1) - (_can(b) ? 0 : 1));
    return SidePanel(
      title: 'Kitchen',
      note: '${life.cooked.length} of ${recipes.length} recipes made',
      onClose: onClose,
      footer: Padding(
        padding: const EdgeInsets.all(10),
        child: FilledButton.icon(
          onPressed: onShop,
          icon: const Icon(Icons.shopping_cart_rounded),
          label: const Text('Go to the grocery'),
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 6),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final r = list[i];
          return _Line(
            picture: _food(r.dish),
            title: r.name,
            about: '',
            action: 'Cook',
            onTap: busy || !_can(r) ? null : () => onCook(r),
            extra: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final n in r.needs)
                    _Needed(groceryById(n), life.pantry[n] ?? 0),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Needed extends StatelessWidget {
  const _Needed(this.item, this.have);
  final Grocery item;
  final int have;

  @override
  Widget build(BuildContext context) => Semantics(
    label: have > 0 ? '${item.name}, you have $have' : '${item.name}, missing',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          have > 0 ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 14,
          color: have > 0 ? AppColors.success : AppColors.textMuted,
        ),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            item.name,
            style: _muted.copyWith(color: have > 0 ? AppColors.text : null),
          ),
        ),
      ],
    ),
  );
}

/// Shelves with steppers, and one till for the whole basket.
class GroceryPanel extends StatefulWidget {
  const GroceryPanel({
    super.key,
    required this.life,
    required this.coins,
    required this.busy,
    required this.onBuy,
    required this.onClose,
  });

  final WorldLife life;
  final int coins;
  final bool busy;

  /// True when it was paid for.
  final Future<bool> Function(Map<String, int> basket) onBuy;
  final VoidCallback onClose;

  @override
  State<GroceryPanel> createState() => _GroceryPanelState();
}

class _GroceryPanelState extends State<GroceryPanel> {
  final _basket = <String, int>{};

  int get _total =>
      _basket.entries.fold(0, (s, e) => s + groceryById(e.key).price * e.value);

  void _add(Grocery g, int by) {
    HapticFeedback.selectionClick();
    setState(() {
      final n = (_basket[g.id] ?? 0) + by;
      n <= 0 ? _basket.remove(g.id) : _basket[g.id] = math.min(9, n);
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _total;
    final can = total > 0 && total <= widget.coins && !widget.busy;
    return SidePanel(
      title: 'Grocery',
      note: 'What you buy goes to the kitchen at home',
      coins: widget.coins,
      onClose: widget.onClose,
      footer: Padding(
        padding: const EdgeInsets.all(10),
        child: FilledButton(
          onPressed: can
              ? () async {
                  if (await widget.onBuy({..._basket}) && mounted) {
                    setState(_basket.clear);
                  }
                }
              : null,
          child: Text(
            total == 0
                ? 'Pick something'
                : total > widget.coins
                ? 'That is $total coins, too much for now'
                : 'Pay $total coins',
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 6),
        children: [
          for (final (i, g) in groceries.indexed) ...[
            if (i == 0 || groceries[i - 1].group != g.group)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
                child: Semantics(
                  header: true,
                  child: Text(
                    g.group,
                    style: _bold.copyWith(color: AppColors.accent),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 8, 2),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: Color(g.color),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black12),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.name, style: _bold),
                        Text(
                          '${g.price} ${g.price == 1 ? 'coin' : 'coins'}, '
                          '${widget.life.pantry[g.id] ?? 0} at home',
                          style: _muted,
                        ),
                      ],
                    ),
                  ),
                  if (_basket.containsKey(g.id)) ...[
                    IconButton(
                      tooltip: 'One ${g.name} less',
                      onPressed: () => _add(g, -1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text('${_basket[g.id]}', style: _bold),
                  ],
                  IconButton(
                    tooltip: 'Add ${g.name}',
                    onPressed: () => _add(g, 1),
                    icon: Icon(
                      Icons.add_circle_rounded,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The ticket booth: posters, and one ticket for two.
class TicketPanel extends StatelessWidget {
  const TicketPanel({
    super.key,
    required this.life,
    required this.coins,
    required this.busy,
    required this.leads,
    required this.pair,
    required this.onBuy,
    required this.onClose,
  });

  final WorldLife life;
  final int coins;
  final bool busy;
  final (AvatarConfig, AvatarConfig) leads;

  /// The space of the two, who I am and what the other is called.
  final ({String id, String me, String theirName}) pair;
  final ValueChanged<Film> onBuy;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = life.ticket;
    final now = SharedClock.ms;
    final holds = t != null && !Life.over(t, now, filmById(t.film).length);
    // Not playing, so it can be handed in for another film.
    final swaps = holds && t.idle;
    return SidePanel(
      title: 'Now showing',
      note: holds
          ? swaps
                ? t.held != null
                      ? '${filmById(t.film).name} is paused at '
                            '${filmTime(t.held! / 1000)}. Take a seat to go on, '
                            'or swap the tickets for free.'
                      : 'You have tickets for ${filmById(t.film).name}. Take '
                            'a seat, or swap them for free.'
                : '${filmById(t.film).name} is playing. Take a seat!'
          : 'One ticket is for you and ${pair.theirName}, $ticketPrice coins. '
                'Watch alone or together. Jump Then Fall is only for the two '
                'of you.',
      coins: coins,
      onClose: onClose,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        children: [
          for (final f in films)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: SizedBox(
                        height: 118,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: FilmPainter(
                              film: f,
                              time: posterTime[f.id] ?? 20,
                              a: leads.$1,
                              b: leads.$2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 10, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.name, style: displayStyle(17)),
                                const SizedBox(height: 2),
                                Text(f.about, style: _muted),
                                Text(
                                  '${f.kind}, ${(f.seconds / 60).round()} minutes'
                                  '${f.forTwo ? ', only together' : ''}'
                                  '${life.films.contains(f.id) ? ', seen' : ''}',
                                  style: _muted,
                                ),
                                if (f.cues.isNotEmpty) _OwnMusic(f, pair),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          holds && t.film == f.id
                              ? Icon(
                                  Icons.confirmation_num_rounded,
                                  color: AppColors.accent,
                                  size: 32,
                                  semanticLabel: 'You have tickets',
                                )
                              : _Buy(
                                  action: 'Tickets for',
                                  what: f.name,
                                  price: swaps ? 0 : ticketPrice,
                                  onTap:
                                      busy ||
                                          !swaps &&
                                              (holds || coins < ticketPrice)
                                      ? null
                                      : () => onBuy(f),
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lets a film play with a sound file from this phone instead of its own songs,
/// and sends that file to the other one's phone.
class _OwnMusic extends ConsumerStatefulWidget {
  const _OwnMusic(this.film, this.pair);

  final Film film;
  final ({String id, String me, String theirName}) pair;

  @override
  ConsumerState<_OwnMusic> createState() => _OwnMusicState();
}

class _OwnMusicState extends ConsumerState<_OwnMusic> {
  bool _has = false, _busy = false;
  String? _said;

  Film get _film => widget.film;
  MusicTransfer get _transfer => ref.read(musicTransferProvider.notifier);

  @override
  void initState() {
    super.initState();
    _look();
  }

  Future<void> _look() async {
    final path = await OwnMusic.path(_film);
    if (mounted) setState(() => _has = path != null);
  }

  Future<void> _do(Future<String?> Function() work) async {
    setState(() {
      _busy = true;
      _said = null;
    });
    final said = await work();
    await _look();
    if (mounted) {
      setState(() {
        _busy = false;
        _said = said;
      });
    }
  }

  Future<String?> _pick() async {
    final minutes = (_film.seconds / 60).round();
    return switch (await OwnMusic.pick(_film)) {
      MusicPick.saved || MusicPick.cancelled => null,
      MusicPick.wrongLength =>
        'That file is not as long as the movie ($minutes minutes).',
      MusicPick.failed => 'That file could not be opened.',
    };
  }

  Widget _button(IconData icon, String text, Future<String?> Function() work) =>
      TextButton.icon(
        onPressed: _busy ? null : () => _do(work),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        icon: Icon(icon, size: 18),
        label: Text(text),
      );

  @override
  Widget build(BuildContext context) {
    final pair = widget.pair;
    final them = pair.theirName;
    // It may arrive from the world while this is open.
    ref.listen(musicTransferProvider, (_, now) {
      if (now.move == MusicMove.none) _look();
    });
    final going = ref.watch(musicTransferProvider);
    if (going.move != MusicMove.none) return MusicProgressLine(going, them);
    final sent = ref
        .watch(sentMusicProvider((pair: pair.id, film: _film.id)))
        .value;
    final mine = sent?.by == pair.me;
    final gift = !mine && sent?.state == MusicState.ready;
    final waiting = mine && sent?.state == MusicState.ready;
    final said =
        _said ??
        going.problem ??
        (gift
            ? '$them sent you music for this movie.'
            : waiting
            ? 'Sent! It waits here until $them gets it.'
            : mine && sent?.state == MusicState.got
            ? '$them has your music.'
            : !mine && sent?.state == MusicState.sending
            ? '$them is sending you music.'
            : mine && sent?.state == MusicState.sending
            ? 'The sending stopped half way. Please send it again.'
            : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          children: [
            if (gift)
              _button(
                Icons.download_rounded,
                'Get it (${sent!.megabytes} MB)',
                () async {
                  await _transfer.get(pair.id, _film, sent);
                  return null;
                },
              ),
            if (!_has)
              _button(Icons.library_music_rounded, 'Use my own music', _pick)
            else ...[
              if (!waiting && !gift)
                _button(Icons.send_rounded, 'Send it to $them', () async {
                  await _transfer.send(pair.id, _film, myUid: pair.me);
                  return null;
                }),
              _button(Icons.music_off_rounded, 'Remove my own music', () async {
                await OwnMusic.remove(_film);
                return null;
              }),
            ],
            if (waiting)
              _button(Icons.undo_rounded, 'Take it back', () async {
                await _transfer.takeBack(pair.id, _film, myUid: pair.me);
                return null;
              }),
          ],
        ),
        if (said != null) Text(said, style: _muted),
      ],
    );
  }
}

/// How far the music is on its way to the other phone, or to this one.
class MusicProgressLine extends StatelessWidget {
  const MusicProgressLine(this.going, this.theirName, {super.key});

  final MusicProgress going;
  final String theirName;

  @override
  Widget build(BuildContext context) {
    final share = going.total == 0 ? null : going.done / going.total;
    final what = going.move == MusicMove.sending
        ? 'Sending the music to $theirName'
        : 'Getting the music from $theirName';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$what${share == null ? '' : ', ${(share * 100).floor()}%'}. '
            'Keep HUSS open.',
            style: _muted,
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: share),
        ],
      ),
    );
  }
}

/// The boutique: looks that come in two halves.
class OutfitPanel extends StatelessWidget {
  const OutfitPanel({
    super.key,
    required this.mine,
    required this.theirs,
    required this.theirName,
    required this.busy,
    required this.onWear,
    required this.onClose,
  });

  final AvatarConfig mine, theirs;
  final String theirName;
  final bool busy;

  /// Puts half [half] of the look on me, and asks my partner for the other.
  final void Function(MatchLook look, int half) onWear;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final now = AvatarConfig.matchOf(mine, theirs);
    return SidePanel(
      title: 'Matching outfits',
      note: now == null
          ? 'Tap the half you want. $theirName is asked to wear the other.'
          : 'You two are matching: ${now.name}',
      onClose: onClose,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 140 + MediaQuery.textScalerOf(context).scale(26),
        ),
        itemCount: AvatarConfig.matchLooks.length,
        itemBuilder: (context, i) {
          final m = AvatarConfig.matchLooks[i];
          return DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: 2,
                color: identical(m, now)
                    ? AppColors.accent
                    : Colors.transparent,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      for (var h = 0; h < 2; h++)
                        Expanded(
                          child: Press(
                            label: 'Wear ${m.name}, half ${h + 1}',
                            onTap: busy ? null : () => onWear(m, h),
                            child: RepaintBoundary(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: BlockyCharacterPainter(
                                    config: m.half(h, h == 0 ? mine : theirs),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                  child: Text(
                    m.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _bold.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The solo games, on the arcade machines.
class ArcadePanel extends StatelessWidget {
  const ArcadePanel({
    super.key,
    required this.space,
    required this.me,
    required this.them,
    required this.theirName,
    required this.onPlay,
    required this.onClose,
  });

  final Space space;

  /// Who we are in the scores.
  final String me, them;
  final String theirName;

  /// The game to open, by its place under `/together/<uid>/`.
  final ValueChanged<String> onPlay;
  final VoidCallback onClose;

  String _solo(SoloEntry g) {
    final mine = g.game.bestOf(space.scores, me);
    final theirs = g.game.bestOf(space.scores, them);
    if (mine == 0 && theirs == 0) return g.blurb;
    return 'Best: you $mine, $theirName $theirs';
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
    child: Semantics(header: true, child: Text(text, style: displayStyle(16))),
  );

  @override
  Widget build(BuildContext context) => SidePanel(
    title: 'Arcade',
    note: 'All your games. The coins go to the purse you share',
    onClose: onClose,
    child: ListView(
      padding: const EdgeInsets.only(top: 6),
      children: [
        _title('Play together'),
        for (final g in togetherGames)
          _Line(
            picture: Icon(g.icon, color: g.color, size: 36),
            title: g.title,
            about: g.path == 'sync' && space.bestTeam > 0
                ? 'Best sync ${space.bestTeam}%'
                : g.blurb,
            action: 'Play',
            onTap: () => onPlay(g.path),
          ),
        _title('Play solo'),
        for (final g in soloRoutes)
          _Line(
            picture: Icon(g.icon, color: g.color, size: 36),
            title: g.game.title,
            about: _solo(g),
            action: 'Play',
            onTap: () => onPlay('solo/${g.path}'),
          ),
      ],
    ),
  );
}

/// The board at the entrance of the fair: every ride, and the way to it.
class RidesPanel extends StatelessWidget {
  const RidesPanel({super.key, required this.onGo, required this.onClose});

  /// Goes to the ride with this id.
  final ValueChanged<String> onGo;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SidePanel(
    title: 'Rides',
    note: 'All of them are free tonight',
    onClose: onClose,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 12, 12),
      children: [
        for (final MapEntry(key: id, value: r) in rides.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(usesOf[id]!.icon, color: AppColors.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name, style: _bold),
                      Text(r.about, style: _muted),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => onGo(id),
                  child: Semantics(
                    label: 'Go to ${r.name}',
                    excludeSemantics: true,
                    child: const Text('Go'),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Today's three jobs, the level of the couple and the people they know.
class TasksPanel extends StatelessWidget {
  const TasksPanel({
    super.key,
    required this.life,
    required this.onGo,
    required this.onClose,
  });

  final WorldLife life;

  /// Travel to a place.
  final ValueChanged<String> onGo;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final day = todayKey(), now = life.on(day);
    final tasks = tasksOf(day);
    final people = cast.entries
        .where((e) => (life.friends[e.key] ?? 0) > 0)
        .toList();
    return SidePanel(
      title: 'Level ${life.level}: ${levelName(life.level)}',
      note: '${xpFor(life.level + 1) - life.xp} more to the next level',
      onClose: onClose,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 12),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: life.progress,
              minHeight: 10,
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              semanticsLabel: 'Progress to the next level',
            ),
          ),
          const SizedBox(height: 14),
          Text('Today', style: displayStyle(16)),
          Text(
            '$taskCoins coins each, and $allTasksCoins more for all three',
            style: _muted,
          ),
          for (final t in tasks)
            Row(
              children: [
                Icon(
                  now.done.contains(t.id)
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: now.done.contains(t.id)
                      ? AppColors.success
                      : AppColors.textMuted,
                  semanticLabel: now.done.contains(t.id) ? 'Done' : 'To do',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.text, style: _bold),
                      Text(placeById(t.place).name, style: _muted),
                    ],
                  ),
                ),
                if (!now.done.contains(t.id))
                  TextButton(
                    onPressed: () => onGo(t.place),
                    child: const Text('Go'),
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
          const SizedBox(height: 10),
          Text('People in town', style: displayStyle(16)),
          if (people.isEmpty)
            Text(
              'Nobody yet. Talk to someone behind a counter, they all have a '
              'story and tell it a bit at a time.',
              style: _muted,
            ),
          for (final e in people)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  AvatarBadge(config: e.value.look, size: 38),
                  const SizedBox(width: 10),
                  Expanded(child: Text(e.value.name, style: _bold)),
                  Text(
                    '${math.min(life.friends[e.key]!, e.value.chapters.length)}'
                    ' of ${e.value.chapters.length} chapters',
                    style: _muted,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Every piece of furniture, by kind: to buy, and to place or find when
/// decorating.
class FurnitureGrid extends StatefulWidget {
  const FurnitureGrid({
    super.key,
    required this.space,
    required this.placed,
    required this.onBuy,
    this.selected,
    this.onPlace,
    this.onSelect,
  });

  final Space space;
  final List<PlacedItem> placed;
  final String? selected;
  final ValueChanged<RoomItem> onBuy;

  /// Null in the shop, where things can only be bought.
  final ValueChanged<RoomItem>? onPlace;
  final ValueChanged<String>? onSelect;

  @override
  State<FurnitureGrid> createState() => _FurnitureGridState();
}

class _FurnitureGridState extends State<FurnitureGrid> {
  RoomCategory _category = RoomCategory.values.first;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final i in roomItems)
        if (i.category == _category) i,
    ];
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 4),
            children: [
              for (final cat in RoomCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat.label),
                    showCheckmark: false,
                    selected: cat == _category,
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            key: ValueKey(_category),
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 150,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 104 + MediaQuery.textScalerOf(context).scale(38),
            ),
            itemCount: shown.length,
            itemBuilder: (context, i) => _tile(shown[i]),
          ),
        ),
      ],
    );
  }

  /// A piece as it really looks, with its price or what a tap will do.
  Widget _tile(RoomItem item) {
    final w = widget;
    final owned = w.space.owned.contains(item.id);
    final out = w.placed.any((p) => p.id == item.id);
    final canBuy = w.space.coins >= item.price;
    final (String what, VoidCallback? tap) = !owned
        ? ('${item.price} coins', canBuy ? () => w.onBuy(item) : null)
        : out
        ? (
            'In your house',
            w.onSelect == null ? null : () => w.onSelect!(item.id),
          )
        : w.onPlace == null
        ? ('Yours', null)
        : ('Place', () => w.onPlace!(item));
    return Press(
      label: owned ? '${item.name}, $what' : 'Buy ${item.name}, $what',
      onTap: tap,
      child: AnimatedContainer(
        duration: Motion.quick,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 2,
            color: w.selected == item.id && out
                ? AppColors.accent
                : Colors.transparent,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          children: [
            Expanded(
              child: Opacity(
                opacity: owned || canBuy ? 1 : 0.45,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: FurniturePainter(furnitureFor(item.id)),
                  ),
                ),
              ),
            ),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            Text(
              what,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: tap == null || out
                    ? AppColors.textMuted
                    : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
