import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/core/security/pin_hasher.dart';
import 'package:simeulue_jejak/features/catalog/data/mappers/catalog_mappers.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';

class LocalProfile {
  final String id;
  final String displayName;
  final String? pinHash;
  final String? pinSalt;

  const LocalProfile({
    required this.id,
    required this.displayName,
    this.pinHash,
    this.pinSalt,
  });

  bool get hasPin => pinHash != null && pinSalt != null;
}

class PreferencesSnapshot {
  final UserPreferences preferences;
  final double fontScale;

  const PreferencesSnapshot({
    required this.preferences,
    required this.fontScale,
  });
}

class ProfileRepository {
  ProfileRepository(this._db);

  final db.AppDatabase _db;
  final PinHasher _pinHasher = const PinHasher();

  Future<LocalProfile> ensureProfile() async {
    final rows = await (_db.select(_db.profiles)..limit(1)).get();
    if (rows.isNotEmpty) {
      final row = rows.first;
      return LocalProfile(
        id: row.id,
        displayName: row.displayName,
        pinHash: row.pinHash,
        pinSalt: row.pinSalt,
      );
    }

    final id = _newId();
    await _db
        .into(_db.profiles)
        .insert(
          db.ProfilesCompanion.insert(
            id: id,
            displayName: 'Pengunjung',
            createdAt: DateTime.now().toUtc(),
          ),
        );
    return LocalProfile(id: id, displayName: 'Pengunjung');
  }

  Future<LocalProfile> loadProfile() => ensureProfile();

  Future<PreferencesSnapshot> loadPreferences() async {
    final profile = await ensureProfile();
    final rows = await (_db.select(
      _db.preferences,
    )..where((row) => row.profileId.equals(profile.id))).get();
    if (rows.isEmpty) {
      const defaults = UserPreferences();
      await savePreferences(profile.id, defaults, 1.0);
      return const PreferencesSnapshot(preferences: defaults, fontScale: 1.0);
    }

    final row = rows.first;
    final interests = db.parseJsonStringList(row.interestsJson);
    final preferences = UserPreferences(
      interests: interests.toSet(),
      availableMinutesPerDay: row.availableMinutesPerDay,
      transportMode: parseTransportMode(row.transportMode),
      needsAccessibility: row.needsAccessibility,
      startPoint: LatLng(row.startLatitude, row.startLongitude),
      activeStartMinute: row.activeStartMinute,
      activeEndMinute: row.activeEndMinute,
    );
    return PreferencesSnapshot(
      preferences: preferences,
      fontScale: row.fontScale,
    );
  }

  Future<void> savePreferences(
    String profileId,
    UserPreferences preferences,
    double fontScale,
  ) async {
    await _db
        .into(_db.preferences)
        .insert(
          db.PreferencesCompanion.insert(
            profileId: profileId,
            interestsJson: Value(
              jsonEncode(preferences.normalizedInterests.toList()),
            ),
            availableMinutesPerDay: Value(preferences.availableMinutesPerDay),
            transportMode: Value(transportModeToDb(preferences.transportMode)),
            needsAccessibility: Value(preferences.needsAccessibility),
            startLatitude: Value(preferences.startPoint.latitude),
            startLongitude: Value(preferences.startPoint.longitude),
            activeStartMinute: Value(preferences.activeStartMinute),
            activeEndMinute: Value(preferences.activeEndMinute),
            fontScale: Value(fontScale),
            updatedAt: DateTime.now().toUtc(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> setDisplayName(String profileId, String displayName) async {
    await (_db.update(_db.profiles)..where((row) => row.id.equals(profileId)))
        .write(db.ProfilesCompanion(displayName: Value(displayName)));
  }

  Future<void> setPin(String profileId, String pin) async {
    final result = _pinHasher.hash(pin);
    await (_db.update(
      _db.profiles,
    )..where((row) => row.id.equals(profileId))).write(
      db.ProfilesCompanion(
        pinHash: Value(result.hash),
        pinSalt: Value(result.salt),
      ),
    );
  }

  Future<void> clearPin(String profileId) async {
    await (_db.update(
      _db.profiles,
    )..where((row) => row.id.equals(profileId))).write(
      const db.ProfilesCompanion(pinHash: Value(null), pinSalt: Value(null)),
    );
  }

  Future<bool> verifyPin(String profileId, String pin) async {
    final rows = await (_db.select(
      _db.profiles,
    )..where((row) => row.id.equals(profileId))).get();
    if (rows.isEmpty) return false;
    final row = rows.first;
    if (row.pinHash == null || row.pinSalt == null) return true;
    return _pinHasher.verify(pin, row.pinHash!, row.pinSalt!);
  }

  Future<bool> hasPin(String profileId) async {
    final rows = await (_db.select(
      _db.profiles,
    )..where((row) => row.id.equals(profileId))).get();
    return rows.isNotEmpty && rows.first.pinHash != null;
  }

  /// Menghapus data pribadi lokal sambil mempertahankan konten publik.
  ///
  /// Profil sengaja tetap ada agar aplikasi tidak perlu membuat identitas baru
  /// setiap kali data dihapus. Katalog, cache peta, dan catatan persetujuan
  /// kebijakan tidak tersentuh.
  Future<void> deletePersonalData(String profileId) async {
    await _db.transaction(() async {
      final itineraryRows = await (_db.select(
        _db.itineraries,
      )..where((row) => row.profileId.equals(profileId))).get();
      final itineraryIds = itineraryRows.map((row) => row.id).toList();
      if (itineraryIds.isNotEmpty) {
        await (_db.delete(
          _db.itineraryItems,
        )..where((row) => row.itineraryId.isIn(itineraryIds))).go();
      }
      await (_db.delete(
        _db.itineraries,
      )..where((row) => row.profileId.equals(profileId))).go();
      await (_db.delete(
        _db.feedback,
      )..where((row) => row.profileId.equals(profileId))).go();
      await (_db.delete(
        _db.preferences,
      )..where((row) => row.profileId.equals(profileId))).go();
      await (_db.update(
        _db.profiles,
      )..where((row) => row.id.equals(profileId))).write(
        const db.ProfilesCompanion(
          displayName: Value('Pengunjung'),
          pinHash: Value(null),
          pinSalt: Value(null),
        ),
      );
    });
  }

  String _newId() => 'profile-${DateTime.now().microsecondsSinceEpoch}';
}
