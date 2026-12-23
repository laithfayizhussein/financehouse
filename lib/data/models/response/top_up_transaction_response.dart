import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

part 'top_up_transaction_response.g.dart';

enum TopUpStatus {
  @JsonValue('SUCCESS')
  success,
  @JsonValue('FAILED')
  failed,
}

@JsonSerializable()
@MoneyConverter()
class TopUpTransactionResponse extends Equatable {
  final String id;
  final String reference;
  final String beneficiaryId;
  final String? beneficiaryNickname;
  final String? phoneNumber;
  final Money amount;
  final Money fee;
  final Money total;
  final TopUpStatus status;

  /// Only on `POST /topups`.
  final Money? balanceAfter;
  final DateTime createdAt;

  const TopUpTransactionResponse({
    required this.id,
    required this.reference,
    required this.beneficiaryId,
    this.beneficiaryNickname,
    this.phoneNumber,
    required this.amount,
    required this.fee,
    required this.total,
    required this.status,
    this.balanceAfter,
    required this.createdAt,
  });

  bool get isSuccessful => status == TopUpStatus.success;

  factory TopUpTransactionResponse.fromJson(Map<String, dynamic> json) => _$TopUpTransactionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TopUpTransactionResponseToJson(this);

  @override
  List<Object?> get props => [
    id,
    reference,
    beneficiaryId,
    beneficiaryNickname,
    phoneNumber,
    amount,
    fee,
    total,
    status,
    balanceAfter,
    createdAt,
  ];
}
