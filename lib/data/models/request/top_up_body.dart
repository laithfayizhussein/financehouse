import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

part 'top_up_body.g.dart';

@JsonSerializable()
@MoneyConverter()
class TopUpBody {
  final String beneficiaryId;
  final Money amount;

  const TopUpBody({required this.beneficiaryId, required this.amount});

  factory TopUpBody.fromJson(Map<String, dynamic> json) => _$TopUpBodyFromJson(json);

  Map<String, dynamic> toJson() => _$TopUpBodyToJson(this);
}
