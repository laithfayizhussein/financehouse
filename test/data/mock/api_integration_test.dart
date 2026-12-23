import 'package:dio/dio.dart';
import 'package:financehouse/application/network/dio_error_mapper.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/mock/mock_api_interceptor.dart';
import 'package:financehouse/data/mock/mock_scenario.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/domain/value_objects/money.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fakes.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

/// Dio + mock interceptor + Retrofit, end to end, without the network.
void main() {
  late TopUpApi api;
  late MockConnectivityService connectivity;

  setUp(() {
    connectivity = MockConnectivityService();
    when(() => connectivity.isOnline).thenReturn(true);
    final server = MockServer(FakeClock())..reset(MockScenario.defaultScenario);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.mock-topup.ae/v1'))
      ..interceptors.add(
        MockApiInterceptor(server: server, connectivity: connectivity, minDelay: Duration.zero, maxDelay: Duration.zero),
      );
    api = TopUpApi(dio);
  });

  test('parses the user with money as fils', () async {
    final user = await api.getUser();
    expect(user.fullName, 'Omar Khalid');
    expect(user.balance, Money.aed(1250));
  });

  test('sends the idempotency key and parses the transaction', () async {
    final t = await api.submitTopUp('key-1', TopUpBody(beneficiaryId: 'ben_002', amount: Money.aed(20)));
    expect(t.total, Money.aed(23));
    expect(t.balanceAfter, Money.aed(1227));
    final again = await api.submitTopUp('key-1', TopUpBody(beneficiaryId: 'ben_002', amount: Money.aed(20)));
    expect(again.id, t.id);
  });

  test('an API error becomes a typed LimitFailure with remaining', () async {
    try {
      await api.submitTopUp('key-2', TopUpBody(beneficiaryId: 'ben_001', amount: Money.aed(100)));
      fail('should throw');
    } on DioException catch (e) {
      expect(DioErrorMapper.map(e), LimitFailure(LimitType.beneficiaryMonthly, remaining: Money.aed(80)));
    }
  });

  test('offline device gives a connectionError → NetworkFailure', () async {
    when(() => connectivity.isOnline).thenReturn(false);
    try {
      await api.getBeneficiaries();
      fail('should throw');
    } on DioException catch (e) {
      expect(e.type, DioExceptionType.connectionError);
      expect(DioErrorMapper.map(e), const NetworkFailure());
    }
  });

  test('DELETE returns 204 with no body', () async {
    await api.removeBeneficiary('ben_004');
    final bens = await api.getBeneficiaries();
    expect(bens.items.map((b) => b.id), isNot(contains('ben_004')));
  });
}
