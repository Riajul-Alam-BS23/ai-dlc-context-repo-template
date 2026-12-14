---
status: draft
owner:
last_reviewed: {{DATE}}
---

# {{PROJECT_NAME}}: Project Index

Master index. Keep it current: the Doc DRI owns it. Last updated: {{DATE}}

## Quick facts

| Item | Value |
|---|---|
| Name | {{PROJECT_NAME}} |
| Type | {Greenfield / Brownfield / PoC} |
| Architecture | {e.g. modular monolith, microservices} |
| Tech stack | {summary, details in PROJECT-CONTEXT} |
| Code repos | `{{PROJECT_KEBAB}}-api`, `{{PROJECT_KEBAB}}-web` |
| Current phase | {0-6} |
| Status | {Draft / Active / Paused} |

## Vision

{One paragraph: what we build and why.}

## Essential documents

| Role | Start with |
|---|---|
| Product manager | `docs/01-concept/`, `docs/02-specification/` |
| Architect | `docs/00-project-context/`, `docs/03-architecture/` |
| Developer | `docs/05-breakdown/modules/`, `docs/05-breakdown/backend/BACKEND-INDEX.md` |
| QA | `docs/06-development/` |
| AI assistant | Tier-1 files listed in `AGENTS.md` |

## Phases and exit gates

| Phase | Folder | Owner | Done when |
|---|---|---|---|
| 0 Project context | `docs/00-project-context/` | Architect | Stack, integrations, constraints and out-of-scope answerable without opening code |
| 1 Concept note | `docs/01-concept/` | PM | Vision, scope and out-of-scope approved |
| 2 Specification | `docs/02-specification/` | PM, architect reviews | Every requirement has a stable `FR-*` ID and acceptance criteria |
| 3 Business and tech context | `docs/03-context/`, `docs/03-architecture/` | Business architect | ADR-001 (stack) and ADR-002 (architecture) accepted, no blocking PDRs |
| 4 Context directories (optional) | `docs/04-context-directories/` | Architect | Each domain slice fits one AI session |
| 5 Breakdown | `docs/05-breakdown/` | Dev lead and PM | First sprint has implementable tickets |
| 6 Development | `docs/06-development/` | Developers | Features ship and docs match code |

## Modules

| # | Module | Spec refs | Sprint | Status |
|---|---|---|---|---|
| 01 | {module} | FR-{MOD}-001 | S1 | Planned |

## Decisions

The full index is [docs/03-architecture/decisions/README.md](docs/03-architecture/decisions/README.md). Summary:

| ID | Title | Status |
|---|---|---|
| ADR-001 | {Platform and stack} | {Proposed} |
| ADR-002 | {Architecture pattern} | {Proposed} |

Pending decisions (PDR):

| ID | Question | Owner | Due |
|---|---|---|---|
| PDR-001 | {question} | {name} | {date} |

## Current work

- In progress: {…}
- Completed: {…}
- Blocked: {…}

## Repository layout

Context repo is `{{PROJECT_KEBAB}}-architecture`, a sibling of the code repos. See `README.md`.
