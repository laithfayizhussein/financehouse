import 'package:financehouse/domain/rules/monthly_usage_calculator.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

UsageEntry entry(String id, num aed, DateTime at, {bool ok = true}) =>
    UsageEntry(beneficiaryId: id, amount: Money.aed(aed), createdAt: at, isSuccessful: ok);

void main() {
  group('MonthlyUsageCalculator (A1, A3, A4, A7)', () {
    final now = DateTime.utc(2026, 12, 21, 8);

    test('counts successful top-ups of this month only', () {
      final entries = [
        entry('a', 100, DateTime.utc(2026, 12, 5)),
        entry('a', 50, DateTime.utc(2026, 12, 6), ok: false),
        entry('a', 75, DateTime.utc(2026, 11, 20)),
        entry('b', 20, DateTime.utc(2026, 12, 10)),
      ];
      expect(MonthlyUsageCalculator.usedForBeneficiary(entries, 'a', now: now), Money.aed(100));
      expect(MonthlyUsageCalculator.usedInTotal(entries, now: now), Money.aed(120));
    });

    test('a new month resets usage, in UAE time (UTC+4)', () {
      // 30 Nov 21:00 UTC is already 1 Dec 01:00 in the UAE.
      final lateNovemberUtc = DateTime.utc(2026, 11, 30, 21);
      // 30 Nov 19:00 UTC is still 30 Nov 23:00 in the UAE.
      final stillNovember = DateTime.utc(2026, 11, 30, 19);
      final entries = [entry('a', 100, lateNovemberUtc), entry('a', 50, stillNovember)];

      expect(MonthlyUsageCalculator.usedForBeneficiary(entries, 'a', now: now), Money.aed(100));
      expect(UaeCalendar.monthKey(lateNovemberUtc), '2026-12');
      expect(UaeCalendar.monthKey(stillNovember), '2026-11');
    });

    test('on 1 January everything from December is gone', () {
      final firstOfJanuaryUae = DateTime.utc(2026, 12, 31, 20, 1); // 1 Jan 00:01 UAE
      final entries = [entry('a', 500, DateTime.utc(2026, 12, 31, 19, 59))];
      expect(MonthlyUsageCalculator.usedInTotal(entries, now: firstOfJanuaryUae), Money.zero);
    });

    test('next reset date', () {
      expect(UaeCalendar.nextResetDate(now), DateTime.utc(2027, 1, 1));
      expect(UaeCalendar.monthStart(now), DateTime.utc(2026, 11, 30, 20));
    });
  });
}
