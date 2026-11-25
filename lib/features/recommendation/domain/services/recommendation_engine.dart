import '../../../../core/geo/lat_lng.dart';
import '../../../catalog/domain/entities/destination.dart';
import '../../../profile/domain/entities/user_preferences.dart';

/// Bobot komponen skor. Didefinisikan sebagai konstanta agar dapat diuji
/// dan diubah tanpa menyentuh logika ranking.
class RecommendationWeights {
  final double interest;
  final double timeFeasibility;
  final double travelFit;
  final double access;
  final double feedback;

  const RecommendationWeights({
    this.interest = 0.35,
    this.timeFeasibility = 0.20,
    this.travelFit = 0.20,
    this.access = 0.15,
    this.feedback = 0.10,
  });

  double get total =>
      interest + timeFeasibility + travelFit + access + feedback;
}

/// Hasil rekomendasi yang dapat dijelaskan kepada pengguna.
class RecommendationResult {
  final Destination destination;
  final double score;
  final Map<String, double> components;
  final List<String> reasons;

  const RecommendationResult({
    required this.destination,
    required this.score,
    required this.components,
    required this.reasons,
  });
}

/// Kecepatan rata-rata untuk estimasi awal (km/jam).
///
/// Ini bukan data terverifikasi. Jika [TravelGraph] memiliki edge lapangan,
/// engine akan memakai nilai tersebut sebagai ganti estimasi ini.
double averageSpeedKmh(TransportMode mode) {
  switch (mode) {
    case TransportMode.motor:
      return 30;
    case TransportMode.mobil:
      return 35;
    case TransportMode.jalanKaki:
      return 5;
    case TransportMode.kapal:
      return 18;
  }
}

class RecommendationEngine {
  final RecommendationWeights weights;

  const RecommendationEngine({this.weights = const RecommendationWeights()});

  List<RecommendationResult> rank({
    required List<Destination> destinations,
    required UserPreferences preferences,
    DateTime? now,
    int limit = 10,
  }) {
    if (limit <= 0) return const <RecommendationResult>[];

    final reference = now ?? DateTime.now();
    final results = <RecommendationResult>[];

    for (final destination in destinations) {
      if (!destination.isRecommendable) continue;
      final location = destination.location;
      if (location == null) continue;

      final interest = _interestScore(destination, preferences);
      final time = _timeScore(destination, preferences, reference);
      final travel = _travelScore(location, preferences);
      final access = _accessScore(destination.accessStatus);
      final feedback = _feedbackScore(destination, preferences);

      final components = <String, double>{
        'interest': interest,
        'timeFeasibility': time,
        'travelFit': travel,
        'access': access,
        'feedback': feedback,
      };

      final score =
          (interest * weights.interest) +
          (time * weights.timeFeasibility) +
          (travel * weights.travelFit) +
          (access * weights.access) +
          (feedback * weights.feedback);

      final reasons = _buildReasons(
        destination: destination,
        components: components,
        travelMinutes: _estimatedTravelMinutes(location, preferences),
        preferences: preferences,
      );

      results.add(
        RecommendationResult(
          destination: destination,
          score: _clamp01(score),
          components: components,
          reasons: reasons,
        ),
      );
    }

    results.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.destination.name.compareTo(b.destination.name);
    });

    return results.take(limit).toList();
  }

  double _interestScore(Destination destination, UserPreferences preferences) {
    final interests = preferences.normalizedInterests;
    if (interests.isEmpty) return 0.5;

    final tags = destination.normalizedTags;
    final category = destination.category.trim().toLowerCase();
    var matches = 0;
    for (final interest in interests) {
      if (tags.contains(interest) || category == interest) matches++;
    }
    return _clamp01(matches / interests.length);
  }

  double _timeScore(
    Destination destination,
    UserPreferences preferences,
    DateTime now,
  ) {
    if (!destination.openingHours.isKnown) return 0.5;

    final slot = destination.openingHours.earliestSlot(
      date: now,
      durationMinutes: destination.typicalVisitMinutes,
      earliestMinute: preferences.activeStartMinute,
      latestMinute: preferences.activeEndMinute,
    );
    return slot == null ? 0.2 : 1.0;
  }

  double _travelScore(LatLng location, UserPreferences preferences) {
    final travelMinutes = _estimatedTravelMinutes(location, preferences);
    final budget = preferences.availableMinutesPerDay <= 0
        ? 1
        : preferences.availableMinutesPerDay;

    if (travelMinutes <= budget * 0.25) return 1.0;
    return _clamp01(1 - ((travelMinutes - budget * 0.25) / (budget * 0.75)));
  }

  double _accessScore(AccessStatus status) {
    switch (status) {
      case AccessStatus.terbuka:
        return 1.0;
      case AccessStatus.bermusim:
        return 0.7;
      case AccessStatus.perluPanduan:
        return 0.6;
      case AccessStatus.aksesTerbatas:
        return 0.3;
      case AccessStatus.ditutup:
        return 0.0;
    }
  }

  double _feedbackScore(Destination destination, UserPreferences preferences) {
    var score = 0.5;
    if (preferences.savedDestinationIds.contains(destination.id)) score += 0.5;
    if (preferences.outdatedReportIds.contains(destination.id)) score -= 0.5;
    return _clamp01(score);
  }

  double _estimatedTravelMinutes(LatLng location, UserPreferences preferences) {
    final distanceKm = haversineDistanceKm(preferences.startPoint, location);
    final speed = averageSpeedKmh(preferences.transportMode);
    return distanceKm / speed * 60;
  }

  List<String> _buildReasons({
    required Destination destination,
    required Map<String, double> components,
    required double travelMinutes,
    required UserPreferences preferences,
  }) {
    final reasons = <String>[];

    final interest = components['interest'] ?? 0;
    if (preferences.normalizedInterests.isEmpty) {
      reasons.add('Belum ada preferensi minat yang dipilih');
    } else if (interest >= 0.5) {
      reasons.add('Sesuai minat yang dipilih');
    } else {
      reasons.add('Kurang cocok dengan minat yang dipilih');
    }

    final travel = components['travelFit'] ?? 0;
    if (travel >= 0.8) {
      reasons.add('Estimasi ${travelMinutes.round()} menit dari titik awal');
    } else {
      reasons.add('Perjalanan relatif jauh (~${travelMinutes.round()} menit)');
    }

    final time = components['timeFeasibility'] ?? 0;
    if (!destination.openingHours.isKnown) {
      reasons.add('Jam buka belum terverifikasi');
    } else if (time >= 1) {
      reasons.add('Jadwal kunjungan memungkinkan');
    } else {
      reasons.add('Tidak cocok dengan jam aktif yang dipilih');
    }

    final access = components['access'] ?? 0;
    if (access < 0.6) {
      reasons.add('Perlu perhatian pada status akses');
    }

    if (preferences.needsAccessibility &&
        !destination.normalizedTags.contains('aksesibel')) {
      reasons.add('Data aksesibilitas belum tersedia');
    }

    return reasons.take(4).toList();
  }

  double _clamp01(double value) => value.clamp(0.0, 1.0).toDouble();
}
