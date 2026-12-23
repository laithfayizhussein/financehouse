import 'package:financehouse/domain/rules/nickname_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NicknameValidator (R3)', () {
    test('empty is invalid', () => expect(NicknameValidator.validate(''), NicknameError.empty));

    test('whitespace only is invalid', () => expect(NicknameValidator.validate('   '), NicknameError.empty));

    test('20 characters is valid', () => expect(NicknameValidator.validate('a' * 20), isNull));

    test('21 characters is too long', () => expect(NicknameValidator.validate('a' * 21), NicknameError.tooLong));

    test('surrounding spaces are not counted', () => expect(NicknameValidator.validate('  ${'a' * 20}  '), isNull));

    test('Arabic letters count one each', () {
      expect(NicknameValidator.length('أمي'), 3);
      expect(NicknameValidator.validate('م' * 20), isNull);
      expect(NicknameValidator.validate('م' * 21), NicknameError.tooLong);
    });

    test('Arabic diacritics do not add to the length', () {
      // "مُحَمَّد" is 4 letters but 8 code units.
      expect(NicknameValidator.length('مُحَمَّد'), 4);
    });

    test('an emoji counts as one character', () => expect(NicknameValidator.length('Mom ❤️'), 5));
  });
}
