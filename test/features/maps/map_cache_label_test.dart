import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/geo/lat_lng.dart' as domain;
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/maps/presentation/map_cache_label.dart';

Destination _destination(String id, domain.LatLng? location) {
  return Destination(
    id: id,
    name: id,
    description: '',
    category: '',
    location: location,
  );
}

void main() {
  group('MapCacheLabel.download', () {
    test('menyebut jumlah destinasi aktif dan batas tile', () {
      final label = MapCacheLabel.download([
        _destination('a', const domain.LatLng(2.3536, 96.155)),
        _destination('b', const domain.LatLng(2.628, 96.3186)),
      ]);

      expect(
        label,
        'Cache peta: unduh region 2 destinasi aktif (maks. 5.000 tile)',
      );
      expect(label, isNot(contains('demo')));
    });

    test('hanya menghitung destinasi dengan lokasi valid', () {
      final label = MapCacheLabel.download([
        _destination('a', const domain.LatLng(2.45, 96.22)),
        _destination('tanpa-lokasi', null),
      ]);

      expect(label, contains('1 destinasi aktif'));
      expect(label, isNot(contains('demo')));
    });

    test('memberi petunjuk bila tidak ada lokasi valid', () {
      final label = MapCacheLabel.download([
        _destination('tanpa-lokasi', null),
      ]);

      expect(label, 'Cache peta: tidak ada destinasi dengan lokasi valid');
      expect(label, isNot(contains('demo')));
    });
  });
}
