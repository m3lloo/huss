import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/background_music.dart';
import '../../../core/motion/motion.dart';
import '../../../core/platform/keep_awake.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../core/widgets/blocky_character.dart';
import '../../../core/widgets/ui.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/world_life.dart';
import 'films.dart';
import 'sounds.dart';
import 'world_ui.dart';

/// The film, as wide as the screen. It begins when both are ready, or when one
/// chooses to watch it alone, and is always at the moment the clock says, so two
/// phones stay together.
class CinemaView extends StatefulWidget {
  const CinemaView({
    super.key,
    required this.film,
    required this.ticket,
    required this.me,
    required this.them,
    required this.a,
    required this.b,
    required this.nameA,
    required this.nameB,
    required this.company,
    required this.beside,
    required this.onReady,
    required this.onGo,
    required this.onHold,
    required this.onSkip,
    required this.onEnd,
    required this.onLeave,
    this.onAlone,
    this.onAway,
    this.hidden = false,
    this.list,
  });

  final Film film;

  /// Whether the film stands still, who is ready, and since when it runs.
  final Ticket ticket;

  /// Me and the other one.
  final ({String id, AvatarConfig look}) me;
  final ({String id, AvatarConfig look, String name}) them;
  final AvatarConfig a, b;
  final String nameA, nameB;

  /// "Bobby is watching too", or null when alone.
  final String? company;

  /// Whether the other one sits here too.
  final bool Function() beside;

  /// Says that I am ready, or not after all.
  final Future<void> Function(bool on) onReady;

  /// Both are ready and here: begins the countdown on both phones.
  final VoidCallback onGo;

  /// The other one is gone: stops at so many milliseconds, on both phones.
  final ValueChanged<int> onHold;

  /// Another chapter was chosen: goes to so many milliseconds, on both phones.
  final ValueChanged<int> onSkip;
  final VoidCallback onEnd, onLeave;

  /// Begins it, or goes on, without the other one.
  final Future<void> Function()? onAlone;

  /// HUSS was put away while I watch alone: stops at so many milliseconds.
  final ValueChanged<int>? onAway;

  /// Whether the other one can not see that I am here, so that a film for the
  /// two of us would wait for ever.
  final bool hidden;

  /// How long the other one may be out of sight (a slow connection) before the
  /// film stops, and how long they are back before it goes on.
  static const patience = Duration(seconds: 8), settle = Duration(seconds: 1);

  /// Whether the list of chapters is open. Whoever holds it can close it, for
  /// the back button.
  final ValueNotifier<bool>? list;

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
  late final _list = widget.list ?? ValueNotifier(false);

  /// Not moving, and what is left of the countdown in seconds.
  late bool _waits = _still;
  int _count = 0;

  /// The other one is gone and the ticket does not say so yet. [_stood] is
  /// where the film was when they were last seen.
  bool _lost = false;
  int _stood = 0;
  bool _heard = false;

  /// Whether the other one sat here a moment ago, as the stage shows it.
  late bool _here = widget.beside();

  /// Since when (on the ticker) the other one is away, or back.
  Duration? _away, _back;

  /// The start of the ticket at that time: a new one after it goes on or jumps
  /// to another chapter.
  int _from = 0;
  Duration _again = Duration.zero;

