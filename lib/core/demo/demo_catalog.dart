import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/data/mappers/catalog_mappers.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';

abstract final class DemoCatalog {
  static const String banner =
      'MODE DEMO — bukan data nyata. Nama, koordinat, dan jam buka hanya untuk pengujian.';
  static const String sourceNote =
      'MODE DEMO — bukan data nyata; data sintetis untuk pengujian UI, bukan destinasi nyata di Simeulue.';
  static final DateTime updatedAt = DateTime.utc(2026, 1, 1);

  static List<CatalogEntry> entries() {
    final ids = List<String>.generate(
      10,
      (i) => 'demo-${(i + 1).toString().padLeft(2, '0')}',
    );
    final names = <String>[
      'Titik Demo 01 - Pantai Sintetis',
      'Titik Demo 02 - Hutan Sintetis',
      'Titik Demo 03 - Budaya Sintetis',
      'Titik Demo 04 - Pantai Sintetis Dua',
      'Titik Demo 05 - Air Terjun Sintetis',
      'Titik Demo 06 - Sejarah Sintetis',
      'Titik Demo 07 - Kuliner Sintetis',
      'Titik Demo 08 - Pulau Sintetis',
      'Titik Demo 09 - Pantai Sintetis Tiga',
      'Titik Demo 10 - Destinasi Sintetis Ditutup',
    ];
    final categories = <String>[
      'pantai',
      'alam',
      'budaya',
      'pantai',
      'alam',
      'sejarah',
      'kuliner',
      'pantai',
      'pantai',
      'lainnya',
    ];
    final tags = <Set<String>>[
      {'pantai', 'snorkeling', 'murah'},
      {'alam', 'hiking', 'aksesibel'},
      {'budaya', 'festival', 'murah'},
      {'pantai', 'sunset', 'sedang'},
      {'alam', 'air terjun', 'sedang'},
      {'sejarah', 'monumen', 'murah'},
      {'kuliner', 'pasar', 'murah'},
      {'pantai', 'kapal', 'mahal'},
      {'pantai', 'surfing', 'sedang'},
      {'ditutup', 'uji coba'},
    ];
    final hours = <OpeningHours>[
      OpeningHours.daily(7 * 60, 18 * 60),
      OpeningHours.daily(8 * 60, 17 * 60),
      OpeningHours.daily(9 * 60, 16 * 60),
      OpeningHours.daily(7 * 60, 18 * 60),
      OpeningHours.daily(8 * 60, 15 * 60),
      OpeningHours.daily(9 * 60, 17 * 60),
      OpeningHours.daily(10 * 60, 20 * 60),
      OpeningHours.empty(),
      OpeningHours.daily(7 * 60, 18 * 60),
      OpeningHours.daily(8 * 60, 17 * 60),
    ];
    final access = <AccessStatus>[
      AccessStatus.terbuka,
      AccessStatus.terbuka,
      AccessStatus.terbuka,
      AccessStatus.bermusim,
      AccessStatus.perluPanduan,
      AccessStatus.terbuka,
      AccessStatus.terbuka,
      AccessStatus.aksesTerbatas,
      AccessStatus.terbuka,
      AccessStatus.ditutup,
    ];
    final prices = <String?>[
      'murah',
      'murah',
      'murah',
      'sedang',
      'sedang',
      'murah',
      'murah',
      'mahal',
      'sedang',
      'murah',
    ];
    final visits = <int>[90, 120, 75, 90, 120, 60, 45, 150, 90, 60];
    final coords = <LatLng>[
      const LatLng(0.010, 0.020),
      const LatLng(0.012, 0.023),
      const LatLng(0.015, 0.018),
      const LatLng(0.011, 0.026),
      const LatLng(0.018, 0.021),
      const LatLng(0.013, 0.016),
      const LatLng(0.016, 0.025),
      const LatLng(0.009, 0.022),
      const LatLng(0.014, 0.028),
      const LatLng(0.017, 0.019),
    ];

    final edges = <TravelEdgeEntry>[];
    for (var i = 0; i < ids.length - 1; i++) {
      edges.add(
        TravelEdgeEntry(
          fromId: ids[i],
          toId: ids[i + 1],
          mode: TransportMode.motor,
          durationMin: 8 + i * 3,
          distanceKm: haversineDistanceKm(coords[i], coords[i + 1]),
          verifiedAt: updatedAt,
          source: sourceNote,
        ),
      );
    }

    return List<CatalogEntry>.generate(ids.length, (i) {
      return CatalogEntry(
        id: ids[i],
        slug: ids[i],
        name: names[i],
        description: 'MODE DEMO — bukan data nyata; data sintetis untuk pengujian antarmuka.',
        category: categories[i],
        latitude: coords[i].latitude,
        longitude: coords[i].longitude,
        openingHours: hours[i],
        priceRange: prices[i],
        accessStatus: access[i],
        sourceUrl: null,
        sourceNote: sourceNote,
        verifiedAt: updatedAt,
        typicalVisitMinutes: visits[i],
        version: 1,
        isActive: true,
        updatedAt: updatedAt,
        tags: tags[i],
        edges: edges.where((edge) => edge.fromId == ids[i]).toList(),
      );
    });
  }
}
