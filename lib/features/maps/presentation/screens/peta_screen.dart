import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' as map;
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart' as domain;
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/services/location_service.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/glass_panel.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/core/widgets/parallax_offset.dart';
import 'package:simeulue_jejak/core/widgets/safe_error_view.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/maps/presentation/map_cache_label.dart';
import 'package:simeulue_jejak/features/maps/presentation/offline_region_bounds.dart';

part 'peta_widgets.dart';

class PetaScreen extends ConsumerStatefulWidget {
  const PetaScreen({super.key});

  @override
  ConsumerState<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends ConsumerState<PetaScreen> {
  final MapController _mapController = MapController();
  final LocationService _locationService = const LocationService();
  bool _cacheReady = false;
  String? _cacheError;
  map.LatLng? _currentPosition;
  String? _selectedDestinationId;
  String? _bearingLabel;
  double? _bearingDegrees;
  double? _downloadProgress;
  bool _downloading = false;
  StreamSubscription<MapEvent>? _mapEvents;
  map.LatLng? _lastCameraCenter;
  double _parallaxOffset = 0;

  @override
  void initState() {
    super.initState();
    _initCache();
    _mapEvents = _mapController.mapEventStream.listen((event) {
      // Parallax dimatikan saat navigasi waypoint aktif.
      if (!mounted || _currentPosition != null) return;
      final center = event.camera.center;
      final previous = _lastCameraCenter ?? center;
      _lastCameraCenter = center;
      final delta = (center.latitude - previous.latitude) * 800;
      setState(() {
        _parallaxOffset = (_parallaxOffset + delta)
            .clamp(-24.0, 24.0)
            .toDouble();
      });
    });
  }

  @override
  void dispose() {
    _mapEvents?.cancel();
    super.dispose();
  }

  Future<void> _initCache() async {
    if (!mounted) return;
    setState(() {
      _cacheReady = false;
      _cacheError = null;
    });
    try {
      await ref.read(mapCacheServiceProvider).ensureStore();
      if (mounted) setState(() => _cacheReady = true);
    } catch (error, stack) {
      AppLogger.error(
        'Cache peta gagal disiapkan',
        error,
        stack,
        source: 'peta',
      );
      if (mounted) {
        setState(
          () => _cacheError =
              'Cache peta belum siap. Peta tetap memakai tile online.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogState = ref.watch(catalogProvider);
    final destinations = catalogState.destinations
        .where((item) => item.location != null)
        .toList();
    _selectedDestinationId ??= destinations.isEmpty
        ? null
        : destinations.first.id;

    final selected = destinations
        .where((item) => item.id == _selectedDestinationId)
        .firstOrNull;
    final center = selected?.location != null
        ? map.LatLng(selected!.location!.latitude, selected.location!.longitude)
        : const map.LatLng(0.01, 0.02);

    return Scaffold(
      appBar: AppBar(title: const Text('Peta')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_cacheError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              child: SafeErrorView(message: _cacheError!, onRetry: _initCache),
            ),
          Expanded(
            child: !_cacheReady && _cacheError == null
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(initialCenter: center, initialZoom: 13),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'id.simeulue.jejak',
                        tileProvider: _cacheReady
                            ? ref.read(mapCacheServiceProvider).tileProvider()
                            : null,
                      ),
                      MarkerLayer(
                        markers: [
                          for (final destination in destinations)
                            Marker(
                              point: map.LatLng(
                                destination.location!.latitude,
                                destination.location!.longitude,
                              ),
                              width: 42,
                              height: 42,
                              child: Semantics(
                                label: destination.name,
                                button: true,
                                child: IconButton(
                                  onPressed: () => setState(() {
                                    _selectedDestinationId = destination.id;
                                    _updateBearing();
                                  }),
                                  icon: Icon(
                                    Icons.place,
                                    color:
                                        destination.id == _selectedDestinationId
                                        ? AppColors.terracottaInk
                                        : AppColors.deepSea,
                                    size: 34,
                                  ),
                                  tooltip: destination.name,
                                ),
                              ),
                            ),
                          if (_currentPosition != null)
                            Marker(
                              point: _currentPosition!,
                              width: 36,
                              height: 36,
                              child: const Icon(
                                Icons.my_location,
                                color: AppColors.coastalGreenInk,
                                size: 30,
                              ),
                            ),
                        ],
                      ),
                      PolylineLayer(
                        polylines: [
                          if (_currentPosition != null &&
                              selected?.location != null)
                            Polyline(
                              points: [
                                _currentPosition!,
                                map.LatLng(
                                  selected!.location!.latitude,
                                  selected.location!.longitude,
                                ),
                              ],
                              color: AppColors.terracottaInk,
                              strokeWidth: 3,
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
          _MapPanel(
            destinations: destinations,
            selectedId: _selectedDestinationId,
            onSelected: (value) => setState(() {
              _selectedDestinationId = value;
              _updateBearing();
            }),
            currentPosition: _currentPosition,
            bearingLabel: _bearingLabel,
            bearingDegrees: _bearingDegrees,
            parallaxOffset: _parallaxOffset,
            parallaxEnabled: _currentPosition == null,
            onLocate: _locate,
            downloading: _downloading,
            downloadProgress: _downloadProgress,
            onDownload: _downloadRegion,
            onClear: _clearCache,
          ),
        ],
      ),
    );
  }

  Future<void> _locate() async {
    final position = await _locationService.currentPosition();
    if (position == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin lokasi atau GPS belum tersedia.')),
      );
      return;
    }
    setState(() {
      _currentPosition = map.LatLng(position.latitude, position.longitude);
    });
    _mapController.move(_currentPosition!, 14);
    _updateBearing();
  }

  void _updateBearing() {
    if (_currentPosition == null) {
      setState(() {
        _bearingDegrees = null;
        _bearingLabel = null;
      });
      return;
    }
    final destinations = ref.read(catalogProvider).destinations;
    final selected = destinations
        .where((item) => item.id == _selectedDestinationId)
        .firstOrNull;
    if (selected?.location == null) return;
    final bearing = domain.bearingDegrees(
      domain.LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      domain.LatLng(selected!.location!.latitude, selected.location!.longitude),
    );
    setState(() {
      _bearingDegrees = bearing;
      _bearingLabel = domain.compassLabel(bearing);
    });
  }

  Future<void> _downloadRegion() async {
    final destinations = ref.read(catalogProvider).destinations;
    final bounds = OfflineRegionBounds.fromDestinations(destinations);
    if (bounds == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada destinasi dengan lokasi valid untuk diunduh.',
          ),
        ),
      );
      return;
    }

    final service = ref.read(mapCacheServiceProvider);
    setState(() {
      _downloading = true;
      _downloadProgress = 0;
    });
    try {
      final progress = await service.downloadRegion(bounds: bounds);
      await for (final event in progress) {
        if (!mounted) return;
        setState(() => _downloadProgress = event.percentageProgress);
      }
    } catch (error, stack) {
      AppLogger.error('Unduhan peta gagal', error, stack, source: 'peta');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Gagal mengunduh peta. Periksa koneksi lalu coba lagi.',
          ),
          action: SnackBarAction(
            label: 'Coba lagi',
            onPressed: _downloadRegion,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _clearCache() async {
    try {
      await ref.read(mapCacheServiceProvider).clearStore();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cache peta direset.')));
    } catch (error, stack) {
      AppLogger.error('Reset cache peta gagal', error, stack, source: 'peta');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache peta gagal direset. Coba lagi.')),
      );
    }
  }
}
