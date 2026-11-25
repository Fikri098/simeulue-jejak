import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/core/config/app_config.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/core/sync/sync_service.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';

Map<String, dynamic> _row(int index, DateTime updatedAt) {
  return <String, dynamic>{
    'id': 'sync-${index.toString().padLeft(3, '0')}',
    'slug': 'sync-$index',
    'name': 'Titik Sintetis $index',
    'description': 'Baris uji, bukan destinasi nyata.',
    'category': 'pantai',
    'latitude': 2.4,
    'longitude': 96.3,
    'updated_at': updatedAt.toIso8601String(),
  };
}

void main() {
  test(
    'sync mengambil semua halaman dan watermark mengikuti updated_at server',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      final base = DateTime.utc(2026, 1, 1);
      // 250 baris = satu halaman penuh (200) + satu halaman sisanya (50).
      final rows = List<Map<String, dynamic>>.generate(
        250,
        (i) => _row(i, base.add(Duration(minutes: i + 1))),
      );
      final expectedWatermark = DateTime.parse(
        rows.last['updated_at'] as String,
      );

      var changedCalls = 0;
      final service = SyncService(
        config: const AppConfig(
          supabaseUrl: 'https://example.invalid',
          supabaseAnonKey: 'dummy-key',
        ),
        database: database,
        catalogRepository: CatalogRepository(database, forceDemo: false),
        fetchActiveIds: (offset, limit) async => rows
            .skip(offset)
            .take(limit)
            .map((row) => {'id': row['id']})
            .toList(),
        fetchChangedRows: (cursor, limit) async {
          changedCalls++;
          return rows
              .where(
                (row) =>
                    DateTime.parse(row['updated_at'] as String).isAfter(cursor),
              )
              .take(limit)
              .toList();
        },
        fetchReferenceRows: (table) async => <dynamic>[],
      );

      final result = await service.sync();

      expect(result.success, isTrue);
      expect(result.changed, 250);
      expect(result.message, contains('250 perubahan'));
      expect(changedCalls, 2, reason: 'Harus ada 2 halaman untuk 250 baris');
      expect(result.syncedAt, expectedWatermark);

      final metadata = await database.select(database.syncMetadata).get();
      final stored = metadata
          .where((row) => row.entity == 'destinations')
          .map((row) => row.lastSyncedAt)
          .toList();
      expect(stored, hasLength(1));
      expect(stored.single.isAtSameMomentAs(expectedWatermark), isTrue);

      final entries = await CatalogRepository(
        database,
        forceDemo: false,
      ).readEntries();
      expect(entries.length, 250);
    },
  );
}
