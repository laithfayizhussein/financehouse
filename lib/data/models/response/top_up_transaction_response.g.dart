// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_up_transaction_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopUpTransactionResponse _$TopUpTransactionResponseFromJson(Map<String, dynamic> json) => TopUpTransactionResponse(
  id: json['id'] as String,
  reference: json['reference'] as String,
  beneficiaryId: json['beneficiaryId'] as String,
  beneficiaryNickname: json['beneficiaryNickname'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  amount: const MoneyConverter().fromJson(json['amount'] as num),
  fee: const MoneyConverter().fromJson(json['fee'] as num),
  total: const MoneyConverter().fromJson(json['total'] as num),
  status: $enumDecode(_$TopUpStatusEnumMap, json['status']),
  balanceAfter: _$JsonConverterFromJson<num, Money>(json['balanceAfter'], const MoneyConverter().fromJson),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$TopUpTransactionResponseToJson(TopUpTransactionResponse instance) => <String, dynamic>{
  'id': instance.id,
  'reference': instance.reference,
  'beneficiaryId': instance.beneficiaryId,
  'beneficiaryNickname': instance.beneficiaryNickname,
  'phoneNumber': instance.phoneNumber,
  'amount': const MoneyConverter().toJson(instance.amount),
  'fee': const MoneyConverter().toJson(instance.fee),
  'total': const MoneyConverter().toJson(instance.total),
  'status': _$TopUpStatusEnumMap[instance.status]!,
  'balanceAfter': _$JsonConverterToJson<num, Money>(instance.balanceAfter, const MoneyConverter().toJson),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$TopUpStatusEnumMap = {TopUpStatus.success: 'SUCCESS', TopUpStatus.failed: 'FAILED'};

Value? _$JsonConverterFromJson<Json, Value>(Object? json, Value? Function(Json json) fromJson) =>
    json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(Value? value, Json? Function(Value value) toJson) =>
    value == null ? null : toJson(value);
