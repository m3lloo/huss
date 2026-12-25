import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/ui.dart';
import '../../../core/utils/shared_clock.dart';
import '../../../domain/models/avatar_config.dart';
import '../../../domain/world_life.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';
import 'booth_talk.dart';
import 'photo_poses.dart';
import 'strip_designs.dart';
import 'world_ui.dart';

/// Puts a picture in the phone's gallery. Replaced in tests.
typedef SavePicture = Future<void> Function(Uint8List png, String name);
final savePictureProvider = Provider<SavePicture>(
  (ref) =>
      (png, name) => Gal.putImageBytes(png, name: name),
);

const _frame = Size(560, 420);

/// Steps back until nothing of [actors] sticks out at the top or the sides: a
/// tall hat or a word over somebody's head.
void _fit(RoomCamera camera, Size size, List<Actor> actors) {
  final all = [for (final a in actors) ...a.faces(null)];
  for (var i = 0; i < 24; i++) {
    final cam = camera.at(size);
    var top = size.height, side = size.width;
    for (final f in all) {
      for (var k = 0; k < f.pts.length; k += 3) {
        final at = cam.project(V3(f.pts[k], f.pts[k + 1], f.pts[k + 2]));
        top = math.min(top, at.dy);
        side = math.min(side, math.min(at.dx, size.width - at.dx));
      }
    }
    if (top >= size.height * .03 && side >= size.width * .01) return;
    camera
      ..dist += .16
      ..target += const V3(0, .055, 0);
  }
}

/// One photo in front of the curtain: of the two of them, or without [b] of one.
void paintPhoto(
  Canvas canvas,
  Size size,
  PhotoPose pose,
  Backdrop back,
  AvatarConfig a,
  AvatarConfig? b,
) {
  canvas
    ..save()
    ..clipRect(Offset.zero & size);
  paintCurtain(canvas, size, back);
  final (p, other) =
      (b == null && identical(pose, readyPose) ? readySolo : pose).make(a, b);
  final q = b == null ? null : other;
  final actors = [actorOf(p, a), if (q != null) actorOf(q, b!)];
  // Low when they sit on the floor, and high for whoever is carried.
  final low = p.sit > .5 && p.y < .3, up = math.max(p.y, q?.y ?? 0);
  final camera = RoomCamera(
    yaw: 0,
    pitch: .06,
    dist: low ? 4.5 : (b == null ? 4.9 : 5.3),
    target: V3(
      0,
      low
          ? 1.2
          : 1.62 +
                (p.jump + (q?.jump ?? p.jump)) * .1 +
                (up > .5 ? math.min(.3, up * .4) : 0),
      0,
    ),
  );
  if (up > .3 || [a, ?b].any((c) => c.props != 0)) _fit(camera, size, actors);
  StagePainter(
    camera: camera,
    actors: actors,
    particles: [
      if (pose.air.isNotEmpty)
        for (var i = 0; i < 6; i++)
          Particle(
            pose.air,
            V3(
              (i.isEven ? -1 : 1) * (1.5 + (i % 3) * .28),
              .7 + (i % 3) * .75,
              -.5,
            ),
            .3 + (i % 3) * .1,
          ),
    ],
    dark: back.dark,
  ).paint(canvas, size);
  canvas.restore();
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// The day a strip was taken, on this phone's calendar.
String stripDay(StripCard s) => dayOf(s.at);

String dayOf(int at) {
  final d = DateTime.fromMillisecondsSinceEpoch(at);
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// The strip on its paper, with the names and the day under it.
void paintStrip(Canvas canvas, StripCard s) {
  final size = stripSize(s.poses.length);
  final back = curtainNamed(s.curtain), paper = paperNamed(s.paper);
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..drawRect(Offset.zero & size, Paint()..color = paper.ground);
  paper.under?.call(canvas, size, back);
  for (final (i, p) in s.poses.indexed) {
    final all = Offset.zero & _frame;
    canvas
      ..save()
      ..translate(
        _edge + _frame.width / 2,
        _edge + 8 + i * (_frame.height + _gap) + _frame.height / 2,
      )
      ..rotate(i.isEven ? -paper.tilt : paper.tilt)
      ..translate(-_frame.width / 2, -_frame.height / 2);
    if (paper.mat case final mat?) {
      canvas.drawRect(all.inflate(7), Paint()..color = mat);
    }
    paintPhoto(canvas, _frame, poseNamed(p), back, s.a, s.b);
    if (paper.tape) paintTape(canvas, _frame.width, i);
    canvas.restore();
  }
  final foot = _edge + 8 + s.poses.length * (_frame.height + _gap);
  if (paper.panel) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(_edge + 30, foot, _frame.width - 60, 94),
        const Radius.circular(20),
      ),
      Paint()..color = const Color(0xF2FFFFFF),
    );
  }
  void line(String text, double y, double font, Color c, FontWeight w) {
    const wide = 460.0;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: displayFont,
          fontSize: font,
          color: c,
          fontWeight: w,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '...',
    )..layout(minWidth: wide, maxWidth: wide);
    tp.paint(canvas, Offset((size.width - wide) / 2, y));
    tp.dispose();
  }

  line(s.names, foot + 4, 40, paper.ink ?? back.paper, FontWeight.w800);
  line(
    '${stripDay(s)}   HUSS Mall',
    foot + 56,
    24,
    paper.soft,
    FontWeight.w600,
  );
  canvas.restore();
}

