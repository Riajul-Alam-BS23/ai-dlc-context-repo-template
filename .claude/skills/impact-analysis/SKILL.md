---
description: Run an impact analysis before changing a database schema, an API contract, a shared interface or a dependency. Use whenever such a change is requested, even if it sounds small, such as renaming a column.
argument-hint: <the change, e.g. rename column user_name to display_name>
---

Run an impact analysis for this change: $ARGUMENTS

Follow docs/process/IMPACT-ANALYSIS.md. Cover schema and database, application code, API layer, clients, tests, documentation and operations.

Reply with:

1. An affected-files table: File | Action | Why
2. The order of execution (migration, backend, API, clients, tests, docs)
3. Risks, breaking changes and rollback
4. Questions you need answered

Do NOT edit any files. Wait for my explicit approval of the plan.
