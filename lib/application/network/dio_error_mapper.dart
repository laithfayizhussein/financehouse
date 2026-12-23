import 'package:dio/dio.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/domain/value_objects/money.dart';

/// Turns a [DioException] and the API's `{"error": {...}}` body into a typed
/// [Failure].
abstract final class DioErrorMapper {
  static Failure map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return UnexpectedFailure(e.message);
    }
  }

  static Failure _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final error = _errorBody(response?.data);
    final code = ApiErrorCode.fromValue(error?['code'] as String?);
    final message = error?['message'] as String?;
    final details = error?['details'];
    final remaining = details is Map && details['remaining'] is num ? Money.aed(details['remaining'] as num) : null;

    switch (code) {
      case ApiErrorCode.insufficientBalance:
        return LimitFailure(LimitType.insufficientBalance, remaining: remaining);
      case ApiErrorCode.beneficiaryMonthlyLimitExceeded:
        return LimitFailure(LimitType.beneficiaryMonthly, remaining: remaining);
      case ApiErrorCode.totalMonthlyLimitExceeded:
        return LimitFailure(LimitType.totalMonthly, remaining: remaining);
      case ApiErrorCode.maxBeneficiariesReached:
        return const LimitFailure(LimitType.maxBeneficiaries);
      case ApiErrorCode.invalidNickname:
      case ApiErrorCode.invalidPhoneNumber:
      case ApiErrorCode.invalidAmount:
      case ApiErrorCode.beneficiaryNotFound:
      case ApiErrorCode.duplicateBeneficiary:
        return ValidationFailure(code, message: message);
      case ApiErrorCode.serverError:
      case ApiErrorCode.serviceUnavailable:
      case ApiErrorCode.unknown:
        return ServerFailure(statusCode: status, code: code, message: message);
    }
  }

  static Map<String, dynamic>? _errorBody(Object? data) {
    if (data is Map && data['error'] is Map) {
      return Map<String, dynamic>.from(data['error'] as Map);
    }
    return null;
  }
}
