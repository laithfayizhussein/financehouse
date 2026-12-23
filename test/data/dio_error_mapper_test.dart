import 'package:dio/dio.dart';
import 'package:financehouse/application/network/dio_error_mapper.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

DioException response(int status, String code, {num? remaining}) {
  final options = RequestOptions(path: '/');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {
        'error': {'code': code, 'message': 'msg', if (remaining != null) 'details': {'remaining': remaining}},
      },
    ),
  );
}

void main() {
  test('network types map to NetworkFailure', () {
    for (final type in [DioExceptionType.connectionError, DioExceptionType.connectionTimeout, DioExceptionType.receiveTimeout]) {
      expect(DioErrorMapper.map(DioException(requestOptions: RequestOptions(), type: type)), const NetworkFailure());
    }
  });

  test('error codes map to typed failures', () {
    expect(DioErrorMapper.map(response(400, 'INVALID_NICKNAME')), const ValidationFailure(ApiErrorCode.invalidNickname, message: 'msg'));
    expect(DioErrorMapper.map(response(409, 'DUPLICATE_BENEFICIARY')), isA<ValidationFailure>());
    expect(DioErrorMapper.map(response(422, 'MAX_BENEFICIARIES_REACHED')), const LimitFailure(LimitType.maxBeneficiaries));
    expect(
      DioErrorMapper.map(response(422, 'INSUFFICIENT_BALANCE', remaining: 25)),
      LimitFailure(LimitType.insufficientBalance, remaining: Money.aed(25)),
    );
    expect(DioErrorMapper.map(response(422, 'TOTAL_MONTHLY_LIMIT_EXCEEDED', remaining: 0)), isA<LimitFailure>());
    expect(
      DioErrorMapper.map(response(503, 'SERVICE_UNAVAILABLE')),
      const ServerFailure(statusCode: 503, code: ApiErrorCode.serviceUnavailable, message: 'msg'),
    );
  });
}
