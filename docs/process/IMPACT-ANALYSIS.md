# Impact Analysis

Rule of thumb: if the change could break something that does not appear in the prompt, run an impact analysis first.

## When it is required

- Table, column or index changes
- API path, payload or response changes
- Shared DTO, interface or event changes
- Breaking dependency upgrades
- Feature flag changes that alter production behaviour

A one-file fix with no downstream consumers may skip it, but still needs a one-line plan (`AGENTS.md`).

## Dimensions to check

| Dimension | Ask |
|---|---|
| Schema / database | Migration needed? Data backfill? Rollback? |
| Application code | Which classes read or write this? |
| API layer | Which endpoints and payloads change? Breaking? |
| Clients | Which frontends or services call them? |
| Tests | Which tests change or are missing? |
| Documentation | Which docs, ADRs, `BACKEND-INDEX.md` rows change? |
| Operations | Deploy order, config, monitoring |

## Mandatory sequence

1. Receive the change request.
2. Stop. Do not edit files.
3. Run the analysis across the dimensions above.
4. Present the plan and an affected-files table.
5. Human approves.
6. Execute in dependency order: migration, backend, API, clients, tests, docs.
7. Verify and run the PR checklist.

## Prompt to paste

```
Before editing anything, run an impact analysis for: {change}.
Cover schema, application code, API, clients, tests, docs and operations.
Give me an affected-files table, the order of execution and the risks.
Do NOT edit any files until I approve the plan.
```
