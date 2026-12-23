import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/domain/rules/phone_number_validator.dart';
import 'package:financehouse/domain/utils/uae_calendar.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:flutter/widgets.dart';

/// Money in the design's format: `AED 1,250.00` / `1,250.00 د.إ`.
abstract final class MoneyFormatter {
  static final NumberFormat _decimals = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _whole = NumberFormat('#,##0.##', 'en_US');

  /// Number only: `1,250.00`, or `1,140` with [decimals] false.
  static String number(Money money, {bool decimals = true}) => (decimals ? _decimals : _whole).format(money.fils / 100);

  static String format(Money money, {required String languageCode, bool decimals = true}) {
    final value = number(money, decimals: decimals);
    return languageCode == 'ar' ? '$value د.إ' : 'AED $value';
  }

  static String currency(String languageCode) => languageCode == 'ar' ? 'د.إ' : 'AED';
}

extension MoneyFormatContext on BuildContext {
  String money(Money money, {bool decimals = true}) =>
      MoneyFormatter.format(money, languageCode: locale.languageCode, decimals: decimals);

  String get currency => MoneyFormatter.currency(locale.languageCode);
}

/// Dates shown in UAE time with Western digits in both languages.
abstract final class DateFormatter {
  static String _latinDigits(String s) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final ch in s.runes) {
      final index = arabic.indexOf(String.fromCharCode(ch));
      buffer.write(index >= 0 ? '$index' : String.fromCharCode(ch));
    }
    return buffer.toString();
  }

  static String _format(String pattern, DateTime instantOrUaeDate, String lang, {bool isUaeDate = false}) {
    final uae = isUaeDate ? instantOrUaeDate : UaeCalendar.toUae(instantOrUaeDate);
    return _latinDigits(DateFormat(pattern, lang).format(uae));
  }

  /// `18 Dec`.
  static String dayMonth(DateTime instant, String lang) => _format('d MMM', instant, lang);

  /// `18 Dec 2026`.
  static String fullDate(DateTime instant, String lang) => _format('d MMM y', instant, lang);

  /// `12:42`.
  static String time(DateTime instant, String lang) => _format('HH:mm', instant, lang);

  /// `9:12 AM`.
  static String clock(DateTime instant, String lang) => _format('h:mm a', instant, lang);

  /// `1 Jan` for a UAE calendar date such as [UaeCalendar.nextResetDate].
  static String uaeDayMonth(DateTime uaeDate, String lang) => _format('d MMMM', uaeDate, lang, isUaeDate: true);

  /// `December` for a UAE calendar date.
  static String monthName(DateTime uaeDate, String lang) => _format('MMMM', uaeDate, lang, isUaeDate: true);
}

extension PhoneFormat on String {
  /// `+971501234567` → `+971 50 123 4567`.
  String get formattedPhone => PhoneNumberValidator.format(this);

  String get formattedLocalPhone => PhoneNumberValidator.formatLocal(this);
}
