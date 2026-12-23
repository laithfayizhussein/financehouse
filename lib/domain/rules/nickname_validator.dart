import 'package:characters/characters.dart';

enum NicknameError { empty, tooLong }

/// R3: nickname is required (after trimming) and at most 20 characters.
///
/// Length counts user-perceived characters (grapheme clusters), so Arabic
/// letters with diacritics or an emoji count as one each.
abstract final class NicknameValidator {
  static const int maxLength = 20;

  static int length(String input) => input.trim().characters.length;

  static NicknameError? validate(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return NicknameError.empty;
    if (trimmed.characters.length > maxLength) return NicknameError.tooLong;
    return null;
  }

  static bool isValid(String input) => validate(input) == null;
}
