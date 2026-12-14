---
title: Context repo for AI-assisted projects
hide:
  - navigation
  - toc
---

<div class="hero" markdown>

# Give every AI session the project knowledge it needs

A ready-made **context repo**: one versioned place for your scope, decisions, rules and API list, so people and AI assistants
start every task from the same facts.

[Get started](getting-started.md){ .md-button .md-button--primary }
[Use this template](https://github.com/Riajul-Alam-BS23/ai-dlc-context-repo-template/generate){ .md-button }

</div>

## What is a context repo?

!!! info "In one sentence"
    A Git repository, separate from your code, that holds the documents an AI assistant (or a new teammate) must read before touching the project.

<div class="grid cards" markdown>

-   :material-brain:{ .lg .middle } **The problem**

    ---

    An AI assistant remembers nothing between chats. Without context it guesses: wrong endpoints, broken rules, repeated decisions.

-   :material-folder-text-outline:{ .lg .middle } **The fix**

    ---

    Keep the facts in files. Every session loads the same four short files first, then the task's own documents.

-   :material-source-branch:{ .lg .middle } **Stays true**

    ---

    Docs change in the same pull request as the code, so they do not drift.

</div>

## The five rules

<div class="grid cards" markdown>

-   :material-database-outline:{ .lg .middle } **1. One context repo**

    ---

    Separate from code. Named `{project}-architecture`. No application code inside.

-   :material-identifier:{ .lg .middle } **2. Stable IDs**

    ---

    `FR-*` requirements, `api:*` endpoints, `ADR-*` decisions. Never renamed once published.

-   :material-robot-outline:{ .lg .middle } **3. Load context first**

    ---

    Each AI session loads the hot files, and a human checks the AI understood before any work.

-   :material-magnify-scan:{ .lg .middle } **4. Impact analysis**

    ---

    Before changing schema, API or shared interfaces, list everything the change touches.

-   :material-sync:{ .lg .middle } **5. Docs in the same PR**

    ---

    A change is not done until the documents match it.

</div>

## From idea to shipping: six phases

```mermaid
flowchart LR
  P0["0 Project context"] --> P1["1 Concept note"] --> P2["2 Specification"] --> P3["3 Decisions"] --> P5["5 Breakdown"] --> P6["6 Development"]
  P3 -.optional.-> P4["4 Domain slices"] -.-> P5
```

| Phase | Who | You get | Done when |
|---|---|---|---|
| 0 Project context | Architect | Stack, integrations, constraints | Answerable without opening code |
| 1 Concept note | Product manager | Vision, scope, out of scope | Approved |
| 2 Specification | PM, architect reviews | Requirements with `FR-*` IDs and acceptance criteria | Every requirement has an ID |
| 3 Business and tech context | Business architect | ADR-001 (stack), ADR-002 (architecture) | Both accepted, no blocking questions |
| 4 Context directories | Architect (optional) | Domain slices | Each fits one AI session |
| 5 Breakdown | Dev lead and PM | Modules, tickets, API registry | First sprint is ready |
| 6 Development | Developers | Working features, synced docs | Docs match code |

Skip what does not apply: a small project can run phases 0 to 2 and one module of 5.

## Start in three steps

=== "1. Create"

    Click **Use this template** on GitHub. Name the new repo `{project}-architecture`.

=== "2. Initialise"

    ```bash
    ./scripts/init.sh "My Project"
    ```

    Windows PowerShell: `./scripts/init.ps1 -ProjectName "My Project"`

=== "3. First session"

    ```text
    Load, in order: AGENTS.md, PROJECT-INDEX.md,
    .ai/context/project-overview.md, .ai/AI-ASSISTANT-RULES.md.
    Confirm the project, architecture, phase and rules before we start.
    ```

[Full walkthrough](getting-started.md){ .md-button .md-button--primary }

## Explore

<div class="grid cards" markdown>

-   :material-file-document-multiple-outline:{ .lg .middle } **[Phase documents](docs/00-project-context/PROJECT-CONTEXT.md)**

    ---

    Blank templates for each phase, ready to fill.

-   :material-scale-balance:{ .lg .middle } **[Decisions](docs/03-architecture/decisions/README.md)**

    ---

    ADR and PDR templates and how to decide.

-   :material-clipboard-check-outline:{ .lg .middle } **[Workflows](ai/workflows/README.md)**

    ---

    Decision, review, task breakdown and API mapping procedures.

-   :material-lightbulb-on-outline:{ .lg .middle } **[Worked example](examples/desk-booking/README.md)**

    ---

    A small filled-in project, so you can see the finished shape.

-   :material-robot-happy-outline:{ .lg .middle } **[AI tool setup](ai-tools.md)**

    ---

    Claude Code skills, hooks and agents, Cursor rules, and the context test.

-   :material-layers-triple-outline:{ .lg .middle } **[Stack profiles](profiles/README.md)**

    ---

    Real rules and standards for a stack, such as Spring Boot with DDD.

-   :material-update:{ .lg .middle } **[Staying up to date](staying-up-to-date.md)**

    ---

    Pull template updates, and checks that keep IDs and documents honest.

-   :material-book-alphabet:{ .lg .middle } **[Glossary](docs/GLOSSARY.md)**

    ---

    Every term in plain language.

-   :material-help-circle-outline:{ .lg .middle } **[FAQ](docs/FAQ.md)**

    ---

    Common questions and fixes.

</div>
