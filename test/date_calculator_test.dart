import 'package:deadclock/core/constants/app_constants.dart';
import 'package:deadclock/core/utils/date_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateCalculator', () {
    test('calculateTargetDate adds lifespanYears to birthDate', () {
      final birthDate = DateTime(1995, 5, 10, 8, 30);
      final targetDate = DateCalculator.calculateTargetDate(
        birthDate: birthDate,
        lifespanYears: 80,
      );

      expect(targetDate, DateTime(2075, 5, 10, 8, 30));
    });

    test('calculateTargetDate clamps lifespanYears safely', () {
      final birthDate = DateTime(1995, 1, 1);

      expect(
        DateCalculator.calculateTargetDate(
          birthDate: birthDate,
          lifespanYears: 0,
        ),
        DateTime(1995 + AppConstants.minLifespanYears, 1, 1),
      );
      expect(
        DateCalculator.calculateTargetDate(
          birthDate: birthDate,
          lifespanYears: 999,
        ),
        DateTime(1995 + AppConstants.maxLifespanYears, 1, 1),
      );
    });

    test('calculateRemainingDuration returns positive duration before target', () {
      final now = DateTime(2026, 1, 1);
      final target = DateTime(2026, 1, 11);

      final remaining = DateCalculator.calculateRemainingDuration(
        now: now,
        targetDate: target,
      );

      expect(remaining, const Duration(days: 10));
    });

    test('calculateRemainingDuration returns zero when target is in the past', () {
      final now = DateTime(2026, 1, 11);
      final target = DateTime(2026, 1, 1);

      final remaining = DateCalculator.calculateRemainingDuration(
        now: now,
        targetDate: target,
      );

      expect(remaining, Duration.zero);
    });

    test('formatDays formats integers with thousands separators', () {
      expect(DateCalculator.formatDays(0), '0');
      expect(DateCalculator.formatDays(999), '999');
      expect(DateCalculator.formatDays(17540), '17,540');
    });

    test('formatSubDayTime formats HH:MM:SS remainder', () {
      expect(
        DateCalculator.formatSubDayTime(
          const Duration(days: 10, hours: 3, minutes: 5, seconds: 9),
        ),
        '03:05:09',
      );
      expect(DateCalculator.formatSubDayTime(const Duration(seconds: -5)), '00:00:00');
    });
  });
}
