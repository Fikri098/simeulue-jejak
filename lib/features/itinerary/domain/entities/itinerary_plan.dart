import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';

/// Satu destinasi dalam jadwal harian.
class PlannedStop {
  final String destinationId;
  final int dayIndex;
  final int startMinute;
  final int endMinute;
  final bool locked;

  const PlannedStop({
    required this.destinationId,
    required this.dayIndex,
    required this.startMinute,
    required this.endMinute,
    this.locked = false,
  });

  PlannedStop copyWith({int? startMinute, int? endMinute}) {
    return PlannedStop(
      destinationId: destinationId,
      dayIndex: dayIndex,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      locked: locked,
    );
  }
}

/// Permintaan penyusunan itinerary.
class ItineraryRequest {
  /// Kandidat dalam urutan prioritas (biasanya hasil rekomendasi).
  final List<Destination> rankedCandidates;

  /// Destinasi yang wajib muncul, ditempatkan lebih dulu pada hari pertama.
  final List<String> pinnedDestinationIds;
  final int dayCount;
  final int activeStartMinute;
  final int activeEndMinute;
  final int maxStopsPerDay;
  final LatLng startPoint;
  final LatLng? endPoint;
  final TransportMode transportMode;
  final TravelGraph graph;
  final DateTime referenceDate;
  final int restMinutes;

  const ItineraryRequest({
    required this.rankedCandidates,
    this.pinnedDestinationIds = const <String>[],
    this.dayCount = 1,
    this.activeStartMinute = 8 * 60,
    this.activeEndMinute = 17 * 60,
    this.maxStopsPerDay = 4,
    required this.startPoint,
    this.endPoint,
    this.transportMode = TransportMode.motor,
    this.graph = const TravelGraph({}),
    required this.referenceDate,
    this.restMinutes = 30,
  });
}

/// Hasil itinerary beserta catatan pelanggaran kendala.
class ItineraryPlan {
  final List<PlannedStop> stops;
  final Map<int, int> travelMinutesByDay;
  final List<String> violations;

  const ItineraryPlan({
    required this.stops,
    required this.travelMinutesByDay,
    required this.violations,
  });

  bool get isValid => violations.isEmpty;

  List<PlannedStop> stopsForDay(int dayIndex) =>
      stops.where((stop) => stop.dayIndex == dayIndex).toList()
        ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
}
