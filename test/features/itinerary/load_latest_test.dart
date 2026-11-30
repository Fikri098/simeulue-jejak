import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/data/repositories/itinerary_repository.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/itinerary_plan.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';

void main() {
  test('TC-35 loadLatest mengembalikan rencana terakhir', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final profileRepository = ProfileRepository(database);
    final profile = await profileRepository.ensureProfile();

    await database
        .into(database.destinations)
        .insert(
          db.DestinationsCompanion.insert(
            id: 'd1',
            slug: 'd1',
            name: 'Destinasi Uji',
            category: 'alam',
            latitude: -2,
            longitude: 96,
            updatedAt: DateTime.now().toUtc(),
          ),
        );

    final repository = ItineraryRepository(database);
    await repository.savePlan(
      profileId: profile.id,
      title: 'Rencana Uji',
      plan: const ItineraryPlan(
        stops: [
          PlannedStop(
            destinationId: 'd1',
            dayIndex: 0,
            startMinute: 480,
            endMinute: 540,
          ),
        ],
        travelMinutesByDay: <int, int>{0: 0},
        violations: <String>[],
      ),
      byId: const <String, Destination>{
        'd1': Destination(
          id: 'd1',
          name: 'Destinasi Uji',
          description: '',
          category: 'alam',
          location: LatLng(-2, 96),
        ),
      },
    );

    final saved = await repository.loadLatest(profile.id);
    expect(saved?.title, 'Rencana Uji');
    expect(saved?.stops.single.destinationName, 'Destinasi Uji');
    expect(saved?.stops.single.startMinute, 480);
  });
}
