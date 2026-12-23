import 'dart:math';

import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';

/// Records the fake backend keeps in memory. Money is in fils.
class MockUser {
  final String id;
  final String fullName;
  final String phoneNumber;
  final bool isVerified;
  int balanceFils;

  MockUser({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.isVerified,
    required this.balanceFils,
  });
}

class MockBeneficiary {
  final String id;
  String nickname;
  final String phoneNumber;
  bool isActive;
  final DateTime createdAt;

  MockBeneficiary({
    required this.id,
    required this.nickname,
    required this.phoneNumber,
    required this.isActive,
    required this.createdAt,
  });
}

class MockTransaction {
  final String id;
  final String reference;
  final String beneficiaryId;
  final int amountFils;
  final int feeFils;
  final bool isSuccessful;
  final DateTime createdAt;

  const MockTransaction({
    required this.id,
    required this.reference,
    required this.beneficiaryId,
    required this.amountFils,
    required this.feeFils,
    required this.isSuccessful,
    required this.createdAt,
  });
}

class MockDatabase {
  final MockUser user;
  final List<MockBeneficiary> beneficiaries;

  /// Newest first.
  final List<MockTransaction> transactions;
  int sequence;

  MockDatabase({
    required this.user,
    required this.beneficiaries,
    required this.transactions,
    this.sequence = 0,
  });
}

/// Builds the starting data for each [MockScenario].
abstract final class MockSeed {
  static const int feeFils = 300;
  static const List<int> amountsAed = [5, 10, 20, 30, 50, 75, 100];

  static MockDatabase build(MockScenario scenario, DateTime now) {
    final user = MockUser(
      id: 'usr_001',
      fullName: 'Omar Khalid',
      phoneNumber: '+971501112233',
      isVerified: scenario == MockScenario.verified,
      balanceFils: scenario == MockScenario.lowBalance ? 2500 : 125000,
    );
    if (scenario == MockScenario.empty) {
      return MockDatabase(user: user, beneficiaries: [], transactions: []);
    }

    final created = now.subtract(const Duration(days: 200));
    MockBeneficiary ben(
      String id,
      String name,
      String phone, {
      bool active = true,
    }) => MockBeneficiary(
      id: id,
      nickname: name,
      phoneNumber: phone,
      isActive: active,
      createdAt: created,
    );

    final beneficiaries = [
      ben('ben_001', 'Mom', '+971501234567'),
      ben('ben_002', 'Sara', '+971559876543'),
      ben('ben_003', 'Ali', '+971562221100'),
      ben('ben_004', 'Work line', '+971524047788'),
      ben('ben_005', 'Old number', '+971509990000', active: false),
      if (scenario == MockScenario.fullBeneficiaries)
        ben('ben_006', 'Grandma', '+971507654321'),
      if (scenario == MockScenario.totalLimitReached) ...[
        ben('ben_007', 'Cousin', '+971581112222', active: false),
        ben('ben_008', 'Driver', '+971543334444', active: false),
        ben('ben_009', 'Nanny', '+971565556666', active: false),
        ben('ben_010', 'Office', '+971527778888', active: false),
      ],
    ];

    // AED used this month, matching the design (total 1,140).
    final currentMonthUsage = <String, int>{
      'ben_001': 420,
      'ben_002': 120,
      'ben_003': 500,
      'ben_004': 100,
      if (scenario == MockScenario.totalLimitReached) ...{
        'ben_007': 500,
        'ben_008': 500,
        'ben_009': 500,
        'ben_010': 360,
      },
    };

    final generator = _HistoryGenerator(now: now, random: Random(42));
    generator.addCurrentMonth(currentMonthUsage);
    generator.addPastMonths(
      beneficiaryIds: beneficiaries.map((b) => b.id).toList(),
      months: 5,
      perMonth: 45,
    );

    return MockDatabase(
      user: user,
      beneficiaries: beneficiaries,
      transactions: generator.build(),
      sequence: generator.count,
    );
  }
}

class _HistoryGenerator {
  final DateTime now;
  final Random random;
  final List<_Draft> _drafts = [];

  _HistoryGenerator({required this.now, required this.random});

