import 'package:drift/drift.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/services/itinerary_planner.dart';

class SavedStop {
  final String destinationId;
  final String destinationName;
  final int dayIndex;
  final int startMinute;
  final int endMinute;
  final bool locked;

  const SavedStop({
    required this.destinationId,
    required this.destinationName,
    required this.dayIndex,
    required this.startMinute,
    required this.endMinute,
    required this.locked,
  });
}

class SavedItinerary {
  final String id;
  final String title;
  final DateTime createdAt;
  final List<SavedStop> stops;

  const SavedItinerary({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.stops,
  });
}

class ItineraryRepository {
  ItineraryRepository(this._db);

  final db.AppDatabase _db;

  Future<void> savePlan({
    required String profileId,
    required String title,
    required ItineraryPlan plan,
    required Map<String, Destination> byId,
  }) async {
    final itineraryId = 'itinerary-${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toUtc();

    await _db.transaction(() async {
      await _db
          .into(_db.itineraries)
          .insert(
            db.ItinerariesCompanion.insert(
              id: itineraryId,
              profileId: profileId,
              title: title,
              dayCount: Value(
                plan.stops.isEmpty ? 1 : (plan.stops.last.dayIndex + 1),
              ),
              createdAt: now,
            ),
          );

      for (var i = 0; i < plan.stops.length; i++) {
        final stop = plan.stops[i];
        await _db
            .into(_db.itineraryItems)
            .insert(
              db.ItineraryItemsCompanion.insert(
                id: 'item-$itineraryId-$i',
                itineraryId: itineraryId,
                destinationId: stop.destinationId,
                dayIndex: stop.dayIndex,
                orderIndex: i,
                plannedStart: Value(stop.startMinute),
                plannedEnd: Value(stop.endMinute),
                locked: Value(stop.locked),
              ),
            );
      }
    });
  }

  Future<SavedItinerary?> loadLatest(String profileId) async {
    final itineraryRows =
        await (_db.select(_db.itineraries)
              ..where((row) => row.profileId.equals(profileId))
              ..orderBy([(row) => OrderingTerm.desc(row.createdAt)])
              ..limit(1))
            .get();
    if (itineraryRows.isEmpty) return null;

    final itinerary = itineraryRows.first;
    final itemRows =
        await (_db.select(_db.itineraryItems)
              ..where((row) => row.itineraryId.equals(itinerary.id))
              ..orderBy([
                (row) => OrderingTerm.asc(row.dayIndex),
                (row) => OrderingTerm.asc(row.orderIndex),
              ]))
            .get();

    final destinationIds = itemRows.map((row) => row.destinationId).toSet();
    final destinations = await (_db.select(
      _db.destinations,
    )..where((row) => row.id.isIn(destinationIds.toList()))).get();
    final nameById = <String, String>{
      for (final destination in destinations) destination.id: destination.name,
    };

    return SavedItinerary(
      id: itinerary.id,
      title: itinerary.title,
      createdAt: itinerary.createdAt,
      stops: itemRows.map((row) {
        return SavedStop(
          destinationId: row.destinationId,
          destinationName: nameById[row.destinationId] ?? row.destinationId,
          dayIndex: row.dayIndex,
          startMinute: row.plannedStart ?? 0,
          endMinute: row.plannedEnd ?? 0,
          locked: row.locked,
        );
      }).toList(),
    );
  }
}
