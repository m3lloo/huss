import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/offline_banner.dart';
import '../../core/utils/shared_clock.dart';
import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/location/location_service.dart';
import '../../core/location/place_watcher.dart';
import '../../core/location/saved_places.dart';
import '../../core/motion/motion.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui.dart';
import '../../domain/models/avatar_config.dart';
import '../../domain/models/connection.dart';
import '../../domain/models/shared_location.dart';
import '../activity/activity_screen.dart' show timeAgo;
import '../settings/sub_screen.dart' show showSnack;
import 'location_sharing.dart';
import 'saved_places_ui.dart';

/// Where the people you are connected to are, if they chose to share it.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {
  final _map = MapController();
  final _sheet = DraggableScrollableController();

  /// My own position. Only the layers that show it listen, so a new fix (one
  /// or more a second while walking) never rebuilds the whole map.
  final _me = ValueNotifier<({SharedLocation at, double accuracy})?>(null);
  final _tilesFailing = ValueNotifier(false);

  /// Android only gives this app a blurred position (off by a kilometre or so).
  final _rough = ValueNotifier(false);
  late final AppLifecycleListener _lifecycle;

  /// How sharp the fix was that the camera last flew to by itself, or null
  /// once the person moved the map.
  double? _aimed;
  late final AnimationController _flight = AnimationController(vsync: this);
  VoidCallback? _flying;
  StreamSubscription<Position>? _live;
  bool _fitted = false;
  bool _ready = false;
  String? _focus;
  int _tileErrors = 0;

  /// Lets a spot that nobody updates any more disappear.
  late final Timer _minute = Timer.periodic(const Duration(minutes: 1), (_) {
    if (mounted) setState(() {});
  });
  final _watcher = PlaceWatcher();

  @override
  void initState() {
    super.initState();
    // Precise location may have been switched on in the phone's settings.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_rough.value) unawaited(_restart());
      },
    );
    unawaited(_findMe());
    _minute;
  }

  @override
  void dispose() {
    _minute.cancel();
    _lifecycle.dispose();
    _live?.cancel();
    _flight.dispose();
    _sheet.dispose();
    _me.dispose();
    _tilesFailing.dispose();
    _rough.dispose();
    super.dispose();
  }

  /// Follows the phone's real position (exact, whatever people are shown) once
  /// permission is there. Does nothing, and asks for nothing, until it is.
  Future<void> _findMe() async {
    if (_live != null) return;
    if (await LocationService.check() != LocationAccess.granted) return;
    // Two of these can be asking at once (coming back from the permission box).
    if (!mounted || _live != null) return;
    // A first quick spot from the last known fix, then the live, sharper ones.
    _live = LocationService.stream().listen((p) {
      if (!mounted) return;
      final at = SharedLocation(
        lat: p.latitude,
        lng: p.longitude,
        updatedAt: DateTime.now(),
      );
      final old = _me.value;
      // Indoors a much rougher fix can slip in between good ones: skip it
      // unless the good one is getting old.
      if (old != null &&
          p.accuracy > old.accuracy * 3 &&
          at.updatedAt.difference(old.at.updatedAt).inSeconds < 20) {
        return;
      }
      // GPS shivers by a metre or two while standing still: ignore that.
      if (old == null ||
          old.at.kmTo(at.lat, at.lng) > 0.002 ||
          (old.accuracy - p.accuracy).abs() > 5) {
        _me.value = (at: at, accuracy: p.accuracy);
      }
      if (!_fitted) {
        _fitted = true;
        _aimAt(p);
      } else if (_aimed != null && p.accuracy < _aimed! / 2) {
        // The first guess is often rough: follow it to the real spot.
        _aimAt(p);
      }
    }, onError: (_) {});
    final rough = await LocationService.approximateOnly();
    if (mounted) _rough.value = rough;
  }

  void _aimAt(Position p) {
    final rough = p.accuracy > 400;
    _flyTo(LatLng(p.latitude, p.longitude), rough ? 13 : 16);
    _aimed = p.accuracy;
  }

  /// Listens again from scratch, after the permission changed.
  Future<void> _restart() async {
    await _live?.cancel();
    _live = null;
    if (!mounted) return;
    _me.value = null;
    _fitted = false;
    await _findMe();
  }

  Future<void> _makePrecise() async {
    if (await LocationService.requestPrecise() && mounted) await _restart();
  }

  Future<void> _locateMe() async {
    if (await LocationService.check() != LocationAccess.granted) {
      if (!mounted) return;
      final access = await LocationService.request();
      if (access != LocationAccess.granted) {
        if (mounted) {
          showSnack(
            context,
            access == LocationAccess.serviceOff
                ? 'Turn on location on your phone first.'
                : 'HUSS needs location permission to show where you are.',
          );
          if (access == LocationAccess.deniedForever) {
            await LocationService.openSettings();
          }
        }
        return;
      }
    }
    await _findMe();
    if (_rough.value) await _makePrecise();
    if (!mounted) return;
    final me = _me.value?.at;
    if (me != null) _flyTo(LatLng(me.lat, me.lng), 17);
  }

  // --- camera -----------------------------------------------------------------

  void _stopFlight() {
    final f = _flying;
    if (f != null) _flight.removeListener(f);
    _flying = null;
    _flight.stop();
  }

  /// Glides to a spot. A long way zooms out first, so it reads as a journey
  /// and few map pictures are loaded on the way.
  void _flyTo(LatLng to, double zoom) {
    if (!_ready || !mounted) return;
    _aimed = null;
    _stopFlight();
    final from = _map.camera.center, z0 = _map.camera.zoom;
    if (reducedMotion(context)) {
      _map.move(to, zoom);
      return;
    }
    final km = const Distance().as(LengthUnit.Meter, from, to) / 1000;
    // The zoom at which both ends would fit on the screen.
    final wide = 13.5 - math.log(math.max(km, 0.05)) / math.ln2;
    final dip = math.max(0.0, math.min(z0, zoom) - wide).clamp(0.0, 9.0);
    var dLng = to.longitude - from.longitude;
    if (dLng > 180) dLng -= 360;
    if (dLng < -180) dLng += 360;
    void step() {
      final t = Curves.easeInOutCubic.transform(_flight.value);
      var lng = from.longitude + dLng * t;
      if (lng > 180) lng -= 360;
      if (lng < -180) lng += 360;
      _map.move(
        LatLng(from.latitude + (to.latitude - from.latitude) * t, lng),
        (z0 + (zoom - z0) * t - dip * math.sin(t * math.pi)).clamp(2.0, 19.0),
      );
    }

    _flying = step;
    _flight
      ..duration = Duration(milliseconds: 550 + (dip * 90).round())
      ..addListener(step)
      ..forward(from: 0);
  }

  void _fit(List<LatLng> points) {
    if (points.isEmpty || !_ready) return;
    if (points.length == 1) {
      _flyTo(points.first, 14);
      return;
    }
    final size = MediaQuery.sizeOf(context);
    final to = CameraFit.coordinates(
      coordinates: points,
      padding: EdgeInsets.fromLTRB(56, 130, 72, size.height * 0.36),
      maxZoom: 15,
    ).fit(_map.camera);
    _flyTo(to.center, to.zoom);
  }

  void _zoom(double by) =>
      _flyTo(_map.camera.center, (_map.camera.zoom + by).clamp(2.0, 19.0));

  /// Sharing is being turned on: another tap must not ask again.
  bool _asking = false;

  Future<void> _savePlace(LatLng point) async {
    HapticFeedback.mediumImpact();
    final answer = await askPlace(context);
    if (answer == null || !mounted) return;
    final ok = await ref
        .read(savedPlacesProvider.notifier)
        .add(answer.name, point.latitude, point.longitude, alert: answer.alert);
    if (!ok && mounted) {
      showSnack(
        context,
        'You can save up to $maxSavedPlaces places. Delete one first.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final conns = ref.watch(connectionsProvider);
    ref.listen(onlineProvider, (_, next) {
      if (next.value != true) return;
      _tileErrors = 0;
      _tilesFailing.value = false;
    });
    return Scaffold(
      backgroundColor: AppColors.background,
      body: conns.when(
        loading: () => const LoadingState(),
        error: (_, _) => ErrorState(
          message: 'Could not load your connections.',
          onRetry: () => ref.invalidate(connectionsProvider),
        ),
        data: (all) {
          final people = all.where((c) => c.isConnected).toList();
          final spots = <String, SharedLocation>{};
          final places = ref.watch(savedPlacesProvider);
          for (final c in people) {
            ref.listen(locationProvider(c.other.uid), (_, next) {
              final events = _watcher.update(
                c.other.uid,
                next.value,
                ref.read(savedPlacesProvider),
              );
              for (final e in events) {
                showSnack(
                  context,
                  '${c.other.displayName} ${e.kind == PlaceEventKind.arrived ? 'arrived at' : 'left'} ${e.place.name}',
                );
              }
            });
            final l = ref.watch(locationProvider(c.other.uid)).value;
            if (l != null && l.isFresh(SharedClock.now())) {
              spots[c.other.uid] = l;
            }
          }
          List<LatLng> points() => [
            for (final l in spots.values) LatLng(l.lat, l.lng),
            if (_me.value?.at case final me?) LatLng(me.lat, me.lng),
          ];
          if (!_fitted && spots.isNotEmpty) {
            _fitted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _fit(points());
            });
          }
          void focus(Connection c) {
            final l = spots[c.other.uid];
            if (l == null) return;
            HapticFeedback.selectionClick();
            setState(() => _focus = c.other.uid);
            _flyTo(LatLng(l.lat, l.lng), 16);
          }

          final avatar = ref.watch(sessionProvider).profile?.avatar;
          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: _buildMap(people, spots, places, avatar)),
              const _Credit(),
              _Controls(
                onZoomIn: () => _zoom(1),
                onZoomOut: () => _zoom(-1),
                onMe: _locateMe,
                onEveryone: () => _fit(points()),
              ),
              _SheetFrame(
                controller: _sheet,
                builder: (context, scroll) => ListenableBuilder(
                  listenable: Listenable.merge([_me, settings]),
                  builder: (context, _) => _SheetList(
                    scroll: scroll,
                    people: people,
                    spots: spots,
                    me: _me.value?.at,
                    focus: _focus,
                    sharing: settings.shareLocation,
                    places: places,
                    onPlaceFocus: (p) => _flyTo(LatLng(p.lat, p.lng), 16),
                    onPlaceAlert: (p, on) => ref
                        .read(savedPlacesProvider.notifier)
                        .setAlert(p.id, on),
                    onPlaceDelete: (p) =>
                        ref.read(savedPlacesProvider.notifier).remove(p.id),
                    onShare: () async {
                      if (_asking) return;
                      _asking = true;
                      try {
                        if (await turnOnLocationSharing(context, ref)) {
                          await _findMe();
                          if (mounted) _fit(points());
                        }
                      } finally {
                        _asking = false;
                      }
                    },
                    onFocus: focus,
                  ),
                ),
              ),
              _TopStrip(
                people: [
                  for (final c in people)
                    if (spots.containsKey(c.other.uid)) c,
                ],
                spots: spots,
                me: _me,
                focus: _focus,
                failing: _tilesFailing,
                rough: _rough,
                onPrecise: _makePrecise,
                onPerson: focus,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(
    List<Connection> people,
    Map<String, SharedLocation> spots,
    List<SavedPlace> places,
    AvatarConfig? avatar,
  ) {
    const blue = Color(0xFF4F8CF7);
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        backgroundColor: AppPalette.current.dark
            ? const Color(0xFF1B1F24)
            : const Color(0xFFE8EEF2),
        initialCenter: const LatLng(20, 0),
        initialZoom: 2,
        onMapReady: () => _ready = true,
        // A finger on the map always wins over a flight in progress.
        onPointerDown: (_, _) {
          _aimed = null;
          _stopFlight();
        },
        onLongPress: (_, point) => _savePlace(point),
        minZoom: 2,
        maxZoom: 19,
      ),
      children: [
        _Tiles(
          dark: AppPalette.current.dark,
          sharp: RetinaMode.isHighDensity(context),
          onError: () {
            if (++_tileErrors > 3) _tilesFailing.value = true;
          },
        ),
        ValueListenableBuilder(
          valueListenable: _me,
          builder: (context, me, _) => CircleLayer(
            circles: [
              if (me != null && me.accuracy > 0)
                CircleMarker(
                  point: LatLng(me.at.lat, me.at.lng),
                  radius: me.accuracy.clamp(8, 500).toDouble(),
                  useRadiusInMeter: true,
                  color: blue.withValues(alpha: 0.16),
                  borderColor: blue,
                  borderStrokeWidth: 1.5,
                ),
            ],
          ),
        ),
        MarkerLayer(
          markers: [
            for (final p in places)
              Marker(
                key: ValueKey('place-${p.id}'),
                point: LatLng(p.lat, p.lng),
                width: 96,
                height: 56,
                child: _PlaceMark(name: p.name),
              ),
            for (final c in people)
              if (spots[c.other.uid] case final l?)
                Marker(
                  key: ValueKey(c.other.uid),
                  point: LatLng(l.lat, l.lng),
                  width: 96,
                  height: 92,
                  alignment: Alignment.topCenter,
                  child: _Pin(
                    config: c.other.avatar,
                    name: c.other.displayName,
                    selected: _focus == c.other.uid,
                    onTap: () =>
                        context.push('${Routes.person}/${c.other.uid}'),
                  ),
                ),
          ],
        ),
        if (avatar != null)
          ValueListenableBuilder(
            valueListenable: _me,
            builder: (context, me, _) => MarkerLayer(
              markers: [
                if (me != null)
                  Marker(
                    key: const ValueKey('me'),
                    point: LatLng(me.at.lat, me.at.lng),
                    width: 96,
                    height: 92,
                    alignment: Alignment.topCenter,
                    child: _Pin(config: avatar, name: 'You', me: true),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The map pictures. A widget of its own, so nothing above it can make the
/// tiles build again.
class _Tiles extends StatelessWidget {
  const _Tiles({
    required this.dark,
    required this.sharp,
    required this.onError,
  });

  final bool dark, sharp;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    final tiles = TileLayer(
      // OpenStreetMap needs no key. On high-density screens the map loads the
      // next zoom level and shows it at half size, which keeps roads and text
      // sharp. That means many small pictures, so as few as possible are kept
      // and asked for outside the screen.
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      retinaMode: sharp,
      maxNativeZoom: 19,
      keepBuffer: 1,
      panBuffer: 0,
      tileDisplay: const TileDisplay.instantaneous(),
      tileUpdateTransformer: _calm,
      userAgentPackageName: 'com.huss.huss',
      errorTileCallback: (_, _, _) => onError(),
    );
    // One colour filter over all tiles together, not one for each tile.
    return RepaintBoundary(
      child: dark ? ColorFiltered(colorFilter: _night, child: tiles) : tiles,
    );
  }

  static final _calm = TileUpdateTransformers.throttle(
    const Duration(milliseconds: 90),
  );

  static const _night = ColorFilter.matrix(<double>[
    -0.2126, -0.7152, -0.0722, 0, 255, //
    -0.2126, -0.7152, -0.0722, 0, 255, //
    -0.2126, -0.7152, -0.0722, 0, 262, //
    0, 0, 0, 1, 0, //
  ]);
}

/// A panel floating over the map.
class _Float extends StatelessWidget {
  const _Float({required this.child, this.radius = 26});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2E000000),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Material(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

/// Back, then everyone who is on the map: tap a face to fly to them.
class _TopStrip extends StatelessWidget {
  const _TopStrip({
    required this.people,
    required this.spots,
    required this.me,
    required this.focus,
    required this.failing,
    required this.rough,
    required this.onPrecise,
    required this.onPerson,
  });

  final List<Connection> people;
  final Map<String, SharedLocation> spots;
  final ValueNotifier<({SharedLocation at, double accuracy})?> me;
  final String? focus;
  final ValueNotifier<bool> failing;
  final ValueNotifier<bool> rough;
  final VoidCallback onPrecise;
  final void Function(Connection) onPerson;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _Float(
                  child: IconButton(
                    tooltip: 'Back',
                    constraints: const BoxConstraints.tightFor(
                      width: 52,
                      height: 52,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _Float(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: people.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                child: Align(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: Text(
                                    'Your map',
                                    style: displayStyle(19),
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.all(4),
                                child: ValueListenableBuilder(
                                  valueListenable: me,
                                  builder: (context, mine, _) => Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (final c in people)
                                        _Face(
                                          person: c,
                                          spot: spots[c.other.uid]!,
                                          me: mine?.at,
                                          selected: focus == c.other.uid,
                                          onTap: () => onPerson(c),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            ValueListenableBuilder(
              valueListenable: rough,
              builder: (context, on, _) => !on
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _Float(
                        radius: 18,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_searching_rounded,
                                size: 20,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Your spot can be off by a kilometre or more. Precise location is off for HUSS.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: onPrecise,
                                child: const Text('Turn on'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
            ValueListenableBuilder(
              valueListenable: failing,
              builder: (context, bad, _) => AnimatedSwitcher(
                transitionBuilder: fadeSwitch,
                duration: reducedMotion(context) ? Duration.zero : Motion.base,
                child: !bad
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _Float(
                          radius: 18,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wifi_off_rounded,
                                  size: 20,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 10),
                                const Flexible(
                                  child: Text(
                                    'The map pictures could not load. Check your internet.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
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

class _Face extends StatelessWidget {
  const _Face({
    required this.person,
    required this.spot,
    required this.me,
    required this.selected,
    required this.onTap,
  });

  final Connection person;
  final SharedLocation spot;
  final SharedLocation? me;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mine = me;
    final far = mine == null
        ? timeAgo(spot.updatedAt)
        : distanceText(spot.kmTo(mine.lat, mine.lng));
    final name = person.other.displayName;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Go to $name, $far${mine == null ? '' : ' away'}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: AnimatedContainer(
          duration: reducedMotion(context) ? Duration.zero : Motion.base,
          curve: Motion.curve,
          padding: const EdgeInsets.fromLTRB(4, 3, 14, 3),
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.accentSoft
                : AppColors.accentSoft.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarBadge(config: person.other.avatar, size: 38),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        height: 1.2,
                      ),
                    ),
                  ),
                  Text(
                    far,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The credit OpenStreetMap asks for, just above the sheet.
class _Credit extends StatelessWidget {
  const _Credit();

  @override
  Widget build(BuildContext context) => Positioned(
    left: 12,
    bottom: MediaQuery.sizeOf(context).height * _SheetFrame.restOf(context) + 8,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 11, color: AppColors.text),
        ),
      ),
    ),
  );
}

/// Zoom and finding people, in one column by the thumb.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onMe,
    required this.onEveryone,
  });

  final VoidCallback onZoomIn, onZoomOut, onMe, onEveryone;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String tip, VoidCallback onTap) => IconButton(
      tooltip: tip,
      constraints: const BoxConstraints.tightFor(width: 50, height: 48),
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      icon: Icon(icon, size: 23),
    );
    // On a short, sideways screen there is no room for the zoom buttons above
    // the sheet; pinching does the same.
    final tall = MediaQuery.sizeOf(context).height > 520;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(12, 76, 12, 0),
      child: Align(
        alignment: tall ? const Alignment(1, -0.45) : Alignment.topRight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Float(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  button(Icons.my_location_rounded, 'Where am I', onMe),
                  button(Icons.groups_rounded, 'Show everyone', onEveryone),
                ],
              ),
            ),
            if (tall) ...[
              const SizedBox(height: 10),
              _Float(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    button(Icons.add_rounded, 'Zoom in', onZoomIn),
                    button(Icons.remove_rounded, 'Zoom out', onZoomOut),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.config,
    required this.name,
    this.me = false,
    this.selected = false,
    this.onTap,
  });

  final AvatarConfig config;
  final String name;
  final bool me;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    final edge = me
        ? const Color(0xFF4F8CF7)
        : (selected ? AppColors.accent : AppColors.surfaceHigh);
    return Semantics(
      button: onTap != null,
      label: me ? 'You are here' : '$name, open their page',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        // Pins drop in once. The picture inside is drawn once and then only
        // moved, so panning the map does not draw anybody again.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduce ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Transform.scale(
            scale: v,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
          child: RepaintBoundary(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedScale(
                  scale: selected ? 1.12 : 1,
                  duration: reduce ? Duration.zero : Motion.base,
                  curve: Motion.curve,
                  alignment: Alignment.bottomCenter,
                  child: CustomPaint(
                    painter: _PinShape(edge),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 13),
                      child: AvatarBadge(config: config, size: 42),
                    ),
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

/// A round frame with a point underneath that touches the exact spot.
class _PinShape extends CustomPainter {
  const _PinShape(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final shape = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r))
      ..addPolygon([
        Offset(r - 9, r * 1.82),
        Offset(r + 9, r * 1.82),
        Offset(r, size.height),
      ], true);
    canvas.drawPath(
      shape.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0x44000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(shape, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinShape old) => old.color != color;
}

/// The sheet at the bottom: pull it up for everyone and your saved places, or
/// down to see more of the map.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.controller, required this.builder});

  final DraggableScrollableController controller;
  final Widget Function(BuildContext, ScrollController) builder;

  static double _peekOf(BuildContext context) =>
      (112 / MediaQuery.sizeOf(context).height).clamp(0.12, 0.34);

  /// How much of the screen the sheet covers when it is left alone.
  static double restOf(BuildContext context) => math.max(
    _peekOf(context) + 0.02,
    MediaQuery.sizeOf(context).height > 520 ? 0.32 : 0.42,
  );

  @override
  Widget build(BuildContext context) {
    final peek = _peekOf(context), rest = restOf(context);
    return DraggableScrollableSheet(
      controller: controller,
      initialChildSize: rest,
      minChildSize: peek,
      maxChildSize: 0.82,
      snap: true,
      snapSizes: [rest],
      builder: (context, scroll) => Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 20)],
            ),
            child: Material(
              color: AppColors.background,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              clipBehavior: Clip.antiAlias,
              child: builder(context, scroll),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetList extends StatelessWidget {
  const _SheetList({
    required this.scroll,
    required this.people,
    required this.spots,
    required this.me,
    required this.focus,
    required this.sharing,
    required this.places,
    required this.onPlaceFocus,
    required this.onPlaceAlert,
    required this.onPlaceDelete,
    required this.onShare,
    required this.onFocus,
  });

  final ScrollController scroll;
  final List<Connection> people;
  final Map<String, SharedLocation> spots;
  final SharedLocation? me;
  final String? focus;
  final bool sharing;
  final List<SavedPlace> places;
  final void Function(SavedPlace) onPlaceFocus;
  final void Function(SavedPlace, bool) onPlaceAlert;
  final void Function(SavedPlace) onPlaceDelete;
  final VoidCallback onShare;
  final void Function(Connection) onFocus;

  @override
  Widget build(BuildContext context) {
    final count = spots.length;
    return ListView(
      controller: scroll,
      padding: EdgeInsets.only(
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 2, 24, 8),
          child: Text(
            count == 0
                ? 'Nobody is sharing yet'
                : '$count ${count == 1 ? 'person' : 'people'} on the map',
            style: displayStyle(22),
          ),
        ),
        if (!sharing)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Material(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onShare,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.location_off_rounded, color: AppColors.accent),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You are not sharing',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Tap to turn it on. You only see people who share theirs too.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        for (final c in people)
          Builder(
            builder: (context) {
              final l = spots[c.other.uid];
              final far = l != null && me != null
                  ? distanceText(l.kmTo(me!.lat, me!.lng))
                  : null;
              return InfoRow(
                leading: AvatarBadge(
                  config: c.other.avatar,
                  size: 44,
                  ring: focus == c.other.uid,
                ),
                title: c.other.displayName,
                subtitle: l == null
                    ? 'Not sharing their location'
                    : '${far == null ? '' : '$far away, '}updated ${timeAgo(l.updatedAt)}',
                trailing: l == null ? null : chevron,
                onTap: l == null ? null : () => onFocus(c),
              );
            },
          ),
        if (people.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: Text('Connect with someone to see them here.'),
          ),
        const SectionLabel('Saved places'),
        SavedPlaceRows(
          places: places,
          onFocus: onPlaceFocus,
          onAlert: onPlaceAlert,
          onDelete: onPlaceDelete,
        ),
      ],
    );
  }
}

class _PlaceMark extends StatelessWidget {
  const _PlaceMark({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Saved place $name',
      excludeSemantics: true,
      child: RepaintBoundary(
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceHigh, width: 2.5),
              ),
              child: const Icon(
                Icons.bookmark_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
