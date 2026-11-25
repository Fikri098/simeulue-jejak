import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';
import 'package:simeulue_jejak/features/itinerary/domain/services/itinerary_planner.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';
import 'package:simeulue_jejak/features/recommendation/domain/services/recommendation_engine.dart';

void main() {
  test('TC-18 benchmark: rank + build untuk 50 destinasi < 500 ms', () {
    final rng = Random(42);
    final destinations = <Destination>[
      for (var i = 0; i < 50; i++)
        Destination(
          id: 'd$i',
          name: 'Destinasi $i',
          description: 'demo',
          category: i.isEven ? 'pantai' : 'alam',
          location: LatLng(
            -2.0 + rng.nextDouble() * 0.5,
            96.0 + rng.nextDouble() * 0.5,
          ),
          openingHours: OpeningHours.daily(7 * 60, 17 * 60),
          typicalVisitMinutes: 45 + rng.nextInt(60),
          tags: {'pantai', 'alam'},
          accessStatus: AccessStatus.terbuka,
        ),
    ];

    const preferences = UserPreferences(
      interests: {'pantai', 'alam'},
      availableMinutesPerDay: 480,
      transportMode: TransportMode.motor,
      startPoint: LatLng(-2.0, 96.0),
    );

    final stopwatch = Stopwatch()..start();
    final ranked = const RecommendationEngine().rank(
      destinations: destinations,
      preferences: preferences,
      now: DateTime(2026, 1, 1),
      limit: 50,
    );
    final plan = ItineraryPlanner().build(
      ItineraryRequest(
        rankedCandidates: ranked.map((r) => r.destination).toList(),
        dayCount: 2,
        activeStartMinute: 8 * 60,
        activeEndMinute: 17 * 60,
        maxStopsPerDay: 6,
        startPoint: const LatLng(-2.0, 96.0),
        transportMode: TransportMode.motor,
        graph: TravelGraph.empty,
        referenceDate: DateTime(2026, 1, 1),
        restMinutes: 30,
      ),
    );
    stopwatch.stop();

    expect(plan.stops, isNotEmpty);
    // ignore: avoid_print
    print('TC-18 elapsed: ${stopwatch.elapsedMilliseconds} ms');
    expect(stopwatch.elapsedMilliseconds, lessThan(500));
  });
}
