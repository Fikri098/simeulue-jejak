import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';

/// `createMigrator()` di Drift ditandai protected untuk pemakaian internal,
/// tetapi secara eksplisit juga `@visibleForTesting`. Satu ignore lokal di sini
/// lebih baik daripada mengendurkan analyzer untuk seluruh proyek.
Migrator _migratorFor(db.AppDatabase database) {
  // ignore: invalid_use_of_protected_member
  return database.createMigrator();
}

Future<void> _seedData(db.AppDatabase database) async {
  final now = DateTime.utc(2026, 1, 1);
  await database
      .into(database.profiles)
      .insert(
        db.ProfilesCompanion.insert(
          id: 'profil-uji',
          displayName: 'Profil Uji',
          createdAt: now,
        ),
      );
  await database
      .into(database.preferences)
      .insert(
        db.PreferencesCompanion.insert(profileId: 'profil-uji', updatedAt: now),
      );
  await database
      .into(database.destinations)
      .insert(DemoCatalog.entries().first.toDestinationCompanion());
  await database
      .into(database.itineraries)
      .insert(
        db.ItinerariesCompanion.insert(
          id: 'rencana-uji',
          profileId: 'profil-uji',
          title: 'Rencana Uji',
          createdAt: now,
        ),
      );
  await database
      .into(database.itineraryItems)
      .insert(
        db.ItineraryItemsCompanion.insert(
          id: 'item-uji',
          itineraryId: 'rencana-uji',
          destinationId: 'demo-01',
          dayIndex: 0,
          orderIndex: 0,
        ),
      );
  await database
      .into(database.feedback)
      .insert(
        db.FeedbackCompanion.insert(
          id: 'feedback-uji',
          profileId: 'profil-uji',
          destinationId: 'demo-01',
          type: 'usang',
          createdAt: now,
        ),
      );
}

Future<void> _expectUserDataIntact(db.AppDatabase database) async {
  expect(await database.select(database.preferences).get(), hasLength(1));
  expect(await database.select(database.itineraries).get(), hasLength(1));
  expect(await database.select(database.itineraryItems).get(), hasLength(1));
  expect(await database.select(database.feedback).get(), hasLength(1));
}

void main() {
  test(
    'migrasi 0 ke 1 membuat schema dan metadata awal secara idempoten',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await database.migration.onUpgrade(_migratorFor(database), 0, 1);

      final entities = (await database.select(database.syncMetadata).get())
          .map((row) => row.entity)
          .toList();
      expect(entities, contains('destinations'));
    },
  );

  test('migrasi 1 ke 1 adalah no-op dan mempertahankan data lokal', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await _seedData(database);
    await database.migration.onUpgrade(_migratorFor(database), 1, 1);

    await _expectUserDataIntact(database);
  });

  test('downgrade dan migrasi tanpa langkah eksplisit ditolak tanpa menghapus data', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await _seedData(database);

    await expectLater(
      database.migration.onUpgrade(_migratorFor(database), 2, 1),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.migration.onUpgrade(_migratorFor(database), 1, 2),
      throwsA(isA<StateError>()),
    );

    await _expectUserDataIntact(database);
  });
}
