# AGENTS.md

Rules for every AI tool (Claude Code, Cursor, Copilot, ChatGPT) working in or from this context repo.

## Load first (Tier 1)

Read in this order, then state the project, architecture, phase and the ALWAYS/NEVER rules back to the human:

1. `AGENTS.md`
2. `PROJECT-INDEX.md`
3. `.ai/context/project-overview.md`
4. `.ai/AI-ASSISTANT-RULES.md`

## Change protocol: plan before you act

Applies to every change: code, docs, configuration.

1. **Present a plan.** Say what you understood and how you will do it.
2. **List every file change** in a table (`File | Action | Summary`, action = Create, Update or Delete). One row per file, never "several files".
3. **Wait for explicit approval** before writing, editing or deleting anything.

- No silent changes. Every modified file appears in the plan first.
- Do not commit, push, merge or close issues unless the human asks.
- If anything is unclear or has more than one reasonable reading, ask. Do not guess.
- Code changes are made in the code repo, not here.

## Impact analysis

Before a change to schema, API contract, shared DTO or interface, a breaking dependency upgrade or a production feature flag,
follow [docs/process/IMPACT-ANALYSIS.md](docs/process/IMPACT-ANALYSIS.md). A one-file fix with no consumers needs only a one-line plan.

## Documentation stays in sync

1. Update `PROJECT-INDEX.md` ("Last updated", status) when the project state changes.
2. Update `.ai/context/project-overview.md` when how the system works changes.
3. New or changed ADRs and PDRs are listed in `docs/03-architecture/decisions/README.md`, and summarised in `PROJECT-INDEX.md`.
4. Add or change an endpoint: update `docs/05-breakdown/backend/BACKEND-INDEX.md` in the same change.
5. Never rename a published `FR-*`, `api:*`, `ADR-*` or `PDR-*` ID.
6. Run `./scripts/check-doc-links.sh` after editing many links.
7. Run `./scripts/verify-project-docs.sh` before finishing a documentation change. It follows the IDs (`check-traceability.sh`)
   and checks front matter and decision statuses (`check-context-health.sh`). Fix errors; report warnings.
8. When you review a document, update its `last_reviewed` (and `status`, `owner`) in the front matter.
9. Keep the Tier-1 files short. Put detail in `docs/` and link to it.

See [docs/process/DOCUMENTATION-SYNC.md](docs/process/DOCUMENTATION-SYNC.md).

## Where to look next

| Need | File |
|---|---|
| Scope and status | `PROJECT-INDEX.md` |
| Stack, constraints | `docs/00-project-context/PROJECT-CONTEXT.md` |
| Requirements | `docs/02-specification/SPECIFICATION.md` |
| Decisions | `docs/03-architecture/decisions/README.md` |
| How to run a decision, review or breakdown | `.ai/workflows/README.md` |
| Terms | `docs/GLOSSARY.md` |
| A module's tickets | `docs/05-breakdown/modules/` |
| Endpoints | `docs/05-breakdown/backend/BACKEND-INDEX.md` |
| Stack-specific rules | `.ai/AI-ASSISTANT-RULES.md` |
