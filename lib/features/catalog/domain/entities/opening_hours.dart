/// Rentang waktu dalam menit sejak tengah malam.
class TimeRange {
  final int startMinute;
  final int endMinute;

  const TimeRange(this.startMinute, this.endMinute);

  bool contains(int minute) => minute >= startMinute && minute < endMinute;

  int get length => endMinute - startMinute;

  @override
  String toString() => '$startMinute-$endMinute';
}

/// Jam buka per hari. Key memakai [DateTime.weekday]: 1 = Senin, 7 = Minggu.
///
/// Peta kosong berarti jam buka belum terverifikasi. Ini berbeda dengan
/// "buka 24 jam" dan harus ditampilkan berbeda di antarmuka.
class OpeningHours {
  final Map<int, List<TimeRange>> byWeekday;

  const OpeningHours(this.byWeekday);

  factory OpeningHours.empty() => const OpeningHours({});

  factory OpeningHours.daily(int startMinute, int endMinute) {
    return OpeningHours({
      for (var day = 1; day <= 7; day++)
        day: [TimeRange(startMinute, endMinute)],
    });
  }

  bool get isKnown => byWeekday.isNotEmpty;

  List<TimeRange> rangesFor(int weekday) => byWeekday[weekday] ?? const [];

  bool isOpenAt(DateTime dateTime) {
    final minute = dateTime.hour * 60 + dateTime.minute;
    return rangesFor(dateTime.weekday).any((range) => range.contains(minute));
  }

  /// Mengembalikan menit mulai terawal di hari [date] yang memuat seluruh
  /// durasi kunjungan, atau `null` jika tidak ada slot yang memenuhi.
  int? earliestSlot({
    required DateTime date,
    required int durationMinutes,
    required int earliestMinute,
    required int latestMinute,
  }) {
    if (!isKnown) return earliestMinute;
    if (durationMinutes <= 0) return earliestMinute;

    for (final range in rangesFor(date.weekday)) {
      final start = range.startMinute > earliestMinute
          ? range.startMinute
          : earliestMinute;
      final end = range.endMinute < latestMinute
          ? range.endMinute
          : latestMinute;
      if (end - start >= durationMinutes) return start;
    }
    return null;
  }

  bool fits({
    required DateTime date,
    required int durationMinutes,
    required int earliestMinute,
    required int latestMinute,
  }) {
    return earliestSlot(
          date: date,
          durationMinutes: durationMinutes,
          earliestMinute: earliestMinute,
          latestMinute: latestMinute,
        ) !=
        null;
  }
}
