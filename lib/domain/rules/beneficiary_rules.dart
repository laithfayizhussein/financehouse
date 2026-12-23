import 'package:financehouse/domain/rules/phone_number_validator.dart';

/// R2 and A6: how many active beneficiaries are allowed, and no duplicates.
abstract final class BeneficiaryRules {
  static bool canAddMore({required int activeCount, required int maxActive}) => activeCount < maxActive;

  static int slotsLeft({required int activeCount, required int maxActive}) =>
      (maxActive - activeCount).clamp(0, maxActive);

  /// The existing active number equal to [input] once both are normalized.
  static String? findDuplicate(String input, Iterable<String> activeNumbers) {
    final normalized = PhoneNumberValidator.normalize(input);
    if (normalized == null) return null;
    for (final number in activeNumbers) {
      if (PhoneNumberValidator.normalize(number) == normalized) return number;
    }
    return null;
  }
}
