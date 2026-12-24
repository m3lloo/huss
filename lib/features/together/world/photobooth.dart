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
import '../../../domain/models/avatar_config.dart';
import '../../../domain/world_life.dart';
import '../room/room3d.dart';
import '../room/room_choreo.dart';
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
  final (Pose, Pose) Function() make;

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

/// Four different ones, never the same strip twice in a row.
List<PhotoPose> fourPoses(math.Random r) =>
    ([...photoPoses]..shuffle(r)).take(4).toList();

class Backdrop {
  const Backdrop(this.name, this.a, this.b, this.paper);
  final String name;
  final Color a, b, paper;
}

const backdrops = [
  Backdrop(
    'Bubblegum',
    Color(0xFFFFB3D1),
    Color(0xFFFFD6E6),
    Color(0xFFFF6FA8),
  ),
  Backdrop('Sky', Color(0xFFA9DCF7), Color(0xFFD9F1FD), Color(0xFF3F8FD0)),
  Backdrop('Honey', Color(0xFFFFDD8A), Color(0xFFFFF0C4), Color(0xFFE39A1F)),
  Backdrop('Mint', Color(0xFFA8E6CF), Color(0xFFDDF6EB), Color(0xFF2F9E77)),
  Backdrop('Midnight', Color(0xFF2B2F66), Color(0xFF453C86), Color(0xFF15183A)),
];

const _frame = Size(560, 420);

/// One photo: the two of them in front of a striped curtain.
void paintPhoto(
  Canvas canvas,
  Size size,
  PhotoPose pose,
  Backdrop back,
  AvatarConfig a,
  AvatarConfig b,
) {
  canvas
    ..save()
    ..clipRect(Offset.zero & size)
    ..drawRect(Offset.zero & size, Paint()..color = back.a);
  final w = size.width / 9;
  for (var i = 0; i < 9; i += 2) {
    canvas.drawRect(
      Rect.fromLTWH(i * w, 0, w, size.height),
      Paint()..color = back.b,
    );
  }
  final (p, q) = pose.make();
  StagePainter(
    camera: RoomCamera(
      yaw: 0,
      pitch: .06,
      dist: 5.3,
      target: V3(0, 1.62 + (p.jump + q.jump) * .1 + (q.y > .8 ? .3 : 0), 0),
    ),
    actors: [actorOf(p, a), actorOf(q, b)],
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
    dark: back.name == 'Midnight',
  ).paint(canvas, size);
  canvas.restore();
}

/// The strip on paper, with the names and the day under it.
void paintStrip(
  Canvas canvas, {
  required List<PhotoPose> poses,
  required Backdrop back,
  required AvatarConfig a,
  required AvatarConfig b,
  required String names,
  required String day,
}) {
  final size = stripSize(poses.length);
  canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, size.width, 14),
    Paint()..color = back.paper,
  );
  for (final (i, p) in poses.indexed) {
    canvas
      ..save()
      ..translate(_edge, _edge + 8 + i * (_frame.height + _gap));
    paintPhoto(canvas, _frame, p, back, a, b);
    canvas.restore();
  }
  void line(String s, double y, double font, Color c, FontWeight w) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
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
    )..layout(minWidth: _frame.width, maxWidth: _frame.width);
    tp.paint(canvas, Offset(_edge, y));
    tp.dispose();
  }

  final foot = _edge + 8 + poses.length * (_frame.height + _gap);
  line(names, foot + 4, 40, back.paper, FontWeight.w800);
  line(
    '$day   HUSS Mall',
    foot + 58,
    24,
    const Color(0xFF8A8494),
    FontWeight.w600,
  );
}

const _edge = 36.0, _gap = 18.0;
Size stripSize(int n) => Size(
  _frame.width + 2 * _edge,
  _edge + 8 + n * (_frame.height + _gap) + 112,
);

/// The strip as a picture file.
Future<Uint8List> stripPng({
  required List<PhotoPose> poses,
  required Backdrop back,
  required AvatarConfig a,
  required AvatarConfig b,
  required String names,
  required String day,
}) async {
  final rec = ui.PictureRecorder();
  paintStrip(
    Canvas(rec),
    poses: poses,
    back: back,
    a: a,
    b: b,
    names: names,
    day: day,
  );
  final picture = rec.endRecording();
  final size = stripSize(poses.length);
  final image = await picture.toImage(size.width.round(), size.height.round());
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

class _PhotoPainter extends CustomPainter {
  _PhotoPainter(this.pose, this.back, this.a, this.b);
  final PhotoPose pose;
  final Backdrop back;
  final AvatarConfig a, b;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPhoto(canvas, size, pose, back, a, b);

  @override
  bool shouldRepaint(_PhotoPainter old) =>
      old.pose != pose || old.back != back || old.a != a || old.b != b;
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.draw, this.n, this.key);
  final void Function(Canvas) draw;
  final int n;
  final Object key;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / stripSize(n).width);
    draw(canvas);
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.key != key;
}