const _edge = 36.0, _gap = 18.0;
Size stripSize(int n) => Size(
  _frame.width + 2 * _edge,
  _edge + 8 + n * (_frame.height + _gap) + 112,
);

/// The strip as a picture file.
Future<Uint8List> stripPng(StripCard s) async {
  final rec = ui.PictureRecorder();
  paintStrip(Canvas(rec), s);
  final picture = rec.endRecording();
  final size = stripSize(s.poses.length);
  final image = await picture.toImage(size.width.round(), size.height.round());
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// Puts [s] in the phone's photos. Says how that went.
Future<({bool ok, String note})> saveStrip(WidgetRef ref, StripCard s) =>
    savePicture(ref, () => stripPng(s), 'huss_${s.at}');

/// Puts the picture that [png] makes in the phone's photos as [name].
Future<({bool ok, String note})> savePicture(
  WidgetRef ref,
  Future<Uint8List> Function() png,
  String name,
) async {
  final save = ref.read(savePictureProvider);
  try {
    await save(await png(), name);
    return (ok: true, note: 'Saved to your photos');
  } on GalException catch (e) {
    return (
      ok: false,
      note: switch (e.type) {
        GalExceptionType.permissionDenied =>
          'HUSS may not save photos. Allow it in your phone settings.',
        GalExceptionType.notEnoughSpace => 'Your phone is out of space.',
        _ => 'Could not save it. Please try again.',
      },
    );
  } catch (_) {
    return (ok: false, note: 'Could not save it. Please try again.');
  }
}

/// Shares [s]. Says what went wrong, if anything did.
Future<String?> shareStrip(StripCard s) async {
  try {
    final file = 'huss_${s.at}.png';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(await stripPng(s), mimeType: 'image/png', name: file),
        ],
        fileNameOverrides: [file],
      ),
    );
    return null;
  } catch (_) {
    return 'Could not share it. Please try again.';
  }
}

class _PhotoPainter extends CustomPainter {
  _PhotoPainter(this.pose, this.back, this.a, this.b);
  final PhotoPose pose;
  final Backdrop back;
  final AvatarConfig a;
  final AvatarConfig? b;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPhoto(canvas, size, pose, back, a, b);

  @override
  bool shouldRepaint(_PhotoPainter old) =>
      old.pose.name != pose.name ||
      old.back != back ||
      old.a != a ||
      old.b != b;
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.card);
  final StripCard card;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / stripSize(card.poses.length).width);
    paintStrip(canvas, card);
  }

  @override
  bool shouldRepaint(_StripPainter old) => !identical(old.card, card);
}

/// [card] as it was printed, as wide as there is room for.
class StripView extends StatelessWidget {
  const StripView(this.card, {super.key});
  final StripCard card;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: stripSize(card.poses.length).aspectRatio,
    child: Semantics(
      image: true,
      label:
          'Photo strip of ${stripDay(card)}: '
          '${card.poses.map((p) => poseNamed(p).name).join(', ')}',
      child: RepaintBoundary(child: CustomPaint(painter: _StripPainter(card))),
    ),
  );
}

