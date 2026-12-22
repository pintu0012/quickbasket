import 'package:flutter_test/flutter_test.dart';
import 'package:quickbasket/core/network/redacting_log_interceptor.dart';

void main() {
  test('redacts sensitive keys at any depth, case-insensitively', () {
    final input = {
      'username': 'emily',
      'password': 'secret',
      'Authorization': 'Bearer abc',
      'nested': {'accessToken': 'xyz', 'city': 'Pune'},
      'list': [
        {'refreshToken': 'r1'},
      ],
    };

    expect(redact(input), {
      'username': 'emily',
      'password': '***',
      'Authorization': '***',
      'nested': {'accessToken': '***', 'city': 'Pune'},
      'list': [
        {'refreshToken': '***'},
      ],
    });
  });

  test('leaves non-map values unchanged', () {
    expect(redact('plain'), 'plain');
    expect(redact(null), isNull);
  });
}
