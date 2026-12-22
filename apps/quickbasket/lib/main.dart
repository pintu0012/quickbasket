import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:quickbasket/app/app.dart';
import 'package:quickbasket/app/bootstrap.dart';

void main() async {
  await bootStrap(
    () => const QuickBasketApp(),
    reporter: ConsoleCrashReporter(),
  );
  unawaited(
    Future<void>.delayed(const Duration(seconds: 2), () {
      throw StateError('test async crash');
    }),
  );
}
