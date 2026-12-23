import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';
import 'package:json_annotation/json_annotation.dart';

part 'top_up_options_response.g.dart';

@JsonSerializable(explicitToJson: true)
@MoneyConverter()
class TopUpOptionsResponse extends Equatable {
  final String currency;
  final List<Money> amounts;
  final Money fee;
  final TopUpLimitsResponse limits;

  const TopUpOptionsResponse({this.currency = 'AED', required this.amounts, required this.fee, required this.limits});

  TopUpPolicy toPolicy() => TopUpPolicy(
    amounts: amounts,
    fee: fee,
    perBeneficiaryUnverified: limits.perBeneficiaryMonthlyUnverified,
    perBeneficiaryVerified: limits.perBeneficiaryMonthlyVerified,
    totalMonthly: limits.totalMonthly,
    maxActiveBeneficiaries: limits.maxActiveBeneficiaries,
  );

  factory TopUpOptionsResponse.fromJson(Map<String, dynamic> json) => _$TopUpOptionsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TopUpOptionsResponseToJson(this);

  @override
  List<Object?> get props => [currency, amounts, fee, limits];
}

@JsonSerializable()
@MoneyConverter()
class TopUpLimitsResponse extends Equatable {
  final Money perBeneficiaryMonthlyUnverified;
  final Money perBeneficiaryMonthlyVerified;
  final Money totalMonthly;
  final int maxActiveBeneficiaries;

  const TopUpLimitsResponse({
    required this.perBeneficiaryMonthlyUnverified,
    required this.perBeneficiaryMonthlyVerified,
    required this.totalMonthly,
    required this.maxActiveBeneficiaries,
  });

  factory TopUpLimitsResponse.fromJson(Map<String, dynamic> json) => _$TopUpLimitsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TopUpLimitsResponseToJson(this);

  @override
  List<Object?> get props => [
    perBeneficiaryMonthlyUnverified,
    perBeneficiaryMonthlyVerified,
    totalMonthly,
    maxActiveBeneficiaries,
  ];
}
