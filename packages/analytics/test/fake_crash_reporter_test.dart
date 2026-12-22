import 'package:analytics/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FakeCrashReporter records errors and breadcrumbs', () async {
    final reporter = FakeCrashReporter();
    final error = StateError('boom');

    await reporter.recordError(
      error,
      StackTrace.current,
      reason: 'test',
      fatal: true,
    );
    reporter.log('opened cart');

    expect(reporter.errors.single.error, same(error));
    expect(reporter.errors.single.fatal, isTrue);
    expect(reporter.breadcrumbs, ['opened cart']);
  });
}
