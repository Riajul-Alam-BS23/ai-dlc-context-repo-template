# Decision Making Protocol

A five-step process for turning one or more pending decisions (PDRs) into accepted ADRs.

## Use it when

- Finalising one or more PDRs.
- Making a significant architecture change.
- Several options depend on each other.
- You need stakeholder approval before moving on.

## Steps

### 1. Inventory and prioritise

List every open PDR, its dependencies and whether it blocks work.

| PDR | Title | Priority | Depends on | Blocks |
|---|---|---|---|---|

High = blocks implementation or touches several modules. Medium = important, not blocking. Low = can wait.

### 2. Research and analyse

For each PDR: read the context and options, fill the research gaps (feasibility, practice, cost, security), and compare.

| Criteria | Option A | Option B | Option C |
|---|---|---|---|
| Cost | | | |
| Complexity | | | |
| Scalability | | | |
| Time to implement | | | |
| Team expertise | | | |
| Vendor lock-in | | | |

### 3. Recommend

State the recommended option and the reasons in priority order. Say why not the others and what trade-offs you accept.
List risks with probability, impact and mitigation. Present all options fairly.

### 4. Decide and document

1. Collect stakeholder input. Reach consensus or escalate.
2. Record who decided, the date, any dissent and any conditions.
3. Write the ADR from [ADR-TEMPLATE.md](../../docs/03-architecture/decisions/ADR-TEMPLATE.md). Keep every option as an alternative with pros, cons and why not chosen.
4. Mark the PDR Decided. Update [decisions/README.md](../../docs/03-architecture/decisions/README.md) and `PROJECT-INDEX.md`.

### 5. Communicate and follow up

- Tell affected teams. Update diagrams (see [DIAGRAM-UPDATE-PROTOCOL.md](../../docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md)).
- List next steps with owner and date.
- Schedule a review after implementation.

## Deciding several at once

- **Independent PDRs:** finalise one by one, then commit together.
- **Independent and urgent:** split research across people, then hold one approval session.
- **Dependent PDRs:** finalise the foundation first, write ADRs in dependency order.

## Quality checklist

- [ ] All viable options identified and compared
- [ ] Cost, security and scalability considered
- [ ] Stakeholders consulted, concerns recorded
- [ ] Decision maker named
- [ ] ADR follows the template, has at least two alternatives and consequences
- [ ] Indexes and diagrams updated, next steps defined

## Prompts for the AI

Research: `PDR-{NNN} is about {topic} with options A, B, C. Research {aspects} and build a comparison table.`

Document: `Convert PDR-{NNN} to an ADR. We chose B because {reasons}. Keep all options as alternatives.`

Related: [pending-decision-workflow.md](pending-decision-workflow.md), [architecture-review-checklist.md](architecture-review-checklist.md).
