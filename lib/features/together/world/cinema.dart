import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/background_music.dart';
import '../../../core/platform/keep_awake.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/avatar_config.dart';
import 'films.dart';
import 'sounds.dart';
import 'world_ui.dart';

/// The film, as wide as the screen. It is always at the moment the clock says,
/// so two phones that started together stay together.
class CinemaView extends StatefulWidget {
  const CinemaView({
    super.key,
    required this.film,
    required this.start,
    required this.a,
    required this.b,
    required this.nameA,
    required this.nameB,
    required this.company,
    required this.onEnd,
    required this.onLeave,
    this.partner,
    this.partnerName = '',
    this.held,
    this.onHold,
    this.onGoOn,
  });

  final Film film;

  /// When the film began, in milliseconds on the [SharedClock].
  final int start;
  final AvatarConfig a, b;
  final String nameA, nameB;

  /// "Bobby is watching too", or null when alone.
  final String? company;
  final VoidCallback onEnd, onLeave;

  /// Whether the other one sits here too, for a film that is only for two. Null
  /// for every other film.
  final bool Function()? partner;
  final String partnerName;

  /// Where the film stands still (milliseconds) until both are here, or null.
  final int? held;

  /// Asks for the film to stop at so many milliseconds, and to go on again, on
  /// both phones.
  final ValueChanged<int>? onHold;
  final VoidCallback? onGoOn;

  /// How long the other one may be out of sight (a slow connection) before the
  /// film stops, and how long they are back before it goes on.
  static const patience = Duration(seconds: 8), settle = Duration(seconds: 1);

  @override
  State<CinemaView> createState() => _CinemaViewState();
}

