import 'package:equatable/equatable.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// Error codes the top-up API returns in `{"error": {"code": ...}}`.
enum ApiErrorCode {
  invalidNickname('INVALID_NICKNAME'),
  invalidPhoneNumber('INVALID_PHONE_NUMBER'),
  invalidAmount('INVALID_AMOUNT'),
  beneficiaryNotFound('BENEFICIARY_NOT_FOUND'),
  duplicateBeneficiary('DUPLICATE_BENEFICIARY'),
  maxBeneficiariesReached('MAX_BENEFICIARIES_REACHED'),
  insufficientBalance('INSUFFICIENT_BALANCE'),
  beneficiaryMonthlyLimitExceeded('BENEFICIARY_MONTHLY_LIMIT_EXCEEDED'),
  totalMonthlyLimitExceeded('TOTAL_MONTHLY_LIMIT_EXCEEDED'),
  serverError('SERVER_ERROR'),
  serviceUnavailable('SERVICE_UNAVAILABLE'),
  unknown('UNKNOWN');

  const ApiErrorCode(this.value);

  final String value;

  static ApiErrorCode fromValue(String? value) =>
      ApiErrorCode.values.firstWhere((c) => c.value == value, orElse: () => ApiErrorCode.unknown);
}

/// Which business limit a [LimitFailure] is about.
enum LimitType { insufficientBalance, beneficiaryMonthly, totalMonthly, maxBeneficiaries }

sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => [];
}

/// No connection, DNS failure or timeout. Safe to show cached data.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// 5xx or an unexpected status from the server.
final class ServerFailure extends Failure {
  final int? statusCode;
  final ApiErrorCode code;
  final String? message;

  const ServerFailure({this.statusCode, this.code = ApiErrorCode.unknown, this.message});

  @override
  List<Object?> get props => [statusCode, code, message];
}

/// The request was rejected because an input is wrong (400 / 404 / 409).
final class ValidationFailure extends Failure {
  final ApiErrorCode code;
  final String? message;

  const ValidationFailure(this.code, {this.message});

  @override
  List<Object?> get props => [code, message];
}

/// A business limit blocked the request (422).
final class LimitFailure extends Failure {
  final LimitType type;

  /// How much is still allowed, when the server says so.
  final Money? remaining;

  const LimitFailure(this.type, {this.remaining});

  @override
  List<Object?> get props => [type, remaining];
}

final class UnexpectedFailure extends Failure {
  final String? message;

  const UnexpectedFailure([this.message]);

  @override
  List<Object?> get props => [message];
}
