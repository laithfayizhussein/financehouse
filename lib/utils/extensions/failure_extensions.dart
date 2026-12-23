import 'package:easy_localization/easy_localization.dart';
import 'package:financehouse/application/network/failure.dart';

/// Localized, user-facing text for each typed [Failure].
extension FailureMessage on Failure {
  String get message => switch (this) {
    NetworkFailure() => 'error_network'.tr(),
    ServerFailure(:final code) =>
      code == ApiErrorCode.serviceUnavailable ? 'error_service_unavailable'.tr() : 'error_server'.tr(),
    ValidationFailure(:final code) => switch (code) {
      ApiErrorCode.invalidNickname => 'error_invalid_nickname'.tr(),
      ApiErrorCode.invalidPhoneNumber => 'error_invalid_phone'.tr(),
      ApiErrorCode.invalidAmount => 'error_invalid_amount'.tr(),
      ApiErrorCode.beneficiaryNotFound => 'error_beneficiary_not_found'.tr(),
      ApiErrorCode.duplicateBeneficiary => 'error_duplicate_beneficiary'.tr(),
      _ => 'error_unexpected'.tr(),
    },
    LimitFailure(:final type) => switch (type) {
      LimitType.insufficientBalance => 'error_insufficient_balance'.tr(),
      LimitType.beneficiaryMonthly => 'error_beneficiary_limit'.tr(),
      LimitType.totalMonthly => 'error_total_limit'.tr(),
      LimitType.maxBeneficiaries => 'error_max_beneficiaries'.tr(),
    },
    UnexpectedFailure() => 'error_unexpected'.tr(),
  };

  /// Technical line such as `Error 503 · Service temporarily unavailable`.
  String? get detail => switch (this) {
    ServerFailure(:final statusCode) when statusCode != null => 'error_detail'.tr(
      namedArgs: {'code': '$statusCode', 'message': message},
    ),
    NetworkFailure() => 'error_detail_network'.tr(),
    _ => null,
  };

  bool get isNetwork => this is NetworkFailure;
}
