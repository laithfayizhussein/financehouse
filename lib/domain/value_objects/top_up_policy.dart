import 'package:equatable/equatable.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// Top-up options, fee and limits.
///
/// Live values come from `GET /topup/options`; [TopUpPolicy.fallback] holds
/// the agreed business values for when the server has not answered yet.
class TopUpPolicy extends Equatable {
  /// R5: amounts the user can pick.
  final List<Money> amounts;

  /// R9: fee per top-up transaction.
  final Money fee;

  /// R6: per beneficiary per calendar month, unverified user.
  final Money perBeneficiaryUnverified;

  /// R7: per beneficiary per calendar month, verified user.
  final Money perBeneficiaryVerified;

  /// R8: all beneficiaries together per calendar month.
  final Money totalMonthly;

  /// R2: active beneficiaries at once.
  final int maxActiveBeneficiaries;

  const TopUpPolicy({
    required this.amounts,
    required this.fee,
    required this.perBeneficiaryUnverified,
    required this.perBeneficiaryVerified,
    required this.totalMonthly,
    required this.maxActiveBeneficiaries,
  });

  static const TopUpPolicy fallback = TopUpPolicy(
    amounts: [
      Money.fils(500),
      Money.fils(1000),
      Money.fils(2000),
      Money.fils(3000),
      Money.fils(5000),
      Money.fils(7500),
      Money.fils(10000),
    ],
    fee: Money.fils(300),
    perBeneficiaryUnverified: Money.fils(50000),
    perBeneficiaryVerified: Money.fils(100000),
    totalMonthly: Money.fils(300000),
    maxActiveBeneficiaries: 5,
  );

  /// R6 / R7 / R10: cap for one beneficiary, by the user's verification.
  Money perBeneficiaryCap({required bool isVerified}) =>
      isVerified ? perBeneficiaryVerified : perBeneficiaryUnverified;

  @override
  List<Object?> get props => [
    amounts,
    fee,
    perBeneficiaryUnverified,
    perBeneficiaryVerified,
    totalMonthly,
    maxActiveBeneficiaries,
  ];
}
