// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserResponse _$UserResponseFromJson(Map<String, dynamic> json) => UserResponse(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  phoneNumber: json['phoneNumber'] as String,
  isVerified: json['isVerified'] as bool,
  balance: const MoneyConverter().fromJson(json['balance'] as num),
  currency: json['currency'] as String? ?? 'AED',
);

Map<String, dynamic> _$UserResponseToJson(UserResponse instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phoneNumber': instance.phoneNumber,
  'isVerified': instance.isVerified,
  'balance': const MoneyConverter().toJson(instance.balance),
  'currency': instance.currency,
};
