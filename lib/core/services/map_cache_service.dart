import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';

class MapCacheService {
  static const String storeName = 'simeulue';
  static const int maxTiles = 5000;

  static Future<void>? _initialization;
  static Object? _lastError;

  Future<void> ensureInitialized() {
    _initialization ??= _initialize();
    return _initialization!;
  }

  Future<Object?> get lastError async {
    await ensureInitialized();
    return _lastError;
  }

  Future<void> _initialize() async {
    try {
      await FMTCObjectBoxBackend().initialise();
    } catch (error) {
      _lastError = error;
    }
  }

  Future<void> ensureStore() async {
    await ensureInitialized();
    const store = FMTCStore(storeName);
    if (!await store.manage.ready) {
      await store.manage.create(maxLength: maxTiles);
    }
  }

  /// Unduh region dari bounds yang diberikan. Bounds dihitung oleh
  /// `OfflineRegionBounds` dari destinasi yang sedang dimuat.
  Future<Stream<dynamic>> downloadRegion({
    required LatLngBounds bounds,
    int minZoom = 10,
    int maxZoom = 15,
  }) async {
    await ensureStore();
    const store = FMTCStore(storeName);
    final region = RectangleRegion(bounds).toDownloadable(
      minZoom: minZoom,
      maxZoom: maxZoom,
      options: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'id.simeulue.jejak',
      ),
    );
    final streams = store.download.startForeground(
      region: region,
      parallelThreads: 2,
      skipExistingTiles: true,
      skipSeaTiles: true,
    );
    return streams.downloadProgress;
  }

  Future<void> clearStore() async {
    await ensureStore();
    await const FMTCStore(storeName).manage.reset();
  }

  FMTCTileProvider tileProvider() {
    return FMTCTileProvider(
      stores: {storeName: BrowseStoreStrategy.readUpdateCreate},
      otherStoresStrategy: BrowseStoreStrategy.readUpdateCreate,
      loadingStrategy: BrowseLoadingStrategy.cacheFirst,
    );
  }
}
