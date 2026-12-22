import 'package:analytics/analytics.dart';
import 'package:flutter/widgets.dart';
import 'package:quickbasket/app/error_handling.dart';

/// Single startup path for every flavor
/// DI, config and session restore are added here in the next stories
Future<void> bootStrap(
  Widget Function() builder, {
  required CrashReporter reporter,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers(reporter);
  runApp(builder());
}
