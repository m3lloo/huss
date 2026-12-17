import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/presence.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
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
  double _zoomBase = 14;
  Size _size = Size.zero;

  Interaction? _active;
  double _activeStart = 0;

  // Walking. Positions are in room units: x sideways, z toward the front.
  Offset _mePos = const Offset(-1.25, 1.0);
  double _meFace = 0.55;
  double _meStride = 0;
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
      var moved = false;
      if (dir != Offset.zero) {
        final next = _clamp(_mePos + dir * (speed * dt));
        moved = (next - _mePos).distance > speed * dt * 0.25;
        if (moved) {
          _mePos = next;
          _meFace = turnToward(_meFace, headingOf(Offset.zero, dir), dt * 12);
        } else {
          _walkTarget = null;
        }
      }
      _meStride = moved ? math.sin(t * 11) * 0.9 : 0;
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
        _partnerPos += pd / pd.distance * step;
        _partnerFace = turnToward(
          _partnerFace,
          headingOf(Offset.zero, pd),
          dt * 12,
        );
        _partnerStride = math.sin(t * 11 + 1) * 0.9;
      } else {
        _partnerStride = 0;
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
      final lz = sofa ? 0.12 : 0.5;
      final lx = sofa ? 0.5 : 0.42;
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

  void _scaleStart(ScaleStartDetails d, List<SceneItem> items) {
    _zoomBase = _camera.dist;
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
      _camera.dist = (_zoomBase / d.scale).clamp(8.0, 22.0);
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
    _camera.yaw -= d.focalPointDelta.dx * 0.008;
    _camera.pitch = (_camera.pitch + d.focalPointDelta.dy * 0.006).clamp(
      0.25,
      1.25,
    );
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
    final reduce = reducedMotionOf(context);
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
                    final bob = reduce ? 0.0 : math.sin(t * 2.2) * 0.02 + 0.02;
                    final poses = k == null
                        ? (
                            me: Pose(
                              x: _mePos.dx,
                              z: _mePos.dy,
                              facing: _meFace,
                              swing: _meStride,
                              jump: _meStride != 0 ? 0.03 : bob,
                              arms: 0.0,
                            ),
                            partner: Pose(
                              x: _partnerPos.dx,
                              z: _partnerPos.dy,
                              facing: _partnerFace,
                              swing: _partnerStride,
                              jump: _partnerStride != 0 ? 0.03 : bob,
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
                        accent: AppColors.accent,
                        dark: AppPalette.current.dark,
                        actors: [
                          actorOf(poses.me, meConfig ?? AvatarConfig.defaults),
                          actorOf(
                            poses.partner,
                            c.other.avatar,
                            asleep:
                                !partnerOnline &&
                                k == null &&
                                _partnerStride == 0,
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
                  padding: const EdgeInsets.only(top: 56),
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
              minimum: const EdgeInsets.all(10),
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

  bool reducedMotionOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Row(
            children: [
              _RoundButton(
                icon: Icons.arrow_back_rounded,
                label: 'Back',
                onTap: _exit,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    partnerOnline
                        ? 'Home with ${c.other.displayName}'
                        : 'Home (${c.other.displayName} is away)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const Spacer(),
              Tag('${space.coins}', icon: Icons.toll_rounded),
              const SizedBox(width: 8),
              _RoundButton(
                icon: _decorating ? Icons.check_rounded : Icons.chair_rounded,
                label: _decorating ? 'Done decorating' : 'Decorate',
                filled: _decorating,
                onTap: () => setState(() {
                  _decorating = !_decorating;
                  _selected = null;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One round button in the corner. It opens a small grid of things to do
  /// together and closes again after a pick, so the room stays in view.
  Widget _interactionMenu(BuildContext context) {
    final busy = _active != null;
    final reduce = reducedMotionOf(context);
    final dur = reduce ? Duration.zero : const Duration(milliseconds: 260);
    return Positioned.fill(
      child: Stack(
        children: [
          if (_menuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _menuOpen = false),
              ),
            ),
          SafeArea(
            minimum: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IgnorePointer(
                    ignoring: !_menuOpen,
                    child: AnimatedSlide(
                      offset: _menuOpen ? Offset.zero : const Offset(0, 0.15),
                      duration: dur,
                      curve: Curves.easeOutBack,
                      child: AnimatedScale(
                        scale: _menuOpen ? 1 : 0.85,
                        alignment: Alignment.bottomRight,
                        duration: dur,
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: _menuOpen ? 1 : 0,
                          duration: dur,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceHigh.withValues(
                                alpha: 0.94,
                              ),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: math.min(
                                  5 * 76.0,
                                  MediaQuery.sizeOf(context).width * 0.6,
                                ),
                                maxHeight: math.max(
                                  120,
                                  MediaQuery.sizeOf(context).height - 150,
                                ),
                              ),
                              child: SingleChildScrollView(
                                reverse: true,
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.end,
                                  children: [
                                    for (final k in Interaction.values)
                                      _ActionTile(
                                        icon: k.icon,
                                        label: k.label,
                                        enabled: !busy,
                                        onTap: () {
                                          setState(() => _menuOpen = false);
                                          _perform(k);
                                        },
                                      ),
                                    _ActionTile(
                                      icon: Icons.bolt_rounded,
                                      label: 'Double HUSS',
                                      enabled: true,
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
                  Opacity(
                    opacity: busy ? 0.5 : 1,
                    child: Semantics(
                      button: true,
                      label: _menuOpen
                          ? 'Close actions'
                          : 'Do something together',
                      child: Material(
                        color: AppColors.accent,
                        shape: const CircleBorder(),
                        elevation: 4,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: busy
                              ? null
                              : () => setState(() => _menuOpen = !_menuOpen),
                          child: SizedBox(
                            width: 56,
                            height: 56,
                            child: AnimatedRotation(
                              turns: _menuOpen ? 0.125 : 0,
                              duration: dur,
                              curve: Curves.easeOutBack,
                              child: Icon(
                                _menuOpen
                                    ? Icons.add_rounded
                                    : Icons.favorite_rounded,
                                color: AppColors.onAccent,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _decoratePanel(
    BuildContext context,
    Space space,
    List<PlacedItem> placed,
  ) {
    final w = MediaQuery.sizeOf(context).width;
    final panelW = math.min(250.0, w * 0.36);
    final sel = _selected == null
        ? null
        : placed.where((p) => p.id == _selected).firstOrNull;
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: panelW,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) =>
                FractionalTranslation(translation: Offset(v, 0), child: child),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 52, 8, 8),
                child: Material(
                  color: AppColors.surfaceHigh.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                        child: Text('Furniture', style: displayStyle(20)),
                      ),
                      for (final cat in RoomCategory.values) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                          child: Text(
                            cat.label.toUpperCase(),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        for (final item in roomItems)
                          if (item.category == cat)
                            _shopRow(item, space, placed),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (sel != null)
          Positioned(
            left: 0,
            right: panelW,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionChip(
                      icon: Icons.rotate_90_degrees_cw_rounded,
                      label: 'Rotate',
                      onTap: () => _save([
                        for (final p in placed) p.id == sel.id ? p.turned() : p,
                      ]),
                    ),
                    const SizedBox(width: 8),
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
          )
        else
          Positioned(
            left: 0,
            right: panelW,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceHigh.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Tap a piece to move it. Drag empty space to turn the room.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _shopRow(RoomItem item, Space space, List<PlacedItem> placed) {
    final owned = space.owned.contains(item.id);
    final inRoom = placed.any((p) => p.id == item.id);
    final canBuy = space.coins >= item.price;
    Widget? trailing;
    if (!owned) {
      trailing = FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: canBuy
            ? () async {
                try {
                  await ref
                      .read(spaceRepositoryProvider)
                      .buyItem(_pair, itemId: item.id, price: item.price);
                  if (mounted) setState(() => _selected = item.id);
                } catch (e) {
                  _fail(e);
                }
              }
            : null,
        child: Text('${item.price}'),
      );
    } else if (!inRoom) {
      trailing = OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: () async {
          final spot = suggestSpot(placed, furnitureFor(item.id));
          await _save([
            ...placed,
            PlacedItem(id: item.id, x: spot.x, y: spot.y),
          ]);
          if (mounted) setState(() => _selected = item.id);
        },
        child: const Text('Place'),
      );
    }
    return InkWell(
      onTap: inRoom ? () => setState(() => _selected = item.id) : null,
      child: Container(
        color: _selected == item.id ? AppColors.accentSoft : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            IconBubble(item.icon, color: item.color, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            ?trailing,
            if (trailing == null)
              Icon(Icons.check_rounded, color: AppColors.success),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled
            ? AppColors.accent
            : AppColors.surfaceHigh.withValues(alpha: 0.88),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              icon,
              color: filled ? AppColors.onAccent : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 1,
      child: Material(
        color: AppColors.surfaceHigh.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(32),
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.accent, size: 22),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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

/// A compact icon with a small label, for the actions grid.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 70,
            height: 62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.accent, size: 24),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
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
