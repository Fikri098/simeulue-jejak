import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';

void main() {
  test('uses verified edge when available', () {
    final graph = TravelGraph({
      TravelGraph.key('a', 'b', TransportMode.motor): 12,
    });

    expect(
      graph.estimateMinutes(
        fromId: 'a',
        toId: 'b',
        fromLocation: const LatLng(0, 0),
        toLocation: const LatLng(1, 1),
        mode: TransportMode.motor,
      ),
      12,
    );
  });

  test('falls back to haversine estimate for missing edge', () {
    final minutes = TravelGraph.empty.estimateMinutes(
      fromId: 'a',
      toId: 'b',
      fromLocation: const LatLng(0, 0),
      toLocation: const LatLng(0, 1),
      mode: TransportMode.motor,
    );

    expect(minutes, greaterThan(5));
  });

  test('same origin and destination returns zero', () {
    expect(
      TravelGraph.empty.estimateMinutes(
        fromId: 'a',
        toId: 'a',
        fromLocation: const LatLng(0, 0),
        toLocation: const LatLng(1, 1),
        mode: TransportMode.motor,
      ),
      0,
    );
  });
}
