import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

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
import 'strip_designs.dart';
import 'world_ui.dart';

/// Puts a picture in the phone's gallery. Replaced in tests.
typedef SavePicture = Future<void> Function(Uint8List png, String name);
final savePictureProvider = Provider<SavePicture>(
  (ref) =>
      (png, name) => Gal.putImageBytes(png, name: name),
);

/// Something cute to do for the camera, frozen in the best moment.
class PhotoPose {
  const PhotoPose(this.name, this.make, {this.air = ''});
  final String name;

  /// How the two stand; a pose for just one person has no second.
  final (Pose, Pose?) Function() make;

  /// What floats around them.
  final String air;
}

const _pi = math.pi;

(Pose, Pose) _move(Interaction k, double t) {
  final p = posesFor(
    k,
    t,
    meFrom: const Offset(-1.1, 0),
    partnerFrom: const Offset(1.1, 0),
    meLeft: true,
  );
  return (p.me, p.partner);
}

final photoPoses = <PhotoPose>[
  PhotoPose('A big hug', () => _move(Interaction.hug, 3.5), air: 'heart'),
  PhotoPose('A kiss', () => _move(Interaction.kiss, 3.1), air: 'heart'),
  PhotoPose(
    'Peace',
    () => const (
      Pose(
        x: -.6,
        z: 0,
        facing: .12,
        arms: .82,
        rightArm: 0,
        roll: -.2,
        tilt: -.05,
        mouth: .5,
      ),
      Pose(
        x: .6,
        z: 0,
        facing: -.12,
        arms: .82,
        leftArm: 0,
        roll: .2,
        tilt: .05,
        blink: 1,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Too cool',
    () => const (
      Pose(x: -.42, z: 0, facing: -1.0, reach: .85, wrap: 1, turn: .5),
      Pose(x: .42, z: 0, facing: 1.0, reach: .85, wrap: 1, turn: -.5),
    ),
  ),
  PhotoPose(
    'One big heart',
    () => const (
      Pose(
        x: -1.02,
        z: 0,
        facing: 0,
        arms: .86,
        leftArm: 0,
        roll: -.15,
        blink: 1,
      ),
      Pose(
        x: 1.02,
        z: 0,
        facing: 0,
        arms: .86,
        rightArm: 0,
        roll: .15,
        blink: 1,
      ),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Piggyback',
    () => const (
      Pose(x: -.1, z: .3, facing: 0, reach: .5, wrap: .2, mouth: .3),
      Pose(
        x: .22,
        z: -.4,
        y: .62,
        facing: 0,
        reach: .55,
        wrap: .3,
        roll: .24,
        mouth: .7,
      ),
    ),
  ),
  PhotoPose(
    'Jump',
    () => const (
      Pose(
        x: -.85,
        z: 0,
        facing: .2,
        arms: .9,
        jump: 1.5,
        swing: .6,
        mouth: .9,
      ),
      Pose(
        x: .85,
        z: 0,
        facing: -.2,
        arms: .9,
        jump: 1.2,
        swing: -.6,
        mouth: .9,
      ),
    ),
    air: 'star',
  ),
  PhotoPose(
    'Silly faces',
    () => const (
      Pose(
        x: -.55,
        z: .1,
        facing: .1,
        tilt: .16,
        roll: .4,
        mouth: 1,
        arms: .45,
      ),
      Pose(
        x: .65,
        z: -.1,
        facing: -.1,
        tilt: -.12,
        roll: -.45,
        mouth: 1,
        blink: 1,
        arms: .6,
      ),
    ),
  ),
  PhotoPose(
    'Nose to nose',
    () => const (
      Pose(x: -.6, z: 0, facing: _pi / 2 - .25, lean: .07, reach: .5, blink: 1),
      Pose(x: .6, z: 0, facing: -_pi / 2 + .25, lean: .07, reach: .5, blink: 1),
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Side by side',
    () => const (
      Pose(
        x: -.5,
        z: 0,
        facing: .25,
        sit: 1,
        y: .78,
        reach: .3,
        wrap: .4,
        roll: -.26,
        tilt: -.05,
        blink: 1,
      ),
      Pose(
        x: .5,
        z: 0,
        facing: -.25,
        sit: 1,
        y: .78,
        reach: .3,
        wrap: .4,
        roll: .26,
        tilt: .05,
      ),
    ),
  ),
  PhotoPose(
    'Surprise',
    () => const (
      Pose(x: -.55, z: .25, facing: 0, mouth: .5),
      Pose(
        x: .75,
        z: -.25,
        facing: -.1,
        arms: .97,
        leftArm: 0,
        mouth: .8,
        roll: -.12,
      ),
    ),
    air: 'star',
  ),
];

/// The same for one person alone. The names are kept in the gallery, so they
/// never change and none is like one of [photoPoses].
final soloPoses = <PhotoPose>[
  PhotoPose(
    'Hello there',
    () => const (
      Pose(x: 0, z: 0, facing: .1, arms: .95, leftArm: 0, roll: .1, mouth: .5),
      null,
    ),
  ),
  PhotoPose(
    'Superstar',
    () => const (
      Pose(x: 0, z: 0, facing: 0, arms: .92, roll: -.12, mouth: .7),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Cool as ice',
    () => const (
      Pose(x: 0, z: 0, facing: .7, reach: .85, wrap: 1, turn: -.5, tilt: -.05),
      null,
    ),
  ),
  PhotoPose(
    'Jump for joy',
    () => const (
      Pose(x: 0, z: 0, facing: .1, arms: .9, jump: 1.5, swing: .6, mouth: .9),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'A wink',
    () => const (
      Pose(
        x: 0,
        z: 0,
        facing: -.15,
        arms: .72,
        rightArm: 0,
        roll: .24,
        blink: 1,
      ),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'All the love',
    () => const (
      Pose(x: 0, z: 0, facing: 0, reach: .62, wrap: 1, nod: .06, blink: 1),
      null,
    ),
    air: 'heart',
  ),
  PhotoPose(
    'Silly me',
    () => const (
      Pose(
        x: 0,
        z: 0,
        facing: .1,
        tilt: .16,
        roll: .42,
        mouth: 1,
        arms: .5,
        swing: .3,
      ),
      null,
    ),
  ),
  PhotoPose(
    'Sitting pretty',
    () => const (
      Pose(x: 0, z: 0, y: .78, facing: .3, sit: 1, reach: .3, wrap: .4),
      null,
    ),
  ),
  PhotoPose(
    'Ta-da',
    () => const (
      Pose(x: 0, z: 0, facing: .2, arms: .55, lean: .08, mouth: .8),
      null,
    ),
    air: 'star',
  ),
  PhotoPose(
    'Dance move',
    () => const (
      Pose(
        x: 0,
        z: 0,
        facing: -.3,
        arms: .9,
        rightArm: .35,
        swing: -.7,
        roll: -.2,
        tilt: .08,
        mouth: .4,
      ),
      null,
    ),
    air: 'star',
  ),
];

PhotoPose poseNamed(String name) => [
  ...photoPoses,
  ...soloPoses,
].firstWhere((p) => p.name == name, orElse: () => _ready);

/// How they stand before the flash.
final _ready = PhotoPose(
  'Ready',
  () => const (
    Pose(x: -.72, z: 0, facing: .15),
    Pose(x: .72, z: 0, facing: -.15),
  ),
);

/// How one person stands before the flash.
final _readySolo = PhotoPose(
  'Ready',
  () => const (Pose(x: 0, z: 0, facing: 0), null),
);

/// Four different ones, never the same strip twice in a row.
List<PhotoPose> fourPoses(math.Random r, {bool solo = false}) =>
    ([...solo ? soloPoses : photoPoses]..shuffle(r)).take(4).toList();

const _frame = Size(560, 420);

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
  final (p, other) = (b == null && identical(pose, _ready) ? _readySolo : pose)
      .make();
  final q = b == null ? null : other;
  StagePainter(
    camera: RoomCamera(
      yaw: 0,
      pitch: .06,
      dist: b == null ? 4.9 : 5.3,
      target: V3(
        0,
        1.62 +
            (p.jump + (q?.jump ?? p.jump)) * .1 +
            ((q?.y ?? 0) > .8 ? .3 : 0),
        0,
      ),
    ),
    actors: [actorOf(p, a), if (q != null) actorOf(q, b!)],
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
String stripDay(StripCard s) {
  final d = DateTime.fromMillisecondsSinceEpoch(s.at);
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
Future<({bool ok, String note})> saveStrip(WidgetRef ref, StripCard s) async {
  final save = ref.read(savePictureProvider);
  try {
    await save(await stripPng(s), 'huss_${s.at}');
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
      old.pose != pose || old.back != back || old.a != a || old.b != b;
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

enum _Step { choose, shoot, done }

/// The booth: pick a curtain and a paper, pay, strike four poses, keep the strip.
class PhotoBooth extends ConsumerStatefulWidget {
  const PhotoBooth({
    super.key,
    required this.a,
    required this.b,
    required this.names,
    required this.me,
    required this.coins,
    required this.onPay,
    required this.onSound,
    required this.onClose,
    this.missing,
    this.onBusy,
    this.random,
  });

  final AvatarConfig a, b;
  final String names;

  /// For a strip of just me.
  final ({AvatarConfig look, String name}) me;
  final int coins;

  /// Pays for a strip and puts it in the gallery; false when that did not work.
  final Future<bool> Function(StripCard card) onPay;

  /// Why there can be no photo of the two right now: one of them is not here.
  final String? missing;
  final ValueChanged<String> onSound;
  final VoidCallback onClose;

  /// Whether they are paying or posing, when it is no time to leave.
  final ValueChanged<bool>? onBusy;
  final math.Random? random;

  @override
  ConsumerState<PhotoBooth> createState() => _PhotoBoothState();
}

class _PhotoBoothState extends ConsumerState<PhotoBooth> {
  late final _random = widget.random ?? math.Random();
  var _step = _Step.choose;
  var _back = backdrops.first;
  var _paper = stripPapers.first;

  /// A strip of just me. The other one cannot be in it while they are away.
  late var _solo = widget.missing != null;
  late var _poses = fourPoses(_random, solo: _solo);
  int get _price => _solo ? soloPrice : boothPrice;
  String? get _missing => _solo ? null : widget.missing;

  /// What the strip will look like, and then the one that was paid for.
  late var _card = _preview();

  StripCard _make(Iterable<String> poses) => StripCard(
    at: SharedClock.ms,
    poses: [...poses],
    curtain: _back.name,
    paper: _paper.name,
    a: _solo ? widget.me.look : widget.a,
    b: _solo ? null : widget.b,
    names: _solo ? widget.me.name : widget.names,
  );

  /// The poses stay a surprise.
  StripCard _preview() => _make(List.filled(4, _ready.name));
  int _shot = 0, _count = 3;
  bool _flash = false, _busy = false, _saved = false;
  String? _note;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy || _missing != null) return;
    setState(() => _busy = true);
    widget.onBusy?.call(true);
    final card = _make(_poses.map((p) => p.name));
    final paid = await widget.onPay(card);
    if (!mounted) return;
    if (!paid) widget.onBusy?.call(false);
    setState(() {
      _busy = false;
      if (!paid) return;
      _card = card;
      _step = _Step.shoot;
      _shot = 0;
      _count = 3;
      _saved = false;
      _note = null;
    });
    if (paid) _tick();
  }

  void _tick() {
    _timer = Timer(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      if (_count > 1) {
        setState(() => _count--);
        _tick();
        return;
      }
      widget.onSound('shutter');
      HapticFeedback.mediumImpact();
      setState(() {
        _count = 0;
        _flash = !reducedMotion(context);
      });
      _timer = Timer(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        setState(() => _flash = false);
        _timer = Timer(const Duration(milliseconds: 900), () {
          if (!mounted) return;
          if (_shot == _poses.length - 1) {
            widget.onSound('chime');
            widget.onBusy?.call(false);
            setState(() => _step = _Step.done);
            return;
          }
          setState(() {
            _shot++;
            _count = 3;
          });
          _tick();
        });
      });
    });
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
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    final note = await shareStrip(_card);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = note ?? _note;
    });
  }

  void _again() => setState(() {
    final last = _poses;
    do {
      _poses = fourPoses(_random, solo: _solo);
    } while (_poses.first == last.first);
    _step = _Step.choose;
    _card = _preview();
    _note = null;
  });

  void _who({required bool solo}) => _pick(() {
    _solo = solo;
    _poses = fourPoses(_random, solo: solo);
  });

  void _pick(VoidCallback choose) => setState(() {
    choose();
    _card = _preview();
  });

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
                _Step.shoot => _photo(),
                _Step.choose => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: _photo()),
                    const SizedBox(width: 12),
                    ExcludeSemantics(child: StripView(_card)),
                  ],
                ),
              };
              final side = SingleChildScrollView(child: _side());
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
        if (_step != _Step.shoot && !_busy)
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
    final p = _poses[_shot.clamp(0, _poses.length - 1)];
    // The pose is a surprise until the flash.
    final posing = _step == _Step.shoot && _count == 0;
    return AspectRatio(
      aspectRatio: _frame.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _PhotoPainter(
                  posing ? p : _ready,
                  _back,
                  _card.a,
                  _card.b,
                ),
              ),
            ),
            if (_step == _Step.shoot && _count > 0)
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
  Widget _choices(String title, List<Widget> all) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      SizedBox(
        height: 52,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: all.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) => all[i],
        ),
      ),
      const SizedBox(height: 10),
    ],
  );

  Widget _choice(String label, bool on, _Sample sample, VoidCallback choose) =>
      Press(
        label: '$label${on ? ', chosen' : ''}',
        onTap: () => _pick(choose),
        child: Container(
          width: 52,
          height: 52,
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: on ? Colors.white : Colors.white24,
              width: on ? 3 : 1,
            ),
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
          child: CustomPaint(painter: sample),
        ),
      );

  /// The two of us, or just me.
  Widget _whoButton(bool solo) {
    final on = solo == _solo;
    return Press(
      label: '${solo ? 'Just me' : 'Both of us'}${on ? ', chosen' : ''}',
      onTap: on ? null : () => _who(solo: solo),
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? Colors.white : Colors.white10,
          borderRadius: BorderRadius.circular(14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                solo ? Icons.person_rounded : Icons.people_rounded,
                size: 20,
                color: on ? const Color(0xFF1D1622) : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                solo ? 'Just me' : 'Both of us',
                style: TextStyle(
                  color: on ? const Color(0xFF1D1622) : Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
          Semantics(
            liveRegion: _missing != null,
            child: Text(
              _missing ?? 'Four poses, one strip to keep.',
              style: white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final solo in [false, true]) ...[
                if (solo) const SizedBox(width: 8),
                Expanded(child: _whoButton(solo)),
              ],
            ],
          ),
          const SizedBox(height: 12),
          _choices('Curtain: ${_back.name}', [
            for (final b in backdrops)
              _choice(
                '${b.name} curtain',
                b == _back,
                _Sample(b),
                () => _back = b,
              ),
          ]),
          _choices('Paper: ${_paper.name}', [
            for (final p in stripPapers)
              _choice(
                '${p.name} paper',
                p == _paper,
                _Sample(_back, p),
                () => _paper = p,
              ),
          ]),
          FilledButton.icon(
            onPressed: _busy || _missing != null || widget.coins < _price
                ? null
                : _start,
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text('Start, $_price coins'),
          ),
          if (_missing == null && widget.coins < _price)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'You two have ${widget.coins}. Play a game to earn more.',
                style: white,
              ),
            ),
        ],
        _Step.shoot => [
          Text(
            'Photo ${_shot + 1} of ${_poses.length}',
            style: displayStyle(26, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            _count == 0 ? _poses[_shot].name : 'Get ready...',
            style: white.copyWith(fontSize: 16),
          ),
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
