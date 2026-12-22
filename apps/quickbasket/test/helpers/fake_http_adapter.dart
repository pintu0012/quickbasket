import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Replaces Dio's real network layer in tests.
/// [_handler] decides the response for each request.
class FakeHttpAdapter implements HttpClientAdapter {
  new(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  /// The last request Dio sent, for asserting method, path and body.
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response with the given status code.
ResponseBody jsonBody(Object? json, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(json),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
