// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_usage_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MonthlyUsageResponse _$MonthlyUsageResponseFromJson(Map<String, dynamic> json) => MonthlyUsageResponse(
  month: json['month'] as String,
  totalUsed: const MoneyConverter().fromJson(json['totalUsed'] as num),
  totalLimit: const MoneyConverter().fromJson(json['totalLimit'] as num),
  perBeneficiaryLimit: const MoneyConverter().fromJson(json['perBeneficiaryLimit'] as num),
  byBeneficiary:
      (json['byBeneficiary'] as List<dynamic>?)
          ?.map((e) => BeneficiaryUsageResponse.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$MonthlyUsageResponseToJson(MonthlyUsageResponse instance) => <String, dynamic>{
  'month': instance.month,
  'totalUsed': const MoneyConverter().toJson(instance.totalUsed),
  'totalLimit': const MoneyConverter().toJson(instance.totalLimit),
  'perBeneficiaryLimit': const MoneyConverter().toJson(instance.perBeneficiaryLimit),
  'byBeneficiary': instance.byBeneficiary.map((e) => e.toJson()).toList(),
};

BeneficiaryUsageResponse _$BeneficiaryUsageResponseFromJson(Map<String, dynamic> json) => BeneficiaryUsageResponse(
  beneficiaryId: json['beneficiaryId'] as String,
  used: const MoneyConverter().fromJson(json['used'] as num),
);

Map<String, dynamic> _$BeneficiaryUsageResponseToJson(BeneficiaryUsageResponse instance) => <String, dynamic>{
  'beneficiaryId': instance.beneficiaryId,
  'used': const MoneyConverter().toJson(instance.used),
};