/// A bit of curtain or paper to choose from.
class _Sample extends CustomPainter {
  const _Sample(this.back, [this.paper]);
  final Backdrop back;
  final StripPaper? paper;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final p = paper;
    if (p == null) return paintCurtain(canvas, size, back);
    canvas.drawRect(Offset.zero & size, Paint()..color = p.ground);
    final all = stripSize(4);
    canvas.scale(size.width / 250);
    p.under?.call(canvas, all, back);
    const photo = Rect.fromLTWH(_edge, _edge + 8, 420, 420);
    if (p.mat case final mat?) {
      canvas.drawRect(photo.inflate(7), Paint()..color = mat);
    }
    canvas.drawRect(photo, Paint()..color = back.a);
  }

  @override
  bool shouldRepaint(_Sample old) => old.back != back || old.paper != paper;
}

/// Somebody trying on a thing for the photos, seen from where it shows best.
class _TryOn extends CustomPainter {
  _TryOn(this.look, this.place);
  final AvatarConfig look;
  final PropPlace place;

  @override
  void paint(Canvas canvas, Size size) {
    final (yaw, dist, up) = switch (place) {
      PropPlace.head => (.35, 1.9, 2.55),
      PropPlace.eyes || PropPlace.face => (.3, 1.35, 2.3),
      PropPlace.neck => (.25, 1.6, 1.85),
      PropPlace.back => (math.pi - .5, 3.7, 1.75),
      PropPlace.shoulder => (.25, 1.8, 2.2),
      PropPlace.above => (0.0, 2.1, 2.75),
    };
    final side = place == PropPlace.shoulder ? .35 : 0.0;
    StagePainter(
      camera: RoomCamera(
        yaw: yaw,
        pitch: .08,
        dist: dist,
        target: V3(side, up, 0),
      ),
      actors: [actorOf(const Pose(x: 0, z: 0, facing: 0), look)],
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_TryOn old) => old.look != look || old.place != place;
}

enum _Step { choose, shoot, print, done }

/// What there is to choose from: the curtain, the paper, and a tab for every
/// place to wear something.
sealed class _Tab {
  const _Tab();
  String get label;
}

class _CurtainTab extends _Tab {
  const _CurtainTab();
  @override
  String get label => 'Curtain';
}

class _PaperTab extends _Tab {
  const _PaperTab();
  @override
  String get label => 'Paper';
}

class _WearTab extends _Tab {
  const _WearTab(this.place);
  final PropPlace place;
  @override
  String get label => place.label;
}

const _tabs = <_Tab>[
  _CurtainTab(),
  _PaperTab(),
  _WearTab(PropPlace.head),
  _WearTab(PropPlace.eyes),
  _WearTab(PropPlace.face),
  _WearTab(PropPlace.neck),
  _WearTab(PropPlace.back),
  _WearTab(PropPlace.shoulder),
  _WearTab(PropPlace.above),
];

/// The booth: pick a curtain and a paper, dress up, then choose a pose and
/// press the button, four times, and keep the strip. With both of you in it,
/// each sees at once what the other chooses, either can press the button, and
/// the photos are taken on both phones at the same moment.
class PhotoBooth extends ConsumerStatefulWidget {
  const PhotoBooth({
    super.key,
    required this.a,
    required this.b,
    required this.names,
    required this.me,
    required this.them,
    required this.meFirst,
    required this.theirs,
    required this.onTalk,
    this.live,
    required this.coins,
    required this.onPay,
    required this.onSound,
    required this.onClose,
    this.missing,
    this.onBusy,
    this.random,
    this.turned = false,
  });

  final AvatarConfig a, b;
  final String names;

  /// For a strip of just me.
  final ({AvatarConfig look, String name}) me;

  /// The name of my partner, and whether [a] is me.
  final String them;
  final bool meFirst;

  /// What my partner has chosen, or null while they are not in the booth.
  final ValueListenable<BoothTalk?> theirs;

  /// Tells them what I have chosen; null when I leave.
  final ValueChanged<BoothTalk?> onTalk;

  /// The strip of us both that was just printed, by whichever phone.
  final StripCard? live;
  final int coins;

  /// Pays for a strip and puts it in the gallery. Gives back the strip that was
  /// printed, which is the one of my partner when they were first, or null when
  /// it did not work.
  final Future<StripCard?> Function(StripCard card) onPay;

  /// Why there can be no photo of the two right now: one of them is not here.
  final String? missing;
  final ValueChanged<String> onSound;
  final VoidCallback onClose;

  /// Whether the camera is counting or the strip is being printed, when it is
  /// no time to leave.
  final ValueChanged<bool>? onBusy;
  final math.Random? random;

  /// Begin with the two of us the other way round, as on our last strip.
  final bool turned;

