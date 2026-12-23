// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_up_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopUpBody _$TopUpBodyFromJson(Map<String, dynamic> json) => TopUpBody(
  beneficiaryId: json['beneficiaryId'] as String,
  amount: const MoneyConverter().fromJson(json['amount'] as num),
);

Map<String, dynamic> _$TopUpBodyToJson(TopUpBody instance) => <String, dynamic>{
  'beneficiaryId': instance.beneficiaryId,
  'amount': const MoneyConverter().toJson(instance.amount),
};
