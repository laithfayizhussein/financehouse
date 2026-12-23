import 'package:equatable/equatable.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// Cost of the selected amount and what is left afterwards. Plain values,
/// calculated by `TopUpBloc`; only exists for an amount that is allowed.
class TopUpSummary extends Equatable {
  final Money amount;
  final Money fee;

  /// Amount + fee (R9, A2).
  final Money total;
  final Money balanceAfter;
  final Money remainingForBeneficiaryAfter;
  final Money remainingTotalAfter;

  const TopUpSummary({
    required this.amount,
    required this.fee,
    required this.total,
    required this.balanceAfter,
    required this.remainingForBeneficiaryAfter,
    required this.remainingTotalAfter,
  });

  @override
  List<Object?> get props => [
    amount,
    fee,
    total,
    balanceAfter,
    remainingForBeneficiaryAfter,
    remainingTotalAfter,
  ];
}
