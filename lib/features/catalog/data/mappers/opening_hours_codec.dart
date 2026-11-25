import 'dart:convert';

import 'package:simeulue_jejak/features/catalog/domain/entities/opening_hours.dart';

OpeningHours parseOpeningHours(Object? raw) {
  if (raw == null) return OpeningHours.empty();
  final decoded = raw is String ? _decodeObject(raw) : raw;
  if (decoded is! Map) return OpeningHours.empty();

  final byWeekday = <int, List<TimeRange>>{};
  decoded.forEach((key, value) {
    final weekday = key is int ? key : int.tryParse(key.toString());
    if (weekday == null || weekday < 1 || weekday > 7 || value is! List) return;

    final ranges = <TimeRange>[];
    for (final item in value) {
      final parsed = _parseTimeRange(item);
      if (parsed != null) ranges.add(parsed);
    }
    if (ranges.isNotEmpty) byWeekday[weekday] = ranges;
  });
  return OpeningHours(byWeekday);
}

Map<String, dynamic> encodeOpeningHours(OpeningHours hours) {
  if (!hours.isKnown) return <String, dynamic>{};
  final result = <String, dynamic>{};
  for (var weekday = 1; weekday <= 7; weekday++) {
    final ranges = hours.rangesFor(weekday);
    if (ranges.isEmpty) continue;
    result['$weekday'] = [
      for (final range in ranges)
        <String, String>{
          'start': minuteToTime(range.startMinute),
          'end': minuteToTime(range.endMinute),
        },
    ];
  }
  return result;
}

Map<String, dynamic>? _decodeObject(String raw) {
  if (raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}

TimeRange? _parseTimeRange(Object? item) {
  if (item is Map) {
    final start = _parseMinute(item['start'] ?? item['start_minute']);
    final end = _parseMinute(item['end'] ?? item['end_minute']);
    if (start == null || end == null || end <= start) return null;
    return TimeRange(start, end);
  }
  if (item is List && item.length == 2) {
    final start = _parseMinute(item[0]);
    final end = _parseMinute(item[1]);
    if (start == null || end == null || end <= start) return null;
    return TimeRange(start, end);
  }
  return null;
}

int? _parseMinute(Object? value) {
  if (value is int) return value;
  if (value is String) {
    final text = value.trim();
    if (text.contains(':')) {
      final parts = text.split(':');
      if (parts.length != 2) return null;
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) return null;
      return hour * 60 + minute;
    }
    return int.tryParse(text);
  }
  return null;
}

String minuteToTime(int minutes) {
  final normalized = minutes.clamp(0, 1439);
  final hour = normalized ~/ 60;
  final minute = normalized % 60;
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
