import '../../../../core/geo/lat_lng.dart';
import '../../../catalog/domain/entities/destination.dart';
import '../entities/itinerary_plan.dart';
export '../entities/itinerary_plan.dart';

/// Penyusun itinerary deterministik.
///
/// Strategi:
/// 1. Tempatkan item yang dikunci pengguna lebih dulu.
/// 2. Isi sisa slot dengan kandidat berperingkat memakai greedy insertion.
/// 3. Perbaiki urutan lokal di segmen antar item terkunci untuk mengurangi
///    total waktu tempuh.
class ItineraryPlanner {
  static const String _startId = '__start__';
  static const String _endId = '__end__';

  ItineraryPlan build(ItineraryRequest request) {
    final violations = <String>[];

    if (request.dayCount < 1) {
      violations.add('Jumlah hari harus minimal 1');
    }
    if (request.activeEndMinute <= request.activeStartMinute) {
      violations.add('Jam aktif tidak valid');
    }
    if (request.maxStopsPerDay < 1) {
      violations.add('Maksimal kunjungan per hari harus minimal 1');
    }

    final days = request.dayCount < 1 ? 1 : request.dayCount;
    final perDay = List<List<PlannedStop>>.generate(
      days,
      (_) => <PlannedStop>[],
    );
    final byId = <String, Destination>{
      for (final destination in request.rankedCandidates)
        destination.id: destination,
    };
    final scheduledIds = <String>{};

    // 1. Item terkunci diprioritaskan.
    for (final id in request.pinnedDestinationIds) {
      final destination = byId[id];
      if (destination == null || !destination.isRecommendable) {
        violations.add('Destinasi terkunci tidak ditemukan: $id');
        continue;
      }

      var placed = false;
      for (var day = 0; day < days; day++) {
        if (perDay[day].length >= request.maxStopsPerDay) continue;
        final placement = _tryPlace(
          destination: destination,
          day: day,
          perDay: perDay,
          byId: byId,
          request: request,
        );
        if (placement == null) continue;
        perDay[day].add(
          PlannedStop(
            destinationId: destination.id,
            dayIndex: day,
            startMinute: placement.startMinute,
            endMinute: placement.endMinute,
            locked: true,
          ),
        );
        scheduledIds.add(destination.id);
        placed = true;
        break;
      }
      if (!placed) {
        violations.add('Destinasi terkunci tidak dapat dijadwalkan: $id');
      }
    }

    // 2. Greedy insertion mengikuti urutan peringkat.
    for (final destination in request.rankedCandidates) {
      if (scheduledIds.contains(destination.id) ||
          !destination.isRecommendable) {
        continue;
      }

      for (var day = 0; day < days; day++) {
        if (perDay[day].length >= request.maxStopsPerDay) continue;
        final placement = _tryPlace(
          destination: destination,
          day: day,
          perDay: perDay,
          byId: byId,
          request: request,
        );
        if (placement == null) continue;
        perDay[day].add(
          PlannedStop(
            destinationId: destination.id,
            dayIndex: day,
            startMinute: placement.startMinute,
            endMinute: placement.endMinute,
          ),
        );
        scheduledIds.add(destination.id);
        break;
      }
    }

    // 3. Perbaikan lokal per hari.
    final optimizedDays = List<List<PlannedStop>>.generate(
      days,
      (day) => _optimizeDay(
        dayStops: perDay[day],
        day: day,
        byId: byId,
        request: request,
      ),
    );

    final stops = <PlannedStop>[
      for (var day = 0; day < days; day++) ...optimizedDays[day],
    ];

    final travelByDay = <int, int>{};
    for (var day = 0; day < days; day++) {
      final dailyStops = optimizedDays[day];
      if (dailyStops.isEmpty) {
        travelByDay[day] = 0;
        continue;
      }

      var position = request.startPoint;
      var positionId = _startId;
      var total = 0;
      for (final stop in dailyStops) {
        final destination = byId[stop.destinationId];
        if (destination?.location == null) continue;
        total += request.graph.estimateMinutes(
          fromId: positionId,
          toId: destination!.id,
          fromLocation: position,
          toLocation: destination.location!,
          mode: request.transportMode,
        );
        position = destination.location!;
        positionId = destination.id;
      }

      final endPoint = request.endPoint;
      if (day == days - 1 && endPoint != null) {
        final toEnd = request.graph.estimateMinutes(
          fromId: positionId,
          toId: _endId,
          fromLocation: position,
          toLocation: endPoint,
          mode: request.transportMode,
        );
        total += toEnd;
        final lastEnd = dailyStops.last.endMinute + toEnd;
        if (lastEnd > request.activeEndMinute) {
          violations.add('Kembali ke titik akhir melewati jam aktif');
        }
      }

      travelByDay[day] = total;
    }

    return ItineraryPlan(
      stops: stops,
      travelMinutesByDay: travelByDay,
      violations: violations,
    );
  }

  _Placement? _tryPlace({
    required Destination destination,
    required int day,
    required List<List<PlannedStop>> perDay,
    required Map<String, Destination> byId,
    required ItineraryRequest request,
  }) {
    if (destination.location == null) return null;

    final last = perDay[day].isEmpty ? null : perDay[day].last;
    LatLng fromLocation = request.startPoint;
    String fromId = _startId;
    var currentMinute = request.activeStartMinute;

    if (last != null) {
      final previous = byId[last.destinationId];
      if (previous?.location == null) return null;
      fromLocation = previous!.location!;
      fromId = previous.id;
      currentMinute = last.endMinute + request.restMinutes;
    }

    final travel = request.graph.estimateMinutes(
      fromId: fromId,
      toId: destination.id,
      fromLocation: fromLocation,
      toLocation: destination.location!,
      mode: request.transportMode,
    );
    final arrival = currentMinute + travel;
    final date = request.referenceDate.add(Duration(days: day));
    final slot = destination.openingHours.earliestSlot(
      date: date,
      durationMinutes: destination.typicalVisitMinutes,
      earliestMinute: arrival,
      latestMinute: request.activeEndMinute,
    );
    if (slot == null) return null;

    final end = slot + destination.typicalVisitMinutes;
    if (end > request.activeEndMinute) return null;
    return _Placement(slot, end);
  }

