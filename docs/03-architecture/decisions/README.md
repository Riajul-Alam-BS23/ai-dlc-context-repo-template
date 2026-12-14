# Decisions

The index of all architecture decisions. Keep it current: `scripts/verify-project-docs.sh` fails if an ADR file is not listed here.

- ADR template: [ADR-TEMPLATE.md](ADR-TEMPLATE.md)
- PDR template: [PDR-TEMPLATE.md](PDR-TEMPLATE.md)
- Process: [.ai/workflows/pending-decision-workflow.md](../../../.ai/workflows/pending-decision-workflow.md), [.ai/workflows/decision-making-protocol.md](../../../.ai/workflows/decision-making-protocol.md)

ADR-001 is the platform and stack. ADR-002 is the architecture pattern. Both must be Accepted before Phase 5 (breakdown).

## Accepted and proposed decisions (ADR)

| ID | Title | Status | Date |
|---|---|---|---|
| ADR-001 | {Platform and stack} | Proposed | |
| ADR-002 | {Architecture pattern} | Proposed | |

When you add `ADR-{NNN}-{slug}.md`, add a row here with a link to the file.

## Pending decisions (PDR)

PDR files live in `pending/`. Link each one by file name, as with ADRs.

| ID | Title | Created | Target | Owner |
|---|---|---|---|---|
| PDR-001 | {question} | {date} | {date} | {name} |

Move a decided PDR to the ADR table above and mark it Decided in `docs/03-context/BUSINESS-TECH-CONTEXT.md`.
