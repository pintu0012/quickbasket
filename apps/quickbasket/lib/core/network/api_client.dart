import 'package:dio/dio.dart';
import 'package:quickbasket/core/error/failure.dart';
import 'package:quickbasket/core/network/dio_error_mapper.dart';
import 'package:quickbasket/core/result/result.dart';

/// Converts decoded JSON (Map, List, String, num, bool or null) into [T].
typedef FromJson<T> = T Function(Object? json);

/// Typed HTTP client. Never throws: every outcome is a [Result].
class ApiClient {
  new(this._dio);

  final Dio _dio;

  Future<Result<T>> get<T>(
    String path, {
    required FromJson<T> fromJson,
    Map<String, Object?>? query,
  }) => _send(() => _dio.get<Object?>(path, queryParameters: query), fromJson);

  Future<Result<T>> post<T>(
    String path, {
    required FromJson<T> fromJson,
    Object? body,
  }) => _send(() => _dio.post<Object?>(path, data: body), fromJson);

  Future<Result<T>> _send<T>(
    Future<Response<Object?>> Function() request,
    FromJson<T> fromJson,
  ) async {
    // 1. Transport: network, HTTP status, JSON decoding.
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      return Err(e.toFailure());
    }

    // 2. Parsing: JSON is valid but not the shape we expected.
    try {
      return Ok(fromJson(response.data));
    } on Object catch (e) {
      return Err(
        ServerFailure(
          statusCode: response.statusCode,
          message: 'Malformed response: $e',
        ),
      );
    }
  }
}
