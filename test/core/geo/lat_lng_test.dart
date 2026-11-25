import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart';

void main() {
  group('LatLng', () {
    test('validity checks', () {
      expect(const LatLng(0, 0).isValid, isTrue);
      expect(const LatLng(91, 0).isValid, isFalse);
      expect(const LatLng(0, 181).isValid, isFalse);
    });
  });

  group('haversineDistanceKm', () {
    test('identical points return zero', () {
      const point = LatLng(2.5, 96.5);
      expect(haversineDistanceKm(point, point), 0);
    });

    test('known-ish distance is positive', () {
      final distance = haversineDistanceKm(
        const LatLng(0, 0),
        const LatLng(0, 1),
      );
      expect(distance, greaterThan(110));
      expect(distance, lessThan(112));
    });
  });

  group('bearingDegrees', () {
    test('north bearing is zero', () {
      expect(
        bearingDegrees(const LatLng(0, 0), const LatLng(1, 0)),
        closeTo(0, 0.1),
      );
    });

    test('identical points return zero', () {
      const point = LatLng(2.5, 96.5);
      expect(bearingDegrees(point, point), 0);
    });
  });

  group('compassLabel', () {
    test('labels eight directions', () {
      expect(compassLabel(0), 'Utara');
      expect(compassLabel(90), 'Timur');
      expect(compassLabel(180), 'Selatan');
      expect(compassLabel(270), 'Barat');
    });
  });
}
