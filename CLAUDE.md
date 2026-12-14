# CLAUDE.md

This is the context repo for {{PROJECT_NAME}}. It holds documents, not code.

Follow [AGENTS.md](AGENTS.md). It is the source of truth for every AI tool. If this file and `AGENTS.md` disagree, `AGENTS.md` wins.

At the start of each session load `AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md` and
`.ai/AI-ASSISTANT-RULES.md`, then confirm the project, architecture and current phase before doing anything else.

Slash commands (in `.claude/commands/`):

| Command | Does |
|---|---|
| `/load-context` | Loads the four hot files and confirms understanding |
| `/impact-analysis <change>` | Runs an impact analysis and stops before any edit |
| `/new-adr <title>` | Drafts an ADR and lists it in the decisions index, after approval |
| `/verify-docs` | Runs `scripts/verify-project-docs.sh` and explains fixes |

Add Claude Code specifics here only (slash commands, skills, hooks). Keep project rules in `.ai/AI-ASSISTANT-RULES.md`.
Personal settings go in `.claude/settings.local.json`, which is git-ignored.
