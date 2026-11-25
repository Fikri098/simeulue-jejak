import 'package:drift/drift.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/features/catalog/data/mappers/catalog_mappers.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/entities/travel_graph.dart';

class CatalogSnapshot {
  final List<Destination> destinations;
  final TravelGraph graph;
  final bool isDemo;
  final DateTime? lastSyncedAt;

  const CatalogSnapshot({
    required this.destinations,
    required this.graph,
    required this.isDemo,
    required this.lastSyncedAt,
  });

  static const empty = CatalogSnapshot(
    destinations: <Destination>[],
    graph: TravelGraph.empty,
    isDemo: false,
    lastSyncedAt: null,
  );
}

class CatalogRepository {
  CatalogRepository(this._db, {this.forceDemo = true});

  final db.AppDatabase _db;
  final bool forceDemo;

  Future<List<CatalogEntry>> readEntries() async {
    final rows = await _db.readCatalog();
    final tags = await _db.readAllTags();
    final edges = await _db.readAllEdges();
    final tagsByDestination = <String, Set<String>>{};
    for (final tag in tags) {
      tagsByDestination
          .putIfAbsent(tag.destinationId, () => <String>{})
          .add(tag.tag);
    }
    final edgesBySource = <String, List<TravelEdgeEntry>>{};
    for (final edge in edges) {
      edgesBySource
          .putIfAbsent(edge.fromId, () => <TravelEdgeEntry>[])
          .add(TravelEdgeEntry.fromDatabaseRow(edge));
    }
    return [
      for (final row in rows)
        CatalogEntry.fromDatabaseRow(
          row,
          tags: tagsByDestination[row.id] ?? <String>{},
          edges: edgesBySource[row.id] ?? const <TravelEdgeEntry>[],
        ),
    ];
  }

  Future<CatalogSnapshot> load() async {
    final rows = await _db.readCatalog();
    if (rows.isEmpty) {
      if (forceDemo) {
        await seedDemo();
        return load();
      }
      return CatalogSnapshot.empty;
    }

    final tags = await _db.readAllTags();
    final edges = await _db.readAllEdges();
    final tagsByDestination = <String, Set<String>>{};
    for (final tag in tags) {
      tagsByDestination
          .putIfAbsent(tag.destinationId, () => <String>{})
          .add(tag.tag);
    }
    final edgesBySource = <String, List<TravelEdgeEntry>>{};
    for (final edge in edges) {
      edgesBySource
          .putIfAbsent(edge.fromId, () => <TravelEdgeEntry>[])
          .add(TravelEdgeEntry.fromDatabaseRow(edge));
    }

    final entries = <CatalogEntry>[
      for (final row in rows)
        CatalogEntry.fromDatabaseRow(
          row,
          tags: tagsByDestination[row.id] ?? <String>{},
          edges: edgesBySource[row.id] ?? const <TravelEdgeEntry>[],
        ),
    ];
    final graphEdges = <String, int>{
      for (final entry in entries)
        for (final edge in entry.edges)
          TravelGraph.key(edge.fromId, edge.toId, edge.mode): edge.durationMin,
    };

    final metadataRows = await (_db.select(
      _db.syncMetadata,
    )..where((row) => row.entity.equals('destinations'))).get();
    final metadata = metadataRows.isEmpty ? null : metadataRows.first;

    return CatalogSnapshot(
      destinations: entries.map((entry) => entry.toDomain()).toList(),
      graph: TravelGraph(graphEdges),
      isDemo: await _db.isDemoMode(),
      lastSyncedAt: metadata?.lastSyncedAt,
    );
  }

  Future<DateTime?> lastSyncedAt() async {
    final rows = await (_db.select(
      _db.syncMetadata,
    )..where((row) => row.entity.equals('destinations'))).get();
    return rows.isEmpty ? null : rows.first.lastSyncedAt;
  }

  Future<void> seedDemo() async {
    final entries = DemoCatalog.entries();
    final destinationRows = <db.DestinationsCompanion>[];
    final tagRows = <db.DestinationTagsCompanion>[];
    final edgeRows = <db.TravelEdgesCompanion>[];

    for (final entry in entries) {
      destinationRows.add(entry.toDestinationCompanion());
      tagRows.addAll(entry.toTagCompanions());
      edgeRows.addAll(entry.toEdgeCompanions());
    }

    await _db.replaceCatalog(
      destinationRows: destinationRows,
      tagRows: tagRows,
      edgeRows: edgeRows,
      syncedAt: DemoCatalog.updatedAt,
    );
    await _db.setDemoMode(true);
  }

  Future<void> addFeedback({
    required String profileId,
    required String destinationId,
    required String type,
    String? note,
  }) async {
    await _db
        .into(_db.feedback)
        .insert(
          db.FeedbackCompanion.insert(
            id: _newId(),
            profileId: profileId,
            destinationId: destinationId,
            type: type,
            note: Value(note),
            createdAt: DateTime.now().toUtc(),
          ),
        );
  }

  String _newId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    return 'feedback-$now';
  }
}
