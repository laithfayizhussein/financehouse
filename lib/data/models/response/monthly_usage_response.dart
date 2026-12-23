import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/converters/money_converter.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:json_annotation/json_annotation.dart';

part 'monthly_usage_response.g.dart';

@JsonSerializable(explicitToJson: true)
@MoneyConverter()
class MonthlyUsageResponse extends Equatable {
  /// `yyyy-MM` in UAE time.
  final String month;

  /// All beneficiaries, removed ones included (A7).
  final Money totalUsed;
  final Money totalLimit;
  final Money perBeneficiaryLimit;
  final List<BeneficiaryUsageResponse> byBeneficiary;

  const MonthlyUsageResponse({
    required this.month,
    required this.totalUsed,
    required this.totalLimit,
    required this.perBeneficiaryLimit,
    this.byBeneficiary = const [],
  });

  Money usedBy(String beneficiaryId) {
    for (final usage in byBeneficiary) {
      if (usage.beneficiaryId == beneficiaryId) return usage.used;
    }
    return Money.zero;
  }

  Money get remainingTotal => (totalLimit - totalUsed).orZero;

  factory MonthlyUsageResponse.fromJson(Map<String, dynamic> json) => _$MonthlyUsageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MonthlyUsageResponseToJson(this);

  @override
  List<Object?> get props => [month, totalUsed, totalLimit, perBeneficiaryLimit, byBeneficiary];
}

@JsonSerializable()
@MoneyConverter()
class BeneficiaryUsageResponse extends Equatable {
  final String beneficiaryId;
  final Money used;

  const BeneficiaryUsageResponse({required this.beneficiaryId, required this.used});

  factory BeneficiaryUsageResponse.fromJson(Map<String, dynamic> json) => _$BeneficiaryUsageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BeneficiaryUsageResponseToJson(this);

  @override
  List<Object?> get props => [beneficiaryId, used];
}
