---
description: Check which documents a change affects and keep them in sync. Use after finishing a code or documentation change, an endpoint change, a new decision, or a status change.
---

A change is not done until the documents match it (docs/process/DOCUMENTATION-SYNC.md). For the change just made:

1. List the documents it affects, from this table, and say which you updated:

| If you changed | Update |
|---|---|
| Project state or phase | PROJECT-INDEX.md |
| How the system works | .ai/context/project-overview.md |
| An endpoint | docs/05-breakdown/backend/BACKEND-INDEX.md |
| A requirement | docs/02-specification/SPECIFICATION.md and the module docs that cite it |
| A decision | an ADR or PDR, and docs/03-architecture/decisions/README.md |
| Architecture | the diagrams (docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md) |

2. Never rename a published FR-*, api:*, ADR-* or PDR-* ID.
3. Update `last_reviewed` (and `status`, `owner`) in the front matter of each document you reviewed.
4. Run ./scripts/verify-project-docs.sh and report the result. Fix errors. Report warnings.

If a document needs a change, present the plan and wait for approval, as AGENTS.md requires.
