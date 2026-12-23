import 'package:financehouse/domain/rules/beneficiary_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BeneficiaryRules (R2, A6)', () {
    test('max 5 active beneficiaries', () {
      expect(BeneficiaryRules.canAddMore(activeCount: 4, maxActive: 5), isTrue);
      expect(BeneficiaryRules.canAddMore(activeCount: 5, maxActive: 5), isFalse);
      expect(BeneficiaryRules.slotsLeft(activeCount: 4, maxActive: 5), 1);
      expect(BeneficiaryRules.slotsLeft(activeCount: 7, maxActive: 5), 0);
    });

    test('finds a duplicate typed in another format', () {
      final existing = ['+971559876543', '+971501234567'];
      expect(BeneficiaryRules.findDuplicate('055 987 6543', existing), '+971559876543');
      expect(BeneficiaryRules.findDuplicate('0507654321', existing), isNull);
    });
  });
}
