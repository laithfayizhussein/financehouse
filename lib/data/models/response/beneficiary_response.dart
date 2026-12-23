import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

part 'beneficiary_response.g.dart';

@JsonSerializable()
@MoneyConverter()
class BeneficiaryResponse extends Equatable {
  final String id;
  final String nickname;
  final String phoneNumber;
  final bool isActive;
  final DateTime createdAt;

  /// Amount topped up to this beneficiary in the current UAE month.
  final Money monthlyUsed;

  const BeneficiaryResponse({
    required this.id,
    required this.nickname,
    required this.phoneNumber,
    required this.isActive,
    required this.createdAt,
    this.monthlyUsed = Money.zero,
  });

  BeneficiaryResponse copyWith({String? nickname, Money? monthlyUsed}) => BeneficiaryResponse(
    id: id,
    nickname: nickname ?? this.nickname,
    phoneNumber: phoneNumber,
    isActive: isActive,
    createdAt: createdAt,
    monthlyUsed: monthlyUsed ?? this.monthlyUsed,
  );

  factory BeneficiaryResponse.fromJson(Map<String, dynamic> json) => _$BeneficiaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BeneficiaryResponseToJson(this);

  @override
  List<Object?> get props => [id, nickname, phoneNumber, isActive, createdAt, monthlyUsed];
}

@JsonSerializable(explicitToJson: true)
class BeneficiariesResponse extends Equatable {
  final List<BeneficiaryResponse> items;
  final int maxActive;

  const BeneficiariesResponse({required this.items, this.maxActive = 5});

  factory BeneficiariesResponse.fromJson(Map<String, dynamic> json) => _$BeneficiariesResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BeneficiariesResponseToJson(this);

  @override
  List<Object?> get props => [items, maxActive];
}
