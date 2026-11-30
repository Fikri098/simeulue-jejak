import 'package:intl/intl.dart';

import 'package:simeulue_jejak/core/services/map_cache_service.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';

/// Kosakata unduhan peta mengikuti destinasi aktif yang dipakai sebagai bounds,
/// bukan menyebut "demo" secara tetap.
class MapCacheLabel {
  const MapCacheLabel._();

  static String download(Iterable<Destination> destinations) {
    final count = destinations.where((item) => item.hasVerifiedLocation).length;
    if (count == 0) {
      return 'Cache peta: tidak ada destinasi dengan lokasi valid';
    }
    final limit = NumberFormat.decimalPattern('id')
        .format(MapCacheService.maxTiles);
    return 'Cache peta: unduh region $count destinasi aktif (maks. $limit tile)';
  }
}
