import 'package:simeulue_jejak/core/config/app_config.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/features/catalog/data/mappers/catalog_mappers.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Sambungan uji untuk pagination. Implementasi default memakai Supabase.
typedef ActiveIdsFetcher = Future<List<dynamic>> Function(
  int offset,
  int limit,
);
typedef ChangedRowsFetcher = Future<List<dynamic>> Function(
  DateTime cursor,
  int limit,
);
typedef ReferenceRowsFetcher = Future<List<dynamic>> Function(String table);

class SyncResult {
  final bool success;
  final String message;
  final DateTime? syncedAt;
  final int changed;

  const SyncResult({
    required this.success,
    required this.message,
    this.syncedAt,
    this.changed = 0,
  });
}

class SyncService {
  SyncService({
    required this.config,
    required this.database,
    required this.catalogRepository,
    ActiveIdsFetcher? fetchActiveIds,
    ChangedRowsFetcher? fetchChangedRows,
    ReferenceRowsFetcher? fetchReferenceRows,
  }) : _fetchActiveIds = fetchActiveIds ?? _defaultFetchActiveIds,
       _fetchChangedRows = fetchChangedRows ?? _defaultFetchChangedRows,
       _fetchReferenceRows = fetchReferenceRows ?? _defaultFetchReferenceRows;

  static const int _activePageSize = 1000;
  static const int _changedPageSize = 200;
  static const int _maxPages = 50;

  final AppConfig config;
  final db.AppDatabase database;
  final CatalogRepository catalogRepository;
  final ActiveIdsFetcher _fetchActiveIds;
  final ChangedRowsFetcher _fetchChangedRows;
  final ReferenceRowsFetcher _fetchReferenceRows;

  static Future<List<dynamic>> _defaultFetchActiveIds(
    int offset,
    int limit,
  ) async {
    return await Supabase.instance.client
            .from('destinations')
            .select('id')
            .eq('is_active', true)
            .order('id')
            .range(offset, offset + limit - 1)
        as List<dynamic>;
  }

  static Future<List<dynamic>> _defaultFetchChangedRows(
    DateTime cursor,
    int limit,
  ) async {
    return await Supabase.instance.client
            .from('destinations')
            .select()
            .eq('is_active', true)
            .gt('updated_at', cursor.toUtc().toIso8601String())
            .order('updated_at')
            .limit(limit)
        as List<dynamic>;
  }

  static Future<List<dynamic>> _defaultFetchReferenceRows(String table) async {
    return await Supabase.instance.client.from(table).select() as List<dynamic>;
  }

  Future<SyncResult> sync() async {
    if (!config.hasSupabaseConfig) {
      return const SyncResult(
        success: false,
        message: 'Supabase belum dikonfigurasi. Mode offline tetap aktif.',
      );
    }

    try {
      final lastSynced =
          await catalogRepository.lastSyncedAt() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

      // Ambil daftar ID aktif dengan pagination. Batas lama 1000 baris
      // menyisakan data jika katalog berkembang.
      final activeIds = <String>{};
      for (var page = 0; page < _maxPages; page++) {
        final rows = await _fetchActiveIds(
          page * _activePageSize,
          _activePageSize,
        );
        for (final row in rows) {
          if (row is Map && row['id'] is String) {
            activeIds.add(row['id'] as String);
          }
        }
        if (rows.length < _activePageSize) break;
      }

      final tagRows = await _fetchReferenceRows('destination_tags');
      final edgeRows = await _fetchReferenceRows('travel_edges');

      final tagsByDestination = <String, Set<String>>{};
      for (final row in tagRows.whereType<Map<String, dynamic>>()) {
        final destinationId = row['destination_id'] as String?;
        final tag = row['tag'] as String?;
        if (destinationId != null && tag != null) {
          tagsByDestination
              .putIfAbsent(destinationId, () => <String>{})
              .add(tag);
        }
      }

      final edgesBySource = <String, List<TravelEdgeEntry>>{};
      for (final row in edgeRows.whereType<Map<String, dynamic>>()) {
        final entry = TravelEdgeEntry.fromJson(row);
        edgesBySource
            .putIfAbsent(entry.fromId, () => <TravelEdgeEntry>[])
            .add(entry);
      }

      // Watermark maju mengikuti updated_at terbesar yang benar-benar dibaca,
      // bukan DateTime.now(). Jika tidak, perubahan ke-201 dan seterusnya
      // tidak akan pernah diambil pada sinkronisasi berikutnya.
      var cursor = lastSynced;
      final changedEntries = <String, CatalogEntry>{};
      for (var page = 0; page < _maxPages; page++) {
        final rows = await _fetchChangedRows(cursor, _changedPageSize);

        var nextCursor = cursor;
        for (final row in rows.whereType<Map<String, dynamic>>()) {
          final id = row['id'] as String?;
          if (id == null) continue;
          changedEntries[id] = CatalogEntry.fromJson(
            row,
            tags: tagsByDestination[id] ?? <String>{},
            edges: edgesBySource[id] ?? const <TravelEdgeEntry>[],
          );
          final updated = DateTime.tryParse(row['updated_at'] as String? ?? '');
          if (updated != null) {
            final utc = updated.toUtc();
            if (utc.isAfter(nextCursor)) nextCursor = utc;
          }
        }

        final advanced = nextCursor.isAfter(cursor);
        cursor = nextCursor;
        if (rows.length < _changedPageSize || !advanced) break;
      }

      final localEntries = await catalogRepository.readEntries();
      final merged = <CatalogEntry>[];
      for (final local in localEntries) {
        if (!activeIds.contains(local.id)) continue;
        merged.add(changedEntries[local.id] ?? local);
      }
      for (final entry in changedEntries.values) {
        if (!merged.any((item) => item.id == entry.id)) merged.add(entry);
      }

      final syncedAt = cursor;
      final destinationRows = <db.DestinationsCompanion>[];
      final tagCompanionRows = <db.DestinationTagsCompanion>[];
      final edgeCompanionRows = <db.TravelEdgesCompanion>[];

      for (final entry in merged) {
        destinationRows.add(entry.toDestinationCompanion());
        tagCompanionRows.addAll(entry.toTagCompanions());
        edgeCompanionRows.addAll(entry.toEdgeCompanions());
      }

      await database.replaceCatalog(
        destinationRows: destinationRows,
        tagRows: tagCompanionRows,
        edgeRows: edgeCompanionRows,
        syncedAt: syncedAt,
      );
      await database.setDemoMode(false);

      return SyncResult(
        success: true,
        message: 'Sinkronisasi berhasil: ${changedEntries.length} perubahan.',
        syncedAt: syncedAt,
        changed: changedEntries.length,
      );
    } catch (error, stack) {
      AppLogger.error('Sinkronisasi gagal', error, stack, source: 'sync');
      // Detail teknis sengaja tidak diteruskan ke UI: dapat memuat endpoint
      // atau nilai konfigurasi sensitif. Data lokal tetap dipakai.
      return const SyncResult(
        success: false,
        message: 'Sinkronisasi gagal. Data lokal tetap dipakai.',
      );
    }
  }
}
