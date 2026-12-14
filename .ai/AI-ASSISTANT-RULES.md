---
status: draft
owner:
last_reviewed: {{DATE}}
---

# AI Assistant Rules

Project rules for every AI tool. Keep the universal section. Replace the examples in the project-specific section with your stack's rules and delete what does not apply, or apply a stack profile (`./scripts/apply-profile.sh`, see `profiles/README.md`).

## Universal (keep)

- Load the Tier-1 files first (see `AGENTS.md`) and confirm understanding before any work.
- Follow `AGENTS.md`: plan, file-change table, wait for approval.
- Ask when unclear. Do not guess.
- Do not commit, push, merge or close issues unless asked.
- Keep docs in sync in the same change (see `docs/process/DOCUMENTATION-SYNC.md`).
- Never rename a published `FR-*`, `api:*`, `ADR-*` or `PDR-*` ID.

## Impact analysis (keep)

### ALWAYS, before schema, API or shared-interface changes

- Stop. Do not edit files until the impact analysis is done (`docs/process/IMPACT-ANALYSIS.md`).
- Present the plan with an affected-files table and wait for explicit human approval.
- Execute in dependency order: migration, backend, API, clients, tests, docs.

### NEVER

- Declare "done" after changing only the object named in the prompt.
- Invent an endpoint. Use `BACKEND-INDEX.md`; if a row is `pending` or `not_deployed`, stop and ask.

## Project-specific (fill in)

<!-- profile:start -->

### ALWAYS

- {e.g. read the module doc and its `FR-*` entries before coding}
- {e.g. write tests for both sides of each business rule}

### NEVER

- Commit secrets or credentials.
- Add a dependency without architect approval.
- {e.g. bypass the application layer from a controller}

### Architecture and code standards

- {Architecture pattern, layering, naming, error format, test tools.}

### Pre-commit checklist

- [ ] Build and tests pass.
- [ ] Docs updated (index, ADR, `BACKEND-INDEX.md`).
- [ ] No secrets, no generated files.
<!-- profile:end -->
