import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/couple_games.dart';
import '../together_providers.dart';
import 'game_frame.dart';

/// Match Me: ten questions, you each answer about yourself, and you see how
/// often you picked the same thing.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  bool _creating = false;
  bool _createFailed = false;

  @override
  Widget build(BuildContext context) {
    return GameFrame(
      uid: widget.uid,
      title: 'Match Me',
      builder: (context, c, live) {
        final async = ref.watch(
          liveProvider((otherUid: widget.uid, game: 'quiz')),
        );
        final s = QuizState.decode(async.value?.data);
        if (async.hasValue && s == null && !_creating && !_createFailed) {
          _creating = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final ok = await live.edit(
              context,
              'quiz',
              (cur) => QuizState.decode(cur) != null
                  ? cur!
                  : QuizState.fresh().encode(),
            );
            _creating = false;
            if (!ok && mounted) setState(() => _createFailed = true);
          });
        }
        if (s == null) {
          return GameLoading(
            failed: async.hasError || _createFailed,
            onRetry: () => setState(() {
              _createFailed = false;
              ref.invalidate(
                liveProvider((otherUid: widget.uid, game: 'quiz')),
              );
            }),
          );
        }
        final me = live.me;
        final them = c.other.uid;
        final name = c.other.displayName;

        if (s.done) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              Icon(Icons.favorite_rounded, size: 64, color: AppColors.accent),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'You matched on ${s.matches} of ${QuizState.rounds}',
                  textAlign: TextAlign.center,
                  style: displayStyle(30),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.matches >= 7
                    ? 'You two really know each other!'
                    : s.matches >= 4
                    ? 'A lovely mix of alike and different.'
                    : 'Opposites attract. Time for a long talk!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Center(child: Tag('+${s.coins} coins', icon: Icons.toll_rounded)),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => live.edit(context, 'quiz', (cur) {
                  final st = QuizState.decode(cur);
                  return st != null && st.done
                      ? QuizState.fresh().encode()
                      : (cur ?? '');
                }),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('New round of questions'),
              ),
            ],
          );
        }

        final q = s.question;
        final mine = s.answers[me];
        final theirs = s.answers[them];
        final both = s.bothAnswered(me, them);
        final match = s.matched(me, them);

        Future<void> answer(int choice) => live.edit(context, 'quiz', (cur) {
          final st = QuizState.decode(cur);
          if (st == null) return cur ?? '';
          final n = st.answer(me, choice, them);
          return identical(n, st) ? cur! : n.encode();
        });

        Future<void> next() async {
          var ended = false;
          var coins = 0;
          await live.edit(context, 'quiz', (cur) {
            // This runs again when the other phone was first.
            ended = false;
            final st = QuizState.decode(cur);
            if (st == null) return cur ?? '';
            final n = st.next(me, them);
            if (identical(n, st)) return cur!;
            ended = n.done;
            coins = n.coins;
            return n.encode();
          });
          if (ended) await live.coins(coins);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Question ${s.round + 1} of ${QuizState.rounds}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(width: 8),
                Tag('${s.matches} matches', icon: Icons.favorite_rounded),
              ],
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(end: (s.round + (both ? 1 : 0)) / QuizState.rounds),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                borderRadius: BorderRadius.circular(8),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (w, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(a),
                  child: w,
                ),
              ),
              layoutBuilder: (cur, prev) => Stack(
                alignment: Alignment.topLeft,
                children: [...prev, ?cur],
              ),
              child: Align(
                key: ValueKey(s.round),
                alignment: Alignment.centerLeft,
                child: Text(q.text, style: displayStyle(30)),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Answer about yourself. No peeking at $name!',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < q.options.length; i++)
              FadeSlideIn(
                key: ValueKey('${s.round}-$i'),
                index: i + 1,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _Option(
                    text: q.options[i],
                    chosen: mine == i,
                    revealedOther: both && theirs == i ? name : null,
                    enabled: mine == null,
                    onTap: () => answer(i),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            if (mine != null && !both)
              Center(
                child: Text(
                  'Waiting for $name to answer...',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            if (both) ...[
              Center(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('res${s.round}'),
                  tween: Tween(begin: 0.6, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.elasticOut,
                  builder: (context, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Text(
                    match ? 'A match!' : 'Different answers, how cute.',
                    style: displayStyle(
                      24,
                      color: match ? AppColors.accent : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: next,
                child: Text(
                  s.round + 1 >= QuizState.rounds
                      ? 'See results'
                      : 'Next question',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.text,
    required this.chosen,
    required this.revealedOther,
    required this.enabled,
    required this.onTap,
  });

  final String text;
  final bool chosen;
  final String? revealedOther;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: enabled,
      selected: chosen,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: chosen ? AppColors.accentSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: chosen ? AppColors.accent : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              if (revealedOther != null)
                Flexible(
                  child: Tag(revealedOther!, icon: Icons.person_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
