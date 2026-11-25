import '../../../../core/geo/lat_lng.dart';
import 'opening_hours.dart';

enum AccessStatus { terbuka, bermusim, perluPanduan, aksesTerbatas, ditutup }

enum TransportMode { motor, mobil, jalanKaki, kapal }

/// Entitas destinasi dalam lapisan domain. Tidak boleh mengimpor Flutter,
/// Drift, atau Supabase.
class Destination {
  final String id;
  final String name;
  final String description;
  final String category;
  final LatLng? location;
  final OpeningHours openingHours;
  final int typicalVisitMinutes;
  final Set<String> tags;
  final AccessStatus accessStatus;
  final int costLevel;
  final String? sourceNote;
  final DateTime? verifiedAt;

  const Destination({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.location,
    this.openingHours = const OpeningHours({}),
    this.typicalVisitMinutes = 60,
    this.tags = const <String>{},
    this.accessStatus = AccessStatus.terbuka,
    this.costLevel = 0,
    this.sourceNote,
    this.verifiedAt,
  });

  bool get hasVerifiedLocation => location != null && location!.isValid;

  bool get isRecommendable =>
      hasVerifiedLocation && accessStatus != AccessStatus.ditutup;

  Set<String> get normalizedTags =>
      tags.map((tag) => tag.trim().toLowerCase()).toSet();
}
