---
paths:
  - "docs/05-breakdown/**/*.md"
  - "docs/04-reference/**/*.md"
---

# API registry

When a document or task refers to an API endpoint:

- Find the module's `api:*` IDs and look them up in `docs/05-breakdown/backend/BACKEND-INDEX.md`.
- Use only rows with status `verified`. For `pending` or `not_deployed`, stop and ask. Never invent a path.
- Never rename a published `api:*` ID. Mark the old row `deprecated` and add a new one.
- Update `BACKEND-INDEX.md` in the same change as any contract change.
- Module docs list `api:*` IDs, never raw URLs.

Full rules: `docs/process/AGENT-RULES-BACKEND-API.md`.
