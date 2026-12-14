# API Reference: {{PROJECT_NAME}}

Copy to `docs/04-reference/api/API-REFERENCE.md`. Endpoint readiness lives in `docs/05-breakdown/backend/BACKEND-INDEX.md`; this file holds the shared rules and the shapes.

| Field | Value |
|---|---|
| Base URL | {https://api.example.com} |
| Version | {v1} |
| Format | {JSON, REST} |
| Last updated | {{DATE}} |

## Authentication

| Token | Issued by | Lifetime | Used for |
|---|---|---|---|
| Access token | {login endpoint} | {minutes} | Every call |
| Refresh token | {login endpoint} | {days} | Getting a new access token |

Header: `Authorization: Bearer <token>`. Where clients store tokens: {…}.

## Standard errors

One error shape for every endpoint. Document the fields clients can rely on (for example a stable `code`).

| Status | Meaning | Client action |
|---|---|---|
| 400 | Malformed request | Fix the request |
| 401 | Missing or expired token | Refresh or sign in |
| 403 | Not allowed | Show a permission message |
| 404 | Not found | Show not found |
| 409 | Conflict with current state | Reload and retry |
| 422 | Valid format, breaks a rule | Show field errors |
| 500 | Server fault | Retry later |

## Conventions

- Paging: {page and pageSize, or cursor and limit}, default and maximum size.
- Sorting and filtering: {parameters}.
- Dates: ISO 8601 UTC. Money: decimal strings with a currency code.
- Concurrency: {ETag and If-Match, or version field}.
- Retries: {Idempotency-Key header on POST, or none}.
- Language and locale: {header}.

## Catalog

One section per module, in the order of `docs/05-breakdown/modules/`.

### {Module}

#### {Operation}

`{METHOD} {path}`, ID `api:{domain}:{slug}`, auth {role}

Request:

```json
{ "field": "value" }
```

Response:

```json
{ "id": "…", "field": "value" }
```

Notes: {pagination, filters, status values}.

## Backend-only endpoints

Called server to server. Clients must not use them.

| ID | Purpose |
|---|---|

## TBD endpoints

| Feature | Expected endpoint | Question for the backend team |
|---|---|---|

## Third-party integrations

| Service | Purpose | How clients interact |
|---|---|---|
