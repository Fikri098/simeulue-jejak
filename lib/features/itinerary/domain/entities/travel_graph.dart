import 'dart:math' as math;

import '../../../../core/geo/lat_lng.dart';
import '../../../catalog/domain/entities/destination.dart';
import '../../../recommendation/domain/services/recommendation_engine.dart';

/// Graf perjalanan antar destinasi.
///
/// Edge terverifikasi lebih diutamakan. Jika tidak ada, digunakan estimasi
/// jarak haversine dibagi kecepatan rata-rata moda.
class TravelGraph {
  final Map<String, int> _minutesByKey;

  /// Constructor const agar dapat dipakai sebagai nilai default.
  /// Map tidak dimodifikasi oleh kelas ini; panggil [copyWithEdges] untuk
  /// membuat graf baru.
  const TravelGraph(this._minutesByKey);

  static const TravelGraph empty = TravelGraph(<String, int>{});

  static String key(String fromId, String toId, TransportMode mode) =>
      '$fromId|$toId|${mode.name}';

  TravelGraph copyWithEdges(Map<String, int> edges) {
    final merged = Map<String, int>.from(_minutesByKey)..addAll(edges);
    return TravelGraph(merged);
  }

  int? directMinutes(String fromId, String toId, TransportMode mode) =>
      _minutesByKey[key(fromId, toId, mode)];

  int estimateMinutes({
    required String fromId,
    required String toId,
    required LatLng fromLocation,
    required LatLng toLocation,
    required TransportMode mode,
  }) {
    if (fromId == toId) return 0;

    final verified =
        directMinutes(fromId, toId, mode) ?? directMinutes(toId, fromId, mode);
    if (verified != null && verified > 0) return verified;

    final distanceKm = haversineDistanceKm(fromLocation, toLocation);
    final estimated = distanceKm / averageSpeedKmh(mode) * 60;
    return math.max(5, estimated.round());
  }
}
