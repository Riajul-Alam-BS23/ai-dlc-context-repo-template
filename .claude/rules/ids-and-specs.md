---
paths:
  - "docs/02-specification/**/*.md"
  - "docs/05-breakdown/modules/**/*.md"
  - "docs/06-development/**/*.md"
---

# Requirements, tickets and tests

- Requirement IDs are `FR-{MODULE}-{NNN}` with three digits. Tickets are `{MODULE}-{NNN}`. QA scenarios are `{MODULE}-QA-{NNN}`.
- Never rename or reuse a published ID. Add a new one, and mark the old requirement or API deprecated.
- Every requirement has acceptance criteria that describe observable behaviour ("the user sees X when Y happens"), not "works correctly".
- Every ticket points to the requirements it implements. Every must-have requirement has at least one QA scenario that covers it.
- After editing, run `./scripts/check-traceability.sh`, and `./scripts/check-traceability.sh --update-registry` once the new IDs are published.
- Update `last_reviewed` in the front matter of a document you reviewed.
