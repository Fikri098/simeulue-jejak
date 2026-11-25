import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';
import 'package:simeulue_jejak/features/itinerary/domain/services/itinerary_planner.dart';

void main() {
  final destination = Destination(
    id: 'a',
    name: 'Pantai A',
    description: 'demo',
    category: 'pantai',
    location: const LatLng(0.01, 0.02),
    openingHours: OpeningHours.daily(7 * 60, 17 * 60),
    typicalVisitMinutes: 60,
  );

  test('builds one stop for one candidate', () {
    final request = ItineraryRequest(
      rankedCandidates: [destination],
      dayCount: 1,
      activeStartMinute: 8 * 60,
      activeEndMinute: 17 * 60,
      maxStopsPerDay: 4,
      startPoint: const LatLng(0, 0),
      transportMode: TransportMode.motor,
      graph: TravelGraph.empty,
      referenceDate: DateTime(2026, 1, 1),
      restMinutes: 30,
    );

    final plan = ItineraryPlanner().build(request);
    expect(plan.stops, hasLength(1));
    expect(plan.stops.first.destinationId, 'a');
    expect(plan.travelMinutesByDay[0], greaterThanOrEqualTo(0));
  });

  test('reports invalid day count', () {
    final request = ItineraryRequest(
      rankedCandidates: [destination],
      dayCount: 0,
      activeStartMinute: 8 * 60,
      activeEndMinute: 17 * 60,
      maxStopsPerDay: 4,
      startPoint: const LatLng(0, 0),
      referenceDate: DateTime(2026, 1, 1),
    );

    final plan = ItineraryPlanner().build(request);
    expect(plan.violations, contains('Jumlah hari harus minimal 1'));
  });
}
