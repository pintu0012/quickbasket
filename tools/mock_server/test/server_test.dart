import 'dart:io';

import 'package:http/http.dart';
import 'package:test/test.dart';

void main() {
  late Process server;

  setUp(() async {
    server = await Process.start(
      'dart',
      ['run', 'bin/server.dart'],
      environment: {'PORT': '8081'},
    );
    // Wait for the server to start.
    await server.stdout.first;
  });

  tearDown(() => server.kill());

  test('GET /health returns ok', () async {
    final response = await get(Uri.parse('http://localhost:8081/health'));
    expect(response.statusCode, 200);
    expect(response.body, contains('ok'));
  });
}
