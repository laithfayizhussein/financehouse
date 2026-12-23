import 'package:financehouse/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money (A8)', () {
    test('keeps integer fils, no floating point drift', () {
      expect(Money.aed(0.1) + Money.aed(0.2), Money.aed(0.3));
      expect(Money.aed(1250).fils, 125000);
      expect(Money.aed(1197.5).aed, 1197.5);
      expect(Money.aed(50).aed, 50);
    });

    test('comparison and orZero', () {
      expect(Money.aed(53) <= Money.aed(53), isTrue);
      expect((Money.aed(10) - Money.aed(20)).orZero, Money.zero);
      expect(Money.aed(420).ratioOf(Money.aed(500)), closeTo(0.84, 0.0001));
    });
  });
}
