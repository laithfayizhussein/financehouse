import 'package:financehouse/domain/rules/phone_number_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneNumberValidator (A5)', () {
    for (final input in ['0501234567', '501234567', '+971501234567', '971501234567', '00971501234567', '050 123 4567', '+971 50-123-4567']) {
      test('"$input" is valid and normalized', () {
        expect(PhoneNumberValidator.normalize(input), '+971501234567');
      });
    }

    for (final input in ['+97142123456', '042123456', '05012345', '0501234567890', '05O1234567', 'abcdefghi', '', '+966501234567', '0601234567']) {
      test('"$input" is invalid', () => expect(PhoneNumberValidator.isValid(input), isFalse));
    }

    test('formats for display', () {
      expect(PhoneNumberValidator.format('+971501234567'), '+971 50 123 4567');
      expect(PhoneNumberValidator.formatLocal('+971501234567'), '050 123 4567');
    });
  });
}
