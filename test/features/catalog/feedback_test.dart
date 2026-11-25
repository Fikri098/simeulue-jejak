import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/features/catalog/data/repositories/catalog_repository.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';

void main() {
  test(
    'TC-16 feedback lokal: row feedback bertambah dengan synced = false',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      final catalogRepository = CatalogRepository(database);
      await catalogRepository.seedDemo();

      final profileRepository = ProfileRepository(database);
      final profile = await profileRepository.ensureProfile();

      final destinationId = DemoCatalog.entries().first.id;
      await catalogRepository.addFeedback(
        profileId: profile.id,
        destinationId: destinationId,
        type: 'outdated',
        note: 'jam buka berubah',
      );

      final rows = await database.select(database.feedback).get();
      expect(rows, hasLength(1));
      expect(rows.first.profileId, profile.id);
      expect(rows.first.destinationId, destinationId);
      expect(rows.first.type, 'outdated');
      expect(rows.first.synced, isFalse);

      await database.close();
    },
  );
}
