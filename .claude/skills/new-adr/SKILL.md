---
description: Draft a new ADR from the template and list it in the decisions index. Use after a decision is made.
argument-hint: <decision title, optionally with the PDR it resolves>
disable-model-invocation: true
---

Draft a new Architecture Decision Record for: $ARGUMENTS

Steps:

1. Read docs/03-architecture/decisions/ADR-TEMPLATE.md and docs/03-architecture/decisions/README.md.
2. Pick the next free ADR number. Do not reuse or rename an existing ID.
3. If a PDR is named, read it and carry its options and discussion log into the alternatives and references (see .ai/workflows/decision-making-protocol.md).
4. Present the plan first: the new file name, its content outline, and the index rows you will add.

Wait for my approval, then:

- Create docs/03-architecture/decisions/ADR-{NNN}-{slug}.md with at least two alternatives and the consequences.
- Add a row, linked by file name, to docs/03-architecture/decisions/README.md.
- Mark the PDR Decided if one was resolved.
- Update the decisions summary in PROJECT-INDEX.md.

Do not commit.
