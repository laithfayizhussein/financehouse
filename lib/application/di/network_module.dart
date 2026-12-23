import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:financehouse/application/constant/app_strings.dart';
import 'package:financehouse/application/network/retry_interceptor.dart';
import 'package:financehouse/data/api_services/top_up_api.dart';
import 'package:financehouse/data/mock/mock_api_interceptor.dart';
import 'package:financehouse/data/mock/mock_server.dart';
import 'package:financehouse/managers/connectivity_service.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@module
abstract class NetworkModule {
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @lazySingleton
  Dio getDio(MockServer mockServer, ConnectivityService connectivity) {
    late final Dio dio;
    dio =
        Dio(
            BaseOptions(
              baseUrl: AppStrings.baseUrl,
              contentType: Headers.jsonContentType,
              responseType: ResponseType.json,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
            ),
          )
          ..interceptors.addAll([
            RetryInterceptor(dio: () => dio),
            if (AppStrings.useMockApi) MockApiInterceptor(server: mockServer, connectivity: connectivity),
            if (kDebugMode) LogInterceptor(requestBody: true, responseBody: false, logPrint: (o) => debugPrint('$o')),
          ]);
    return dio;
  }

  @lazySingleton
  TopUpApi getTopUpApi(Dio dio) => TopUpApi(dio);
}
