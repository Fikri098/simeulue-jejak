import 'package:drift/drift.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';

import 'catalog_enum_parsers.dart';
import 'catalog_json_parsers.dart';

/// Edge perjalanan dalam bentuk Data Transfer Object, bebas dari Drift/Supabase.
class TravelEdgeEntry {
  final String fromId;
  final String toId;
  final TransportMode mode;
  final int durationMin;
  final double distanceKm;
  final DateTime? verifiedAt;
  final String? source;
  final String? notes;

  const TravelEdgeEntry({
    required this.fromId,
    required this.toId,
    required this.mode,
    required this.durationMin,
    required this.distanceKm,
    this.verifiedAt,
    this.source,
    this.notes,
  });

  factory TravelEdgeEntry.fromJson(Map<String, dynamic> json) {
    return TravelEdgeEntry(
      fromId: requiredString(json, 'from_id'),
      toId: requiredString(json, 'to_id'),
      mode: parseTransportMode(requiredString(json, 'mode')),
      durationMin: requiredInt(json, 'duration_min'),
      distanceKm: requiredDouble(json, 'distance_km'),
      verifiedAt: optionalDateTime(json['verified_at']),
      source: optionalString(json, 'source'),
      notes: optionalString(json, 'notes'),
    );
  }

  factory TravelEdgeEntry.fromDatabaseRow(db.TravelEdge row) {
    return TravelEdgeEntry(
      fromId: row.fromId,
      toId: row.toId,
      mode: parseTransportMode(row.mode),
      durationMin: row.durationMin,
      distanceKm: row.distanceKm,
      verifiedAt: row.verifiedAt,
      source: row.source,
      notes: row.notes,
    );
  }

  db.TravelEdgesCompanion toCompanion() => db.TravelEdgesCompanion.insert(
    fromId: fromId,
    toId: toId,
    mode: transportModeToDb(mode),
    durationMin: durationMin,
    distanceKm: distanceKm,
    verifiedAt: Value(verifiedAt),
    source: Value(source),
    notes: Value(notes),
  );
}
