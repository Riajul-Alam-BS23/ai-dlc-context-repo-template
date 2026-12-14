# API conventions

Applies to every REST endpoint.

## At a glance

| Topic | Rule |
|---|---|
| Style | REST, JSON only, OpenAPI generated from code |
| Base path | `/api/v1/<resource>` |
| Reads | `GET` only, never changes state |
| Create and edit | `POST` to create, `PATCH` (JSON Merge Patch) for plain fields. No `PUT` |
| State changes | `POST /<resource>/{id}/<command>`. Status fields are never written by `PATCH` |
| Errors | `application/problem+json` with a stable `code` |
| Lists | `{ data, page }`, `page` and `pageSize` |
| Concurrency | `version` on every resource, `ETag` on reads, `If-Match` on writes |
| Retries | `Idempotency-Key` on every `POST` |

## URLs

Plural kebab-case nouns: `/api/v1/shipments/{shipmentId}`. Nest only parts of one aggregate. Cross-aggregate links are filters
(`/shipments?orderId=...`). The `id` is an opaque UUID. A human reference (such as `SH-26-0412`) is a `number` field and a filter.

## Data formats

| Type | Wire format |
|---|---|
| Timestamp | ISO 8601 UTC |
| Date | `2026-12-01` |
| Time zone | IANA id in its own field |
| Money | `{ "amount": "4120.00", "currency": "EUR" }`, amount as a decimal string |
| Percentage | decimal string |
| Enum | `UPPER_SNAKE_CASE` |

JSON properties are camelCase. Never serialise money or rates as JSON numbers. Omit an absent field; use `null` only where the schema says so.

## Every resource

`id`, `version`, `createdAt`, `createdBy`, `updatedAt`, `updatedBy`. Fields a role may not see are omitted, not set to `null`.

## Verbs and status codes

| Intent | Shape | Success |
|---|---|---|
| List | `GET /<resource>?filters` | `200` |
| Read one | `GET /<resource>/{id}` | `200` and `ETag` |
| Create | `POST /<resource>` | `201` and `Location` |
| Edit fields | `PATCH /<resource>/{id}` | `200` |
| Change state | `POST /<resource>/{id}/<command>` | `200` |
| Check first | `GET /<resource>/{id}/readiness?command=<command>` | `200` with `{ allowed, blockers[] }` |
| Remove | `DELETE /<resource>/{id}` (drafts only) | `204` |

Wrong state returns `409 INVALID_STATE`. A rule or gate not met returns `422 GATE_BLOCKED` with every blocker, never only the first.
The readiness endpoint and the command share one rule evaluation.

## Concurrency and idempotency

- `PATCH`, `DELETE` and commands need `If-Match: "7"`. Missing: `428`. Stale: `412 VERSION_CONFLICT`.
- Every `POST` needs `Idempotency-Key` (a UUID). Missing: `428`. A replay within 24 hours returns the original response.
  The same key with a different body is `409 IDEMPOTENCY_KEY_REUSED`.

## Errors

Every non-2xx response is a `ProblemDetail` with `type`, `title`, `status`, `detail`, `instance`, `code`, `correlationId` and `timestamp`.
Add `errors[]` for field errors and `blockers[]` for rule failures.

| Status | `code` | When |
|---|---|---|
| 400 | `MALFORMED_REQUEST` | Bad JSON, wrong type, unknown query parameter, `pageSize` over the maximum |
| 401 | `UNAUTHENTICATED` | Missing or expired token |
| 403 | `FORBIDDEN` | The role may not act |
| 404 | `NOT_FOUND` | Unknown id, or outside the caller's scope |
| 409 | `INVALID_STATE` / `DUPLICATE` / `IDEMPOTENCY_KEY_REUSED` | Wrong state, duplicate, reused key |
| 412 | `VERSION_CONFLICT` | `If-Match` does not match |
| 422 | `VALIDATION_FAILED` / `GATE_BLOCKED` | A value breaks a rule, or a gate is not met |
| 428 | `PRECONDITION_REQUIRED` | `If-Match` or `Idempotency-Key` missing |
| 500 | `INTERNAL_ERROR` | Unexpected fault. Only the `correlationId` helps |

Keep every code in one enum per service. Never rename or reuse a released code. Never include stack traces, SQL or class names.

## Lists

`page` (1-based, default 1) and `pageSize` (default 25, maximum 100). Response `{ "data": [...], "page": { "number", "size", "totalItems", "totalPages" } }`.
`pageSize` over the maximum is a `400`, never silently clamped. Sort with `sort=-updatedAt,name` from an allowed set, with `id` as the last tie-breaker.
An unknown parameter or sort field is a `400`. Timelines use `cursor` and `limit`.

## Headers

`Authorization: Bearer ...` on every call. `X-Correlation-Id` is generated if absent and always echoed.

## OpenAPI

Every operation has a unique camelCase `operationId` (`listShipments`), one tag per aggregate, named record DTOs for request and
response, and its explicit `409`, `412` and `422` responses.
