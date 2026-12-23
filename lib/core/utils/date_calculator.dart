import '../constants/app_constants.dart';

/// Calendar-based breakdown of remaining time into six display units.
class CountdownBreakdown {
  const CountdownBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  static const CountdownBreakdown zero = CountdownBreakdown(
    years: 0,
    months: 0,
    days: 0,
    hours: 0,
    minutes: 0,
    seconds: 0,
  );

  final int years;
  final int months;
  final int days;
  final int hours;
  final int minutes;
  final int seconds;
}

/// Pure date and lifespan calculation utilities, independent of UI.
///
/// Calculations represent a simple arithmetic estimate based on configured
/// sample values and are not a medically accurate prediction.
class DateCalculator {
  const DateCalculator._();

  /// Computes an estimated target date by adding [lifespanYears] to [birthDate].
  ///
  /// [lifespanYears] is clamped to [AppConstants.minLifespanYears]..
  /// [AppConstants.maxLifespanYears] to avoid invalid date ranges.
  static DateTime calculateTargetDate({
    required DateTime birthDate,
    required int lifespanYears,
  }) {
    final safeYears = lifespanYears.clamp(
      AppConstants.minLifespanYears,
      AppConstants.maxLifespanYears,
    );

    return DateTime(
      birthDate.year + safeYears,
      birthDate.month,
      birthDate.day,
      birthDate.hour,
      birthDate.minute,
      birthDate.second,
    );
  }

  /// Returns the remaining duration from [now] until [targetDate].
  ///
  /// Returns [Duration.zero] if [targetDate] is in the past or equal to [now].
  static Duration calculateRemainingDuration({
    required DateTime now,
    required DateTime targetDate,
  }) {
    final difference = targetDate.difference(now);
    return difference.isNegative ? Duration.zero : difference;
  }

  /// Computes a calendar-aware breakdown from [now] until [targetDate].
  ///
  /// Returns [CountdownBreakdown.zero] when [targetDate] is not in the future.
  static CountdownBreakdown calculateBreakdown({
    required DateTime now,
    required DateTime targetDate,
  }) {
    if (!targetDate.isAfter(now)) {
      return CountdownBreakdown.zero;
    }

    var years = targetDate.year - now.year;
    var months = targetDate.month - now.month;
    var days = targetDate.day - now.day;
    var hours = targetDate.hour - now.hour;
    var minutes = targetDate.minute - now.minute;
    var seconds = targetDate.second - now.second;

    if (seconds < 0) {
      seconds += 60;
      minutes -= 1;
    }
    if (minutes < 0) {
      minutes += 60;
      hours -= 1;
    }
    if (hours < 0) {
      hours += 24;
      days -= 1;
    }
    if (days < 0) {
      final daysInPrevMonth =
          DateTime(targetDate.year, targetDate.month, 0).day;
      days += daysInPrevMonth;
      months -= 1;
    }
    if (months < 0) {
      months += 12;
      years -= 1;
    }

    return CountdownBreakdown(
      years: years < 0 ? 0 : years,
      months: months < 0 ? 0 : months,
      days: days < 0 ? 0 : days,
      hours: hours < 0 ? 0 : hours,
      minutes: minutes < 0 ? 0 : minutes,
      seconds: seconds < 0 ? 0 : seconds,
    );
  }

  /// Formats a non-negative integer day count with thousands separators.
  static String formatDays(int days) {
    final safeDays = days < 0 ? 0 : days;
    final raw = safeDays.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final remainingDigits = raw.length - i;
      if (i > 0 && remainingDigits % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  /// Formats the sub-day portion of [duration] as `HH:MM:SS`.
  static String formatSubDayTime(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = (safe.inHours % 24).toString().padLeft(2, '0');
    final minutes = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
