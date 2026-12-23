import 'dart:async';

import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/local/cache_store.dart';
import 'package:financehouse/data/models/request/top_up_body.dart';
import 'package:financehouse/data/models/response/monthly_usage_response.dart';
import 'package:financehouse/data/models/response/top_up_history_response.dart';
import 'package:financehouse/data/models/response/top_up_options_response.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:financehouse/data/repository_impl/base/api_call_handler.dart';
import 'package:financehouse/domain/repository/top_up_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TopUpRepository)
class TopUpRepoImpl with ApiCallHandler implements TopUpRepository {
  final TopUpApi api;
  final CacheStore cache;

  TopUpRepoImpl(this.api, this.cache);

  final StreamController<TopUpTransactionResponse> _completed = StreamController<TopUpTransactionResponse>.broadcast();

  @override
  Stream<TopUpTransactionResponse> get completedTopUps => _completed.stream;

  @override
  Future<RequestState<TopUpOptionsResponse>> getOptions() => handleCachedCall(
    cache: cache,
    key: CacheKeys.options,
    call: api.getTopUpOptions,
    toJson: (data) => data.toJson(),
    fromJson: TopUpOptionsResponse.fromJson,
  );

  @override
  Future<RequestState<MonthlyUsageResponse>> getMonthlyUsage({required String month}) => handleCachedCall(
    cache: cache,
    key: CacheKeys.usage(month),
    call: () => api.getMonthlyUsage(month),
    toJson: (data) => data.toJson(),
    fromJson: MonthlyUsageResponse.fromJson,
  );

  @override
  Future<RequestState<TopUpTransactionResponse>> submitTopUp({
    required TopUpBody body,
    required String idempotencyKey,
  }) async {
    // Never retried automatically and never served from cache.
    final result = await handleCall(() => api.submitTopUp(idempotencyKey, body));
    if (result case Success(:final data) when data.isSuccessful) {
      _completed.add(data);
    }
    return result;
  }

  @override
  Future<RequestState<TopUpHistoryResponse>> getHistory({required int page, required int pageSize, String? month}) {
    Future<TopUpHistoryResponse> call() => api.getTopUpHistory(page, pageSize, month);
    // Only the first page is kept offline.
    if (page != 1) return handleCall(call);
    return handleCachedCall(
      cache: cache,
      key: CacheKeys.historyFirstPage(pageSize: pageSize, month: month),
      call: call,
      toJson: (data) => data.toJson(),
      fromJson: TopUpHistoryResponse.fromJson,
    );
  }
}
