import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

/// Profil lokal. PIN hanya proteksi antarmuka, bukan autentikasi server.
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().named('display_name')();
  TextColumn get pinHash => text().named('pin_hash').nullable()();
  TextColumn get pinSalt => text().named('pin_salt').nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

/// Preferensi satu baris per profil. Field fleksibel disimpan sebagai JSON.
class Preferences extends Table {
  TextColumn get profileId => text()
      .named('profile_id')
      .references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get interestsJson =>
      text().named('interests_json').withDefault(const Constant('[]'))();
  IntColumn get availableMinutesPerDay => integer()
      .named('available_minutes_per_day')
      .withDefault(const Constant(480))();
  TextColumn get transportMode =>
      text().named('transport_mode').withDefault(const Constant('motor'))();
  BoolColumn get needsAccessibility => boolean()
      .named('needs_accessibility')
      .withDefault(const Constant(false))();
  RealColumn get startLatitude =>
      real().named('start_latitude').withDefault(const Constant(0.0))();
  RealColumn get startLongitude =>
      real().named('start_longitude').withDefault(const Constant(0.0))();
  IntColumn get activeStartMinute =>
      integer().named('active_start_minute').withDefault(const Constant(480))();
  IntColumn get activeEndMinute =>
      integer().named('active_end_minute').withDefault(const Constant(1020))();
  RealColumn get fontScale =>
      real().named('font_scale').withDefault(const Constant(1.0))();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {profileId};
}

/// Cermin konten publik dari Supabase. Sumber baca katalog offline.
@TableIndex.sql(
  'CREATE INDEX destinations_active_updated_idx ON destinations (is_active, updated_at)',
)
@TableIndex.sql(
  'CREATE INDEX destinations_category_idx ON destinations (category) WHERE is_active = 1',
)
class Destinations extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get openingHoursJson =>
      text().named('opening_hours_json').nullable()();
  TextColumn get priceRange => text().named('price_range').nullable()();
  TextColumn get contact => text().nullable()();
  TextColumn get accessStatus =>
      text().named('access_status').withDefault(const Constant('terbuka'))();
  TextColumn get sourceUrl => text().named('source_url').nullable()();
  TextColumn get sourceNote => text().named('source_note').nullable()();
  DateTimeColumn get verifiedAt => dateTime().named('verified_at').nullable()();
  IntColumn get typicalVisitMinutes => integer()
      .named('typical_visit_minutes')
      .withDefault(const Constant(60))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().named('updated_at')();

  @override
  Set<Column> get primaryKey => {id};
}

