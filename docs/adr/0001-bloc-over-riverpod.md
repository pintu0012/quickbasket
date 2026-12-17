# ADR 0001: BLoC over Riverpod for app state

- Status: Accepted
- Date: 2026-12-16

## Context
QuickBasket has several event-heavy flows where *how* events are processed matters,
not just the resulting state:
- Search: typing fires many events; only the latest query should win.
- Payment: a double tap must never trigger two payments.
- Cart: quantity updates must apply in order.
- Live tracking: a continuous stream of rider locations.

We need a state management approach that makes this concurrency explicit, is easy to
test, and is common in the industry.

## Decision
Use **flutter_bloc**:
- **BLoC** for event-heavy flows (Auth, Search, Checkout, Tracking), with
  `bloc_concurrency` transformers per event:
  `restartable()` for search, `droppable()` for pay, `sequential()` for cart updates.
- **Cubit** for simple state (theme, settings, cart badge animation).
- A global `BlocObserver` logs transitions in debug and sends breadcrumbs to Sentry.

## Alternatives considered
- **Riverpod**: compile-safe, less boilerplate, great for dependency wiring. Rejected
  for app state because event concurrency is less explicit and we want one
  consistent pattern. (Compared directly in Sprint 8's state-management study.)
- **Provider + ChangeNotifier**: simple, but mutable state and no event
  model; hard to guarantee "one payment per tap".
- **setState only**: fine for local UI state (we still use it there), but doesn't
  scale across screens and is hard to unit test.

## Consequences
Good:
- Concurrency rules are visible in one line per event handler.
- `bloc_test` makes every transition testable, including error paths.
- Clear separation: widgets send events and render states.

Bad / costs:
- More boilerplate (events, states, bloc) than Riverpod or Cubit.
- Developers must know when Cubit is enough, to avoid over-engineering.