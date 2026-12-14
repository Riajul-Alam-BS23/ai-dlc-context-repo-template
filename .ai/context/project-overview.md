---
status: draft
owner:
last_reviewed: {{DATE}}
---

# {{PROJECT_NAME}}: Project Overview

AI-facing summary. Keep under two pages. Link to `docs/` for detail instead of copying it.

## Vision

{What we build, for whom, and why. 2-3 sentences.}

## Target users

- {Role}: {what they do with the product}

## Core features by module

| Module | What it does |
|---|---|
| {module} | {one line} |

## Technology stack

| Layer | Technology | Decided in |
|---|---|---|
| Language | {…} | ADR-001 |
| Framework | {…} | ADR-001 |
| Database | {…} | ADR-001 |
| Build and test | {…} | ADR-001 |

## Integrations

| System | Purpose | Documented in |
|---|---|---|
| {system} | {purpose} | {link} |

## Architecture

- Pattern: {e.g. modular monolith, DDD layers} (ADR-002)
- Layers and dependency direction: {presentation, application, domain, infrastructure}
- Repos: `{{PROJECT_KEBAB}}-architecture` (this repo), `{{PROJECT_KEBAB}}-api`, `{{PROJECT_KEBAB}}-web`

## Constraints

- Technical: {…}
- Business: {…}

## Out of scope

- {item}: {reason}

## Success criteria

- {measurable outcome}

## Known technical debt

- {item}

## Related documents

`PROJECT-INDEX.md`, `docs/00-project-context/PROJECT-CONTEXT.md`, `docs/02-specification/SPECIFICATION.md`