  @override
  ConsumerState<PhotoBooth> createState() => _PhotoBoothState();
}

class _PhotoBoothState extends ConsumerState<PhotoBooth> {
  late final _random = widget.random ?? math.Random();
  var _step = _Step.choose;
  var _back = backdrops.first;
  var _paper = stripPapers.first;
  _Tab _tab = _tabs.first;

  /// When the curtain or the paper was last chosen by one of us.
  int _chosen = 0;

  /// What I am dressed up in, and what my partner last told.
  int _wear = 0;
  BoothTalk? _heard;
  BoothTalk? get _with => widget.missing == null ? _heard : null;

  /// What my partner just did.
  String? _news;

  /// A strip of just me. The other one cannot be in it while they are away.
  late var _solo = widget.missing != null;
  int get _price => _solo ? soloPrice : boothPrice;
  String? get _missing => _solo ? null : widget.missing;

  /// The photos while they are taken, and the last ones that are over.
  BoothShoot? _shoot;
  int _over = 0;

  /// Whether it was me who pressed the button last: then I print the strip.
  bool _mine = false;

  /// What the strip looks like so far, and then the one that was printed.
  late StripCard _card;

  StripCard _make(Iterable<String> poses) {
    final theirs = _with?.props ?? 0;
    return StripCard(
      at: SharedClock.ms,
      poses: [...poses],
      curtain: _back.name,
      paper: _paper.name,
      a: _solo
          ? widget.me.look.dressedUp(_wear)
          : widget.a.dressedUp(widget.meFirst ? _wear : theirs),
      b: _solo ? null : widget.b.dressedUp(widget.meFirst ? theirs : _wear),
      names: _solo ? widget.me.name : widget.names,
      shoot: _solo ? 0 : _shoot?.id ?? 0,
    );
  }

  /// With the photos that are taken, and room for the others.
  StripCard _preview() {
    final taken = _shoot?.taken ?? const <String>[];
    return _make([
      ...taken,
      for (var i = taken.length; i < BoothShoot.photos; i++) readyPose.name,
    ]);
  }

  /// The seconds before the flash; 0 while they choose or hold the pose.
  int _count = 0;
  bool _flash = false, _busy = false, _saved = false;
  String? _note;
  Timer? _timer;

  List<PhotoPose> get _list => _solo ? soloPoses : photoPoses;

