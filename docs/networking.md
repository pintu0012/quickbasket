# Networking

All HTTP goes through `ApiClient` (`lib/core/network/api_client.dart`).

- `get<T>` / `post<T>` take a `fromJson` and return `Result<T>`; they never throw.
- `DioException`s are mapped to `Failure`s in `dio_error_mapper.dart`:
  timeouts/connection → Network, 401 → Unauthorized, 400/422 → Validation,
  other statuses → Server, invalid JSON or wrong shape → Server ("Malformed").
- `createDio` sets timeouts (10s connect, 15s receive) and, in debug only,
  `RedactingLogInterceptor`, which masks passwords and tokens in logs.
- One Dio per backend (DummyJSON, mock server), wired by DI.
- Tests replace the network with `FakeHttpAdapter`; everything else in Dio is real.

Coming next: auth header interceptor and single-flight token refresh (QueuedInterceptor).