  Ticket get _ticket => widget.ticket;
  bool get _still => _lost || _ticket.idle || SharedClock.ms < _ticket.go;
  double get _now => (_lost ? _stood : _ticket.at(SharedClock.ms)) / 1000;
  Duration get _at => Duration(milliseconds: (_now * 1000).round());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    KeepAwake.set(this, true);
    _list.addListener(_listed);
    _time.value = _now;
    _ready.tick(_now);
    if (!_waits) _play();
    BackgroundMusic.instance.muted.addListener(_onMute);
    _follow = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _waits ? null : _sound.follow(_at),
    );
    _ticker = createTicker((at) {
      _mind(at);
      _wait();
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

  /// Stops or goes on when it is time to, and counts down.
  void _wait() {
    final left = _lost || _ticket.idle ? 0 : _ticket.go - SharedClock.ms;
    final count = left <= 0 ? 0 : (left / 1000).ceil();
    if (_still == _waits && count == _count) return;
    final was = _waits;
    setState(() {
      _waits = _still;
      _count = count;
    });
    if (count > 0 && count <= 3) HapticFeedback.selectionClick();
    if (was == _waits) return;
    if (_waits) {
      if (_heard) _sound.pause(true);
      _touch();
    } else {
      _play();
    }
  }

  /// Begins when both are ready and here. Stops when the other one has been
  /// away for a while.
  void _mind(Duration now) {
    final here = widget.beside();
    if (here != _here) setState(() => _here = here);
    if (_ticket.alone case final who?) {
      // Nobody has to be here for it. Mine stopped when HUSS was put away, and
      // that is said again until the ticket knows.
      _away = _back = null;
      _from = _ticket.start;
      if (who != widget.me.id) _lost = false;
      if (_lost && now >= _again) {
        _again = now + const Duration(seconds: 3);
        widget.onAway?.call(_stood);
      }
      return;
    }
    // How long they are away counts from here on: not from while it stood
    // still, nor from before another chapter was chosen.
    if (_ticket.idle || _ticket.start != _from) _away = null;
    _from = _ticket.start;
    if (here) {
      _away = null;
      _back ??= now;
    } else {
      _back = null;
      if (_away == null) {
        _away = now;
        _stood = _ticket.at(SharedClock.ms);
      }
    }
    if (_ticket.idle) {
      // The button to go on works again.
      if (_lost) setState(() => _lost = false);
      if (here && _ticket.ready.containsAll({widget.me.id, widget.them.id})) {
        // Asked again now and then, in case the message was lost.
        if (now < _again) return;
        _again = now + const Duration(seconds: 3);
        widget.onGo();
      }
    } else if (here) {
      if (_lost && now - _back! >= CinemaView.settle) _lost = false;
    } else if (now - _away! >= CinemaView.patience && now >= _again) {
      _again = now + const Duration(seconds: 3);
      _lost = true;
      // Back to the last thing they saw.
      widget.onHold(_stood);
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

  void _listed() => setState(() {});

  void _skip(FilmChapter c) {
    HapticFeedback.selectionClick();
    _list.value = false;
    widget.onSkip((c.at * 1000).round());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused && _heard) _sound.pause(true);
    if (s == AppLifecycleState.paused &&
        _ticket.alone == widget.me.id &&
        !_lost &&
        !_ended) {
      // Nobody is left who sees it.
      _stood = _ticket.at(SharedClock.ms);
      _lost = true;
      widget.onAway?.call(_stood);
    }
    if (s == AppLifecycleState.resumed && !_waits) {
      _sound.pause(false);
      unawaited(_sound.follow(_at));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    KeepAwake.set(this, false);
    _list.removeListener(_listed);
    widget.list == null ? _list.dispose() : _list.value = false;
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
          Positioned.fill(
            child: Semantics(
              label: 'Show the buttons',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _touch,
              ),
            ),
          ),
          if (_waits)
            _Stage(
              film: widget.film,
              ticket: _ticket,
              at: _now,
              count: _count,
              lost: _lost,
              me: widget.me,
              them: widget.them,
              here: _here,
              hidden: widget.hidden,
              onReady: widget.onReady,
              onAlone: widget.film.forTwo ? null : widget.onAlone,
            ),
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                ignoring: !_bar && !_waits,
                child: AnimatedOpacity(
                  opacity: _bar || _waits ? 1 : 0,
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
                      RoundButton(
                        icon: Icons.format_list_numbered_rounded,
                        label: 'Chapters',
                        onTap: () => _list.value = true,
                      ),
                      const SizedBox(width: 8),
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
          if (_list.value)
            ValueListenableBuilder<double>(
              valueListenable: _time,
              builder: (context, t, _) => _Chapters(
                film: widget.film,
                now: widget.film.chapterAt(t),
                together:
                    _here || widget.film.forTwo && widget.ticket.start != 0
                    ? widget.them.name
                    : null,
                onPick: _skip,
                onClose: () => _list.value = false,
              ),
            ),
        ],
      ),
    );
  }
}

/// The chapters of a film, to go back to or on to.
class _Chapters extends StatefulWidget {
  const _Chapters({
    required this.film,
    required this.now,
    required this.together,
    required this.onPick,
    required this.onClose,
  });

