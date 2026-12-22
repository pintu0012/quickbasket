import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickbasket/core/error/failure.dart';
import 'package:quickbasket/core/network/api_client.dart';
import 'package:quickbasket/core/result/result.dart';

import '../../helpers/fake_http_adapter.dart';

String nameFromJson(Object? json) =>
    (json! as Map<String, Object?>)['name']! as String;

Failure failureOf(Result<Object?> result) => (result as Err).failure;

void main() {
  late FakeHttpAdapter adapter;

  ApiClient clientReturning(ResponseBody Function(RequestOptions) handler) {
    adapter = FakeHttpAdapter(handler);
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return ApiClient(dio);
  }

  group('ApiClient.get', () {
    test('200 with valid JSON returns Ok with the parsed value', () async {
      final client = clientReturning((_) => jsonBody({'name': 'Apple'}));

      final result = await client.get('/products/1', fromJson: nameFromJson);

      expect(result.valueOrNull, 'Apple');
      expect(adapter.lastRequest?.path, '/products/1');
    });

    test('sends query parameters', () async {
      final client = clientReturning((_) => jsonBody({'name': 'x'}));

      await client.get(
        '/products',
        fromJson: nameFromJson,
        query: {'limit': 10, 'skip': 20},
      );

      expect(adapter.lastRequest?.queryParameters, {'limit': 10, 'skip': 20});
    });

    test('401 returns UnauthorizedFailure', () async {
      final client = clientReturning(
        (_) => jsonBody({'message': 'Token Expired!'}, status: 401),
      );

      final result = await client.get('/auth/me', fromJson: nameFromJson);

      expect(failureOf(result), isA<UnauthorizedFailure>());
    });

    test('400 returns ValidationFailure with the server message', () async {
      final client = clientReturning(
        (_) => jsonBody({'message': 'Invalid credentials'}, status: 400),
      );

      final result = await client.get('/x', fromJson: nameFromJson);

      expect(
        failureOf(result),
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'Invalid credentials',
        ),
      );
    });

    test('500 returns ServerFailure with the status code', () async {
      final client = clientReturning((_) => jsonBody({}, status: 500));

      final result = await client.get('/x', fromJson: nameFromJson);

      expect(
        failureOf(result),
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 500),
      );
    });

    test('timeout returns NetworkFailure', () async {
      final client = clientReturning(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await client.get('/x', fromJson: nameFromJson);

      expect(failureOf(result), isA<NetworkFailure>());
    });

    test('invalid JSON returns ServerFailure', () async {
      final client = clientReturning(
        (_) => ResponseBody.fromString(
          'not json',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );

      final result = await client.get('/x', fromJson: nameFromJson);

      expect(failureOf(result), isA<ServerFailure>());
    });

    test('valid JSON with the wrong shape returns ServerFailure', () async {
      final client = clientReturning((_) => jsonBody([1, 2, 3]));

      final result = await client.get('/x', fromJson: nameFromJson);

      expect(failureOf(result), isA<ServerFailure>());
    });
  });

  group('ApiClient.post', () {
    test('sends method and body, returns parsed value', () async {
      final client = clientReturning((_) => jsonBody({'name': 'emily'}));

      final result = await client.post(
        '/auth/login',
        fromJson: nameFromJson,
        body: {'username': 'emily', 'password': 'emilyspass'},
      );

      expect(result.valueOrNull, 'emily');
      expect(adapter.lastRequest?.method, 'POST');
      expect(adapter.lastRequest?.data, {
        'username': 'emily',
        'password': 'emilyspass',
      });
    });
  });
}