  int get count => _drafts.length;

  /// Successful top-ups adding up exactly to [usageAed] per beneficiary, plus
  /// a couple of failed ones, all between the 1st of this month and now.
  void addCurrentMonth(Map<String, int> usageAed) {
    final start = UaeCalendar.monthStart(now);
    final span = now.difference(start);
    final drafts = <_Draft>[];
    usageAed.forEach((id, aed) {
      for (final amount in _split(aed)) {
        drafts.add(_Draft(id, amount, true));
      }
    });
    drafts.add(_Draft(usageAed.keys.elementAt(1 % usageAed.length), 50, false));
    drafts.shuffle(random);
    for (var i = 0; i < drafts.length; i++) {
      // Spread evenly, the last one a few minutes ago.
      final fraction = (i + 1) / (drafts.length + 1);
      drafts[i].createdAt = start.add(span * fraction);
    }
    _drafts.addAll(drafts);
  }

  /// Random top-ups in earlier months that respect every limit.
  void addPastMonths({
    required List<String> beneficiaryIds,
    required int months,
    required int perMonth,
  }) {
    for (var back = 1; back <= months; back++) {
      final monthDate = UaeCalendar.monthsAgo(now, back);
      final daysInMonth = DateTime.utc(
        monthDate.year,
        monthDate.month + 1,
        0,
      ).day;
      final usedPer = <String, int>{};
      var usedTotal = 0;
      for (var i = 0; i < perMonth; i++) {
        final id = beneficiaryIds[random.nextInt(beneficiaryIds.length)];
        var amount =
            MockSeed.amountsAed[random.nextInt(MockSeed.amountsAed.length)];
        final success = random.nextInt(10) != 0;
        if (success) {
          while (amount > 5 &&
              ((usedPer[id] ?? 0) + amount > 500 ||
                  usedTotal + amount > 3000)) {
            amount =
                MockSeed.amountsAed[MockSeed.amountsAed.indexOf(amount) - 1];
          }
          if ((usedPer[id] ?? 0) + amount > 500 || usedTotal + amount > 3000)
            continue;
          usedPer[id] = (usedPer[id] ?? 0) + amount;
          usedTotal += amount;
        }
        final uae = DateTime.utc(
          monthDate.year,
          monthDate.month,
          1 + random.nextInt(daysInMonth),
          8 + random.nextInt(14),
          random.nextInt(60),
        );
        _drafts.add(
          _Draft(id, amount, success)
            ..createdAt = uae.subtract(UaeCalendar.offset),
        );
      }
    }
  }

  List<MockTransaction> build() {
    _drafts.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final result = <MockTransaction>[];
    for (var i = 0; i < _drafts.length; i++) {
      final d = _drafts[i];
      result.add(
        MockTransaction(
          id: 'txn_${(i + 1).toString().padLeft(4, '0')}',
          reference: MockReference.build(d.createdAt, i + 1),
          beneficiaryId: d.beneficiaryId,
          amountFils: d.amountAed * 100,
          feeFils: MockSeed.feeFils,
          isSuccessful: d.success,
          createdAt: d.createdAt,
        ),
      );
    }
    return result.reversed.toList();
  }

  /// Splits [aed] into option amounts, largest first (420 → 100×4 + 20).
  List<int> _split(int aed) {
    final parts = <int>[];
    var left = aed;
    for (final option in MockSeed.amountsAed.reversed) {
      while (left >= option) {
        parts.add(option);
        left -= option;
      }
    }
    return parts;
  }
}

class _Draft {
  final String beneficiaryId;
  final int amountAed;
  final bool success;
  late DateTime createdAt;

  _Draft(this.beneficiaryId, this.amountAed, this.success);
}

abstract final class MockReference {
  /// `TU-20261221-0457`.
  static String build(DateTime createdAt, int sequence) {
    final uae = UaeCalendar.toUae(createdAt);
    final date =
        '${uae.year}${uae.month.toString().padLeft(2, '0')}${uae.day.toString().padLeft(2, '0')}';
    return 'TU-$date-${(sequence % 10000).toString().padLeft(4, '0')}';
  }
}
