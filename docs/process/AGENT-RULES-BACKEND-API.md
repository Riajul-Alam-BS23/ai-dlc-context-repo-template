# Agent rules: backend API

Applies to every AI tool. Ignore this file if the project has no HTTP API.

## A. Before implementing or changing code that calls an API

1. Find the module doc and collect its `api:*` IDs.
2. Open `docs/05-breakdown/backend/BACKEND-INDEX.md` and look each ID up.
3. Prefer rows with status `verified`.
4. If the status is `pending` or `not_deployed`, **do not invent a path**. Stop and ask for a confirmed route or a registry update.
5. Never use a `deprecated` row. Use its successor.

## B. When you add or change a contract

1. Update `BACKEND-INDEX.md` **in the same change**.
2. Never rename a published `api:*` ID. Add a new row, mark the old one `deprecated` and point to its successor.
3. Add a line to the registry changelog.
4. Run the impact analysis first if the change is breaking (`docs/process/IMPACT-ANALYSIS.md`).

## C. Statuses

| Status | Meaning | May a client build on it? |
|---|---|---|
| verified | Smoke-tested in the target environment | Yes |
| pending | Contract agreed, not confirmed | No, ask first |
| not_deployed | Documented, missing in the environment | No |
| deprecated | Replaced | No |

Module docs reference `api:*` IDs, never raw URLs.
