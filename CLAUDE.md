This is the context repo for {{PROJECT_NAME}}. It holds documents, not code.

Follow `AGENTS.md`. It is the source of truth for every AI tool. If this file and `AGENTS.md` disagree, `AGENTS.md` wins.

The four Tier-1 files load into every session through these imports. Confirm the project, architecture and current phase before doing anything else.

@AGENTS.md
@PROJECT-INDEX.md
@.ai/context/project-overview.md
@.ai/AI-ASSISTANT-RULES.md

## Skills

Run one with `/name`. The ones marked auto also start on their own when the task matches.

| Skill | Does |
|---|---|
| `/load-context` | Loads the four hot files and confirms understanding |
| `/impact-analysis <change>` (auto) | Runs an impact analysis and stops before any edit |
| `/doc-sync` (auto) | Lists the documents a change affects and runs the checks |
| `/new-adr <title>` | Drafts an ADR and lists it in the decisions index, after approval |
| `/verify-docs` | Runs `scripts/verify-project-docs.sh` and explains fixes |
| `/update-template` | Reports template updates (read-only) |
| `/check-context` | Runs the context test (asks Claude questions, costs a few cents each) |

## Subagents

`docs-reviewer` reviews documents against the architecture checklist. `decision-researcher` researches a PDR's options. Both are read-only.

## Hooks (`.claude/settings.json`)

- **SessionStart:** states the project name, phase and status.
- **Before Edit or Write:** blocks hand edits to `.template-lock` and removal of IDs from `docs/id-registry.txt`.
- **After Edit or Write on a Markdown file:** runs the link check, and the traceability check for documents under `docs/`, and reports problems back.

The hooks need `jq`. Without it they do nothing.

## Rules

`.claude/rules/` holds short rules that load only when you touch matching files (API registry, decisions, requirements and tickets).
Keep project rules in `.ai/AI-ASSISTANT-RULES.md`. Add Claude Code specifics here only.
Personal settings go in `.claude/settings.local.json`, which is git-ignored.
