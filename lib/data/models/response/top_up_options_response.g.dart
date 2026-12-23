// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_up_options_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopUpOptionsResponse _$TopUpOptionsResponseFromJson(Map<String, dynamic> json) => TopUpOptionsResponse(
  currency: json['currency'] as String? ?? 'AED',
  amounts: (json['amounts'] as List<dynamic>).map((e) => const MoneyConverter().fromJson(e as num)).toList(),
  fee: const MoneyConverter().fromJson(json['fee'] as num),
  limits: TopUpLimitsResponse.fromJson(json['limits'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TopUpOptionsResponseToJson(TopUpOptionsResponse instance) => <String, dynamic>{
  'currency': instance.currency,
  'amounts': instance.amounts.map(const MoneyConverter().toJson).toList(),
  'fee': const MoneyConverter().toJson(instance.fee),
  'limits': instance.limits.toJson(),
};

TopUpLimitsResponse _$TopUpLimitsResponseFromJson(Map<String, dynamic> json) => TopUpLimitsResponse(
  perBeneficiaryMonthlyUnverified: const MoneyConverter().fromJson(json['perBeneficiaryMonthlyUnverified'] as num),
  perBeneficiaryMonthlyVerified: const MoneyConverter().fromJson(json['perBeneficiaryMonthlyVerified'] as num),
  totalMonthly: const MoneyConverter().fromJson(json['totalMonthly'] as num),
  maxActiveBeneficiaries: (json['maxActiveBeneficiaries'] as num).toInt(),
);

Map<String, dynamic> _$TopUpLimitsResponseToJson(TopUpLimitsResponse instance) => <String, dynamic>{
  'perBeneficiaryMonthlyUnverified': const MoneyConverter().toJson(instance.perBeneficiaryMonthlyUnverified),
  'perBeneficiaryMonthlyVerified': const MoneyConverter().toJson(instance.perBeneficiaryMonthlyVerified),
  'totalMonthly': const MoneyConverter().toJson(instance.totalMonthly),
  'maxActiveBeneficiaries': instance.maxActiveBeneficiaries,
};
