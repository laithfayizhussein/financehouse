import 'package:injectable/injectable.dart';

/// Source of "now", injectable so tests can pin the date.
@lazySingleton
class AppClock {
  DateTime now() => DateTime.now();
}

/// Calendar helpers in the UAE time zone (UTC+4, no daylight saving).
///
/// Monthly limits run from the 1st 00:00 to the end of the month in UAE time,
/// whatever time zone the device is set to.
abstract final class UaeCalendar {
  static const Duration offset = Duration(hours: 4);

  /// Wall-clock time in the UAE for [instant], as a UTC `DateTime` whose
  /// fields (year, month, day, hour…) read as UAE local time.
  static DateTime toUae(DateTime instant) => instant.toUtc().add(offset);

  /// `yyyy-MM` key of the UAE month [instant] falls in, e.g. `2026-12`.
  static String monthKey(DateTime instant) {
    final uae = toUae(instant);
    return '${uae.year}-${uae.month.toString().padLeft(2, '0')}';
  }

  static bool isSameMonth(DateTime a, DateTime b) => monthKey(a) == monthKey(b);

  /// Instant the UAE month containing [instant] starts (1st, 00:00 UAE).
  static DateTime monthStart(DateTime instant) {
    final uae = toUae(instant);
    return DateTime.utc(uae.year, uae.month).subtract(offset);
  }

  /// UAE calendar date (as a date-only UTC value) when limits reset next.
  static DateTime nextResetDate(DateTime instant) {
    final uae = toUae(instant);
    return DateTime.utc(uae.year, uae.month + 1);
  }

  /// First day (UAE) of the month [monthsBack] months before [instant].
  static DateTime monthsAgo(DateTime instant, int monthsBack) {
    final uae = toUae(instant);
    return DateTime.utc(uae.year, uae.month - monthsBack);
  }

  /// `yyyy-MM` key of a date-only UAE value built by [monthsAgo].
  static String keyOfUaeDate(DateTime uaeDate) => '${uaeDate.year}-${uaeDate.month.toString().padLeft(2, '0')}';
}
