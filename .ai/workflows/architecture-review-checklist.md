# Architecture Review Checklist

Review architecture decisions and docs before a major merge. It catches gaps, contradictions and stale diagrams.

## Review when

- Before merging new or changed ADRs.
- After finishing the architecture phase, or before implementation starts.
- After adding a service, module or integration.
- After updating architecture diagrams.

## Prepare

Create a reading list, ordered from overview to detail, with a time estimate per step:

1. `PROJECT-INDEX.md` (overview)
2. The critical ADRs
3. Service or module docs
4. Diagrams
5. The decision index and the PR description

## Checklist

### A. Decisions

- [ ] Every PDR is resolved or explicitly deferred with a date
- [ ] Each ADR follows the template: status, date, context, decision, at least two alternatives, consequences
- [ ] Major choices have an ADR: stack, infrastructure, security, data, integration

### B. Consistency

- [ ] `decisions/README.md` lists every ADR, numbers are sequential
- [ ] `PROJECT-INDEX.md` matches reality (module count, stack, phase)
- [ ] ADRs link related ADRs; diagrams match decisions
- [ ] Naming and terms are consistent across documents

### C. Integrity

- [ ] Every service or module is documented, with boundaries and dependencies
- [ ] Data models, API contracts and integration points are defined
- [ ] No conflicting patterns
- [ ] Non-functional needs covered: security, scalability, performance, monitoring, recovery

### D. Diagrams

- [ ] Context and container diagrams exist and show every service
- [ ] Technology choices match ADRs
- [ ] Source files are committed and exports are current

### E. Readiness

- [ ] The implementation path is clear and acceptance criteria exist
- [ ] Risks are known and owners assigned

### F. Alignment

- [ ] Stakeholders consulted and concerns recorded
- [ ] The change is communicated to the team

### Add by project type (keep what applies)

- **Multi-tenant:** isolation, per-tenant config, provisioning.
- **Microservices:** service boundaries, communication, discovery, tracing.
- **Event-driven:** event schemas, ordering, replay.
- **API-first:** versioning, rate limits, auth, backward compatibility.

## Run the review

1. Read in order and take notes.
2. Work through the checklist. Mark each item or note the issue.
3. Check links and cross-references (`./scripts/check-doc-links.sh`).
4. Write the summary.

```
Reviewer: {name}   Date: {YYYY-MM-DD}   Scope: {what was reviewed}

Critical (must fix):
Major (should fix):
Minor (nice to fix):
Questions:
Decision: Approved | Approved with minor changes | Not approved
```

For a team review: share the reading list and checklist, review alone first, then meet to resolve differences and assign actions.

## After the review

- **Approved:** merge, tell the team, start implementation referencing the ADRs.
- **Not approved:** fix critical items first, then re-review only what changed.

## Prompts for the AI

Reading list: `I need to review {scope}. Build a reading list ordered by importance with time estimates.`

Review: `Review these documents against the checklist. List gaps, contradictions and missing items. Do not edit anything.`

Related: [decision-making-protocol.md](decision-making-protocol.md), [DIAGRAM-UPDATE-PROTOCOL.md](../../docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md).
