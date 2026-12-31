import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/shared_clock.dart';
import '../../core/utils/text_limit.dart';
import '../../app/session.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/offline_banner.dart';
import '../../domain/daily_questions.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/moments.dart';
import '../settings/sub_screen.dart';
import 'together_providers.dart';
import 'together_screen.dart';

/// One question a day. You each answer, and the answers show only once both
/// of you have answered.
class DailyQuestionScreen extends ConsumerStatefulWidget {
  const DailyQuestionScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<DailyQuestionScreen> createState() =>
      _DailyQuestionScreenState();
}

class _DailyQuestionScreenState extends ConsumerState<DailyQuestionScreen> {
  final _text = TextEditingController();
  String _day = dailyDayKey(SharedClock.now());
  bool _busy = false;
  Timer? _next;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _look);
    _look();
  }

  /// A new day has a new question, also when this stayed open all night.
  void _look() {
    final now = SharedClock.now().toUtc(), day = dailyDayKey(now);
    _next?.cancel();
    _next = Timer(
      DateTime.utc(now.year, now.month, now.day + 1).difference(now) +
          const Duration(seconds: 1),
      _look,
    );
    if (day == _day) return;
    // An answer to yesterday's question would go out under today's.
    _text.clear();
    setState(() => _day = day);
  }

  @override
  void dispose() {
    _next?.cancel();
    _life.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    final session = ref.read(sessionProvider);
    setState(() => _busy = true);
    try {
      await ref
          .read(momentsRepositoryProvider)
          .answer(
            pairIdFor(session, widget.uid),
            _day,
            myUid: session.user?.uid ?? '',
            text: text,
          );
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

  @override
  Widget build(BuildContext context) {
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) {
        final key = (otherUid: widget.uid, day: _day);
        final mine = ref.watch(myAnswerProvider(key)).value;
        final theirs = ref.watch(theirAnswerProvider(key)).value;
        final name = c.other.displayName;
        final online = isOnline(ref);
        return SubScreen(
          title: 'Question of the day',
          children: [
            Text(
              dailyQuestionFor(_day),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            if (mine == null) ...[
              TextField(
                controller: _text,
                enabled: !_busy,
                maxLength: maxDailyAnswer,
                inputFormatters: const [TextLimit(maxDailyAnswer)],
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Your answer',
                  helperText: '$name sees it only after answering too',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                onPressed: _busy || !online ? null : _submit,
                child: Text(_busy ? 'Saving...' : 'Send my answer'),
              ),
              if (!online) const OfflineHint(),
            ] else ...[
              _AnswerCard(who: 'You', text: mine.text, mine: true),
              const SizedBox(height: 12),
              theirs == null
                  ? _Waiting(name: name)
                  : _AnswerCard(who: name, text: theirs.text, mine: false),
            ],
          ],
        );
      },
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.who,
    required this.text,
    required this.mine,
  });

  final String who;
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$who answered: $text',
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: mine
                ? AppColors.accent.withValues(alpha: 0.14)
                : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                who,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
              Text(text, style: const TextStyle(fontSize: 16, height: 1.35)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.hourglass_top_rounded, size: 18, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Waiting for $name. Their answer appears here when they reply.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}
