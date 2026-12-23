import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_response.g.dart';

@JsonSerializable()
@MoneyConverter()
class UserResponse extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;

  /// R10: read only; changing it is out of scope.
  final bool isVerified;
  final Money balance;
  final String currency;

  const UserResponse({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.isVerified,
    required this.balance,
    this.currency = 'AED',
  });

  UserResponse copyWith({Money? balance}) => UserResponse(
    id: id,
    fullName: fullName,
    phoneNumber: phoneNumber,
    isVerified: isVerified,
    balance: balance ?? this.balance,
    currency: currency,
  );

  factory UserResponse.fromJson(Map<String, dynamic> json) => _$UserResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserResponseToJson(this);

  @override
  List<Object?> get props => [id, fullName, phoneNumber, isVerified, balance, currency];
}
