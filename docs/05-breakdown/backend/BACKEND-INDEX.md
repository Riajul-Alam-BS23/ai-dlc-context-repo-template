# Backend API Index

Registry of every endpoint the clients call. Skip this file if the project exposes no HTTP APIs.

## How to use

1. Find the `api:*` IDs in the module doc.
2. Look them up here.
3. Use only rows with status `verified`. For `pending` or `not_deployed`, do not invent a path: stop and get a confirmed route or a registry update.

## Conventions

| Column | Meaning |
|---|---|
| ID | `api:<area>:<feature>`, stable, never renamed |
| Feature | what it does |
| Method + path | e.g. `GET /api/v1/things` |
| Status | `verified` (smoke-tested), `pending` (not confirmed), `not_deployed` (missing on the target environment), `deprecated` (do not use) |
| Last verified | date |
| Detail doc | link |

| ID | Feature | Method + path | Status | Last verified | Detail doc |
|---|---|---|---|---|---|
| api:example:health | Health check | `GET /health` | pending | | |

## Rules

- Adding, removing or changing a contract updates this file in the same change.
- Replace a changed contract by marking the old row `deprecated` and adding a new row.
- Add a line to the changelog.

## Changelog

| Date | Change |
|---|---|
