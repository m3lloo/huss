import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' show Position;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/session.dart';
import '../../core/location/location_service.dart';
import '../../core/location/place_watcher.dart';
import '../../core/location/saved_places.dart';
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

class _MapScreenState extends ConsumerState<MapScreen> {
  final _map = MapController();
  SharedLocation? _me;
  double _meAccuracy = 0;
  StreamSubscription<Position>? _live;
  bool _fitted = false;
  String? _focus;
  int _tileErrors = 0;
  final _watcher = PlaceWatcher();

  @override
  void initState() {
    super.initState();
    unawaited(_findMe());
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  /// Follows the phone's real position (exact, whatever people are shown) once
  /// permission is there. Does nothing, and asks for nothing, until it is.
  Future<void> _findMe() async {
    if (_live != null) return;
    if (await LocationService.check() != LocationAccess.granted) return;
    if (!mounted) return;
    // A first quick spot from the last known fix, then the live, sharper ones.
    _live = LocationService.stream().listen((p) {
      if (!mounted) return;
      setState(() {
        _me = SharedLocation(
          lat: p.latitude,
          lng: p.longitude,
          updatedAt: DateTime.now(),
        );
        _meAccuracy = p.accuracy;
      });
      if (!_fitted) {
        _fitted = true;
        _map.move(LatLng(p.latitude, p.longitude), 16);
      }
    }, onError: (_) {});
    if (await LocationService.approximateOnly() && mounted) {
      showSnack(
        context,
        'Android is only giving HUSS an approximate location. Allow "Precise" in app settings for an accurate dot.',
      );
    }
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
    final me = _me;
    if (me != null) _map.move(LatLng(me.lat, me.lng), 17);
  }

  Future<void> _savePlace(LatLng point) async {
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

  String _distanceLine(
    List<Connection> people,
    Map<String, SharedLocation> spots,
    SharedLocation me,
  ) {
    final parts = <String>[];
    for (final c in people) {
      final l = spots[c.other.uid];
      if (l != null) {
        parts.add(
          '${c.other.displayName} ${distanceText(l.kmTo(me.lat, me.lng))} away',
        );
      }
    }
    return parts.take(2).join(' · ');
  }

  void _fit(List<LatLng> points) {
    if (points.isEmpty) return;
    if (points.length == 1) {
      _map.move(points.first, 13);
    } else {
      _map.fitCamera(
        CameraFit.coordinates(
          coordinates: points,
          padding: const EdgeInsets.fromLTRB(60, 120, 60, 280),
          maxZoom: 15,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final conns = ref.watch(connectionsProvider);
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
            if (l != null) spots[c.other.uid] = l;
          }
          final points = [
            for (final l in spots.values) LatLng(l.lat, l.lng),
            if (_me != null) LatLng(_me!.lat, _me!.lng),
          ];
          if (!_fitted && points.isNotEmpty) {
            _fitted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _fit(points);
            });
          }
          final myProfile = ref.watch(sessionProvider).profile;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    backgroundColor: AppPalette.current.dark
                        ? const Color(0xFF1B1F24)
                        : const Color(0xFFE8EEF2),
                    initialCenter: const LatLng(20, 0),
                    initialZoom: 2,
                    onLongPress: (_, point) => _savePlace(point),
                    minZoom: 2,
                    maxZoom: 19,
                  ),
                  children: [
                    TileLayer(
                      // OpenStreetMap needs no key. On high-density screens
                      // the map loads the next zoom level and shows it at half
                      // size, which keeps roads and text sharp.
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      retinaMode: RetinaMode.isHighDensity(context),
                      maxNativeZoom: 19,
                      tileBuilder: AppPalette.current.dark
                          ? darkModeTileBuilder
                          : null,
                      keepBuffer: 3,
                      userAgentPackageName: 'com.huss.huss',
                      errorTileCallback: (tile, error, stack) {
                        if (_tileErrors++ == 3 && mounted) setState(() {});
                      },
                    ),
                    if (_me != null && _meAccuracy > 0)
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: LatLng(_me!.lat, _me!.lng),
                            radius: _meAccuracy.clamp(8, 500).toDouble(),
                            useRadiusInMeter: true,
                            color: const Color(0xFF4F8CF7)
                                .withValues(alpha: 0.16),
                            borderColor: const Color(0xFF4F8CF7),
                            borderStrokeWidth: 1.5,
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        for (final p in places)
                          Marker(
                            point: LatLng(p.lat, p.lng),
                            width: 72,
                            height: 46,
                            child: _PlaceMark(name: p.name),
                          ),
                        for (final c in people)
                          if (spots[c.other.uid] case final l?)
                            Marker(
                              point: LatLng(l.lat, l.lng),
                              width: 64,
                              height: 72,
                              child: _Pin(
                                config: c.other.avatar,
                                name: c.other.displayName,
                                selected: _focus == c.other.uid,
                                onTap: () => context.push(
                                  '${Routes.person}/${c.other.uid}',
                                ),
                              ),
                            ),
                        if (_me != null && myProfile != null)
                          Marker(
                            point: LatLng(_me!.lat, _me!.lng),
                            width: 64,
                            height: 72,
                            child: _Pin(
                              config: myProfile.avatar,
                              name: 'You',
                              me: true,
                            ),
                          ),
                      ],
                    ),
                    const SimpleAttributionWidget(
                      source: Text('© OpenStreetMap contributors'),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      SoftIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      SoftIconButton(
                        icon: Icons.my_location_rounded,
                        tooltip: 'Where am I',
                        onPressed: _locateMe,
                      ),
                      const SizedBox(width: 8),
                      SoftIconButton(
                        icon: Icons.center_focus_strong_rounded,
                        tooltip: 'Show everyone',
                        onPressed: () => _fit(points),
                      ),
                    ],
                  ),
                ),
              ),
              if (_me != null && spots.isNotEmpty)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 64),
                      child: Center(
                        child: _DistanceChip(
                          text: _distanceLine(people, spots, _me!),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_tileErrors > 3)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(64, 14, 64, 0),
                      child: Material(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(14),
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text(
                            'The map pictures could not load. Check your internet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _Sheet(
                  people: people,
                  spots: spots,
                  me: _me,
                  sharing: settings.shareLocation,
                  places: places,
                  onPlaceFocus: (p) => _map.move(LatLng(p.lat, p.lng), 16),
                  onPlaceAlert: (p, on) =>
                      ref.read(savedPlacesProvider.notifier).setAlert(p.id, on),
                  onPlaceDelete: (p) =>
                      ref.read(savedPlacesProvider.notifier).remove(p.id),
                  onShare: () async {
                    if (await turnOnLocationSharing(context, ref)) {
                      await _findMe();
                      if (mounted) _fit(points);
                    }
                  },
                  onFocus: (c, l) {
                    setState(() => _focus = c.other.uid);
                    _map.move(LatLng(l.lat, l.lng), 15);
                  },
                ),
              ),
            ],
          );
        },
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
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v.clamp(0.0, 1.3), child: child),
            child: AvatarBadge(
              config: config,
              size: selected ? 52 : 44,
              ring: me || selected,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.text,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.people,
    required this.spots,
    required this.me,
    required this.sharing,
    required this.places,
    required this.onPlaceFocus,
    required this.onPlaceAlert,
    required this.onPlaceDelete,
    required this.onShare,
    required this.onFocus,
  });

  final List<Connection> people;
  final Map<String, SharedLocation> spots;
  final SharedLocation? me;
  final bool sharing;
  final List<SavedPlace> places;
  final void Function(SavedPlace) onPlaceFocus;
  final void Function(SavedPlace, bool) onPlaceAlert;
  final void Function(SavedPlace) onPlaceDelete;
  final VoidCallback onShare;
  final void Function(Connection, SharedLocation) onFocus;

  @override
  Widget build(BuildContext context) {
    final sharedCount = spots.length;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18)],
      ),
      child: SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(0, 14, 0, 12),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                sharedCount == 0
                    ? 'Nobody is sharing yet'
                    : '$sharedCount ${sharedCount == 1 ? 'person' : 'people'} on the map',
                style: displayStyle(22),
              ),
            ),
            if (!sharing)
              InfoRow(
                leading: const IconBubble(Icons.location_off_rounded),
                title: 'You are not sharing',
                subtitle: 'Tap to share it. Your phone will ask for permission. People you are connected to also need to turn theirs on for you to see them.',
                trailing: chevron,
                onTap: onShare,
              ),
            for (final c in people)
              Builder(
                builder: (context) {
                  final l = spots[c.other.uid];
                  final far = l != null && me != null
                      ? distanceText(l.kmTo(me!.lat, me!.lng))
                      : null;
                  return InfoRow(
                    leading: AvatarBadge(config: c.other.avatar, size: 44),
                    title: c.other.displayName,
                    subtitle: l == null
                        ? 'Not sharing their location'
                        : '${far == null ? '' : '$far away, '}updated ${timeAgo(l.updatedAt)}',
                    trailing: l == null ? null : chevron,
                    onTap: l == null ? null : () => onFocus(c, l),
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
        ),
      ),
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
      child: Column(
        children: [
          Icon(Icons.place_rounded, color: AppColors.error, size: 26),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistanceChip extends StatelessWidget {
  const _DistanceChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
        ),
        child: Text(
          text,
          style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