  List<PlannedStop> _optimizeDay({
    required List<PlannedStop> dayStops,
    required int day,
    required Map<String, Destination> byId,
    required ItineraryRequest request,
  }) {
    if (dayStops.length < 2) return List.of(dayStops);

    final result = <PlannedStop>[];
    var segment = <PlannedStop>[];
    var previousEndMinute = request.activeStartMinute;
    LatLng segmentStartLocation = request.startPoint;
    var segmentStartId = _startId;

    void flushSegment(int nextStartMinute) {
      if (segment.isEmpty) return;
      final optimized = _optimizeSegment(
        segment: segment,
        day: day,
        byId: byId,
        request: request,
        startLocation: segmentStartLocation,
        startId: segmentStartId,
        earliestMinute: previousEndMinute,
        latestMinute: nextStartMinute,
      );
      result.addAll(optimized.stops);
      if (optimized.stops.isNotEmpty) {
        previousEndMinute = optimized.stops.last.endMinute;
        final lastDestination = byId[optimized.stops.last.destinationId];
        if (lastDestination?.location != null) {
          segmentStartLocation = lastDestination!.location!;
          segmentStartId = lastDestination.id;
        }
      }
      segment = <PlannedStop>[];
    }

    for (final stop in dayStops) {
      if (stop.locked) {
        flushSegment(stop.startMinute);
        result.add(stop);
        previousEndMinute = stop.endMinute;
        final destination = byId[stop.destinationId];
        if (destination?.location != null) {
          segmentStartLocation = destination!.location!;
          segmentStartId = destination.id;
        }
      } else {
        segment.add(stop);
      }
    }
    flushSegment(request.activeEndMinute);

    return result;
  }

  _SegmentResult _optimizeSegment({
    required List<PlannedStop> segment,
    required int day,
    required Map<String, Destination> byId,
    required ItineraryRequest request,
    required LatLng startLocation,
    required String startId,
    required int earliestMinute,
    required int latestMinute,
  }) {
    final original = _scheduleSequence(
      sequence: segment,
      day: day,
      byId: byId,
      request: request,
      startLocation: startLocation,
      startId: startId,
      earliestMinute: earliestMinute,
      latestMinute: latestMinute,
    );

    if (segment.length < 2 || segment.length > 5 || original == null) {
      return original ?? _SegmentResult(segment, 0);
    }

    var best = original;
    final permutations = _permutations(segment);
    for (final candidate in permutations) {
      final scheduled = _scheduleSequence(
        sequence: candidate,
        day: day,
        byId: byId,
        request: request,
        startLocation: startLocation,
        startId: startId,
        earliestMinute: earliestMinute,
        latestMinute: latestMinute,
      );
      if (scheduled == null) continue;
      if (scheduled.totalTravel < best.totalTravel) best = scheduled;
    }
    return best;
  }

  _SegmentResult? _scheduleSequence({
    required List<PlannedStop> sequence,
    required int day,
    required Map<String, Destination> byId,
    required ItineraryRequest request,
    required LatLng startLocation,
    required String startId,
    required int earliestMinute,
    required int latestMinute,
  }) {
    var position = startLocation;
    var positionId = startId;
    var currentMinute = earliestMinute;
    var totalTravel = 0;
    final scheduled = <PlannedStop>[];
    final date = request.referenceDate.add(Duration(days: day));

    for (final stop in sequence) {
      final destination = byId[stop.destinationId];
      if (destination?.location == null) return null;

      final travel = request.graph.estimateMinutes(
        fromId: positionId,
        toId: destination!.id,
        fromLocation: position,
        toLocation: destination.location!,
        mode: request.transportMode,
      );
      totalTravel += travel;
      final arrival = currentMinute + travel;
      final slot = destination.openingHours.earliestSlot(
        date: date,
        durationMinutes: destination.typicalVisitMinutes,
        earliestMinute: arrival,
        latestMinute: latestMinute,
      );
      if (slot == null) return null;
      final end = slot + destination.typicalVisitMinutes;
      if (end > latestMinute) return null;

      scheduled.add(stop.copyWith(startMinute: slot, endMinute: end));
      currentMinute = end + request.restMinutes;
      position = destination.location!;
      positionId = destination.id;
    }

    return _SegmentResult(scheduled, totalTravel);
  }

  List<List<PlannedStop>> _permutations(List<PlannedStop> input) {
    if (input.length <= 1) return [List.of(input)];
    final result = <List<PlannedStop>>[];
    for (var i = 0; i < input.length; i++) {
      final rest = List<PlannedStop>.of(input)..removeAt(i);
      for (final tail in _permutations(rest)) {
        result.add([input[i], ...tail]);
      }
    }
    return result;
  }
}

class _Placement {
  final int startMinute;
  final int endMinute;

  const _Placement(this.startMinute, this.endMinute);
}

class _SegmentResult {
  final List<PlannedStop> stops;
  final int totalTravel;

  const _SegmentResult(this.stops, this.totalTravel);
}
