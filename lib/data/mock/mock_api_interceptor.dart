import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:financehouse/managers/connectivity_service.dart';

/// Answers every request from [MockServer] instead of the network.
///
/// Everything above Dio (repositories, blocs, UI) doesn't know the data is
/// fake: removing this interceptor from `NetworkModule` is the only change
/// needed to talk to a real server.
class MockApiInterceptor extends Interceptor {
  final MockServer server;
  final ConnectivityService connectivity;
  final Random _random;
  final Duration minDelay;
  final Duration maxDelay;

  MockApiInterceptor({
    required this.server,
    required this.connectivity,
    Random? random,
    this.minDelay = const Duration(milliseconds: 400),
    this.maxDelay = const Duration(milliseconds: 900),
  }) : _random = random ?? Random();

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final spread = maxDelay.inMilliseconds - minDelay.inMilliseconds;
    await Future<void>.delayed(minDelay + Duration(milliseconds: spread > 0 ? _random.nextInt(spread) : 0));

    if (!connectivity.isOnline) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const SocketException('No internet connection'),
          message: 'No internet connection',
        ),
        true,
      );
      return;
    }

    final result = server.handle(
      MockRequest(
        method: options.method,
        path: _relativePath(options),
        query: options.queryParameters,
        body: options.data,
        headers: options.headers,
      ),
    );

    final response = Response<dynamic>(requestOptions: options, statusCode: result.statusCode, data: result.body);
    if (result.isError) {
      handler.reject(
        DioException.badResponse(statusCode: result.statusCode, requestOptions: options, response: response),
        true,
      );
    } else {
      handler.resolve(response, true);
    }
  }

  /// `https://api.mock-topup.ae/v1/beneficiaries/ben_1` → `/beneficiaries/ben_1`.
  String _relativePath(RequestOptions options) {
    final full = options.uri.path;
    final base = Uri.tryParse(options.baseUrl)?.path ?? '';
    final trimmedBase = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return trimmedBase.isNotEmpty && full.startsWith(trimmedBase) ? full.substring(trimmedBase.length) : full;
  }
}
