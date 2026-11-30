import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/privacy/privacy_repository.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';

void main() {
  test(
    'FC-03 hapus data pribadi mempertahankan konten publik dan persetujuan',
    () async {
      final database = db.AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = ProfileRepository(database);
      final profile = await repository.ensureProfile();
      final now = DateTime.utc(2026, 10, 15);

      await repository.setDisplayName(profile.id, 'Nama Uji');
      await repository.setPin(profile.id, '1234');
      await repository.savePreferences(
        profile.id,
        const UserPreferences(interests: {'alam'}),
        1.15,
      );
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
              updatedAt: now,
            ),
          );
      await database
          .into(database.itineraries)
          .insert(
            db.ItinerariesCompanion.insert(
              id: 'it-1',
              profileId: profile.id,
              title: 'Rencana Uji',
              createdAt: now,
            ),
          );
      await database
          .into(database.itineraryItems)
          .insert(
            db.ItineraryItemsCompanion.insert(
              id: 'item-1',
              itineraryId: 'it-1',
              destinationId: 'd1',
              dayIndex: 0,
              orderIndex: 0,
            ),
          );
      await database
          .into(database.feedback)
          .insert(
            db.FeedbackCompanion.insert(
              id: 'fb-1',
              profileId: profile.id,
              destinationId: 'd1',
              type: 'usang',
              createdAt: now,
            ),
          );
      await database
          .into(database.offlineRegions)
          .insert(
            db.OfflineRegionsCompanion.insert(
              id: 'region-1',
              name: 'Region Uji',
              boundsJson: '{}',
              zoomMin: 10,
              zoomMax: 14,
            ),
          );
      final privacyRepository = PrivacyRepository(database);
      await privacyRepository.accept(privacyPolicyVersion);

      await repository.deletePersonalData(profile.id);

      expect(await database.select(database.preferences).get(), isEmpty);
      expect(await database.select(database.itineraries).get(), isEmpty);
      expect(await database.select(database.itineraryItems).get(), isEmpty);
      expect(await database.select(database.feedback).get(), isEmpty);

      final updated = await repository.loadProfile();
      expect(updated.displayName, 'Pengunjung');
      expect(updated.hasPin, isFalse);
      expect(await repository.hasPin(profile.id), isFalse);

      expect(await database.select(database.destinations).get(), hasLength(1));
      expect(
        await database.select(database.offlineRegions).get(),
        hasLength(1),
      );
      expect(await privacyRepository.hasAccepted(privacyPolicyVersion), isTrue);
    },
  );
}
