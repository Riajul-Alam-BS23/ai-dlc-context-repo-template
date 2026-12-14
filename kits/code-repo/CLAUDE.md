# CLAUDE.md

This is a code repo. Its rules, decisions and requirements live in the context repo `{{CONTEXT_REPO}}`, a sibling folder.

Work with both repos open: `claude --add-dir ../{{CONTEXT_REPO}}`.

Before any task:

1. Read `../{{CONTEXT_REPO}}/AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md` and `.ai/AI-ASSISTANT-RULES.md`, in that order.
2. Read the module document and the `FR-*` requirements for the task, in `../{{CONTEXT_REPO}}/docs/`.
3. For an endpoint, use only `verified` rows of `docs/05-breakdown/backend/BACKEND-INDEX.md`. Never invent a path.
4. Present a plan and wait for approval before editing (see the context repo's `AGENTS.md`).

Rules for changes:

- Run an impact analysis before changing a schema, an API contract or a shared interface (`docs/process/IMPACT-ANALYSIS.md` in the context repo).
- Documents change in a matching pull request in the context repo. Put its link on the `Docs:` line of this repo's pull request, or write `Docs: none needed`.
- Never rename a published `FR-*`, `api:*`, ADR or PDR ID.
- Do not commit, push or merge unless asked.

Add this repo's build and test commands and coding conventions below.
