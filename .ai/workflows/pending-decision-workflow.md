# Pending Decision Workflow (PDR)

Explore options without committing to one. A Pending Decision Record (PDR) holds the research until a decision is made, then it becomes an ADR.

## Use a PDR when

- More than one valid approach exists.
- You need stakeholder input or research first.
- The decision affects several modules or teams.
- You do not know when it will be decided.

Do not write a PDR for an obvious or trivial choice.

## Steps

1. **Spot the decision.** State the question and the options you know.
2. **Create the PDR.** Copy [PDR-TEMPLATE.md](../../docs/03-architecture/decisions/PDR-TEMPLATE.md) to
   `docs/03-architecture/decisions/pending/PDR-{NNN}-{slug}.md`. Fill in context, question, options, research needed, constraints.
3. **Index it.** Add a row under "Pending decisions" in
   [decisions/README.md](../../docs/03-architecture/decisions/README.md) and in `docs/03-context/BUSINESS-TECH-CONTEXT.md`.
4. **Research.** Add dated entries to the Discussion Log: findings, pros and cons, stakeholder feedback, proof-of-concept results.
5. **Check readiness.** All options researched, stakeholders heard, trade-offs understood, constraints checked, recommendation ready.
6. **Decide.** Follow [decision-making-protocol.md](decision-making-protocol.md). The PDR becomes `ADR-{NNN}-{slug}.md`
   with `Supersedes: PDR-{NNN}`. Keep the discussion log: link to it from the ADR's references.
7. **Update the indexes.** Mark the PDR Decided and add the ADR in `decisions/README.md` and `PROJECT-INDEX.md`.

## Several PDRs at once

Give each a priority (High, Medium, Low), note dependencies, research independent ones in parallel, and finalise them together.

## Do and don't

- Do keep PDRs short while exploring, update them as you learn, and set a target date.
- Do link related PDRs and ADRs.
- Don't leave a PDR untouched for weeks, or lose its research when you write the ADR.

## Prompt for the AI

```
We have PDR-{NNN} about {topic}. Research {aspect} and add the findings to the Discussion Log.
Do not change anything else until I approve.
```

Metrics worth watching: days from PDR to ADR, number of open PDRs (keep it low), PDRs abandoned.
