import 'package:dio/dio.dart';

/// Retries GET requests that failed with a 5xx or a timeout.
///
/// Only GET is retried: a `POST /topups` must never be sent again on its own.
class RetryInterceptor extends Interceptor {
  static const String _attemptKey = 'retry_attempt';

  final Dio Function() dio;
  final int maxRetries;
  final Duration baseDelay;

  RetryInterceptor({required this.dio, this.maxRetries = 2, this.baseDelay = const Duration(milliseconds: 300)});

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (!_shouldRetry(err) || attempt >= maxRetries) {
      handler.next(err);
      return;
    }
    await Future<void>.delayed(baseDelay * (attempt + 1));
    options.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await dio().fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    final status = err.response?.statusCode ?? 0;
    return status >= 500 ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout;
  }
}
