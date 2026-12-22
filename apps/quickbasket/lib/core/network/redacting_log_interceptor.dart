import 'dart:developer' as developer;

import 'package:dio/dio.dart';

const _sensitiveKeys = {
  'authorization',
  'password',
  'token',
  'accesstoken',
  'refreshtoken',
};

/// Returns a copy of [value] with sensitive keys replaced by '***'.
/// Works recursively through nested maps and lists.
Object? redact(Object? value) => switch (value) {
  Map() => {
    for (final MapEntry(:key, value: v) in value.entries)
      key: _sensitiveKeys.contains(key.toString().toLowerCase())
          ? '***'
          : redact(v),
  },
  List() => [for (final item in value) redact(item)],
  _ => value,
};

/// Logs requests and responses in debug builds without leaking secrets.
class RedactingLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '→ ${options.method} ${options.uri}\n'
      'headers: ${redact(options.headers)}\n'
      'body: ${redact(options.data)}',
      name: 'HTTP',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    developer.log(
      '← ${response.statusCode} ${response.requestOptions.uri}',
      name: 'HTTP',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      '✕ ${err.type.name} ${err.response?.statusCode} '
      '${err.requestOptions.uri}',
      name: 'HTTP',
    );
    handler.next(err);
  }
}
