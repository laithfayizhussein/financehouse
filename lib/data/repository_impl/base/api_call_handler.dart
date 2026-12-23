import 'package:dio/dio.dart';
import 'package:financehouse/application/network/dio_error_mapper.dart';
import 'package:financehouse/application/network/failure.dart';
import 'package:financehouse/application/network/request_state.dart';
import 'package:financehouse/data/local/cache_store.dart';

/// Shared try/catch for repository implementations: every call returns a
/// [RequestState] and no exception leaves the data layer.
mixin ApiCallHandler {
  Future<RequestState<T>> handleCall<T>(Future<T> Function() call) async {
    try {
      return Success(data: await call());
    } on DioException catch (e) {
      return Error(failure: DioErrorMapper.map(e));
    } catch (e) {
      return Error(failure: UnexpectedFailure(e.toString()));
    }
  }

  /// Network first. On success the response is cached; on a [NetworkFailure]
  /// the last cached response is returned with its `cachedAt` time.
  Future<RequestState<T>> handleCachedCall<T>({
    required CacheStore cache,
    required String key,
    required Future<T> Function() call,
    required Object? Function(T data) toJson,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final result = await handleCall(call);
    switch (result) {
      case Success<T>(:final data):
        await cache.write(key, toJson(data));
        return result;
      case Error<T>(:final failure):
        if (failure is! NetworkFailure) return result;
        final cached = cache.read(key);
        if (cached?.json is! Map) return result;
        try {
          return Success(data: fromJson(Map<String, dynamic>.from(cached!.json as Map)), cachedAt: cached.savedAt);
        } catch (_) {
          return result;
        }
    }
  }
}