  final Film film;

  /// The chapter that is playing.
  final int now;

  /// Who comes along to the chapter that is chosen.
  final String? together;
  final ValueChanged<FilmChapter> onPick;
  final VoidCallback onClose;

  @override
  State<_Chapters> createState() => _ChaptersState();
}

class _ChaptersState extends State<_Chapters> {
  static const _high = 56.0;

  /// The one that is playing is in view, with the one before it.
  late final _scroll = ScrollController(
    initialScrollOffset: math.max(0, widget.now - 1) * _high,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.film.chapters;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          label: 'Close the chapters',
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onClose,
            child: const ColoredBox(color: Color(0x73000000)),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Material(
              color: const Color(0xF21B1726),
              child: SafeArea(
                left: false,
                minimum: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Chapters',
                            style: displayStyle(26, color: Colors.white),
                          ),
                        ),
                        RoundButton(
                          icon: Icons.close_rounded,
                          label: 'Close',
                          onTap: widget.onClose,
                        ),
                      ],
                    ),
                    Text(
                      widget.together == null
                          ? 'Choose where the movie begins.'
                          : '${widget.together} goes there with you.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        controller: _scroll,
                        padding: EdgeInsets.zero,
                        itemExtent: _high,
                        itemCount: all.length,
                        itemBuilder: (context, i) => _row(all[i], i),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(FilmChapter c, int i) {
    final on = i == widget.now;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => widget.onPick(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: on ? widget.film.poster : Colors.white12,
                  child: on
                      ? const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 20,
                        )
                      : Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  filmTime(c.at),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Over a film that stands still: who is here, who is ready, and the button to
/// say so. The film begins when both have, or when one goes on alone.
class _Stage extends StatefulWidget {
  const _Stage({
    required this.film,
    required this.ticket,
    required this.at,
    required this.count,
    required this.lost,
    required this.me,
    required this.them,
    required this.here,
    required this.hidden,
    required this.onReady,
    required this.onAlone,
  });

  final Film film;
  final Ticket ticket;
  final double at;
  final int count;
  final bool lost, here, hidden;
  final ({String id, AvatarConfig look}) me;
  final ({String id, AvatarConfig look, String name}) them;
  final Future<void> Function(bool on) onReady;

  /// Null when the film is only for two.
  final Future<void> Function()? onAlone;

  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  /// What I just said, until the ticket knows.
  bool? _said;

  Future<void> _say(bool on) async {
    HapticFeedback.selectionClick();
    setState(() => _said = on);
    await widget.onReady(on);
    if (mounted) setState(() => _said = null);
  }

  /// I asked to go on alone, and the ticket does not know yet.
  bool _going = false;

  Future<void> _goAlone() async {
    HapticFeedback.selectionClick();
    setState(() => _going = true);
    await widget.onAlone!();
    if (mounted) setState(() => _going = false);
  }

  /// With the other one here it is for the two of us.
  bool get _mayAlone =>
      widget.onAlone != null && (!widget.here || widget.hidden);

  /// What is going on, and what to do about it.
  (String, String) get _words {
    final name = widget.them.name, t = widget.ticket;
    final begun = t.held != null || widget.lost;
    final all = widget.film.chapters;
    final part = all.isEmpty ? null : all[widget.film.chapterAt(widget.at)];
    // Right at the beginning of a chapter: that one was chosen.
    final chosen =
        part != null && widget.at > 1 && (widget.at - part.at).abs() < .1;
    final stood = chosen
        ? 'Next is "${part.name}".'
        : 'The movie is paused at ${filmTime(widget.at)}.';
    if (widget.count > 0) {
      return (
        widget.count <= 3
            ? '${widget.count}'
            : t.alone == null
            ? 'Both ready!'
            : 'Here we go!',
        chosen
            ? part.name
            : begun || widget.at > 1
            ? 'Here it goes on.'
            : 'Enjoy the movie.',
      );
    }
    if (_mayAlone && widget.hidden) {
      return (
        begun ? 'Welcome back' : widget.film.name,
        '${begun ? '$stood ' : ''}To watch with $name, turn on "Show when I am '
            'online" in Settings > Privacy.',
      );
    }
    if (!begun) {
      return (
        widget.film.name,
        widget.here
            ? 'It begins when you are both ready.'
            : _mayAlone
            ? 'Watch it alone, or together when $name sits here too.'
            : 'It begins when $name sits here too and you are both ready.',
      );
    }
    if (widget.here) {
      return (
        t.gone == widget.me.id ? 'Welcome back' : '$name is back',
        '$stood It goes on when you are both ready.',
      );
    }
    return (
      t.gone == widget.me.id ? 'Welcome back' : '$name left',
      _mayAlone
          ? '$stood Go on alone, or wait until $name sits here too.'
          : '$stood It goes on when $name sits here again and is ready.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final (title, text) = _words;
    final t = widget.ticket;
    final counting = widget.count > 0;
    final mine = counting || (_said ?? t.ready.contains(widget.me.id));
    final theirs =
        counting && t.alone == null ||
        (widget.here && (counting || t.ready.contains(widget.them.id)));
    final idle = _said == null && !_going && !widget.lost;
    // A phone lying down has little room.
    final low = _isLow(context);
    final gap = SizedBox(height: low ? 8 : 16);
    const white = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      height: 1.35,
    );
    return ColoredBox(
      color: Colors.black.withValues(alpha: .74),
      child: SafeArea(
        minimum: EdgeInsets.fromLTRB(24, low ? 52 : 60, 24, low ? 8 : 14),
        child: Center(
          // The buttons are always in sight, the rest scrolls when it has to.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: displayStyle(
                            counting && widget.count <= 3
                                ? 64
                                : low
                                ? 24
                                : 30,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: white,
                        ),
                      ),
                      gap,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Seat(
                            widget.me.look,
                            'You',
                            mine ? 'Ready' : 'Not ready yet',
                            mine,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 18),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFFF8FC0),
                              size: 28,
                            ),
                          ),
                          _Seat(
                            widget.them.look,
                            widget.them.name,
                            theirs
                                ? 'Ready'
                                : widget.here
                                ? 'Not ready yet'
                                : 'Not here',
                            theirs,
                            away: !widget.here && !theirs,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (!counting) ...[
                gap,
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: _mayAlone ? 540 : 340),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_mayAlone)
                        Flexible(
                          child: FilledButton.icon(
                            onPressed: idle ? _goAlone : null,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(
                              t.held != null || widget.lost
                                  ? 'Go on alone'
                                  : 'Watch alone',
                            ),
                          ),
                        ),
                      if (_mayAlone && !widget.hidden)
                        const SizedBox(width: 10),
                      if (!_mayAlone || !widget.hidden)
                        Flexible(
                          child: mine
                              ? OutlinedButton.icon(
                                  onPressed: _said != null || _going
                                      ? null
                                      : () => _say(false),
                                  icon: const Icon(Icons.check_rounded),
                                  label: const Text(
                                    'You are ready. Tap to wait',
                                  ),
                                )
                              : _mayAlone
                              ? OutlinedButton.icon(
                                  onPressed: idle ? () => _say(true) : null,
                                  icon: const Icon(Icons.favorite_rounded),
                                  label: const Text('I am ready'),
                                )
                              : FilledButton.icon(
                                  onPressed: idle ? () => _say(true) : null,
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('I am ready'),
                                ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Little room for the words and the two seats: a phone lying down, all the more
/// with large text.
bool _isLow(BuildContext context) =>
    MediaQuery.sizeOf(context).height <
    375 * MediaQuery.textScalerOf(context).scale(1);

/// One of the two in front of the screen, with a green ring when ready.
class _Seat extends StatelessWidget {
  const _Seat(
    this.look,
    this.name,
    this.state,
    this.ready, {
    this.away = false,
  });

  final AvatarConfig look;
  final String name, state;
  final bool ready, away;

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF6EE7A0);
    return MergeSemantics(
      child: SizedBox(
        width: 132,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: reducedMotion(context) ? Duration.zero : Motion.base,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: ready ? green : Colors.white24,
                  width: 3,
                ),
              ),
              child: Opacity(
                opacity: away ? .35 : 1,
                child: AvatarBadge(
                  config: look,
                  size: _isLow(context) ? 44 : 64,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              state,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ready ? green : Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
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
