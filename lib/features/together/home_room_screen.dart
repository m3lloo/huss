import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/motion/motion.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/states.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/space.dart';
import '../settings/sub_screen.dart' show showSnack;
import 'room/room3d.dart';
import '../huss/double_huss.dart' show doubleHussMoveOf;
import 'room/room_choreo.dart';
import 'room_catalog.dart';
import 'together_providers.dart';
import 'together_screen.dart';

/// "Our little home" as a full screen, landscape mode: a 3D room you can turn
/// around, decorate with real 3D furniture, and share with your partner. Your
/// characters can hug, kiss, cuddle, dance and more, and your partner sees it
/// happen when they are in the room too.
class HomeRoomScreen extends ConsumerStatefulWidget {
  const HomeRoomScreen({super.key, required this.uid});

  final String uid;

  @override
  ConsumerState<HomeRoomScreen> createState() => _HomeRoomScreenState();
}

class _HomeRoomScreenState extends ConsumerState<HomeRoomScreen>
    with TickerProviderStateMixin {
  final RoomCamera _camera = RoomCamera();
  final ValueNotifier<double> _clock = ValueNotifier(0);
  late final Ticker _ticker;

  bool _decorating = false;
  String? _selected;

  /// The layout while a finger is dragging furniture.
  List<PlacedItem>? _draft;
  String? _dragging;
  bool _moved = false;
  double _zoomBase = 11.5;

  // Where the camera is heading. It glides there instead of jumping, and moves
  // in close by itself while the two of you do something together.
  double _yaw = 0.5;
  double _pitch = 0.42;
  double _dist = 11.5;
  double _yawSpeed = 0;
  Size _size = Size.zero;

  Interaction? _active;
  double _activeStart = 0;

  // Walking. Positions are in room units: x sideways, z toward the front.
  Offset _mePos = const Offset(-1.25, 1.0);
  double _meFace = 0.55;
  double _meStride = 0;
  Offset _velocity = Offset.zero;
  double _meWalked = 0;
  double _partnerWalked = 0;
  Offset? _walkTarget;
  Offset _stick = Offset.zero;
  Offset _partnerPos = const Offset(1.25, 1.0);
  Offset _partnerGoal = const Offset(1.25, 1.0);
  double _partnerFace = -0.55;
  double _partnerStride = 0;
  bool _heardPartner = false;
  double _lastTick = 0;
  double _lastSent = -10;
  bool _wasMoving = false;
  List<SceneItem> _scene = const [];
  Offset _fromMe = const Offset(-1.25, 1.0);
  Offset _fromPartner = const Offset(1.25, 1.0);
  double _fromMeFace = 0.55;
  double _fromPartnerFace = -0.55;
  String? _toast;
  Timer? _toastTimer;
  int? _lastLiveV;

  // Turning the phone: a curtain hides the rotation going in and out.
  bool _curtain = true;
  bool _leaving = false;
  bool _allowPop = false;
  bool _menuOpen = false;
  final _opened = Stopwatch()..start();
  Timer? _curtainTimer;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Never leave the curtain up if the room cannot load.
    _fallbackTimer = Timer(const Duration(milliseconds: 3000), () {
      if (mounted && !_leaving) setState(() => _curtain = false);
    });
    _ticker = createTicker((d) {
      final t = d.inMicroseconds / 1e6;
      final dt = (t - _lastTick).clamp(0.0, 0.1);
      _lastTick = t;
      _walk(dt, t);
      _film(dt);
      _clock.value = t;
      final a = _active;
      if (a != null && t - _activeStart > a.seconds) {
        _finishInteraction(a);
      }
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    _toastTimer?.cancel();
    _curtainTimer?.cancel();
    _fallbackTimer?.cancel();
    // Give the phone back its normal rotation and bars.
    SystemChrome.setPreferredOrientations(const []);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  /// Lifts the curtain once the phone really is sideways, but not so fast that
  /// the turn cannot be seen.
  void _maybeLiftCurtain(bool landscape) {
    if (!_curtain || _leaving || _curtainTimer != null || !landscape) return;
    final wait = 900 - _opened.elapsedMilliseconds;
    _curtainTimer = Timer(Duration(milliseconds: wait.clamp(0, 900)), () {
      if (mounted) setState(() => _curtain = false);
    });
  }

  /// Turns the phone back upright behind the curtain, then leaves.
  Future<void> _exit() async {
    if (_leaving) return;
    setState(() {
      _leaving = true;
      _curtain = true;
      _menuOpen = false;
    });
    _stick = Offset.zero;
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  String get _pair => pairIdFor(ref.read(sessionProvider), widget.uid);
  String get _me => ref.read(sessionProvider).user?.uid ?? '';

  void _fail(Object e) {
    if (!mounted) return;
    showSnack(
      context,
      e is AppFailure ? e.message : 'Something went wrong. Please try again.',
    );
  }

  void _say(String text) {
    _toastTimer?.cancel();
    setState(() => _toast = text);
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  // --- interactions -----------------------------------------------------------

  /// Keeps a spot inside the room and out of the furniture.
  Offset _clamp(Offset p) {
    var x = p.dx.clamp(-3.4, 3.4), z = p.dy.clamp(-3.4, 3.4);
    for (final i in _scene) {
      final m = i.model;
      if (m.wall || m.flat) continue;
      final at = placeOf(i.placed, m).pos;
      final r = m.radius * 0.62 + 0.28;
      final dx = x - at.x, dz = z - at.z;
      final dist = math.sqrt(dx * dx + dz * dz);
      if (dist < r) {
        if (dist < 0.001) {
          x = at.x + r;
        } else {
          x = at.x + dx / dist * r;
          z = at.z + dz / dist * r;
        }
      }
    }
    return Offset(x.clamp(-3.4, 3.4), z.clamp(-3.4, 3.4));
  }

  /// Glides the camera toward where it should be.
  void _film(double dt) {
    if (dt <= 0) return;
    _yaw += _yawSpeed * dt;
    _yawSpeed *= math.exp(-dt * 4);
    var yaw = _yaw, pitch = _pitch, dist = _dist;
    var look = Offset(
      (_mePos.dx * 0.6 + _partnerPos.dx * 0.4) * 0.35,
      (_mePos.dy * 0.6 + _partnerPos.dy * 0.4) * 0.35,
    );
    var height = 1.15;
    var ease = 9.0;
    final k = _active;
    if (_decorating) {
      look = Offset.zero;
    } else if (k != null) {
      final d = _fromPartner - _fromMe;
      final seats = k == Interaction.cuddle ? _seats() : null;
      look = (_fromMe + _fromPartner) / 2;
      // Side on, from whichever side the camera is nearer to already.
      var side = headingOf(Offset.zero, Offset(-d.dy, d.dx));
      if (seats != null) {
        look = Offset(
          (seats.me.x + seats.partner.x) / 2,
          (seats.me.z + seats.partner.z) / 2,
        );
        side = seats.me.facing;
      } else if (math.cos(side - _yaw) < 0) {
        side += math.pi;
      }
      yaw = turnToward(_yaw, side + 0.35, 1);
      pitch = 0.24;
      dist = math.max(6.2, math.min(d.distance * 1.5 + 3.6, 9));
      height = 1.35;
      ease = 2.6;
    }
    final still = reducedMotion(context);
    final f = still ? 1.0 : 1 - math.exp(-dt * ease);
    // Pans are slower than turns, so walking never makes the room lurch.
    final p = still ? 1.0 : 1 - math.exp(-dt * 2.6);
    _camera
      ..yaw += (yaw - _camera.yaw) * f
      ..pitch += (pitch - _camera.pitch) * f
      ..dist += (dist - _camera.dist) * f
      ..target += (V3(look.dx, height, look.dy) - _camera.target) * p;
  }

  /// Moves my character from the stick or a tapped spot, and eases my
  /// partner's to where they last said they were.
  void _walk(double dt, double t) {
    if (dt <= 0) return;
    if (_active == null) {
      var dir = Offset.zero;
      var speed = 2.3;
      if (_stick != Offset.zero) {
        _walkTarget = null;
        final f = Offset(-math.sin(_camera.yaw), -math.cos(_camera.yaw));
        final r = Offset(math.cos(_camera.yaw), -math.sin(_camera.yaw));
        // The stick's up is the way the camera looks.
        final w = r * _stick.dx + f * (-_stick.dy);
        final len = w.distance;
        if (len > 0.05) {
          dir = w / len;
          speed = 2.3 * math.min(1.0, len);
        }
      } else if (_walkTarget != null) {
        final d = _walkTarget! - _mePos;
        if (d.distance < 0.09) {
          _walkTarget = null;
        } else {
          dir = d / d.distance;
        }
      }
      // Speeding up and slowing down takes a moment, as it does for legs.
      _velocity = Offset.lerp(
        _velocity,
        dir * speed,
        1 - math.exp(-dt * (dir == Offset.zero ? 14 : 9)),
      )!;
      var moved = false;
      if (_velocity.distance > 0.08) {
        final next = _clamp(_mePos + _velocity * dt);
        final went = (next - _mePos).distance;
        moved = went > _velocity.distance * dt * 0.25;
        if (moved) {
          _mePos = next;
          _meWalked += went;
          _meFace = turnToward(
            _meFace,
            headingOf(Offset.zero, _velocity),
            dt * 11,
          );
        } else {
          _walkTarget = null;
        }
      }
      _meStride = moved
          ? strideAt(_meWalked) * math.min(1, _velocity.distance / 1.6)
          : _meStride * math.exp(-dt * 16);
      if (moved && t - _lastSent > 0.9) {
        _lastSent = t;
        unawaited(_sendPosition());
      }
      if (_wasMoving && !moved) {
        _lastSent = t;
        unawaited(_sendPosition());
      }
      _wasMoving = moved;

      final pd = _partnerGoal - _partnerPos;
      if (pd.distance > 0.04) {
        final step = math.min(pd.distance, 2.6 * dt);
        _partnerWalked += step;
        _partnerPos += pd / pd.distance * step;
        _partnerFace = turnToward(
          _partnerFace,
          headingOf(Offset.zero, pd),
          dt * 12,
        );
        _partnerStride = strideAt(_partnerWalked);
      } else {
        _partnerStride *= math.exp(-dt * 16);
        if (_partnerStride.abs() < 0.01) _partnerStride = 0;
      }
    }
  }

  Future<void> _sendPosition() async {
    final me = _me;
    if (me.isEmpty) return;
    final mine = {
      'x': double.parse(_mePos.dx.toStringAsFixed(2)),
      'z': double.parse(_mePos.dy.toStringAsFixed(2)),
      'n': DateTime.now().millisecondsSinceEpoch,
    };
    try {
      await ref.read(spaceRepositoryProvider).editLive(_pair, 'pos', (cur) {
        Map<String, dynamic> m = {};
        try {
          if (cur != null && cur.isNotEmpty) {
            m = Map<String, dynamic>.from(jsonDecode(cur) as Map);
          }
        } catch (_) {}
        m[me] = mine;
        return jsonEncode(m);
      });
    } catch (_) {
      // Walking should never show an error.
    }
  }

  /// My partner's latest spot.
  void _onPosition(LiveDoc next) {
    if (next.data.isEmpty) return;
    try {
      final m = jsonDecode(next.data) as Map<String, dynamic>;
      final theirs = m[widget.uid];
      if (theirs is Map) {
        final p = Offset(
          (theirs['x'] as num).toDouble().clamp(-3.4, 3.4),
          (theirs['z'] as num).toDouble().clamp(-3.4, 3.4),
        );
        _partnerGoal = p;
        if (!_heardPartner) {
          _partnerPos = p;
          _heardPartner = true;
        }
      }
      final mine = m[_me];
      if (mine is Map && _mePosFromDoc == false) {
        _mePosFromDoc = true;
        _mePos = Offset(
          (mine['x'] as num).toDouble().clamp(-3.4, 3.4),
          (mine['z'] as num).toDouble().clamp(-3.4, 3.4),
        );
      }
    } catch (_) {}
  }

  bool _mePosFromDoc = false;

  void _finishInteraction(Interaction k) {
    final end = _poses(k, k.seconds - 0.001);
    setState(() {
      _meFace = end.me.facing;
      _partnerFace = end.partner.facing;
      _active = null;
    });
  }

  ({Pose me, Pose partner}) _poses(Interaction k, double local) {
    final l = _camera.project(V3(_fromMe.dx, 0, _fromMe.dy), _size).at;
    final r = _camera
        .project(V3(_fromPartner.dx, 0, _fromPartner.dy), _size)
        .at;
    return posesFor(
      k,
      local,
      meFrom: _fromMe,
      partnerFrom: _fromPartner,
      meLeft: l.dx <= r.dx,
      seats: k == Interaction.cuddle ? _seats() : null,
      meFacing: _fromMeFace,
      partnerFacing: _fromPartnerFace,
    );
  }

  /// A sofa or a bed to cuddle on, if the room has one.
  ({Seat me, Seat partner})? _seats() {
    for (final id in const ['sofa', 'bed']) {
      final item = _scene.where((i) => i.placed.id == id).firstOrNull;
      if (item == null) continue;
      final sofa = id == 'sofa';
      final lz = sofa ? 0.16 : 0.9;
      final lx = sofa ? 0.66 : 0.62;
      final y = sofa ? 0.72 : 0.75;
      final angle = placeOf(item.placed, item.model).angle;
      V3 at(double sx) => pointOn(item.placed, item.model, sx, lz);
      final a = at(-lx), b = at(lx);
      final meFirst =
          (a.x - _fromMe.dx) * (a.x - _fromMe.dx) +
              (a.z - _fromMe.dy) * (a.z - _fromMe.dy) <=
          (b.x - _fromMe.dx) * (b.x - _fromMe.dx) +
              (b.z - _fromMe.dy) * (b.z - _fromMe.dy);
      final first = Seat(a.x, a.z, y, angle);
      final second = Seat(b.x, b.z, y, angle);
      return meFirst
          ? (me: first, partner: second)
          : (me: second, partner: first);
    }
    return null;
  }

  void _play(Interaction k) {
    HapticFeedback.mediumImpact();
    _walkTarget = null;
    _stick = Offset.zero;
    _velocity = Offset.zero;
    _meStride = 0;
    _partnerStride = 0;
    _fromMe = _mePos;
    _fromPartner = _partnerPos;
    _fromMeFace = _meFace;
    _fromPartnerFace = _partnerFace;
    setState(() {
      _active = k;
      _activeStart = _clock.value;
      _decorating = false;
      _selected = null;
    });
  }

  Future<void> _perform(Interaction k) async {
    _play(k);
    try {
      await ref
          .read(spaceRepositoryProvider)
          .editLive(
            _pair,
            'room',
            (_) => jsonEncode({
              'k': k.name,
              'by': _me,
              'n': DateTime.now().millisecondsSinceEpoch,
            }),
          );
    } catch (e) {
      _fail(e);
    }
  }

  /// My partner did something while I am in the room: play it too.
  void _onLive(LiveDoc? prev, LiveDoc next, String partnerName) {
    final first = _lastLiveV == null;
    _lastLiveV = next.v;
    if (first || next.data.isEmpty) return;
    try {
      final m = jsonDecode(next.data) as Map<String, dynamic>;
      if (m['by'] == _me) return;
      final k = Interaction.values.where((i) => i.name == m['k']).firstOrNull;
      final n = (m['n'] as num?)?.toInt() ?? 0;
      // Ignore old news from before I walked in.
      if (k == null || DateTime.now().millisecondsSinceEpoch - n > 15000) {
        return;
      }
      _play(k);
      _say('$partnerName ${k.verb} you');
    } catch (_) {}
  }

  /// Chooses what you two do when a Double HUSS happens.
  Future<void> _pickDoubleHussMove() async {
    final settings = ref.read(appSettingsProvider);
    await showDialog<void>(
      context: context,
      builder: (context) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final current = doubleHussMoveOf(settings.doubleHussMove);
          return AlertDialog(
            title: const Text('Double HUSS move'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What you two do when you HUSS each other at the same time.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in Interaction.values)
                        ChoiceChip(
                          avatar: Icon(k.icon, size: 18),
                          label: Text(k.label),
                          selected: k == current,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            settings.setDoubleHussMove(k.name);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- decorating -------------------------------------------------------------

  Future<void> _save(List<PlacedItem> placed) async {
    try {
      await ref.read(spaceRepositoryProvider).savePlacement(_pair, placed);
    } catch (e) {
      _fail(e);
    } finally {
      if (mounted) setState(() => _draft = null);
    }
  }

  String? _pick(Offset at, List<SceneItem> items) {
    String? best;
    var bestDepth = double.infinity;
    for (final i in items) {
      final place = placeOf(i.placed, i.model);
      final c = _camera.project(
        place.pos + V3(0, i.model.height / 2, 0),
        _size,
      );
      final px = _camera.focal(_size) / math.max(0.2, c.depth);
      final r = (i.model.radius + 0.25) * px;
      if ((c.at - at).distance < r && c.depth < bestDepth) {
        best = i.placed.id;
        bestDepth = c.depth;
      }
    }
    return best;
  }

  /// Whether a finger at [at] is on the person standing at [who].
  bool _touches(Offset who, Offset at) {
    final c = _camera.project(V3(who.dx, 1.35, who.dy), _size);
    final unit = _camera.focal(_size) / math.max(0.2, c.depth);
    final d = at - c.at;
    return d.dx.abs() < unit * 0.8 && d.dy.abs() < unit * 1.4;
  }

  void _scaleStart(ScaleStartDetails d, List<SceneItem> items) {
    _zoomBase = _dist;
    _yawSpeed = 0;
    _moved = false;
    _dragging = null;
    if (_decorating) {
      final hit = _pick(d.localFocalPoint, items);
      if (hit != null) {
        setState(() {
          _selected = hit;
          _dragging = hit;
          _draft = [for (final i in items) i.placed];
        });
      } else {
        setState(() => _selected = null);
      }
    }
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (d.pointerCount >= 2) {
      _dist = (_zoomBase / d.scale).clamp(6.5, 15.0);
      return;
    }
    final dragging = _dragging;
    if (dragging != null && _draft != null) {
      final floor = _camera.floorAt(d.localFocalPoint, _size);
      if (floor == null) return;
      _moved = true;
      setState(() {
        _draft = [
          for (final p in _draft!)
            p.id == dragging
                ? p.moved(worldToFraction(floor.x), worldToFraction(floor.z))
                : p,
        ];
      });
      return;
    }
    _yaw -= d.focalPointDelta.dx * 0.007;
    _pitch = (_pitch + d.focalPointDelta.dy * 0.005).clamp(0.16, 1.05);
  }

  void _scaleEnd(ScaleEndDetails d) {
    if (_dragging != null) {
      final draft = _draft;
      _dragging = null;
      if (_moved && draft != null) {
        _save(draft);
      } else {
        setState(() => _draft = null);
      }
    } else if (d.pointerCount == 0 && !reducedMotion(context)) {
      // A flick keeps the room turning for a moment.
      _yawSpeed = (-d.velocity.pixelsPerSecond.dx * 0.004).clamp(-3.0, 3.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // My partner did something: play it here too.
    ref.listen<AsyncValue<LiveDoc>>(
      liveProvider((otherUid: widget.uid, game: 'room')),
      (prev, next) {
        final v = next.value;
        if (v == null) return;
        final name =
            ref
                .read(connectionsProvider)
                .value
                ?.where((c) => c.other.uid == widget.uid)
                .firstOrNull
                ?.other
                .displayName ??
            'Your partner';
        _onLive(prev?.value, v, name);
      },
    );
    ref.listen<AsyncValue<LiveDoc>>(
      liveProvider((otherUid: widget.uid, game: 'pos')),
      (prev, next) {
        final v = next.value;
        if (v != null) _onPosition(v);
      },
    );
    return PartnerGate(
      uid: widget.uid,
      builder: (context, c) {
        final me = ref.watch(sessionProvider).profile;
        final async = ref.watch(spaceProvider(widget.uid));
        return PopScope(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _exit();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              fit: StackFit.expand,
              children: [
                async.when(
                  loading: () => const LoadingState(),
                  error: (e, _) => Stack(
                    children: [
                      ErrorState(
                        message: e is AppFailure
                            ? e.message
                            : 'Could not load your room.',
                        onRetry: () =>
                            ref.invalidate(spaceProvider(widget.uid)),
                      ),
                      SafeArea(
                        child: IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                    ],
                  ),
                  data: (space) => _room(context, c, me?.avatar, space),
                ),
                _CurtainLayer(visible: _curtain, leaving: _leaving),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _room(
    BuildContext context,
    Connection c,
    AvatarConfig? meConfig,
    Space space,
  ) {
    final placed = _draft ?? space.placed;
    final items = [
      for (final p in placed)
        if (roomItemById(p.id) != null) SceneItem(p, furnitureFor(p.id)),
    ];
    _scene = items;
    final s = watchPresence(ref, widget.uid);
    final partnerOnline = s.presence?.isOnline(s.now) ?? false;
    final reduce = reducedMotion(context);
    _maybeLiftCurtain(
      MediaQuery.orientationOf(context) == Orientation.landscape,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) {
              _size = Size(box.maxWidth, box.maxHeight);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: (d) => _scaleStart(d, items),
                onScaleUpdate: _scaleUpdate,
                onScaleEnd: _scaleEnd,
                onTapUp: (d) {
                  if (_decorating || _active != null) return;
                  if (_touches(_partnerPos, d.localPosition)) {
                    HapticFeedback.selectionClick();
                    setState(() => _menuOpen = true);
                    return;
                  }
                  final f = _camera.floorAt(d.localPosition, _size);
                  if (f != null) {
                    _walkTarget = _clamp(Offset(f.x, f.z));
                    _stick = Offset.zero;
                  }
                },
                child: ListenableBuilder(
                  listenable: _clock,
                  builder: (context, _) {
                    final t = _clock.value;
                    final k = _active;
                    final local = t - _activeStart;
                    final asleep = !partnerOnline && _partnerStride == 0;
                    Pose standing(
                      Offset at,
                      double face,
                      double stride,
                      Offset other,
                      double seed, {
                      bool asleep = false,
                    }) {
                      final near = (other - at).distance < 3.2;
                      final breath = reduce
                          ? 0.0
                          : (math.sin(t * 2.1 + seed) + 1) * 0.02;
                      return Pose(
                        x: at.dx,
                        z: at.dy,
                        facing: face,
                        swing: stride,
                        jump: stride.abs() * 0.07 + breath,
                        lean: stride.abs() * 0.04,
                        turn: near && !asleep && stride.abs() < 0.1
                            ? glanceAt(at, face, other)
                            : 0,
                        nod: asleep ? 0.22 + breath : 0,
                        blink: reduce ? 0 : blinkAt(t, seed),
                      );
                    }

                    final poses = k == null
                        ? (
                            me: standing(
                              _mePos,
                              _meFace,
                              _meStride,
                              _partnerPos,
                              0,
                            ),
                            partner: standing(
                              _partnerPos,
                              _partnerFace,
                              _partnerStride,
                              _mePos,
                              1,
                              asleep: asleep,
                            ),
                          )
                        : _poses(k, local);
                    return CustomPaint(
                      size: Size.infinite,
                      painter: RoomPainter(
                        time: t,
                        camera: _camera,
                        items: items,
                        selectedId: _decorating ? _selected : null,
                        grid: _decorating,
                        goal: _walkTarget == null
                            ? null
                            : V3(_walkTarget!.dx, 0, _walkTarget!.dy),
                        accent: AppColors.accent,
                        dark: AppPalette.current.dark,
                        actors: [
                          actorOf(poses.me, meConfig ?? AvatarConfig.defaults),
                          actorOf(
                            poses.partner,
                            c.other.avatar,
                            asleep: asleep && k == null,
                          ),
                        ],
                        particles: k == null
                            ? const []
                            : particlesFor(
                                k,
                                local,
                                center: Offset(
                                  (poses.me.x + poses.partner.x) / 2,
                                  (poses.me.z + poses.partner.z) / 2,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        _topBar(context, c, space, partnerOnline),
        if (_toast != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 68),
                  child: Material(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Text(
                        _toast!,
                        style: TextStyle(
                          color: AppColors.onAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_decorating)
          _decoratePanel(context, space, placed)
        else ...[
          Positioned.fill(
            child: SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: _Joystick(
                  enabled: _active == null,
                  onChanged: (v) => _stick = v,
                ),
              ),
            ),
          ),
          _interactionMenu(context),
        ],
      ],
    );
  }

  Widget _topBar(
    BuildContext context,
    Connection c,
    Space space,
    bool partnerOnline,
  ) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 10, 12, 0),
        child: Row(
          children: [
            _RoundButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onTap: _exit,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: _Glass(
                  radius: 24,
                  padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 38),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (MediaQuery.sizeOf(context).width >= 340)
                          AvatarBadge(
                            config: c.other.avatar,
                            size: 38,
                            ring: partnerOnline,
                          ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            partnerOnline
                                ? '${c.other.displayName} is here'
                                : '${c.other.displayName} is asleep',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _Glass(
              radius: 24,
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.toll_rounded,
                      size: 20,
                      color: AppColors.warning,
                      semanticLabel: 'Coins',
                    ),
                    const SizedBox(width: 6),
                    CountingText(
                      value: space.coins,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            _ActionChip(
              icon: _decorating ? Icons.check_rounded : Icons.chair_rounded,
              label: _decorating ? 'Done' : 'Decorate',
              filled: _decorating,
              compact: MediaQuery.sizeOf(context).width < 560,
              onTap: () => setState(() {
                _decorating = !_decorating;
                _selected = null;
                _menuOpen = false;
              }),
            ),
          ],
        ),
      ),
    );
  }

  static const _quick = [Interaction.hug, Interaction.kiss, Interaction.cuddle];

  /// The moves you use most sit in a dock; "More" unfolds the rest above it.
  Widget _interactionMenu(BuildContext context) {
    final busy = _active != null;
    final reduce = reducedMotion(context);
    final dur = reduce ? Duration.zero : Motion.base;
    final screen = MediaQuery.sizeOf(context);
    // Leave the walking stick its corner on narrow screens.
    final quick = _quick
        .take(((screen.width - 160) / 72 - 1).floor().clamp(0, _quick.length))
        .toList();
    return Positioned.fill(
      child: Stack(
        children: [
          if (_menuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => setState(() => _menuOpen = false),
              ),
            ),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 66, 12, 12),
            child: Align(
              alignment: Alignment.bottomRight,
              child: AnimatedSlide(
                // Out of the way while the two of you are busy.
                offset: busy ? const Offset(0, 1.4) : Offset.zero,
                duration: dur,
                curve: Motion.curve,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: IgnorePointer(
                        ignoring: !_menuOpen,
                        child: ExcludeSemantics(
                          excluding: !_menuOpen,
                          child: AnimatedScale(
                            scale: _menuOpen ? 1 : 0.9,
                            alignment: Alignment.bottomRight,
                            duration: dur,
                            curve: Motion.curve,
                            child: AnimatedOpacity(
                              opacity: _menuOpen ? 1 : 0,
                              duration: dur,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _Glass(
                                  padding: const EdgeInsets.all(8),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: math.min(
                                        4 * 72.0,
                                        screen.width * 0.6,
                                      ),
                                    ),
                                    child: SingleChildScrollView(
                                      child: Wrap(
                                        children: [
                                          for (final k in Interaction.values)
                                            if (!quick.contains(k))
                                              _ActionTile(
                                                icon: k.icon,
                                                label: k.label,
                                                enabled: !busy,
                                                onTap: () => _choose(k),
                                              ),
                                          _ActionTile(
                                            icon: Icons.bolt_rounded,
                                            label: 'Double',
                                            onTap: () {
                                              setState(() => _menuOpen = false);
                                              _pickDoubleHussMove();
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _Glass(
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final k in quick)
                            _ActionTile(
                              icon: k.icon,
                              label: k.label,
                              enabled: !busy,
                              onTap: () => _choose(k),
                            ),
                          _ActionTile(
                            icon: _menuOpen
                                ? Icons.close_rounded
                                : Icons.more_horiz_rounded,
                            label: _menuOpen ? 'Close' : 'More',
                            filled: true,
                            enabled: !busy,
                            onTap: () => setState(() => _menuOpen = !_menuOpen),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _choose(Interaction k) {
    setState(() => _menuOpen = false);
    _perform(k);
  }

  RoomCategory _category = RoomCategory.values.first;

  Widget _decoratePanel(
    BuildContext context,
    Space space,
    List<PlacedItem> placed,
  ) {
    final w = MediaQuery.sizeOf(context).width;
    final panelW = math.min(312.0, w * 0.42);
    final sel = _selected == null
        ? null
        : placed.where((p) => p.id == _selected).firstOrNull;
    final reduce = reducedMotion(context);
    final shown = [
      for (final i in roomItems)
        if (i.category == _category) i,
    ];
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: panelW,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduce ? 0 : 1, end: 0),
            duration: Motion.page,
            curve: Motion.curve,
            builder: (context, v, child) =>
                FractionalTranslation(translation: Offset(v, 0), child: child),
            child: SafeArea(
              minimum: const EdgeInsets.fromLTRB(0, 68, 12, 12),
              child: _Glass(
                child: Column(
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
                                onSelected: (_) =>
                                    setState(() => _category = cat),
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
                          mainAxisExtent:
                              104 + MediaQuery.textScalerOf(context).scale(38),
                        ),
                        itemCount: shown.length,
                        itemBuilder: (context, i) =>
                            _shopTile(shown[i], space, placed),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: panelW,
          bottom: 0,
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Center(
              heightFactor: 1,
              child: sel == null
                  ? const _Glass(
                      radius: 20,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Text(
                        'Drag a piece to move it. Drag the floor to look around.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _ActionChip(
                          icon: Icons.rotate_90_degrees_cw_rounded,
                          label: 'Rotate',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _save([
                              for (final p in placed)
                                p.id == sel.id ? p.turned() : p,
                            ]);
                          },
                        ),
                        _ActionChip(
                          icon: Icons.inventory_2_rounded,
                          label: 'Put away',
                          onTap: () {
                            setState(() => _selected = null);
                            _save([
                              for (final p in placed)
                                if (p.id != sel.id) p,
                            ]);
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _buy(RoomItem item) async {
    try {
      await ref
          .read(spaceRepositoryProvider)
          .buyItem(_pair, itemId: item.id, price: item.price);
      HapticFeedback.mediumImpact();
      if (mounted) setState(() => _selected = item.id);
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _place(RoomItem item, List<PlacedItem> placed) async {
    final spot = suggestSpot(placed, furnitureFor(item.id));
    HapticFeedback.lightImpact();
    await _save([...placed, PlacedItem(id: item.id, x: spot.x, y: spot.y)]);
    if (mounted) setState(() => _selected = item.id);
  }

  /// A piece as it really looks, with its price or what a tap will do.
  Widget _shopTile(RoomItem item, Space space, List<PlacedItem> placed) {
    final owned = space.owned.contains(item.id);
    final inRoom = placed.any((p) => p.id == item.id);
    final canBuy = space.coins >= item.price;
    final chosen = _selected == item.id && inRoom;
    final (String what, VoidCallback? tap) = owned
        ? inRoom
              ? ('In the room', () => setState(() => _selected = item.id))
              : ('Place', () => _place(item, placed))
        : ('${item.price} coins', canBuy ? () => _buy(item) : null);
    return _Press(
      label: owned ? '${item.name}, $what' : 'Buy ${item.name}, $what',
      onTap: tap,
      child: AnimatedContainer(
        duration: Motion.quick,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 2,
            color: chosen ? AppColors.accent : Colors.transparent,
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
                color: tap == null || inRoom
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

/// A soft panel that floats over the room.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 18,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: AppColors.surfaceHigh.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Shrinks a little while a finger is on it, so a press can be felt.
class _Press extends StatefulWidget {
  const _Press({required this.child, required this.onTap, this.label});

  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null
          ? null
          : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 110),
        child: widget.child,
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Press(
    label: label,
    onTap: onTap,
    child: _Glass(
      radius: 24,
      child: SizedBox.square(
        dimension: 48,
        child: Icon(icon, color: AppColors.text),
      ),
    ),
  );
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  /// Only the icon, where there is little room.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.onAccent : AppColors.text;
    return _Press(
      label: label,
      onTap: onTap,
      child: _Glass(
        radius: 24,
        child: Container(
          height: 48,
          color: filled ? AppColors.accent : null,
          padding: EdgeInsets.symmetric(horizontal: compact ? 13 : 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: filled ? fg : AppColors.accent, size: 22),
              if (!compact) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w800, color: fg),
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

/// One thing to do together: an icon with its name under it.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled, filled;

  @override
  Widget build(BuildContext context) => _Press(
    label: label,
    onTap: enabled ? onTap : null,
    child: AnimatedOpacity(
      opacity: enabled ? 1 : 0.4,
      duration: const Duration(milliseconds: 160),
      child: Container(
        width: 72,
        height: 60,
        decoration: BoxDecoration(
          color: filled ? AppColors.accent : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: filled ? AppColors.onAccent : AppColors.accent,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.2),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
                color: filled ? AppColors.onAccent : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// An on-screen thumb stick for walking. Reports a vector with each axis from
/// -1 to 1 (up is negative y), and zero when let go.
class _Joystick extends StatefulWidget {
  const _Joystick({required this.onChanged, this.enabled = true});

  final ValueChanged<Offset> onChanged;
  final bool enabled;

  @override
  State<_Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<_Joystick> {
  static const _size = 104.0;
  Offset _knob = Offset.zero;

  void _set(Offset local) {
    final v = (local - const Offset(_size / 2, _size / 2)) / (_size / 2 - 14);
    final len = v.distance;
    final c = len > 1 ? v / len : v;
    setState(() => _knob = c);
    widget.onChanged(c);
  }

  void _release() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Walking stick: drag to walk around',
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.4,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: widget.enabled ? (d) => _set(d.localPosition) : null,
          onPanUpdate: widget.enabled ? (d) => _set(d.localPosition) : null,
          onPanEnd: (_) => _release(),
          onPanCancel: _release,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceHigh.withValues(alpha: 0.55),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Align(
              alignment: Alignment(_knob.dx * 0.58, _knob.dy * 0.58),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), blurRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Covers the screen while the phone turns, with a phone icon that turns too.
class _CurtainLayer extends StatelessWidget {
  const _CurtainLayer({required this.visible, required this.leaving});

  final bool visible;
  final bool leaving;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
        child: ColoredBox(
          color: AppColors.background,
          child: Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(leaving),
              tween: Tween(begin: leaving ? 1 : 0, end: leaving ? 0 : 1),
              duration: reduce
                  ? Duration.zero
                  : const Duration(milliseconds: 750),
              curve: Curves.easeInOutCubic,
              builder: (context, v, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: v * math.pi / 2,
                    child: Icon(
                      Icons.smartphone_rounded,
                      size: 64,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    leaving ? 'Heading back...' : 'Walking into your home...',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
