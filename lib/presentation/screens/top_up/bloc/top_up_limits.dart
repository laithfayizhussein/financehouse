import 'package:equatable/equatable.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// What the user can still send this month. Plain values, calculated by
/// `TopUpBloc` whenever the inputs or the beneficiary change.
class TopUpLimits extends Equatable {
  final Money balance;
  final bool isVerified;
  final Money fee;

  /// Monthly cap for one beneficiary; depends on [isVerified].
  final Money beneficiaryCap;
  final Money usedByBeneficiary;
  final Money remainingForBeneficiary;

  /// All beneficiaries this month, removed ones included.
  final Money usedInTotal;
  final Money remainingTotal;

  /// Largest amount still allowed, for the "choose AED 20 or less" hint.
  final Money? largestAllowed;

  const TopUpLimits({
    required this.balance,
    required this.isVerified,
    required this.fee,
    required this.beneficiaryCap,
    required this.usedByBeneficiary,
    required this.remainingForBeneficiary,
    required this.usedInTotal,
    required this.remainingTotal,
    required this.largestAllowed,
  });

  bool get isBeneficiaryCapReached => remainingForBeneficiary.isZero;

  bool get isTotalCapReached => remainingTotal.isZero;

  @override
  List<Object?> get props => [
    balance,
    isVerified,
    fee,
    beneficiaryCap,
    usedByBeneficiary,
    remainingForBeneficiary,
    usedInTotal,
    remainingTotal,
    largestAllowed,
  ];
}
