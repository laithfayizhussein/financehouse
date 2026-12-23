import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// One past top-up, as far as usage limits care.
class UsageEntry {
  final String beneficiaryId;
  final Money amount;
  final DateTime createdAt;
  final bool isSuccessful;

  const UsageEntry({
    required this.beneficiaryId,
    required this.amount,
    required this.createdAt,
    required this.isSuccessful,
  });
}

/// Sums usage for a UAE calendar month.
///
/// A1: only the amount counts, never the fee. A3: month in UTC+4.
/// A4: failed top-ups do not count. A7: removed beneficiaries still count
/// towards the total.
abstract final class MonthlyUsageCalculator {
  static Iterable<UsageEntry> _inMonth(Iterable<UsageEntry> entries, DateTime now) =>
      entries.where((e) => e.isSuccessful && UaeCalendar.isSameMonth(e.createdAt, now));

  static Money usedForBeneficiary(Iterable<UsageEntry> entries, String beneficiaryId, {required DateTime now}) =>
      Money.sum(_inMonth(entries, now).where((e) => e.beneficiaryId == beneficiaryId).map((e) => e.amount));

  static Money usedInTotal(Iterable<UsageEntry> entries, {required DateTime now}) =>
      Money.sum(_inMonth(entries, now).map((e) => e.amount));
}
