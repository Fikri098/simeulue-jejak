import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';

void main() {
  test('TC-14 replaceCatalog bersifat atomik: kegagalan di tengah tidak mengubah metadata', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    await database.customStatement('PRAGMA foreign_keys = ON');
    final repository = CatalogRepository(database);

    // Seed awal (demo) agar ada metadata.
    await repository.seedDemo();
    final before = await repository.lastSyncedAt();
    expect(before, isNotNull);

    // Satu destinasi valid + tag yang merujuk destinasi tidak ada → pelanggaran FK.
    final dest = DemoCatalog.entries().first.toDestinationCompanion();
    final badTag = db.DestinationTagsCompanion.insert(
      destinationId: 'destinasi-tidak-ada',
      tag: 'pantai',
    );

    expect(
      () => database.replaceCatalog(
        destinationRows: [dest],
        tagRows: [badTag],
        edgeRows: const [],
        syncedAt: DateTime.now().toUtc(),
      ),
      throwsA(anything),
    );

    // Metadata tidak berubah (rollback).
    final after = await repository.lastSyncedAt();
    expect(after, equals(before));

    // Destinasi awal masih ada (rollback).
    final rows = await database.readCatalog();
    expect(rows, isNotEmpty);

    await database.close();
  });
}
