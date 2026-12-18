# ADR 0003: Sealed over exceptions

- Status: Accepted
- Date: 2026-12-17

## Context
Exceptions are invisible in Dart function signatures, so called forget to catch them and the UI gets stuck or crashes.

## Decision
Repositories catch exceptions at the boundary and return Result<T>. Sealed types make handling every case compulsary.

## Alternatives considered
- Throwing custom exceptions: not visible in signatures.
- Either from fpdart: and extra dependency with a steeper learning curve.
- Nullable return values: lose why the call failed.

## Consequences
Good:
- The compiler enforces error handling, and tests are simple.

Bad / costs:
- some wrapping and unwrapping boilerplate; programmer bugs (errors, not exceptions) should still throw.
