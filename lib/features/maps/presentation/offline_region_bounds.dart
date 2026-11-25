import 'package:flutter_map/flutter_map.dart' show LatLngBounds;
import 'package:latlong2/latlong.dart' show LatLng;

import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';

/// Bounds unduhan peta offline diturunkan dari destinasi yang sedang dimuat,
/// bukan koordinat hardcode. Ini mencegah tile diunduh di lokasi yang salah
/// saat aplikasi memakai katalog nyata.
class OfflineRegionBounds {
  const OfflineRegionBounds._();

  /// Padding sekitar 2 km agar titik tepi tetap memiliki tile di sekitarnya.
  static const double paddingDegrees = 0.02;

  static LatLngBounds? fromDestinations(Iterable<Destination> destinations) {
    final points = destinations
        .where((destination) => destination.hasVerifiedLocation)
        .map((destination) => destination.location!)
        .toList();
    if (points.isEmpty) return null;

    var south = points.first.latitude;
    var north = south;
    var west = points.first.longitude;
    var east = west;
    for (final point in points.skip(1)) {
      if (point.latitude < south) south = point.latitude;
      if (point.latitude > north) north = point.latitude;
      if (point.longitude < west) west = point.longitude;
      if (point.longitude > east) east = point.longitude;
    }

    return LatLngBounds(
      LatLng(
        _clamp(south - paddingDegrees, -90, 90),
        _clamp(west - paddingDegrees, -180, 180),
      ),
      LatLng(
        _clamp(north + paddingDegrees, -90, 90),
        _clamp(east + paddingDegrees, -180, 180),
      ),
    );
  }

  static double _clamp(double value, double min, double max) => value < min
      ? min
      : value > max
      ? max
      : value;
}
