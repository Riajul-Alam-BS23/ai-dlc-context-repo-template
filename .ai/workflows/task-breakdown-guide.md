# Task Breakdown Guide

Split complex work into small, trackable tasks before starting. It makes progress visible, work resumable and gaps obvious.

## Use it when

- The work has several steps or touches several files.
- You work with an AI assistant and need to track what is done.
- You coordinate with other people or agents.

## Principles

1. **Right size:** 15 to 60 minutes, one deliverable, independently checkable.
   Too big: "Implement authentication". Too small: "Open the file". Right: "Create ADR-005 for token format".
2. **Action verbs:** `[Verb] + [object] + [context]`, for example "Update PROJECT-INDEX.md with the module count".
3. **Dependencies:** note what blocks what, and what can run in parallel.
4. **Done criteria:** each task says how you will know it is finished.

## Methods

| Method | Best for | Shape |
|---|---|---|
| By phase | Multi-phase projects | Plan, research, decide, document |
| By component | Service or feature work | Design, document, integrate |
| By decision | Finalising PDRs | Per decision: research, recommend, approve, ADR, update docs |
| By document | Documentation work | One task per file, then index, then commit |

## Task states

`pending -> in_progress -> completed`

- Only one task is `in_progress` at a time.
- Mark a task completed immediately when it is done. Do not batch.
- Keep tasks where the work is: an issue tracker or a Markdown checklist.

## Anti-patterns

| Problem | Example | Fix |
|---|---|---|
| Mega task | "Complete the architecture docs" | Split by document or phase |
| Micro task | "Save the file" | Merge into one meaningful unit |
| Vague task | "Improve documentation" | "Add Alternatives section to ADR-003" |
| Orphan task | "Fix that issue" | Name the file and the context |

## Templates

**Create an ADR:** review the PDR, research options, compare, draft the ADR, add alternatives, add consequences, add it to the index, link related ADRs.

**Add a service:** define boundaries, design schema, specify API, define events, write the service doc, write an ADR, update diagrams, update `PROJECT-INDEX.md`.

**Finish a phase:** resolve PDRs, write ADRs, update docs and diagrams, run the architecture review, prepare the PR description.

## Checklist before starting

- [ ] Each task has a clear start and end
- [ ] Tasks use verbs and name their object
- [ ] Dependencies and order are known
- [ ] All the work is covered, nothing implicit

## Prompt for the AI

```
I need to {goal}. Break it into specific tasks with done criteria and dependencies.
List which can run in parallel. Do not start until I approve the list.
```

## Parallel agents

Run tasks in parallel only when they:

- write to **different files**,
- do not need each other's output,
- are independent units (for example, updating seven separate module docs).

Keep them sequential when task B needs task A's output, both write the same file, or they share a resource (same branch, same database).

Tips:

- Give each agent a self-contained task with all the context it needs. Agents do not share context.
- Use background agents for long jobs, foreground when you need the result next.
- After parallel agents finish, do one review pass for consistency.

Related: [decision-making-protocol.md](decision-making-protocol.md), [architecture-review-checklist.md](architecture-review-checklist.md).
