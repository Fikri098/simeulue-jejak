import '../../../../core/geo/lat_lng.dart';
import '../../../catalog/domain/entities/destination.dart';

/// Preferensi pengguna yang dipakai rekomendasi dan itinerary.
class UserPreferences {
  final Set<String> interests;
  final int availableMinutesPerDay;
  final TransportMode transportMode;
  final bool needsAccessibility;
  final LatLng startPoint;
  final int activeStartMinute;
  final int activeEndMinute;
  final Set<String> savedDestinationIds;
  final Set<String> outdatedReportIds;

  const UserPreferences({
    this.interests = const <String>{},
    this.availableMinutesPerDay = 480,
    this.transportMode = TransportMode.motor,
    this.needsAccessibility = false,
    this.startPoint = LatLng.origin,
    this.activeStartMinute = 8 * 60,
    this.activeEndMinute = 17 * 60,
    this.savedDestinationIds = const <String>{},
    this.outdatedReportIds = const <String>{},
  });

  Set<String> get normalizedInterests =>
      interests.map((item) => item.trim().toLowerCase()).toSet();

  bool get hasValidWindow =>
      activeStartMinute >= 0 &&
      activeEndMinute <= 24 * 60 &&
      activeEndMinute > activeStartMinute;
}
