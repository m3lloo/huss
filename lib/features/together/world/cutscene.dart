import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/avatar_config.dart';
import 'story.dart';
import 'world_ui.dart';

/// Plays a list of [Beat]s: moves the camera, types out the lines and waits for
/// taps and answers. The world screen calls [tick] with every frame, so the
/// camera and the words run on the same clock.
class StoryPlayer extends ChangeNotifier {
  var _beats = <Beat>[];
  int _at = 0;
  double _t = 0;
  Completer<List<String>>? _done;
  final _picked = <String>[];
  Shot? _last;
  String me = '', you = '', _n = '';

  /// How many letters of the line are out.
  final letters = ValueNotifier<int>(0);

  bool get playing => _done != null;
  Beat? get beat => playing && _at < _beats.length ? _beats[_at] : null;
  String get text => fill(beat?.text ?? '');
  bool get typed => letters.value >= text.length;

  String fill(String s) =>
      s.replaceAll('{me}', me).replaceAll('{you}', you).replaceAll('{n}', _n);

  String nameOf(String who) => switch (who) {
    'me' => me,
    'you' => you,
    _ => who,
  };

  /// Finishes with the ids of the answers that were picked.
  Future<List<String>> play(List<Beat> beats, {String n = ''}) {
    if (playing) finish();
    if (beats.isEmpty) return Future.value(const []);
    _beats = [...beats];
    _at = 0;
    _t = 0;
    _n = n;
    _last = null;
    _picked.clear();
    letters.value = 0;
    final done = _done = Completer();
    notifyListeners();
    return done.future;
  }

  static const _speed = 42.0;

  void tick(double dt, {bool instant = false}) {
    final b = beat;
    if (b == null) return;
    _t += dt;
    final n = instant ? text.length : (_t * _speed).floor();
    letters.value = math.min(text.length, math.max(n, letters.value));
    // A camera move goes on by itself once its words can have been read.
    if (b.to == null && b.title.isEmpty) return;
    if (b.answers.isNotEmpty) return;
    if (_t > math.max(b.seconds, text.length * .062) + .9) _next();
  }

  /// Where the camera is now, or null when this scene leaves it alone.
  Shot? shot({bool still = false}) {
    final b = beat;
    if (b == null) return null;
    final to = b.to;
    if (to == null) return _last;
    final from = b.from;
    if (from == null || still) return _last = to;
    final k = Curves.easeInOutCubic.transform((_t / b.seconds).clamp(0.0, 1.0));
    double mix(double a, double c) => a + (c - a) * k;
    return _last = Shot(
      mix(from.x, to.x),
      mix(from.z, to.z),
      mix(from.yaw, to.yaw),
      mix(from.pitch, to.pitch),
      mix(from.dist, to.dist),
      y: mix(from.y, to.y),
    );
  }

  /// Shows the whole line, or goes on when it is already there.
  void tap() {
    final b = beat;
    if (b == null) return;
    if (!typed) {
      letters.value = text.length;
      return;
    }
    if (b.answers.isEmpty) _next();
  }

  void answer(Answer a) {
    if (beat == null || !beat!.answers.contains(a)) return;
    if (a.id.isNotEmpty) _picked.add(a.id);
    _beats.insertAll(_at + 1, a.then);
    _next();
  }

  void _next() {
    _at++;
    _t = 0;
    letters.value = 0;
    if (_at >= _beats.length) {
      finish();
    } else {
      notifyListeners();
    }
  }

  void finish() {
    final d = _done;
    if (d == null) return;
    _done = null;
    _beats = [];
    letters.value = 0;
    notifyListeners();
    d.complete([..._picked]);
  }

  @override
  void dispose() {
    final d = _done;
    _done = null;
    if (d != null && !d.isCompleted) d.complete(const []);
    letters.dispose();
    super.dispose();
  }
}

/// The picture frame of a cutscene and the words in it.
class StoryOverlay extends StatelessWidget {
  const StoryOverlay({
    super.key,
    required this.player,
    required this.mine,
    required this.theirs,
  });

  final StoryPlayer player;
  final AvatarConfig mine, theirs;

  AvatarConfig? _look(String who) => switch (who) {
    '' => null,
    'me' => mine,
    'you' => theirs,
    _ => cast.values.where((p) => p.name == who).firstOrNull?.look,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: player,
    builder: (context, _) {
      final b = player.beat;
      final reduce = reducedMotion(context);
      final bar = math.min(34.0, MediaQuery.sizeOf(context).height * .08);
      Widget edge(Alignment at) => Align(
        alignment: at,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : Motion.page,
          curve: Motion.curve,
          height: b == null ? 0 : bar,
          color: Colors.black,
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: edge(Alignment.topCenter)),
          IgnorePointer(child: edge(Alignment.bottomCenter)),
          if (b != null) ...[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: player.tap,
              ),
            ),
            if (b.title.isNotEmpty) _title(context, b, reduce),
            SafeArea(
              minimum: EdgeInsets.fromLTRB(12, bar + 8, 12, bar + 6),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _box(context, b, reduce),
              ),
            ),
            SafeArea(
              minimum: EdgeInsets.fromLTRB(12, bar + 6, 12, 0),
              child: Align(
                alignment: Alignment.topRight,
                child: PillButton(
                  icon: Icons.fast_forward_rounded,
                  label: 'Skip',
                  onTap: player.finish,
                ),
              ),
            ),
          ],
        ],
      );
    },
  );

  Widget _title(BuildContext context, Beat b, bool reduce) => IgnorePointer(
    child: Align(
      alignment: const Alignment(0, -.45),
      child: TweenAnimationBuilder<double>(
        key: ValueKey(b),
        tween: Tween(begin: reduce ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - v)),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: FittedBox(
            child: Text(
              player.fill(b.title),
              style: displayStyle(46, color: Colors.white).copyWith(
                shadows: const [Shadow(color: Colors.black54, blurRadius: 16)],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _box(BuildContext context, Beat b, bool reduce) {
    if (b.text.isEmpty) return const SizedBox.shrink();
    final look = _look(b.who);
    final who = player.nameOf(b.who), text = player.text;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 620,
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: Glass(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        child: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (look != null) ...[
                AvatarBadge(config: look, size: 52),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (who.isNotEmpty)
                      Text(
                        who,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    Semantics(
                      liveRegion: true,
                      button: b.answers.isEmpty,
                      label: text,
                      hint: b.answers.isEmpty ? 'Tap to go on' : null,
                      onTap: b.answers.isEmpty ? player.tap : null,
                      excludeSemantics: true,
                      child: ValueListenableBuilder<int>(
                        valueListenable: player.letters,
                        // The rest is there but clear, so lines never jump.
                        builder: (context, n, _) => Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: text.substring(
                                  0,
                                  math.min(n, text.length),
                                ),
                              ),
                              TextSpan(
                                text: text.substring(math.min(n, text.length)),
                                style: const TextStyle(
                                  color: Colors.transparent,
                                ),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 15.5,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (b.answers.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final a in b.answers)
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 46),
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                player.answer(a);
                              },
                              child: Text(player.fill(a.text)),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
