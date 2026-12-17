# ADR 0002: Feature-first Clean Architecture

- Status: Accepted
- Date: 2026-12-16

## Context
The app has ~8 features (auth, catalog, search, cart, checkout, tracking, orders,
profile) using several data sources (REST, GraphQL, WebSocket, SQLite). We want:
- Business logic testable without Flutter or network code.
- The ability to swap a data source (e.g., REST → GraphQL, or fakes for the web
  demo) without touching UI code.
- Code that is easy to navigate as the project grows.

## Decision
Organise code **by feature first**, then by layer:

    lib/features/<feature>/
      data/          DTOs, data sources (dio, graphql, drift), repository impls
      domain/        entities, repository interfaces, use cases, failures
      presentation/  pages, widgets, BLoCs/Cubits

Dependency rule: `presentation → domain ← data`. **Domain depends on nothing**:
no Flutter, no dio, no drift imports. Enforced by a CI check.

Shared code lives in `lib/core/` (network client, Result/Failure, extensions) and
`lib/app/` (app widget, router, DI, config).

Use cases are written **only when they add logic** (e.g., `PlaceOrderUseCase`
coordinates cart, address, payment and outbox). Simple reads call the repository
directly from the BLoC.

## Alternatives considered
- **Layer-first** (`lib/data`, `lib/domain`, `lib/presentation`): a feature's code is
  spread across the tree and every change touches three distant folders.
- **No layering** (widgets call dio directly): fast to start, but untestable and
  impossible to swap data sources.
- **A use case for every call**: pure, but creates many pass-through classes
  with no value.

## Consequences
Good:
- Domain is 100% unit-testable in plain Dart.
- Data sources can be swapped via DI (the web demo runs on fakes).
- Deleting or adding a feature is mostly a single-folder change.

Bad / costs:
- More files and mapping code (DTO ↔ entity).
- Needs discipline to keep Flutter and dio out of `domain/`.