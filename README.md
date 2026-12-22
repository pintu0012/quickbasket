# QuickBasket
A Flutter food & grocery delivery app built to demonstrate senior-level Flutter engineering.

<!-- CI badge goes here (step 10) -->
![CI](https://github.com/pintu0012/quickbasket/actions/workflows/pr.yml/badge.svg)

## Features
Coming soon.

## Concepts Demonstrated
| Concept | Where | Proof |
|---|---|---|
| Sealed Result/Failure, exhaustive error handling | `lib/core/result/result.dart` | `test/code/result/result+test.dart` |
| Global error handling (framework, async, ErrorWidget) | `lib/app/error_handling.dart` | `test/app/error_handling_test.dart` | 
| Generic typed API client returning Result<T> | `lib/core/network/api_client.dart` | `test/core/network/api_client_test.dart` |
| Secrets redacted from debug logs | `lib/core/network/redacting_log_interceptor.dart` | `test/core/network/redact_test.dart` |

## Architecture
Feature-first Clean Architecture. See [ADRs](docs/adr).

## Getting started
docker compose up -d
flutter pub get
cd apps/quickbasket
flutter run --flavor dev --dart-define-from-file=config/dev.json

## Testing
## Roadmap