// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'beneficiary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BeneficiaryResponse _$BeneficiaryResponseFromJson(Map<String, dynamic> json) => BeneficiaryResponse(
  id: json['id'] as String,
  nickname: json['nickname'] as String,
  phoneNumber: json['phoneNumber'] as String,
  isActive: json['isActive'] as bool,
  createdAt: DateTime.parse(json['createdAt'] as String),
  monthlyUsed: json['monthlyUsed'] == null ? Money.zero : const MoneyConverter().fromJson(json['monthlyUsed'] as num),
);

Map<String, dynamic> _$BeneficiaryResponseToJson(BeneficiaryResponse instance) => <String, dynamic>{
  'id': instance.id,
  'nickname': instance.nickname,
  'phoneNumber': instance.phoneNumber,
  'isActive': instance.isActive,
  'createdAt': instance.createdAt.toIso8601String(),
  'monthlyUsed': const MoneyConverter().toJson(instance.monthlyUsed),
};

BeneficiariesResponse _$BeneficiariesResponseFromJson(Map<String, dynamic> json) => BeneficiariesResponse(
  items: (json['items'] as List<dynamic>).map((e) => BeneficiaryResponse.fromJson(e as Map<String, dynamic>)).toList(),
  maxActive: (json['maxActive'] as num?)?.toInt() ?? 5,
);

Map<String, dynamic> _$BeneficiariesResponseToJson(BeneficiariesResponse instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'maxActive': instance.maxActive,
};