class _CinemaViewState extends State<CinemaView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  final _time = ValueNotifier<double>(0);
  final _sound = FilmSound();
  late final _ready = FilmReady(widget.film);
  Timer? _follow, _hide;
  bool _bar = true, _ended = false;

  /// Waiting for the other one, and where the film stood when that began here.
  late bool _waits = widget.held != null || !(widget.partner?.call() ?? true);
  late int _stood = widget.held ?? _running;
  bool _heard = false, _asked = false;

  /// Since when (on the ticker) the other one is away, or back.
  Duration? _away, _back;
  Duration _again = Duration.zero;

  int get _running => math.max(0, SharedClock.ms - widget.start);
  double get _now => (_waits ? widget.held ?? _stood : _running) / 1000;
  Duration get _at => Duration(milliseconds: (_now * 1000).round());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    KeepAwake.set(this, true);
    _time.value = _now;
    _ready.tick(_now);
    if (!_waits) _play();
    BackgroundMusic.instance.muted.addListener(_onMute);
    _follow = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _waits ? null : _sound.follow(_at),
    );
    _ticker = createTicker((at) {
      if (widget.partner != null) _mind(at);
      _time.value = _now;
      _ready.tick(_now);
      if (_waits) return;
      _sound.tick(_time.value);
      if (_time.value >= widget.film.seconds && !_ended) {
        _ended = true;
        _ticker.stop();
        widget.onEnd();
      }
    })..start();
    _touch();
  }

  void _play() {
    if (_heard) {
      _sound.pause(false);
      unawaited(_sound.follow(_at));
    } else {
      _heard = true;
      unawaited(_sound.start(widget.film, _at));
    }
  }

  void _wait(bool on) {
    if (on == _waits) return;
    setState(() => _waits = on);
    if (on) {
      _sound.pause(true);
    } else {
      _play();
    }
  }

  /// Stops the film when the other one has been away for a while, and lets it
  /// go on when they are back.
  void _mind(Duration now) {
    if (widget.partner!()) {
      _away = null;
      _asked = false;
      _back ??= now;
      if (!_waits) {
        // The other phone stopped it.
        if (widget.held != null) _wait(true);
        return;
      }
      if (now - _back! < CinemaView.settle) return;
      if (widget.held == null) return _wait(false);
      // Asked again now and then, in case the message was lost.
      if (now < _again) return;
      _again = now + const Duration(seconds: 3);
      widget.onGoOn?.call();
    } else {
      _back = null;
      if (_away == null) {
        _away = now;
        if (!_waits) _stood = _running;
      }
      if (widget.held != null) {
        _wait(true);
      } else if (!_asked && now - _away! >= CinemaView.patience) {
        _asked = true;
        _wait(true);
        // Back to the last thing they saw.
        widget.onHold?.call(_stood);
      }
    }
  }

  void _onMute() => _sound.mute(BackgroundMusic.instance.muted.value);

  /// Shows the buttons for a moment.
  void _touch() {
    _hide?.cancel();
    if (!_bar) setState(() => _bar = true);
    _hide = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _bar = false);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) _sound.pause(true);
    if (s == AppLifecycleState.resumed && !_waits) {
      _sound.pause(false);
      unawaited(_sound.follow(_at));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    KeepAwake.set(this, false);
    BackgroundMusic.instance.muted.removeListener(_onMute);
    _follow?.cancel();
    _hide?.cancel();
    _ticker.dispose();
    _ready.dispose();
    _time.dispose();
    _sound.dispose();
    super.dispose();
  }

  /// Who plays the first part, and who the second.
  late final (String, String) _names = widget.film.flips(widget.a, widget.b)
      ? (widget.nameB, widget.nameA)
      : (widget.nameA, widget.nameB);

  String _fill(String s) =>
      s.replaceAll('{a}', _names.$1).replaceAll('{b}', _names.$2);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Material(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AspectRatio(
              // Wide, but never wider than the screen itself.
              aspectRatio: math.max(1.6, size.aspectRatio),
              child: ClipRect(
                child: RepaintBoundary(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _time,
                    builder: (context, t, _) => CustomPaint(
                      painter: FilmPainter(
                        film: widget.film,
                        time: t,
                        a: widget.a,
                        b: widget.b,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _time,
            builder: (context, t, _) => FilmWords(
              film: widget.film,
              time: t,
              fill: _fill,
              nameA: _names.$1,
              nameB: _names.$2,
              a: widget.a,
              b: widget.b,
            ),
          ),
          if (_waits) _Waiting(widget.film, widget.partnerName, _now > 1),
          Positioned.fill(
            child: Semantics(
              label: 'Show the buttons',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _touch,
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                ignoring: !_bar,
                child: AnimatedOpacity(
                  opacity: _bar ? 1 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Row(
                    children: [
                      RoundButton(
                        icon: Icons.arrow_back_rounded,
                        label: 'Leave the film',
                        onTap: widget.onLeave,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.company ?? widget.film.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            shadows: [Shadow(blurRadius: 8)],
                          ),
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: BackgroundMusic.instance.muted,
                        builder: (context, off, _) => RoundButton(
                          icon: off
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          label: off ? 'Sound on' : 'Sound off',
                          onTap: BackgroundMusic.instance.toggleMute,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Over a film that is for two, while one of them is missing.
class _Waiting extends StatelessWidget {
  const _Waiting(this.film, this.name, this.begun);

  final Film film;
  final String name;
  final bool begun;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black.withValues(alpha: .72),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFFF8FC0),
              size: 38,
            ),
            const SizedBox(height: 10),
            Text(
              begun ? 'Waiting for $name' : '${film.name} is for two',
              textAlign: TextAlign.center,
              style: displayStyle(24).copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              begun
                  ? 'The film goes on when $name sits here again.'
                  : 'It begins when $name takes a seat in the cinema too.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Everything over the picture: subtitles, titles and credits, messages on a
/// phone, and the photograph.
class FilmWords extends StatelessWidget {
  const FilmWords({
    super.key,
    required this.film,
    required this.time,
    required this.fill,
    required this.nameA,
    required this.nameB,
    required this.a,
    required this.b,
  });

  final Film film;
  final double time;
  final AvatarConfig a, b;
  final String Function(String) fill;
  final String nameA, nameB;

  @override
  Widget build(BuildContext context) {
    final (shot, t) = film.at(time);
    final line = shot.line(t);
    final who = switch (line?.who) {
      null || '' => '',
      'a' => nameA,
      'b' => nameB,
      final w => w,
    };
    const shade = [
      Shadow(blurRadius: 2),
      Shadow(blurRadius: 6),
      Shadow(blurRadius: 14),
    ];
    // Titles stay for the first shot's opening, credits for the whole one.
    final fade = shot.under.isEmpty
        ? math.min((t / 1.2).clamp(0.0, 1.0), ((4.6 - t) / .8).clamp(0.0, 1.0))
        : (t / 1.2).clamp(0.0, 1.0);
    return IgnorePointer(
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (shot.photo)
              Align(
                alignment: const Alignment(0, -.5),
                child: FractionallySizedBox(
                  heightFactor: .8,
                  child: Opacity(
                    opacity: math.min(
                      (t / 1.6).clamp(0.0, 1.0),
                      ((shot.seconds - t) / 1.2).clamp(0.0, 1.0),
                    ),
                    child: Transform.rotate(
                      angle: -.035 + .012 * math.sin(t * .4),
                      child: FittedBox(
                        child: _Photograph(film: film, a: a, b: b),
                      ),
                    ),
                  ),
                ),
              ),
            if (shot.chat.isNotEmpty)
              Align(
                alignment: const Alignment(.94, -.1),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 270),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final m in shot.chat)
                        if (t >= m.at) _Bubble(m.text, m.who == 'a', t - m.at),
                    ],
                  ),
                ),
              ),
            if (shot.title.isNotEmpty && fade > 0)
              Align(
                alignment: Alignment(0, shot.under.isEmpty ? -.3 : -.75),
                child: Opacity(
                  opacity: fade,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (shot.kicker.isNotEmpty)
                          Text(
                            shot.kicker,
                            style: const TextStyle(
                              color: Color(0xFFFFD3E4),
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              shadows: shade,
                            ),
                          ),
                        Text(
                          shot.title,
                          style: displayStyle(
                            shot.under.isEmpty ? 54 : 34,
                            color: Colors.white,
                          ).copyWith(shadows: shade),
                        ),
                        if (shot.under.isNotEmpty)
                          Text(
                            fill(shot.under),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                              shadows: shade,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            if (line != null)
              Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (who.isNotEmpty)
                          TextSpan(
                            text: '$who: ',
                            style: const TextStyle(color: Color(0xFFFFC2DA)),
                          ),
                        TextSpan(text: fill(line.text)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      shadows: shade,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A message, sent from the right and answered from the left.
class _Bubble extends StatelessWidget {
  const _Bubble(this.text, this.mine, this.age);

  final String text;
  final bool mine;
  final double age;

  @override
  Widget build(BuildContext context) {
    final k = Curves.easeOutBack.transform((age / .35).clamp(0.0, 1.0));
    final side = mine ? Alignment.centerRight : Alignment.centerLeft;
    return Align(
      alignment: side,
      child: Transform.scale(
        scale: k,
        alignment: side,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: mine ? const Color(0xFFFF5C93) : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: text == '♥'
              ? Icon(
                  Icons.favorite_rounded,
                  size: 20,
                  color: mine ? Colors.white : const Color(0xFFFF5C93),
                )
              : Text(
                  text,
                  style: TextStyle(
                    color: mine ? Colors.white : const Color(0xFF5A2A42),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

/// A print with a white border: the real picture, or the two posing for it
/// while there is none.
class _Photograph extends StatelessWidget {
  const _Photograph({required this.film, required this.a, required this.b});

  final Film film;
  final AvatarConfig a, b;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 44),
    decoration: const BoxDecoration(
      color: Color(0xFFFFFBF7),
      boxShadow: [
        BoxShadow(
          color: Color(0x66401030),
          blurRadius: 24,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460, maxHeight: 340),
      child: Image.asset(
        filmPhoto,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => SizedBox(
          width: 440,
          height: 320,
          child: ClipRect(
            child: CustomPaint(
              painter: FilmPainter(film: film, time: photoTime, a: a, b: b),
            ),
          ),
        ),
      ),
    ),
  );
}
