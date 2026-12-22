# Error handling

QuickBasket handles errors in three layers:

1. **Expected errors** (network, server, validation): repositories catch exceptions
   and return `Result<T>` with a typed `Failure` (see ADR 0004).
2. **UI**: BLoCs switch over the `Result` and emit error states the user can act on.
3. **Unexpected errors**: global handlers in `lib/app/error_handling.dart` send
   everything else to `CrashReporter`:
   - `FlutterError.onError`: framework errors (non-fatal)
   - `PlatformDispatcher.instance.onError`: uncaught async errors (fatal)
   - `ErrorWidget.builder`: friendly fallback UI; details only in debug builds

`CrashReporter` is an interface in `packages/analytics`. Implementations:
`ConsoleCrashReporter` (dev), `FakeCrashReporter` (tests), Sentry (Sprint 9).

We use `PlatformDispatcher.onError` instead of `runZonedGuarded`: it is the current
Flutter recommendation and doesn't require running the app in a custom zone.