import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/islamic/services/jamaat_time_rules.dart';

void main() {
  test('Jamaat timings validate their prayer period, not current time', () {
    expect(JamaatTimeRules.validPeriod('fajr', 258), true);
    expect(JamaatTimeRules.validPeriod('fajr', 1028), false);
    expect(JamaatTimeRules.validPeriod('dhuhr', 795), true);
  });
  test(
    'next Jamaat chooses earliest valid future time, not the first prayer label',
    () {
      final now = DateTime(2026, 10, 6, 9, 18);
      expect(
        JamaatTimeRules.nextPrayer({
          'fajr': '17:08',
          'dhuhr': '13:15',
          'asr': '14:08',
        }, now),
        'dhuhr',
      );
      expect(
        JamaatTimeRules.nextPrayer({
          'fajr': '17:08',
          'dhuhr': '09:15',
          'asr': '14:08',
        }, now),
        'asr',
      );
      expect(
        JamaatTimeRules.nextPrayer({'dhuhr': '15:00', 'asr': '14:08'}, now),
        'asr',
      );
    },
  );
  test(
    'Dhuhr advances to Asr at its saved time and no expired prayer reappears',
    () {
      final times = {
        'fajr': '04:18',
        'dhuhr': '13:15',
        'asr': '16:00',
        'isha': '20:00',
      };
      expect(
        JamaatTimeRules.nextPrayer(times, DateTime(2026, 10, 6, 13, 14)),
        'dhuhr',
      );
      expect(
        JamaatTimeRules.nextPrayer(times, DateTime(2026, 10, 6, 13, 15)),
        'asr',
      );
      expect(
        JamaatTimeRules.nextPrayer(times, DateTime(2026, 10, 6, 20)),
        null,
      );
    },
  );
  test(
    'AM/PM parsing preserves 12 AM and 12 PM and rejects malformed times',
    () {
      expect(JamaatTimeRules.parseMinutes('12:00 AM'), 0);
      expect(JamaatTimeRules.parseMinutes('12:00 PM'), 720);
      expect(JamaatTimeRules.parseMinutes('5:08 PM'), 1028);
      expect(JamaatTimeRules.parseMinutes('25:00'), null);
      expect(JamaatTimeRules.parseMinutes('5:99 AM'), null);
    },
  );
}
