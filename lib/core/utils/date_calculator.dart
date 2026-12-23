import '../constants/app_constants.dart';

/// Independent total remaining units across the five display units.
class CountdownBreakdown {
  const CountdownBreakdown({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.hours,
  });

  static const CountdownBreakdown zero = CountdownBreakdown(
    years: 0,
    months: 0,
    weeks: 0,
    days: 0,
    hours: 0,
  );

  final int years;
  final int months;
  final int weeks;
  final int days;
  final int hours;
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

  /// Computes independent total remaining units from [now] until [targetDate].
  ///
  /// Years and months use calendar-aware calculations; weeks, days, and hours
  /// use exact elapsed duration. Each unit represents the total remaining
  /// amount in that unit (not decomposed).
  /// Returns [CountdownBreakdown.zero] when [targetDate] is not in the future.
  static CountdownBreakdown calculateBreakdown({
    required DateTime now,
    required DateTime targetDate,
  }) {
    if (!targetDate.isAfter(now)) {
      return CountdownBreakdown.zero;
    }

    var years = targetDate.year - now.year;
    if (_addYearsClamped(now, years).isAfter(targetDate)) {
      years -= 1;
    }
    if (years < 0) years = 0;

    var months =
        (targetDate.year - now.year) * 12 + (targetDate.month - now.month);
    if (_addMonthsClamped(now, months).isAfter(targetDate)) {
      months -= 1;
    }
    if (months < 0) months = 0;

    final elapsed = targetDate.difference(now);
    if (elapsed.isNegative) {
      return CountdownBreakdown(
        years: years,
        months: months,
        weeks: 0,
        days: 0,
        hours: 0,
      );
    }

    return CountdownBreakdown(
      years: years,
      months: months,
      weeks: elapsed.inDays ~/ 7,
      days: elapsed.inDays,
      hours: elapsed.inHours,
    );
  }

  static DateTime _addYearsClamped(DateTime dt, int years) {
    final targetYear = dt.year + years;
    final maxDay = DateTime(targetYear, dt.month + 1, 0).day;
    final safeDay = dt.day > maxDay ? maxDay : dt.day;
    return DateTime(
      targetYear,
      dt.month,
      safeDay,
      dt.hour,
      dt.minute,
      dt.second,
      dt.millisecond,
      dt.microsecond,
    );
  }

  static DateTime _addMonthsClamped(DateTime dt, int months) {
    final totalMonths = dt.year * 12 + (dt.month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final safeDay = dt.day > maxDay ? maxDay : dt.day;
    return DateTime(
      targetYear,
      targetMonth,
      safeDay,
      dt.hour,
      dt.minute,
      dt.second,
      dt.millisecond,
      dt.microsecond,
    );
  }

  /// Computes completed age in whole years from [birthDate] as of [now].
  static int calculateAge({
    required DateTime birthDate,
    required DateTime now,
  }) {
    if (now.isBefore(birthDate)) return 0;
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age -= 1;
    }
    return age < 0 ? 0 : age;
  }

  /// Formats [dateTime] in either 24-hour or 12-hour format.
  static String formatDateTime(
    DateTime dateTime, {
    required bool use24HourFormat,
  }) {
    final y = dateTime.year.toString().padLeft(4, '0');
    final m = dateTime.month.toString().padLeft(2, '0');
    final d = dateTime.day.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');

    if (use24HourFormat) {
      final hh = dateTime.hour.toString().padLeft(2, '0');
      return '$y-$m-$d  $hh:$mm';
    }

    final isPm = dateTime.hour >= 12;
    final hour12 = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final hh = hour12.toString().padLeft(2, '0');
    return '$y-$m-$d  $hh:$mm ${isPm ? 'PM' : 'AM'}';
  }

  /// Formats a unit value using compact K/M/B/T notation for values >= 1,000,
  /// and optional zero-padding for smaller values.
  static String formatUnitValue(int value, {required bool zeroPad}) {
    final safe = value < 0 ? 0 : value;
    if (safe >= 1000) {
      return formatCompactNumber(safe);
    }
    return zeroPad ? safe.toString().padLeft(2, '0') : '$safe';
  }

  /// Formats [value] >= 1,000 using K, M, B, or T suffixes with up to 2 decimal
  /// places and trailing zeros removed.
  static String formatCompactNumber(int value) {
    final safe = value < 0 ? 0 : value;
    if (safe < 1000) return '$safe';

    const thresholds = [
      (divisor: 1000000000000, suffix: 'T'),
      (divisor: 1000000000, suffix: 'B'),
      (divisor: 1000000, suffix: 'M'),
      (divisor: 1000, suffix: 'K'),
    ];

    for (var i = 0; i < thresholds.length; i++) {
      final entry = thresholds[i];
      if (safe >= entry.divisor) {
        final scaled = safe / entry.divisor;
        // If rounding to 2 decimals pushes scaled to 1000.00, promote to next suffix.
        if (scaled >= 999.995 && i > 0) {
          final next = thresholds[i - 1];
          final promoted = (safe / next.divisor).toStringAsFixed(2);
          return '${_trimTrailingZeros(promoted)}${next.suffix}';
        }
        return '${_trimTrailingZeros(scaled.toStringAsFixed(2))}${entry.suffix}';
      }
    }
    return '$safe';
  }

  static String _trimTrailingZeros(String formatted) {
    if (!formatted.contains('.')) return formatted;
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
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