enum _Step { choose, shoot, done }

/// The booth: pick a curtain, pay, strike four poses, keep the strip.
class PhotoBooth extends ConsumerStatefulWidget {
  const PhotoBooth({
    super.key,
    required this.a,
    required this.b,
    required this.names,
    required this.coins,
    required this.onPay,
    required this.onSound,
    required this.onClose,
    this.onBusy,
    this.random,
  });

  final AvatarConfig a, b;
  final String names;
  final int coins;

  /// Pays for a strip; false when that did not work.
  final Future<bool> Function() onPay;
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
  late var _poses = fourPoses(_random);
  int _shot = 0, _count = 3;
  bool _flash = false, _busy = false, _saved = false;
  String? _note;
  Timer? _timer;

  String get _day {
    final d = DateTime.now();
    const months = [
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
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    widget.onBusy?.call(true);
    final paid = await widget.onPay();
    if (!mounted) return;
    if (!paid) widget.onBusy?.call(false);
    setState(() {
      _busy = false;
      if (!paid) return;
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

  Future<Uint8List> _png() => stripPng(
    poses: _poses,
    back: _back,
    a: widget.a,
    b: widget.b,
    names: widget.names,
    day: _day,
  );

  String get _file => 'huss_${DateTime.now().millisecondsSinceEpoch}';

  Future<void> _save() async {
    setState(() => _busy = true);
    String note;
    try {
      await ref.read(savePictureProvider)(await _png(), _file);
      note = 'Saved to your photos';
      _saved = true;
    } on GalException catch (e) {
      note = switch (e.type) {
        GalExceptionType.permissionDenied =>
          'HUSS may not save photos. Allow it in your phone settings.',
        GalExceptionType.notEnoughSpace => 'Your phone is out of space.',
        _ => 'Could not save it. Please try again.',
      };
    } catch (_) {
      note = 'Could not save it. Please try again.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _note = note;
      });
    }
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final png = await _png();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(png, mimeType: 'image/png', name: '$_file.png'),
          ],
          fileNameOverrides: ['$_file.png'],
        ),
      );
    } catch (_) {
      _note = 'Could not share it. Please try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  void _again() => setState(() {
    final last = _poses;
    do {
      _poses = fourPoses(_random);
    } while (_poses.first == last.first);
    _step = _Step.choose;
    _note = null;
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
              final picture = _step == _Step.done ? _strip() : _photo();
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
                  widget.a,
                  widget.b,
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

  static final _ready = PhotoPose(
    'Ready',
    () => const (
      Pose(x: -.72, z: 0, facing: .15),
      Pose(x: .72, z: 0, facing: -.15),
    ),
  );

  Widget _strip() => AspectRatio(
    aspectRatio: stripSize(_poses.length).aspectRatio,
    child: Semantics(
      image: true,
      label: 'Your photo strip: ${_poses.map((p) => p.name).join(', ')}',
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _StripPainter(
            (canvas) => paintStrip(
              canvas,
              poses: _poses,
              back: _back,
              a: widget.a,
              b: widget.b,
              names: widget.names,
              day: _day,
            ),
            _poses.length,
            (_poses, _back, widget.a, widget.b),
          ),
        ),
      ),
    ),
  );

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
          const Text('Four poses, one strip to keep.', style: white),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in backdrops)
                Press(
                  label: '${b.name} curtain${b == _back ? ', chosen' : ''}',
                  onTap: () => setState(() => _back = b),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [b.a, b.a, b.b, b.b],
                        stops: const [0, .5, .5, 1],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: b == _back ? Colors.white : Colors.white24,
                        width: b == _back ? 3 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _busy || widget.coins < boothPrice ? null : _start,
            icon: const Icon(Icons.photo_camera_rounded),
            label: const Text('Start, $boothPrice coins'),
          ),
          if (widget.coins < boothPrice)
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
            'Look at you two!',
            style: displayStyle(26, color: Colors.white),
          ),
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
