import 'package:financehouse/domain/rules/top_up_rules.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';
import 'package:flutter_test/flutter_test.dart';

Money aed(num v) => Money.aed(v);

TopUpContext ctx({num balance = 10000, bool verified = false, num usedByBeneficiary = 0, num usedInTotal = 0}) => TopUpContext(
  balance: aed(balance),
  isVerified: verified,
  usedByBeneficiary: aed(usedByBeneficiary),
  usedInTotal: aed(usedInTotal),
);

void main() {
  const rules = TopUpRules();

  group('fee (R9)', () {
    test('fee is always AED 3 and total = amount + 3', () {
      expect(TopUpPolicy.fallback.fee, aed(3));
      for (final amount in TopUpPolicy.fallback.amounts) {
        expect(rules.totalWithFee(amount), amount + aed(3));
      }
    });
  });

  group('balance (R1, A2)', () {
    test('amount + fee equal to the balance passes', () {
      expect(rules.check(aed(50), ctx(balance: 53)), isNull);
    });

    test('one fils short fails', () {
      expect(rules.check(aed(50), ctx(balance: 52.99)), AmountBlockReason.insufficientBalance);
    });

    test('balance 25 allows up to AED 20', () {
      final enabled = rules.options(ctx(balance: 25)).where((o) => o.isEnabled).map((o) => o.amount);
      expect(enabled, [aed(5), aed(10), aed(20)]);
    });
  });

  group('per beneficiary, unverified (R6)', () {
    test('used 480 + 20 = 500 passes', () {
      expect(rules.check(aed(20), ctx(usedByBeneficiary: 480)), isNull);
    });

    test('used 480 + 30 fails', () {
      expect(rules.check(aed(30), ctx(usedByBeneficiary: 480)), AmountBlockReason.beneficiaryLimit);
    });

    test('at 500 nothing is allowed', () {
      expect(rules.options(ctx(usedByBeneficiary: 500)).every((o) => !o.isEnabled), isTrue);
    });
  });

  group('per beneficiary, verified (R7)', () {
    test('cap is 1,000', () => expect(rules.perBeneficiaryCap(true), aed(1000)));

    test('used 900 + 100 passes, used 950 + 75 fails', () {
      expect(rules.check(aed(100), ctx(verified: true, usedByBeneficiary: 900)), isNull);
      expect(rules.check(aed(75), ctx(verified: true, usedByBeneficiary: 950)), AmountBlockReason.beneficiaryLimit);
    });

    test('unverified would be blocked at 600', () {
      expect(rules.check(aed(5), ctx(usedByBeneficiary: 600)), AmountBlockReason.beneficiaryLimit);
      expect(rules.check(aed(5), ctx(verified: true, usedByBeneficiary: 600)), isNull);
    });
  });

  group('total for all beneficiaries (R8)', () {
    test('reaching exactly 3,000 passes', () {
      expect(rules.check(aed(100), ctx(usedInTotal: 2900)), isNull);
    });

    test('going over 3,000 fails', () {
      expect(rules.check(aed(100), ctx(usedInTotal: 2950)), AmountBlockReason.totalLimit);
    });

    test('remaining is the smaller of the two limits', () {
      expect(rules.remainingAllowed(ctx(usedByBeneficiary: 100, usedInTotal: 2800)), aed(200));
      expect(rules.remainingAllowed(ctx(usedByBeneficiary: 420, usedInTotal: 1140)), aed(80));
    });
  });

  group('amount picker (R5)', () {
    test('offers AED 5, 10, 20, 30, 50, 75, 100', () {
      expect(rules.options(ctx()).map((o) => o.amount.aed), [5, 10, 20, 30, 50, 75, 100]);
    });

    test('design 3.1: Mom used 420 of 500, so only 100 is disabled', () {
      final options = rules.options(ctx(balance: 1250, usedByBeneficiary: 420, usedInTotal: 1140));
      expect(options.where((o) => !o.isEnabled).map((o) => o.amount), [aed(100)]);
      expect(options.last.blockedBy, AmountBlockReason.beneficiaryLimit);
    });

    test('largest allowed amount', () {
      expect(rules.largestAllowed(ctx(balance: 25)), aed(20));
      expect(rules.largestAllowed(ctx(balance: 2)), isNull);
    });
  });
}
