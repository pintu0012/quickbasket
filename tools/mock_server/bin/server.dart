import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

// Configure routes.
Future<void> main() async {
  final router = Router()
    ..get(
      '/health',
      (Request _) => Response.ok(
        jsonEncode({'status': 'ok'}),
        headers: {'content-type': 'application/json'},
      ),
    )
    ..get(
      '/ws/echo',
      webSocketHandler((channel, _) {
        channel.stream.listen(channel.sink.add);
      }),
    );

  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(handler, InternetAddress.anyIPv4, port);
  stdout.writeln('Mock Server listening on : ${server.port}');
}
