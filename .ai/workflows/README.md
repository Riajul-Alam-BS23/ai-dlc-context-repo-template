# AI Workflows

Repeatable procedures for working with an AI assistant. They describe **how to work**, not what to build. Adapt them to your team.

| Workflow | Use it when | Output |
|---|---|---|
| [pending-decision-workflow.md](pending-decision-workflow.md) | Several options exist and you need to research before deciding | A PDR |
| [decision-making-protocol.md](decision-making-protocol.md) | You are ready to turn PDRs into decisions | Accepted ADRs |
| [architecture-review-checklist.md](architecture-review-checklist.md) | Before merging a major architecture or doc change | Review summary |
| [task-breakdown-guide.md](task-breakdown-guide.md) | Starting multi-step work, or splitting work across agents | Task list |
| [design-review-workflow.md](design-review-workflow.md) | A design (Figma or similar) arrives for a module | Updated module doc |
| [backend-api-mapping-workflow.md](backend-api-mapping-workflow.md) | A backend or API spec exists but module docs say "API TBD" | API mapping in module docs |

## Typical order

```
Task breakdown -> Pending decision (PDR) -> Decision protocol (ADR) -> Architecture review -> Implementation
```

## Where outputs live

- PDRs: `docs/03-architecture/decisions/pending/`
- ADRs and the decision index: `docs/03-architecture/decisions/`
- Module docs and API mapping: `docs/05-breakdown/`
- Project state: `PROJECT-INDEX.md`

## Rules of use

1. Do not skip a workflow for a "small" change. If you skip one, write down why.
2. Update a workflow when you learn something that works better.
3. All workflows obey `AGENTS.md`: plan first, wait for approval.

See also [SESSION-PROTOCOL.md](../SESSION-PROTOCOL.md) and [CONTEXT-RECOVERY.md](../../CONTEXT-RECOVERY.md).
