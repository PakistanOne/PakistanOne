class JamaatTimeRules {
  static const defaultMinutes = {
    'fajr': 330,
    'dhuhr': 810,
    'asr': 960,
    'maghrib': 1080,
    'isha': 1200,
  };

  static bool validPeriod(String prayer, int minutes) =>
      minutes >= 0 &&
      minutes < 1440 &&
      (prayer != 'fajr' || minutes < 720) &&
      (prayer != 'dhuhr' || minutes >= 720);

  static bool correctingInvalidPeriod(String prayer, int? existing) =>
      existing != null && !validPeriod(prayer, existing);

  static bool lockedToday(String prayer, int? existing, int now) =>
      existing != null && validPeriod(prayer, existing) && existing <= now;

  static bool canSaveToday(
    String prayer,
    int minutes,
    int? existing,
    int now,
  ) =>
      validPeriod(prayer, minutes) &&
      !lockedToday(prayer, existing, now) &&
      (minutes > now || correctingInvalidPeriod(prayer, existing));

  static int? parseMinutes(String value) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$',
      caseSensitive: false,
    ).firstMatch(value.trim());
    if (match == null) return null;
    var hour = int.parse(match[1]!);
    final minute = int.parse(match[2]!);
    if (minute > 59) return null;
    final period = match[3]?.toUpperCase();
    if (period != null) {
      if (hour < 1 || hour > 12) return null;
      hour = hour % 12 + (period == 'PM' ? 12 : 0);
    } else if (hour > 23) {
      return null;
    }
    return hour * 60 + minute;
  }

  static String? nextPrayer(Map<String, dynamic> timings, DateTime now) {
    String? next;
    var earliest = 1440;
    for (final prayer in defaultMinutes.keys) {
      final minutes = parseMinutes(timings[prayer]?.toString() ?? '');
      if (minutes == null || !validPeriod(prayer, minutes)) continue;
      final at = DateTime(
        now.year,
        now.month,
        now.day,
        minutes ~/ 60,
        minutes % 60,
      );
      if (at.isAfter(now) && minutes < earliest) {
        next = prayer;
        earliest = minutes;
      }
    }
    return next;
  }
}
