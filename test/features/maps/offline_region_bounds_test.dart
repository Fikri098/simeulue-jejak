import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/geo/lat_lng.dart' as domain;
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/maps/presentation/offline_region_bounds.dart';

Destination _destination(String id, double latitude, double longitude) {
  return Destination(
    id: id,
    name: id,
    description: '',
    category: '',
    location: domain.LatLng(latitude, longitude),
  );
}

void main() {
  group('OfflineRegionBounds.fromDestinations', () {
    test('mengikuti koordinat destinasi nyata Simeulue', () {
      final bounds = OfflineRegionBounds.fromDestinations([
        _destination('pinang', 2.3536, 96.155),
        _destination('mincau', 2.628, 96.3186),
      ]);

      expect(bounds, isNotNull);
      expect(
        bounds!.south,
        closeTo(2.3536 - OfflineRegionBounds.paddingDegrees, 0.000001),
      );
      expect(
        bounds.north,
        closeTo(2.628 + OfflineRegionBounds.paddingDegrees, 0.000001),
      );
      expect(
        bounds.west,
        closeTo(96.155 - OfflineRegionBounds.paddingDegrees, 0.000001),
      );
      expect(
        bounds.east,
        closeTo(96.3186 + OfflineRegionBounds.paddingDegrees, 0.000001),
      );
    });

    test('titik tunggal mendapat padding yang simetris', () {
      final bounds = OfflineRegionBounds.fromDestinations([
        _destination('lasikin', 2.45, 96.22),
      ]);

      expect(bounds, isNotNull);
      expect(
        bounds!.south,
        closeTo(2.45 - OfflineRegionBounds.paddingDegrees, 0.000001),
      );
      expect(
        bounds.north,
        closeTo(2.45 + OfflineRegionBounds.paddingDegrees, 0.000001),
      );
    });

    test('mengembalikan null bila tidak ada lokasi valid', () {
      expect(OfflineRegionBounds.fromDestinations(const []), isNull);
      expect(
        OfflineRegionBounds.fromDestinations([
          const Destination(
            id: 'tanpa-lokasi',
            name: 'Tanpa lokasi',
            description: '',
            category: '',
            location: null,
          ),
        ]),
        isNull,
      );
    });
  });
}