  @override
  void initState() {
    super.initState();
    _heard = widget.theirs.value;
    widget.theirs.addListener(_hear);
    _catchUp();
    _card = _preview();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tell();
      _join();
    });
  }

  @override
  void didUpdateWidget(PhotoBooth old) {
    super.didUpdateWidget(old);
    if (old.theirs != widget.theirs) {
      old.theirs.removeListener(_hear);
      widget.theirs.addListener(_hear);
      _heard = widget.theirs.value;
    }
    if (_step != _Step.done &&
        (old.a != widget.a ||
            old.b != widget.b ||
            old.missing != widget.missing)) {
      _catchUp();
      _card = _preview();
    }
    if (widget.live?.at != old.live?.at) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _printed();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.theirs.removeListener(_hear);
    widget.onTalk(null);
    super.dispose();
  }

  void _tell() => widget.onTalk(
    BoothTalk(
      curtain: _back.name,
      paper: _paper.name,
      at: _chosen,
      props: _wear,
      solo: _solo,
      shoot: _shoot,
    ),
  );

  /// Takes over the curtain and the paper my partner chose after me.
  void _catchUp() {
    final t = _with;
    if (t == null || t.solo || _solo) return;
    final mine = BoothTalk(
      curtain: _back.name,
      paper: _paper.name,
      at: _chosen,
    );
    if (!t.newerThan(mine) || t.at == 0) return;
    _back = curtainNamed(t.curtain);
    _paper = paperNamed(t.paper);
    _chosen = t.at;
  }

  void _hear() {
    final was = _heard, now = widget.theirs.value;
    if (was == now) return;
    _heard = now;
    if (!mounted) return;
    if (_step == _Step.choose || _step == _Step.shoot) {
      setState(() {
        _news = _tidings(was, now) ?? _news;
        _catchUp();
        _card = _preview();
      });
    }
    _join();
  }

  /// What changed between two messages of my partner, in words.
  String? _tidings(BoothTalk? was, BoothTalk? now) {
    final who = widget.them;
    if (now == null) return '$who left the booth.';
    if (was == null) return '$who is here with you.';
    if (now.solo != was.solo) {
      return now.solo ? '$who wants one alone.' : '$who wants one together.';
    }
    if (now.props != was.props) {
      final fresh = PhotoProp.values.where(
        (p) => (now.props & ~was.props) & (1 << p.index) != 0,
      );
      return fresh.isEmpty
          ? '$who took something off.'
          : '$who put on: ${fresh.first.label}.';
    }
    if (now.solo || _solo) return null;
    if (now.shoot case final s?) {
      final mine = _shoot;
      return mine == null ||
              s.id != mine.id ||
              s.pose == mine.pose ||
              s.taken.length != mine.taken.length
          ? null
          : '$who chose ${poseTitle(s.pose)}.';
    }
    if (now.curtain != _back.name) return '$who chose ${now.curtain}.';
    if (now.paper != _paper.name) return '$who chose ${now.paper} paper.';
    return null;
  }

  // ---- the photos ---------------------------------------------------------------

  /// The photos of us both that my partner began or went on with: here too.
  void _join() {
    final t = _with, s = t?.shoot;
    if (s == null || t!.solo || _busy || s.id <= _over) return;
    if (_step == _Step.print) return;
    // I am taking some of just myself.
    if (_solo && _shoot != null) return;
    if (_shoot case final mine? when !s.newerThan(mine)) return;
    // From long ago: they left in the middle of it.
    if (s.flash > 0 && SharedClock.ms - s.flash > 60000) return;
    if (s.flash != 0) _mine = false;
    _solo = false;
    _go(s);
  }

  /// Everything goes on from [s].
  void _go(BoothShoot s) {
    _timer?.cancel();
    setState(() {
      if (_step != _Step.shoot) {
        _saved = false;
        _note = null;
      }
      _step = _Step.shoot;
      _shoot = s;
      _catchUp();
      _card = _preview();
    });
    _tell();
    _run();
  }

  void _begin() {
    if (_busy || _missing != null || widget.coins < _price) return;
    _news = null;
    _mine = false;
    // The first of the list that was not on the strip before this one.
    final first = _list.firstWhere(
      (p) => !_card.poses.map(poseTitle).contains(p.name),
      orElse: () => _list.first,
    );
    _go(
      BoothShoot(
        id: math.max(SharedClock.ms, _over + 1),
        pose: widget.turned && !_solo ? first.turned.name : first.name,
      ),
    );
  }

  /// Counting, or standing still for the flash.
  bool get _posing => (_shoot?.flash ?? 0) > 0;

  void _strike(PhotoPose p) {
    final s = _shoot;
    if (s == null || _posing) return;
    final turned = !_solo && isTurned(s.pose);
    HapticFeedback.selectionClick();
    _news = null;
    _go(s.choose(turned ? p.turned.name : p.name));
  }

  void _surprise() {
    final s = _shoot;
    if (s == null) return;
    final had = {...s.taken.map(poseTitle), poseTitle(s.pose)};
    final rest = _list.where((p) => !had.contains(p.name)).toList();
    _strike(rest[_random.nextInt(rest.length)]);
  }

  /// The other one on the left, or doing the carrying.
  void _turn() {
    final s = _shoot;
    if (s == null || _posing || _solo) return;
    _news = null;
    final p = poseNamed(poseTitle(s.pose));
    _go(s.choose(isTurned(s.pose) ? p.name : p.turned.name));
  }

  void _press() {
    final s = _shoot;
    if (s == null || _posing || _missing != null) return;
    _mine = true;
    _news = null;
    _go(s.press(SharedClock.ms));
  }

  /// What they do after [pose]: the next of the list that is not taken yet, the
  /// same on both phones.
  String _after(BoothShoot s) {
    final had = {...s.taken.map(poseTitle), poseTitle(s.pose)};
    final at = _list.indexWhere((p) => p.name == poseTitle(s.pose));
    for (var i = 1; i <= _list.length; i++) {
      final p = _list[(at + i) % _list.length];
      if (!had.contains(p.name)) {
        return isTurned(s.pose) ? p.turned.name : p.name;
      }
    }
    return s.pose;
  }

  /// Counts down to the flash, holds the pose, and goes on.
  void _run() {
    final s = _shoot;
    if (s == null) return;
    if (s.done) return _finish(s);
    if (s.flash == 0) {
      widget.onBusy?.call(false);
      setState(() {
        _count = 0;
        _flash = false;
      });
      return;
    }
    widget.onBusy?.call(true);
    final left = s.flash - SharedClock.ms;
    void again(int ms) =>
        _timer = Timer(Duration(milliseconds: math.max(1, ms)), () {
          if (mounted) _run();
        });
    if (left > 0) {
      setState(() => _count = math.min(3, (left / 1000).ceil()));
      again(left - (_count - 1) * 1000);
      return;
    }
    if (left > -BoothShoot.hold) {
      final first = _count > 0;
      if (first) {
        widget.onSound('shutter');
        HapticFeedback.mediumImpact();
      }
      setState(() {
        _count = 0;
        _flash = first && !reducedMotion(context);
      });
      again(first ? 120 : BoothShoot.hold + left);
      return;
    }
    setState(() {
      _flash = false;
      _shoot = s.keep(_after(s));
      _card = _preview();
    });
    _tell();
    _run();
  }

  /// All four are taken. Whoever pressed the button prints them; the other
  /// waits for that, and does it when nothing comes.
  void _finish(BoothShoot s) {
    _over = s.id;
    setState(() => _step = _Step.print);
    if (_mine || _solo) {
      unawaited(_print());
      return;
    }
    _printed();
    if (_step != _Step.print) return;
    // Leaving is fine while the other phone prints.
    widget.onBusy?.call(false);
    _timer = Timer(const Duration(seconds: 7), () {
      if (mounted && _step == _Step.print) unawaited(_print());
    });
  }

  Future<void> _print() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _note = null;
    });
    widget.onBusy?.call(true);
    final card = await widget.onPay(_make(_shoot?.taken ?? const []));
    if (!mounted) return;
    _busy = false;
    widget.onBusy?.call(false);
    if (_step != _Step.print) return;
    if (card != null) {
      _show(card);
    } else {
      setState(() => _note = 'It did not print. Please try again.');
      // Unless the other phone did it meanwhile.
      _printed();
    }
  }

  /// My partner's phone printed the strip we took.
  void _printed() {
    final card = widget.live, s = _shoot;
    if (_step != _Step.print || _busy || _solo) return;
    if (card == null || s == null) return;
    final same = card.shoot != 0
        ? card.shoot == s.id
        : card.poses.join('/') == s.taken.join('/');
    if (same) _show(card);
  }

  void _show(StripCard card) {
    _timer?.cancel();
    widget.onSound('chime');
    widget.onBusy?.call(false);
    setState(() {
      _card = card;
      _shoot = null;
      _step = _Step.done;
      _saved = false;
      _note = _news = null;
    });
    _tell();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final (:ok, :note) = await saveStrip(ref, _card);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _saved = ok;
      _note = note;
    });
    _join();
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    final note = await shareStrip(_card);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = note ?? _note;
    });
    _join();
  }

  void _again() {
    setState(() {
      _step = _Step.choose;
      _shoot = null;
      _catchUp();
      _card = _preview();
      _note = null;
    });
    _tell();
  }

  void _who({required bool solo}) => _pick(() {
    _solo = solo;
    _catchUp();
  });

  /// Chooses a curtain or a paper, for us both.
  void _design(VoidCallback choose) => _pick(() {
    choose();
    _chosen = math.max(SharedClock.ms, _chosen + 1);
  });

  void _pick(VoidCallback choose) {
    setState(() {
      choose();
      _news = null;
      _card = _preview();
    });
    _tell();
  }

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF1D1622),
    child: Stack(
      fit: StackFit.expand,
      children: [
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth > box.maxHeight * 1.2;
              final picture = switch (_step) {
                _Step.done => StripView(_card),
                _ => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: _photo()),
                    const SizedBox(width: 12),
                    ExcludeSemantics(child: StripView(_card)),
                  ],
                ),
              };
              // The button to start with is always in sight.
              final side = _step == _Step.choose || _step == _Step.shoot
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(child: SingleChildScrollView(child: _side())),
                        const SizedBox(height: 8),
                        _step == _Step.choose ? _startButton() : _shutter(),
                      ],
                    )
                  : SingleChildScrollView(child: _side());
              return wide
                  ? Row(
                      children: [
                        Expanded(flex: 3, child: Center(child: picture)),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: Center(child: side)),
                      ],
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 54),
                        Expanded(child: Center(child: picture)),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: box.maxHeight * .45,
                          ),
                          child: side,
                        ),
                      ],
                    );
            },
          ),
        ),
        if (!_posing && !_busy)
          SafeArea(
            minimum: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.topLeft,
              child: RoundButton(
                icon: Icons.arrow_back_rounded,
                label: 'Leave the photobooth',
                onTap: widget.onClose,
              ),
            ),
          ),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _flash ? 1 : 0,
            duration: Duration(milliseconds: _flash ? 30 : 380),
            child: const ColoredBox(color: Colors.white),
          ),
        ),
      ],
    ),
  );

  Widget _photo() {
    final shoot = _shoot;
    final pose = shoot == null
        ? readyPose
        : poseNamed(shoot.done ? shoot.taken.last : shoot.pose);
    return AspectRatio(
      aspectRatio: _frame.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // They go from one pose to the next while you look for one.
            AnimatedSwitcher(
              duration: Duration(
                milliseconds: reducedMotion(context) ? 0 : 160,
              ),
              transitionBuilder: fadeSwitch,
              child: RepaintBoundary(
                key: ValueKey(pose.name),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _PhotoPainter(pose, _back, _card.a, _card.b),
                ),
              ),
            ),
            if (_count > 0)
              Center(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '$_count',
                    style: displayStyle(
                      96,
                      color: Colors.white,
                    ).copyWith(shadows: const [Shadow(blurRadius: 18)]),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Things to choose from, in a row that slides.
  Widget _row(double height, List<Widget> all, {Key? key}) => SizedBox(
    height: height,
    child: ListView.separated(
      key: key,
      scrollDirection: Axis.horizontal,
      itemCount: all.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => all[i],
    ),
  );

  Widget _choice(
    String label,
    bool on,
    VoidCallback choose, {
    CustomPainter? sample,
    Widget? child,
  }) => Press(
    label: '$label${on ? ', chosen' : ''}',
    onTap: choose,
    child: Container(
      width: 60,
      height: 60,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: on ? Colors.white : Colors.white24,
          width: on ? 3 : 1,
        ),
      ),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(14),
      ),
      child: sample == null
          ? child
          : RepaintBoundary(child: CustomPaint(painter: sample)),
    ),
  );

  /// What is on the open tab, and the name of what is chosen there.
  List<Widget> _open() {
    final tab = _tab;
    final (chosen, all) = switch (tab) {
      _CurtainTab() => (
        _back.name,
        [
          for (final b in backdrops)
            _choice(
              '${b.name} curtain',
              b == _back,
              () => _design(() => _back = b),
              sample: _Sample(b),
            ),
        ],
      ),
      _PaperTab() => (
        _paper.name,
        [
          for (final p in stripPapers)
            _choice(
              '${p.name} paper',
              p == _paper,
              () => _design(() => _paper = p),
              sample: _Sample(_back, p),
            ),
        ],
      ),
      _WearTab(:final place) => _wardrobe(place),
    };
    return [
      Text(
        '${tab.label}: $chosen',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      _row(60, all, key: ValueKey(tab.label)),
    ];
  }

  /// Everything to wear in [place].
  (String, List<Widget>) _wardrobe(PropPlace place) {
    final here = PhotoProp.values.where((p) => p.place == place);
    final on = here.where((p) => _wear & (1 << p.index) != 0).firstOrNull;
    final look = widget.me.look;
    return (
      on?.label ?? 'nothing',
      [
        _choice(
          'No ${place.label.toLowerCase()}',
          on == null,
          () => on == null ? null : _pick(() => _wear = on.toggled(_wear)),
          child: const Icon(Icons.block_rounded, color: Colors.white70),
        ),
        for (final p in here)
          _choice(
            p.label,
            p == on,
            () => _pick(() => _wear = p.toggled(_wear)),
            sample: _TryOn(look.dressedUp(1 << p.index), place),
          ),
      ],
    );
  }

  Widget _pill(String text, bool on, VoidCallback? tap, {IconData? icon}) {
    final ink = on ? const Color(0xFF1D1622) : Colors.white;
    return Press(
      label: '$text${on ? ', chosen' : ''}',
      onTap: on ? null : tap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: on ? Colors.white : Colors.white10,
          borderRadius: BorderRadius.circular(14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: ink),
                const SizedBox(width: 6),
              ],
              Text(
                text,
                style: TextStyle(color: ink, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _startButton() => FilledButton.icon(
    onPressed: _busy || _missing != null || widget.coins < _price
        ? null
        : _begin,
    icon: const Icon(Icons.photo_camera_rounded),
    label: Text('Start, $_price coins'),
  );

  Widget _shutter() {
    final n = (_shoot?.taken.length ?? 0) + 1;
    return FilledButton.icon(
      onPressed: _posing || _missing != null ? null : _press,
      icon: const Icon(Icons.camera_rounded),
      label: Text(_posing ? 'Hold still...' : 'Take photo $n'),
    );
  }

  /// All the poses there are, each done by us, with its name under it.
  Widget _poses() {
    final s = _shoot!, now = poseTitle(s.pose), turned = isTurned(s.pose);
    final had = {...s.taken.map(poseTitle)};
    final text = MediaQuery.textScalerOf(context).scale(12) * 1.3;
    return _row(68 + 4 + text, [
      for (final p in _list)
        Press(
          label:
              '${p.name} pose'
              '${p.name == now
                  ? ', chosen'
                  : had.contains(p.name)
                  ? ', taken'
                  : ''}',
          onTap: _posing ? null : () => _strike(p),
          child: SizedBox(
            width: 92,
            child: Column(
              children: [
                Container(
                  width: 92,
                  height: 68,
                  clipBehavior: Clip.antiAlias,
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.name == now ? Colors.white : Colors.white24,
                      width: p.name == now ? 3 : 1,
                    ),
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _PhotoPainter(
                            turned ? p.turned : p,
                            _back,
                            _card.a,
                            _card.b,
                          ),
                        ),
                      ),
                      if (had.contains(p.name))
                        const Align(
                          alignment: Alignment(.9, -.85),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    color: p.name == now ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
    ], key: ValueKey('poses $_solo'));
  }

  /// What there is to know before the photos.
  String get _status {
    if (_missing case final why?) return why;
    if (widget.coins < _price) {
      return 'You two have ${widget.coins} coins. Play a game to earn more.';
    }
    if (_news case final news?) return news;
    if (_solo) return 'You choose the poses. Four photos on a strip.';
    return _with == null
        ? '${widget.them} joins in when you start.'
        : 'You both see what you choose.';
  }

  Widget _side() {
    const white = TextStyle(color: Colors.white, fontWeight: FontWeight.w600);
    final note = _note;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (_step) {
        _Step.choose => [
          Text('Photobooth', style: displayStyle(26, color: Colors.white)),
          const SizedBox(height: 4),
          Semantics(liveRegion: true, child: Text(_status, style: white)),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final solo in [false, true]) ...[
                if (solo) const SizedBox(width: 8),
                Expanded(
                  child: _pill(
                    solo ? 'Just me' : 'Both of us',
                    solo == _solo,
                    () => _who(solo: solo),
                    icon: solo ? Icons.person_rounded : Icons.people_rounded,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          _row(44, [
            for (final t in _tabs)
              _pill(t.label, t == _tab, () => setState(() => _tab = t)),
          ]),
          const SizedBox(height: 8),
          ..._open(),
        ],
        _Step.shoot => [
          Text(
            'Photo ${math.min(_shoot!.taken.length + 1, BoothShoot.photos)} '
            'of ${BoothShoot.photos}',
            style: displayStyle(26, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(
              _missing ??
                  _news ??
                  (_posing
                      ? poseTitle(_shoot!.pose)
                      : 'Choose a pose, then press the button.'),
              style: white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _pill(
                  'Surprise',
                  false,
                  _surprise,
                  icon: Icons.casino_rounded,
                ),
              ),
              if (!_solo) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: _pill(
                    'Switch',
                    false,
                    _turn,
                    icon: Icons.swap_horiz_rounded,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          _poses(),
        ],
        _Step.print => [
          Text('All four!', style: displayStyle(26, color: Colors.white)),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(note ?? 'Your strip is coming out...', style: white),
          ),
          if (note != null) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _busy ? null : _print,
              icon: const Icon(Icons.print_rounded),
              label: const Text('Print it'),
            ),
          ],
        ],
        _Step.done => [
          Text(
            _solo ? 'Look at you!' : 'Look at you two!',
            style: displayStyle(26, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text('Kept in Photo strips, in Our space.', style: white),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy || _saved ? null : _save,
            icon: Icon(_saved ? Icons.check_rounded : Icons.download_rounded),
            label: Text(_saved ? 'Saved' : 'Save to my phone'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : _share,
            icon: const Icon(Icons.share_rounded),
            label: const Text('Share'),
          ),
          TextButton(
            onPressed: _busy ? null : _again,
            child: const Text('Another strip'),
          ),
          if (note != null)
            Semantics(
              liveRegion: true,
              child: Text(note, textAlign: TextAlign.center, style: white),
            ),
        ],
      },
    );
  }
}
