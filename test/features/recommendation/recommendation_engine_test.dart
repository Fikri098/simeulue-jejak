import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';
import 'package:simeulue_jejak/features/recommendation/domain/services/recommendation_engine.dart';

void main() {
  final destinationA = Destination(
    id: 'a',
    name: 'Pantai A',
    description: 'demo',
    category: 'pantai',
    location: const LatLng(0.01, 0.02),
    tags: const {'pantai', 'snorkeling'},
    openingHours: OpeningHours.daily(7 * 60, 17 * 60),
  );
  final destinationB = Destination(
    id: 'b',
    name: 'Hutan B',
    description: 'demo',
    category: 'alam',
    location: const LatLng(0.02, 0.03),
    tags: const {'hiking'},
    openingHours: OpeningHours.daily(7 * 60, 17 * 60),
  );

  test('ranks matching interest first', () {
    const engine = RecommendationEngine();
    final results = engine.rank(
      destinations: [destinationB, destinationA],
      preferences: const UserPreferences(
        interests: {'pantai'},
        availableMinutesPerDay: 480,
        startPoint: LatLng(0, 0),
      ),
      now: DateTime(2026, 1, 1, 10),
      limit: 10,
    );

    expect(results, isNotEmpty);
    expect(results.first.destination.id, 'a');
    expect(results.first.reasons, contains('Sesuai minat yang dipilih'));
  });

  test('excludes closed destinations', () {
    const closed = Destination(
      id: 'c',
      name: 'Ditutup',
      description: 'demo',
      category: 'pantai',
      location: LatLng(0.01, 0.02),
      accessStatus: AccessStatus.ditutup,
    );
    const engine = RecommendationEngine();
    final results = engine.rank(
      destinations: [closed],
      preferences: const UserPreferences(),
      now: DateTime(2026, 1, 1, 10),
    );
    expect(results, isEmpty);
  });
}
