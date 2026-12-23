import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

/// Reads dirham numbers from JSON (`1250.00`, `50`) into exact [Money].
class MoneyConverter implements JsonConverter<Money, num> {
  const MoneyConverter();

  @override
  Money fromJson(num json) => Money.aed(json);

  @override
  num toJson(Money money) => money.aed;
}
