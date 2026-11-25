import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart'
    show TransportMode;
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';

void main() {
  test('TC-02 preferensi tersimpan per profil (save → load)', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    final repository = ProfileRepository(database);

    final profile = await repository.ensureProfile();
    const prefs = UserPreferences(
      interests: {'alam', 'pantai'},
      availableMinutesPerDay: 240,
      transportMode: TransportMode.mobil,
      needsAccessibility: true,
      startPoint: LatLng(-2.5, 96.0),
      activeStartMinute: 480,
      activeEndMinute: 1080,
    );

    await repository.savePreferences(profile.id, prefs, 1.15);
    final snapshot = await repository.loadPreferences();

    expect(snapshot.fontScale, 1.15);
    expect(snapshot.preferences.availableMinutesPerDay, 240);
    expect(snapshot.preferences.transportMode, TransportMode.mobil);
    expect(snapshot.preferences.needsAccessibility, isTrue);
    expect(snapshot.preferences.startPoint.latitude, -2.5);
    expect(snapshot.preferences.activeStartMinute, 480);
    expect(snapshot.preferences.activeEndMinute, 1080);
    expect(snapshot.preferences.interests, containsAll(['alam', 'pantai']));

    await database.close();
  });
}
