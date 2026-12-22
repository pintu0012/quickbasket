import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:quickbasket/core/network/redacting_log_interceptor.dart';

/// Creates a Dio configured for one backend.
/// QuickBasket talks to two: DummyJSON and the mock server; each gets its own.
Dio createDio({required String baseUrl}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'accept': 'application/json'},
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(RedactingLogInterceptor());
  }

  return dio;
}
