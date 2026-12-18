import 'package:flutter_test/flutter_test.dart';
import 'package:quickbasket/core/error/failure.dart';
import 'package:quickbasket/core/result/result.dart';

void main() {
  group('Result', () {
    const ok = Ok<int>(2);
    const err = Err<int>(NetworkFailure());

    test('isOk and valueOrNull', () {
      expect(ok.isOk, isTrue);
      expect(ok.valueOrNull, 2);
      expect(err.isOk, isFalse);
      expect(err.valueOrNull, isNull);
    });

    test('map transforms Ok and passes Err through', () {
      expect(ok.map((v) => v * 10).valueOrNull, 20);

      final mapped = err.map((v) => v * 10);
      expect(mapped, isA<Err<int>>());
      expect((mapped as Err<int>).failure, isA<NetworkFailure>());
    });

    test('fold calls the matching branch', () {
      String describe(Result<int> r) =>
          r.fold(onOk: (v) => 'ok $v', onErr: (f) => 'err ${f.message}');

      expect(describe(ok), 'ok 2');
      expect(describe(err), 'err No internet connection');
    });

    test('exhaustive switch over Failure compiles without default', () {
      String label(Failure f) => switch (f) {
        NetworkFailure() => 'network',
        ServerFailure(:final statusCode) => 'server $statusCode',
        UnauthorizedFailure() => 'unauthorized',
        ValidationFailure(:final fieldErrors) => 'invalid ${fieldErrors.keys}',
        CacheFailure() => 'cache',
        UnexpectedFailure() => 'unexpected',
      };

      expect(label(const ServerFailure(statusCode: 503)), 'server 503');
      expect(
        label(const ValidationFailure('bad', fieldErrors: {'phone': 'x'})),
        'invalid (phone)',
      );
    });
  });
}
