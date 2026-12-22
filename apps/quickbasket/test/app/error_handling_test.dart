import 'package:analytics/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickbasket/app/error_handling.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('installErrorHandlers', () {
    late FakeCrashReporter reporter;

    setUp(() {
      // These handlers are global; save and restore them so other tests
      // (and the test framework itself) are not affected.
      final originalFlutterOnError = FlutterError.onError;
      final originalPlatformOnError = PlatformDispatcher.instance.onError;
      final originalErrorBuilder = ErrorWidget.builder;
      addTearDown(() {
        FlutterError.onError = originalFlutterOnError;
        PlatformDispatcher.instance.onError = originalPlatformOnError;
        ErrorWidget.builder = originalErrorBuilder;
      });

      reporter = FakeCrashReporter();
      installErrorHandlers(reporter);
    });

    test('framework errors are reported as non-fatal', () {
      final error = StateError('build failed');
      FlutterError.onError!(
        FlutterErrorDetails(exception: error, stack: StackTrace.current),
      );

      expect(reporter.errors.single.error, same(error));
      expect(reporter.errors.single.fatal, isFalse);
    });

    test('uncaught async errors are reported as fatal and marked handled', () {
      final error = StateError('async failed');
      final handled = PlatformDispatcher.instance.onError!(
        error,
        StackTrace.current,
      );

      expect(handled, isTrue);
      expect(reporter.errors.single.error, same(error));
      expect(reporter.errors.single.fatal, isTrue);
    });
  });

  testWidgets('AppErrorWidget shows error details in debug', (tester) async {
    await tester.pumpWidget(
      AppErrorWidget(
        details: FlutterErrorDetails(exception: StateError('boom')),
      ),
    );

    expect(find.textContaining('boom'), findsOneWidget);
  });
}
