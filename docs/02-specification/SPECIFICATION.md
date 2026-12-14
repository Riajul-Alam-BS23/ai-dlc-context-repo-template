# Specification: {{PROJECT_NAME}}

Phase 2. Author: {PM}, reviewed by the architect. Status: Draft | Under review | Approved. Last updated: {{DATE}}

## ID scheme

`FR-{MODULE}-{NNN}`, for example `FR-LEADS-001`. IDs are stable: never rename one once the breakdown refers to it.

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
