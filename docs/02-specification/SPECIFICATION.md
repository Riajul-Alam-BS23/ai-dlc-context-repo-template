---
status: draft
owner:
last_reviewed: {{DATE}}
---

# Specification: {{PROJECT_NAME}}

Phase 2. Author: {PM}, reviewed by the architect. Last updated: {{DATE}}. The status is in the front matter above.

## ID scheme

`FR-{MODULE}-{NNN}`: the module in capitals, then three digits. IDs are stable: never rename one once the breakdown refers to it.
`scripts/check-traceability.sh` checks that every ID used elsewhere is defined here.

## Priority legend

Must have, Should have, Could have, Won't have (this release).

## Module: {Module name}

### FR-{MODULE}-001: {Requirement title}

- Priority: {Must}
- Description: {what the system must do, one behaviour}
- Acceptance criteria:
  - [ ] {observable: "user sees X when Y happens"}
  - [ ] {error case}
- Dependencies: {FR-… / api:… / PDR-…}
- Out of scope: {…}

## Explicitly out of scope

- {item}

## Traceability (optional)

| FR ID | Module doc | Tickets | Tests |
|---|---|---|---|

## Change log

| Date | Change | Reason |
|---|---|---|
