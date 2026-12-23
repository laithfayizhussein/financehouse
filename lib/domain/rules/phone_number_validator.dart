/// A5: a UAE mobile number is `+971` followed by `5X XXX XXXX`.
///
/// Accepts `05XXXXXXXX`, `5XXXXXXXX`, `9715XXXXXXXX`, `009715XXXXXXXX` or
/// `+9715XXXXXXXX` (spaces, dashes and brackets ignored) and normalizes to
/// `+9715XXXXXXXX`.
abstract final class PhoneNumberValidator {
  static final RegExp _separators = RegExp(r'[\s\-()]');
  static final RegExp _local = RegExp(r'^0?(5\d{8})$');
  static final RegExp _international = RegExp(r'^(?:\+|00)?971(5\d{8})$');

  /// Normalized `+9715XXXXXXXX`, or null when [input] is not a UAE mobile.
  static String? normalize(String input) {
    final cleaned = input.replaceAll(_separators, '');
    final match = _international.firstMatch(cleaned) ?? _local.firstMatch(cleaned);
    if (match == null) return null;
    return '+971${match.group(1)}';
  }

  static bool isValid(String input) => normalize(input) != null;

  /// `+971501234567` → `+971 50 123 4567`.
  static String format(String normalized) {
    final digits = normalized.replaceFirst('+971', '');
    if (digits.length != 9) return normalized;
    return '+971 ${digits.substring(0, 2)} ${digits.substring(2, 5)} ${digits.substring(5)}';
  }

  /// `+971501234567` → `050 123 4567`.
  static String formatLocal(String normalized) {
    final digits = normalized.replaceFirst('+971', '');
    if (digits.length != 9) return normalized;
    return '0${digits.substring(0, 2)} ${digits.substring(2, 5)} ${digits.substring(5)}';
  }
}
