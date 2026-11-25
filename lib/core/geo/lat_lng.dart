import 'dart:math' as math;

/// Immutable koordinat geografis dalam derajat.
///
/// Sengaja tidak bergantung pada Flutter atau latlong2 agar dapat dipakai
/// oleh lapisan domain dan diuji dengan `dart test`.
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  static const LatLng origin = LatLng(0, 0);

  bool get isValid =>
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  @override
  bool operator ==(Object other) =>
      other is LatLng &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'LatLng($latitude, $longitude)';
}

/// Jarak great-circle antara dua titik memakai rumus haversine.
///
/// Returns kilometer. Nilai 0 dikembalikan untuk titik identik.
double haversineDistanceKm(LatLng a, LatLng b) {
  if (a == b) return 0;

  const earthRadiusKm = 6371.0088;
  final lat1 = a.latitude * math.pi / 180;
  final lat2 = b.latitude * math.pi / 180;
  final dLat = (b.latitude - a.latitude) * math.pi / 180;
  final dLon = (b.longitude - a.longitude) * math.pi / 180;

  final sinHalfLat = math.sin(dLat / 2);
  final sinHalfLon = math.sin(dLon / 2);
  final h =
      sinHalfLat * sinHalfLat +
      math.cos(lat1) * math.cos(lat2) * sinHalfLon * sinHalfLon;

  return 2 * earthRadiusKm * math.asin(math.sqrt(h.clamp(0.0, 1.0)));
}

/// Bearing awal dari [from] ke [to], dalam derajat 0..360 (0 = utara).
double bearingDegrees(LatLng from, LatLng to) {
  if (from == to) return 0;

  final lat1 = from.latitude * math.pi / 180;
  final lat2 = to.latitude * math.pi / 180;
  final dLon = (to.longitude - from.longitude) * math.pi / 180;

  final y = math.sin(dLon) * math.cos(lat2);
  final x =
      math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  final degrees = math.atan2(y, x) * 180 / math.pi;
  return (degrees + 360) % 360;
}

/// Label arah 8 kompas untuk ditampilkan ke pengguna.
String compassLabel(double degrees) {
  const labels = [
    'Utara',
    'Timur laut',
    'Timur',
    'Tenggara',
    'Selatan',
    'Barat daya',
    'Barat',
    'Barat laut',
  ];
  final index = ((degrees + 22.5) % 360 / 45).floor();
  return labels[index];
}