class DestinationTags extends Table {
  TextColumn get destinationId => text()
      .named('destination_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  TextColumn get tag => text()();

  @override
  Set<Column> get primaryKey => {destinationId, tag};
}

class DestinationImages extends Table {
  TextColumn get id => text()();
  TextColumn get destinationId => text()
      .named('destination_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  TextColumn get pathOrUrl => text().named('path_or_url')();
  TextColumn get caption => text().nullable()();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Edge perjalanan terverifikasi. Kunci mengikuti skema Supabase.
class TravelEdges extends Table {
  @ReferenceName('outgoingEdges')
  TextColumn get fromId => text()
      .named('from_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('incomingEdges')
  TextColumn get toId => text()
      .named('to_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  TextColumn get mode => text()();
  IntColumn get durationMin => integer().named('duration_min')();
  RealColumn get distanceKm => real().named('distance_km')();
  DateTimeColumn get verifiedAt => dateTime().named('verified_at').nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {fromId, toId, mode};
}

class Itineraries extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text()
      .named('profile_id')
      .references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  DateTimeColumn get startDate => dateTime().named('start_date').nullable()();
  IntColumn get dayCount =>
      integer().named('day_count').withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().named('created_at')();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex.sql(
  'CREATE INDEX itinerary_items_order_idx ON itinerary_items (itinerary_id, day_index, order_index)',
)
class ItineraryItems extends Table {
  TextColumn get id => text()();
  TextColumn get itineraryId => text()
      .named('itinerary_id')
      .references(Itineraries, #id, onDelete: KeyAction.cascade)();
  TextColumn get destinationId => text()
      .named('destination_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayIndex => integer().named('day_index')();
  IntColumn get orderIndex => integer().named('order_index')();
  IntColumn get plannedStart => integer().named('planned_start').nullable()();
  IntColumn get plannedEnd => integer().named('planned_end').nullable()();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class OfflineRegions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get boundsJson => text().named('bounds_json')();
  IntColumn get zoomMin => integer().named('zoom_min')();
  IntColumn get zoomMax => integer().named('zoom_max')();
  IntColumn get estimatedSizeMb =>
      integer().named('estimated_size_mb').withDefault(const Constant(0))();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();
  DateTimeColumn get downloadedAt =>
      dateTime().named('downloaded_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncMetadata extends Table {
  TextColumn get entity => text()();
  DateTimeColumn get lastSyncedAt => dateTime().named('last_synced_at')();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {entity};
}

@TableIndex.sql(
  'CREATE INDEX feedback_sync_idx ON feedback (synced, created_at)',
)
class Feedback extends Table {
  TextColumn get id => text()();
  TextColumn get profileId => text()
      .named('profile_id')
      .references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get destinationId => text()
      .named('destination_id')
      .references(Destinations, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(
  tables: [
    Profiles,
    Preferences,
    Destinations,
    DestinationTags,
    DestinationImages,
    TravelEdges,
    Itineraries,
    ItineraryItems,
    OfflineRegions,
    SyncMetadata,
    Feedback,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'simeulue_jejak'));

  /// Konstruktor untuk test dengan QueryExecutor sementara (in-memory).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Kebijakan: jangan pernah menghapus/membuat ulang tabel yang memuat
      // data pengguna. SchemaVersion sengaja tetap 1 pada rilis ini;
      // semua transisi yang tidak dikenal ditolak, bukan di-"reset".
      if (from > to) {
        throw StateError(
          'Downgrade database dari versi $from ke $to tidak didukung. '
          'Data lokal sengaja tidak dihapus.',
        );
      }
      if (from == to) return;

      if (from < 1 && to >= 1) {
        // Drift menormalkan versi 0 menjadi "database baru", sehingga onCreate
        // yang membuat tabel lebih dulu. Di sini hanya pastikan metadata ada.
        await _ensureInitialSyncMetadata();
        return;
      }

      // Jika schemaVersion dinaikkan, tambahkan langkah eksplisit di sini,
      // misalnya `if (from < 2 && to >= 2) await m.addColumn(...)`.
      // Sampai langkah tersebut ada, gagal lebih baik daripada kehilangan data.
      throw StateError(
        'Tidak ada langkah migrasi eksplisit dari versi $from ke $to. '
        'Tabel dan data pengguna sengaja tidak dihapus.',
      );
    },
    beforeOpen: (details) async {
      if (details.wasCreated) await _ensureInitialSyncMetadata();
    },
  );

  /// Idempoten: aman dipanggil ulang setelah migrasi upgrade.
  Future<void> _ensureInitialSyncMetadata() async {
    final existing = await (select(
      syncMetadata,
    )..where((row) => row.entity.equals('destinations'))).get();
    if (existing.isNotEmpty) return;
    await into(syncMetadata).insert(
      SyncMetadataCompanion.insert(
        entity: 'destinations',
        lastSyncedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      ),
    );
  }

  /// Mengganti seluruh katalog destinasi dalam satu transaksi.
  /// Dipakai oleh sync service setelah parser berhasil.
  Future<void> replaceCatalog({
    required List<DestinationsCompanion> destinationRows,
    required List<DestinationTagsCompanion> tagRows,
    required List<TravelEdgesCompanion> edgeRows,
    required DateTime syncedAt,
  }) async {
    await transaction(() async {
      await delete(destinationTags).go();
      await delete(travelEdges).go();
      await delete(destinationImages).go();
      // Catatan: itineraries & itinerary_items TIDAK dihapus — rencana pengguna
      // tetap di perangkat meskipun katalog disinkronkan ulang.
      await delete(destinations).go();

      for (final row in destinationRows) {
        await into(destinations).insert(row, mode: InsertMode.insertOrReplace);
      }
      for (final row in tagRows) {
        await into(destinationTags)
            .insert(row, mode: InsertMode.insertOrReplace);
      }
      for (final row in edgeRows) {
        await into(travelEdges).insert(row, mode: InsertMode.insertOrReplace);
      }
      await into(syncMetadata).insert(
        SyncMetadataCompanion.insert(
          entity: 'destinations',
          lastSyncedAt: syncedAt,
        ),
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<Destination>> readCatalog() => select(destinations).get();

  Future<List<DestinationTag>> readAllTags() => select(destinationTags).get();

  Future<List<TravelEdge>> readAllEdges() => select(travelEdges).get();

  /// Menandai bahwa katalog saat ini adalah data demo sintetis.
  Future<void> setDemoMode(bool enabled) async {
    if (enabled) {
      await into(syncMetadata).insert(
        SyncMetadataCompanion.insert(
          entity: 'demo_mode',
          lastSyncedAt: DateTime.now().toUtc(),
        ),
        mode: InsertMode.insertOrReplace,
      );
      return;
    }
    await (delete(
      syncMetadata,
    )..where((row) => row.entity.equals('demo_mode'))).go();
  }

  Future<bool> isDemoMode() async {
    final rows = await (select(
      syncMetadata,
    )..where((row) => row.entity.equals('demo_mode'))).get();
    return rows.isNotEmpty;
  }
}

/// Parser aman untuk JSON yang berasal dari database lokal.
Map<String, dynamic> parseJsonObject(String? raw) {
  if (raw == null || raw.trim().isEmpty) return <String, dynamic>{};
  final decoded = jsonDecode(raw);
  return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
}

List<String> parseJsonStringList(String? raw) {
  if (raw == null || raw.trim().isEmpty) return <String>[];
  final decoded = jsonDecode(raw);
  if (decoded is List) return decoded.whereType<String>().toList();
  return <String>[];
}
