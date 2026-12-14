# Testing standards

## What to test

- Every application-layer use case has unit tests (JUnit 5, Mockito only at the edges, not for simple data holders).
- Every controller has a `@WebMvcTest` slice test: the happy path, validation errors, and the `ProblemDetail` for a not-found and a conflict case.
- Every Flyway migration runs in an integration test against a real PostgreSQL.
- Every business rule and gate has tests for **both sides** of the rule (the case that passes and the case that is blocked).

## Endpoint checklist (`@WebMvcTest`)

- [ ] Happy path: status code, body shape, `ETag`, `Location` on create.
- [ ] `428` when `If-Match` or `Idempotency-Key` is missing.
- [ ] `412 VERSION_CONFLICT` on a stale version.
- [ ] `422 VALIDATION_FAILED` with the right `errors[].pointer`.
- [ ] `422 GATE_BLOCKED` lists every unmet blocker. `409 INVALID_STATE` on the wrong state.
- [ ] `400` for an unknown query parameter, an unknown sort field and `pageSize` over the maximum.
- [ ] `404` for an unknown id and for a record outside the caller's scope.
- [ ] Restricted fields are absent (not `null`) for a role without access.
- [ ] An idempotent replay returns the original response. The same key with a new body is `409`.
- [ ] Problem bodies contain `code`, `correlationId` and `timestamp`, and no internals.

## Tools

JUnit 5 and AssertJ. Testcontainers for PostgreSQL: do not use H2, it hides PostgreSQL behaviour (`numeric`, `timestamptz`, `gen_random_uuid()`).
ArchUnit for package boundaries, with a rule per service that enforces the layer rules. MockMvc through the Spring Boot test slices.

## Rules

- Tests run with the full build and a change is not done until it passes.
- Tests do not depend on each other or on execution order.
- Do not call real external services. Stub other services' clients.
- Name tests by behaviour: `approvesQuoteWhenMarginAboveTarget`, not `test1`.
- Do not disable a failing test to get a green build. Fix it or report it.
