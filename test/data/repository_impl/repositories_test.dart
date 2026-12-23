import 'package:dio/dio.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/data/models/response/beneficiary_response.dart';
import 'package:financehouse/data/models/response/user_response.dart';
import 'package:financehouse/data/repository_impl/beneficiary_repo_impl.dart';
import 'package:financehouse/data/repository_impl/top_up_repo_impl.dart';
import 'package:financehouse/data/repository_impl/user_repo_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockTopUpApi extends Mock implements TopUpApi {}

class MockCacheStore extends Mock implements CacheStore {}

DioException offline() => DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

DioException apiError(int status, String code) {
  final options = RequestOptions();
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: {'error': {'code': code, 'message': 'x'}}),
  );
}

void main() {
  late MockTopUpApi api;
  late MockCacheStore cache;

  setUpAll(() => registerFallbackValue(TopUpBody(beneficiaryId: '', amount: aed(5))));

  setUp(() {
    api = MockTopUpApi();
    cache = MockCacheStore();
    when(() => cache.write(any(), any())).thenAnswer((_) async {});
    when(() => cache.read(any())).thenReturn(null);
  });

  group('UserRepoImpl', () {
    test('success returns data and caches it', () async {
      when(() => api.getUser()).thenAnswer((_) async => user());
      final result = await UserRepoImpl(api, cache).getUser();
      expect(result, isA<Success>());
      expect((result as Success).isFromCache, isFalse);
      verify(() => cache.write(CacheKeys.user, user().toJson())).called(1);
    });

    test('offline with cache returns cached data and its time', () async {
      final savedAt = DateTime.utc(2026, 12, 21, 5, 12);
      when(() => api.getUser()).thenThrow(offline());
      when(() => cache.read(CacheKeys.user)).thenReturn(CachedEntry(user().toJson(), savedAt));
      final result = await UserRepoImpl(api, cache).getUser() as Success<UserResponse>;
      expect(result.data, user());
      expect(result.cachedAt, savedAt);
    });

    test('offline without cache is a NetworkFailure', () async {
      when(() => api.getUser()).thenThrow(offline());
      final result = await UserRepoImpl(api, cache).getUser();
      expect((result as Error).failure, const NetworkFailure());
    });

    test('server error is not hidden by the cache', () async {
      when(() => api.getUser()).thenThrow(apiError(500, 'SERVER_ERROR'));
      when(() => cache.read(CacheKeys.user)).thenReturn(CachedEntry(user().toJson(), kNow));
      final result = await UserRepoImpl(api, cache).getUser();
      expect((result as Error).failure, isA<ServerFailure>());
    });
  });

  group('BeneficiaryRepoImpl', () {
    test('caches the list and serves it offline', () async {
      final list = BeneficiariesResponse(items: [beneficiary('ben_001', name: 'Mom', phone: '+971501234567', used: 420)]);
      when(() => api.getBeneficiaries()).thenAnswer((_) async => list);
      expect((await BeneficiaryRepoImpl(api, cache).getBeneficiaries() as Success).data, list);

      when(() => api.getBeneficiaries()).thenThrow(offline());
      when(() => cache.read(CacheKeys.beneficiaries)).thenReturn(CachedEntry(list.toJson(), kNow));
      final cached = await BeneficiaryRepoImpl(api, cache).getBeneficiaries() as Success<BeneficiariesResponse>;
      expect(cached.data, list);
      expect(cached.isFromCache, isTrue);
    });

    test('error codes become the right failure', () async {
      when(() => api.removeBeneficiary(any())).thenThrow(apiError(404, 'BENEFICIARY_NOT_FOUND'));
      final repo = BeneficiaryRepoImpl(api, cache);
      expect(
        ((await repo.removeBeneficiary(id: 'x')) as Error).failure,
        const ValidationFailure(ApiErrorCode.beneficiaryNotFound, message: 'x'),
      );
    });
  });

  group('TopUpRepoImpl', () {
    test('a successful top-up is announced on completedTopUps', () async {
      when(() => api.submitTopUp(any(), any())).thenAnswer((_) async => transaction());
      final repo = TopUpRepoImpl(api, cache);
      final emitted = expectLater(repo.completedTopUps, emits(transaction()));
      await repo.submitTopUp(body: TopUpBody(beneficiaryId: 'ben_001', amount: aed(50)), idempotencyKey: 'k');
      await emitted;
      verify(() => api.submitTopUp('k', any())).called(1);
    });

    test('a top-up is never served from cache', () async {
      when(() => api.submitTopUp(any(), any())).thenThrow(offline());
      final result = await TopUpRepoImpl(api, cache).submitTopUp(
        body: TopUpBody(beneficiaryId: 'ben_001', amount: aed(50)),
        idempotencyKey: 'k',
      );
      expect((result as Error).failure, const NetworkFailure());
      verifyNever(() => cache.read(any()));
    });

    test('limit error maps to LimitFailure', () async {
      when(() => api.submitTopUp(any(), any())).thenThrow(apiError(422, 'TOTAL_MONTHLY_LIMIT_EXCEEDED'));
      final result = await TopUpRepoImpl(api, cache).submitTopUp(
        body: TopUpBody(beneficiaryId: 'ben_001', amount: aed(50)),
        idempotencyKey: 'k',
      );
      expect((result as Error).failure, const LimitFailure(LimitType.totalMonthly));
    });

    test('only the first history page is cached', () async {
      when(() => api.getTopUpHistory(any(), any(), any())).thenAnswer((i) async => historyPage(i.positionalArguments[0] as int));
      final repo = TopUpRepoImpl(api, cache);
      await repo.getHistory(page: 1, pageSize: 20);
      await repo.getHistory(page: 2, pageSize: 20);
      verify(() => cache.write(CacheKeys.historyFirstPage(pageSize: 20), any())).called(1);
      verifyNoMoreInteractions(cache);
    });
  });
}
