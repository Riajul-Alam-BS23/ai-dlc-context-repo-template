---
status: draft
owner:
last_reviewed: {{DATE}}
---

# {NN}-{module-name}

Copy to `docs/05-breakdown/modules/{NN}-{module-name}.md`. The number prefix matches the spec and API reference.

| Field | Value |
|---|---|
| Sprint | S{N} (weeks {X}-{Y}) |
| Spec refs | FR-{MODULE}-001, FR-{MODULE}-002 |
| Dependencies | {other modules} |
| Milestone | {Alpha / Beta / RC / GA} |
| Platform | {Backend / Web / Both} |
| Out of scope | {…} |

## Data layer

| ID | Ticket | Points | Depends on |
|---|---|---|---|
| {MOD}-001 | {title} | | |

## Domain and business logic

| ID | Ticket | Points | Depends on |
|---|---|---|---|

## UI / presentation

Design status: Designed | Pending | In review

| ID | Ticket | Points | Depends on |
|---|---|---|---|

## QA

| ID | Scenario | Covers |
|---|---|---|
| {MOD}-QA-001 | | FR-{MODULE}-001 |

## Backend dependencies

List `api:*` registry IDs only, never raw URLs.

| API ID | Status (from BACKEND-INDEX) |
|---|---|
| api:{domain}:{slug} | verified |

## Notes

{Risks, open questions, links.}
