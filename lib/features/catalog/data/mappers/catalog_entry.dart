import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';

import 'catalog_enum_parsers.dart';
import 'catalog_json_parsers.dart';
import 'opening_hours_codec.dart';
import 'travel_edge_entry.dart';

/// Satu destinasi lengkap dengan tag dan edge, dipakai oleh sync dan demo.
class CatalogEntry {
  final String id;
  final String slug;
  final String name;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final OpeningHours openingHours;
  final String? priceRange;
  final String? contact;
  final AccessStatus accessStatus;
  final String? sourceUrl;
  final String? sourceNote;
  final DateTime? verifiedAt;
  final int typicalVisitMinutes;
  final int version;
  final bool isActive;
  final DateTime updatedAt;
  final Set<String> tags;
  final List<TravelEdgeEntry> edges;

  const CatalogEntry({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.openingHours,
    required this.accessStatus,
    required this.updatedAt,
    this.priceRange,
    this.contact,
    this.sourceUrl,
    this.sourceNote,
    this.verifiedAt,
    this.typicalVisitMinutes = 60,
    this.version = 1,
    this.isActive = true,
    this.tags = const <String>{},
    this.edges = const <TravelEdgeEntry>[],
  });

  factory CatalogEntry.fromJson(
    Map<String, dynamic> json, {
    Set<String> tags = const <String>{},
    List<TravelEdgeEntry> edges = const <TravelEdgeEntry>[],
  }) {
    final latitude = requiredDouble(json, 'latitude');
    final longitude = requiredDouble(json, 'longitude');
    if (!LatLng(latitude, longitude).isValid) {
      throw const FormatException('Koordinat destinasi tidak valid');
    }

    return CatalogEntry(
      id: requiredString(json, 'id'),
      slug: requiredString(json, 'slug'),
      name: requiredString(json, 'name'),
      description: optionalString(json, 'description') ?? '',
      category: requiredString(json, 'category').toLowerCase(),
      latitude: latitude,
      longitude: longitude,
      openingHours: parseOpeningHours(json['opening_hours']),
      priceRange: optionalString(json, 'price_range'),
      contact: optionalString(json, 'contact'),
      accessStatus: parseAccessStatus(
        optionalString(json, 'access_status') ?? 'terbuka',
      ),
      sourceUrl: optionalString(json, 'source_url'),
      sourceNote: optionalString(json, 'source_note'),
      verifiedAt: optionalDateTime(json['verified_at']),
      typicalVisitMinutes: optionalInt(json, 'typical_visit_minutes') ?? 60,
      version: optionalInt(json, 'version') ?? 1,
      isActive: optionalBool(json, 'is_active') ?? true,
      updatedAt: requiredDateTime(json, 'updated_at'),
      tags: tags,
      edges: edges,
    );
  }

  factory CatalogEntry.fromDatabaseRow(
    db.Destination row, {
    required Set<String> tags,
    required List<TravelEdgeEntry> edges,
  }) {
    return CatalogEntry(
      id: row.id,
      slug: row.slug,
      name: row.name,
      description: row.description,
      category: row.category,
      latitude: row.latitude,
      longitude: row.longitude,
      openingHours: parseOpeningHours(row.openingHoursJson),
      priceRange: row.priceRange,
      contact: row.contact,
      accessStatus: parseAccessStatus(row.accessStatus),
      sourceUrl: row.sourceUrl,
      sourceNote: row.sourceNote,
      verifiedAt: row.verifiedAt,
      typicalVisitMinutes: row.typicalVisitMinutes,
      version: row.version,
      isActive: row.isActive,
      updatedAt: row.updatedAt,
      tags: tags,
      edges: edges,
    );
  }

  Destination toDomain() => Destination(
    id: id,
    name: name,
    description: description,
    category: category,
    location: LatLng(latitude, longitude),
    openingHours: openingHours,
    typicalVisitMinutes: typicalVisitMinutes > 0 ? typicalVisitMinutes : 60,
    tags: tags,
    accessStatus: accessStatus,
    costLevel: costLevelFromRange(priceRange),
    sourceNote: sourceNote ?? sourceUrl,
    verifiedAt: verifiedAt,
  );

  db.DestinationsCompanion toDestinationCompanion() {
    final encoded = encodeOpeningHours(openingHours);
    return db.DestinationsCompanion.insert(
      id: id,
      slug: slug,
      name: name,
      description: Value(description),
      category: category,
      latitude: latitude,
      longitude: longitude,
      openingHoursJson: Value(encoded.isEmpty ? null : json.encode(encoded)),
      priceRange: Value(priceRange),
      contact: Value(contact),
      accessStatus: Value(accessStatusToDb(accessStatus)),
      sourceUrl: Value(sourceUrl),
      sourceNote: Value(sourceNote),
      verifiedAt: Value(verifiedAt),
      typicalVisitMinutes: Value(typicalVisitMinutes),
      version: Value(version),
      isActive: Value(isActive),
      updatedAt: updatedAt.toUtc(),
    );
  }

  Iterable<db.DestinationTagsCompanion> toTagCompanions() => tags.map(
    (tag) => db.DestinationTagsCompanion.insert(
      destinationId: id,
      tag: tag.trim().toLowerCase(),
    ),
  );

  Iterable<db.TravelEdgesCompanion> toEdgeCompanions() =>
      edges.map((edge) => edge.toCompanion());
}
