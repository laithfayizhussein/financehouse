import 'package:equatable/equatable.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/domain/value_objects/top_up_policy.dart';

/// Why an amount cannot be picked right now.
enum AmountBlockReason { beneficiaryLimit, totalLimit, insufficientBalance }

/// One chip in the amount grid.
class AmountOption extends Equatable {
  final Money amount;
  final AmountBlockReason? blockedBy;

  const AmountOption(this.amount, {this.blockedBy});

  bool get isEnabled => blockedBy == null;

  @override
  List<Object?> get props => [amount, blockedBy];
}

/// Inputs the limits depend on, for one beneficiary at one moment.
class TopUpContext extends Equatable {
  final Money balance;
  final bool isVerified;
  final Money usedByBeneficiary;
  final Money usedInTotal;

  const TopUpContext({
    required this.balance,
    required this.isVerified,
    required this.usedByBeneficiary,
    required this.usedInTotal,
  });

  @override
  List<Object?> get props => [balance, isVerified, usedByBeneficiary, usedInTotal];
}

/// R1, R5–R9 as pure functions.
class TopUpRules {
  final TopUpPolicy policy;

  const TopUpRules([this.policy = TopUpPolicy.fallback]);

  /// R9 + A2: what leaves the balance.
  Money totalWithFee(Money amount) => amount + policy.fee;

  Money perBeneficiaryCap(bool isVerified) => policy.perBeneficiaryCap(isVerified: isVerified);

  Money remainingForBeneficiary(TopUpContext c) => (perBeneficiaryCap(c.isVerified) - c.usedByBeneficiary).orZero;

  Money remainingTotal(TopUpContext c) => (policy.totalMonthly - c.usedInTotal).orZero;

  /// What the user can still send to this beneficiary this month.
  Money remainingAllowed(TopUpContext c) => Money.min(remainingForBeneficiary(c), remainingTotal(c));

  /// First rule [amount] breaks, or null when it is allowed.
  ///
  /// Limits are checked before the balance so the UI explains the reason the
  /// user can't fix by topping up their wallet first.
  AmountBlockReason? check(Money amount, TopUpContext c) {
    if (amount > remainingForBeneficiary(c)) return AmountBlockReason.beneficiaryLimit;
    if (amount > remainingTotal(c)) return AmountBlockReason.totalLimit;
    if (totalWithFee(amount) > c.balance) return AmountBlockReason.insufficientBalance;
    return null;
  }

  bool isAllowed(Money amount, TopUpContext c) => check(amount, c) == null;

  /// Every option from R5 with whether it can be picked.
  List<AmountOption> options(TopUpContext c) => [
    for (final amount in policy.amounts) AmountOption(amount, blockedBy: check(amount, c)),
  ];

  /// Largest option the user can still afford, for hints.
  Money? largestAllowed(TopUpContext c) {
    final allowed = options(c).where((o) => o.isEnabled).map((o) => o.amount).toList();
    if (allowed.isEmpty) return null;
    return allowed.reduce((a, b) => a >= b ? a : b);
  }
}
