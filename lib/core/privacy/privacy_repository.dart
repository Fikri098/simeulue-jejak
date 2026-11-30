import 'package:drift/drift.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;

/// Menyimpan catatan persetujuan kebijakan privasi.
///
/// Catatan disimpan sebagai pasangan kunci--waktu pada tabel metadata yang
/// sudah ada, sehingga tidak ada perubahan skema atau migrasi yang menyentuh
/// data pengguna. Kuncinya memakai versi teks kebijakan agar perubahan versi
/// dapat meminta persetujuan ulang tanpa menimpa catatan lama.
class PrivacyRepository {
  PrivacyRepository(this._db);

  final db.AppDatabase _db;

  static String consentKey(String version) => 'privacy_consent:$version';

  Future<bool> hasAccepted(String version) async {
    final rows = await (_db.select(
      _db.syncMetadata,
    )..where((row) => row.entity.equals(consentKey(version)))).get();
    return rows.isNotEmpty;
  }

  Future<void> accept(String version) async {
    await _db
        .into(_db.syncMetadata)
        .insert(
          db.SyncMetadataCompanion.insert(
            entity: consentKey(version),
            lastSyncedAt: DateTime.now().toUtc(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> clear() async {
    await (_db.delete(
      _db.syncMetadata,
    )..where((row) => row.entity.like('privacy_consent:%'))).go();
  }
}
