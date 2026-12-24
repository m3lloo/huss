import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/couple_games.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/models/connection.dart';
import '../together_providers.dart';
import 'game_frame.dart';

/// Hearts & Stars: tic-tac-toe for two, taking turns from your own phones.
class TttScreen extends ConsumerStatefulWidget {
  const TttScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<TttScreen> createState() => _TttScreenState();
}

class _TttScreenState extends ConsumerState<TttScreen> {
  bool _creating = false;
  bool _createFailed = false;

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      uid: widget.uid,
      title: 'Hearts & Stars',
      builder: (context, c, live) {
        final async = ref.watch(
          liveProvider((otherUid: widget.uid, game: 'ttt')),
        );
        final state = TttState.decode(async.value?.data);
        if (async.hasValue && state == null && !_creating && !_createFailed) {
          _creating = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final ok = await live.edit(
              context,
              'ttt',
              (cur) => TttState.decode(cur) != null
                  ? cur!
                  : TttState.fresh(live.me, c.other.uid).encode(),
            );
            _creating = false;
            if (!ok && mounted) setState(() => _createFailed = true);
          });
        }
        if (state == null) {
          return GameLoading(
            failed: async.hasError || _createFailed,
            onRetry: () => setState(() {
              _createFailed = false;
              ref.invalidate(liveProvider((otherUid: widget.uid, game: 'ttt')));
            }),
          );
        }
        return _board(context, c, live, state);
      },
    );
  }

  Widget _board(BuildContext context, Connection c, LiveGame live, TttState s) {
    final me = live.me;
    final mine = s.turn == me;
    final line = s.winningLine;
    final myProfile = ref.watch(sessionProvider).profile;
    final names = {me: 'You', c.other.uid: c.other.displayName};
    String status;
    if (s.winner == 'draw') {
      status = 'A draw! You are evenly matched.';
    } else if (s.winner.isNotEmpty) {
      status = s.winner == me ? 'You won!' : '${c.other.displayName} won!';
    } else {
      status = mine ? 'Your turn' : "${c.other.displayName}'s turn";
    }
    Future<void> tap(int cell) async {
      var won = false;
      var drew = false;
      await live.edit(context, 'ttt', (cur) {
        // This runs again when the other phone was first.
        won = drew = false;
        final st = TttState.decode(cur);
        if (st == null) return cur ?? '';
        final n = st.play(cell, me);
        if (identical(n, st)) return cur!;
        won = n.winner == me;
        drew = n.winner == 'draw';
        return n.encode();
      });
      if (won) await live.coins(3);
      if (drew) await live.coins(1);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Flexible(
              child: _Player(
                config: myProfile?.avatar ?? AvatarConfig.defaults,
                name: 'You',
                mark: s.markOf(me),
                wins: s.wins[me] ?? 0,
                active: s.turn == me && !s.over,
              ),
            ),
            Flexible(
              child: _Player(
                config: c.other.avatar,
                name: names[c.other.uid]!,
                mark: s.markOf(c.other.uid),
                wins: s.wins[c.other.uid] ?? 0,
                active: s.turn == c.other.uid && !s.over,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(child: Text(status, style: displayStyle(26))),
        const SizedBox(height: 16),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 9; i++)
                    _Cell(
                      mark: s.board[i],
                      win: line?.contains(i) ?? false,
                      enabled: mine && !s.over && s.board[i] == '-',
                      onTap: () => tap(i),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (s.over) ...[
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => live.edit(context, 'ttt', (cur) {
              final st = TttState.decode(cur);
              return st != null && st.over
                  ? st.rematch().encode()
                  : (cur ?? '');
            }),
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Play again'),
          ),
        ],
      ],
    );
  }
}

class _Player extends StatelessWidget {
  const _Player({
    required this.config,
    required this.name,
    required this.mark,
    required this.wins,
    required this.active,
  });

  final AvatarConfig config;
  final String name;
  final String mark;
  final int wins;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AvatarBadge(config: config, size: 64, ring: active),
        const SizedBox(height: 4),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Mark(mark, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$wins wins',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.mark, {required this.size});

  final String mark;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (mark == 'X') {
      return Icon(
        Icons.favorite_rounded,
        size: size,
        color: const Color(0xFFFF5C84),
      );
    }
    if (mark == 'O') {
      return Icon(
        Icons.star_rounded,
        size: size,
        color: const Color(0xFFFFC857),
      );
    }
    return SizedBox(width: size, height: size);
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.mark,
    required this.win,
    required this.enabled,
    required this.onTap,
  });

  final String mark;
  final bool win;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: enabled,
      label: mark == 'X'
          ? 'Heart'
          : mark == 'O'
          ? 'Star'
          : 'Empty square',
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedScale(
          scale: win ? 1.06 : 1,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: win ? AppColors.accentSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: win ? AppColors.accent : Colors.transparent,
                width: 3,
              ),
            ),
            child: Center(
              child: AnimatedScale(
                scale: mark == '-' ? 0 : 1,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                child: _Mark(mark, size: 52),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
