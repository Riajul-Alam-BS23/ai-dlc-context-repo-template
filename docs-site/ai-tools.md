# AI tool setup

The repo ships ready-made setup for Claude Code and Cursor. Every tool-specific file points back to `AGENTS.md`, so the rules live in one place.

## Claude Code

### The four Tier-1 files load by themselves

`CLAUDE.md` imports `AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md` and `.ai/AI-ASSISTANT-RULES.md` with `@` lines, so
every session starts with them. Keep them short: `check-context-health.sh` warns when they grow past a word budget.

### Skills

Run one with `/name`. The two marked **auto** also start on their own when the task matches.

| Skill | Does |
|---|---|
| `/load-context` | Loads the four files and confirms understanding |
| `/impact-analysis <change>` **auto** | Runs an impact analysis and stops before any edit |
| `/doc-sync` **auto** | Lists the documents a change affects and runs the checks |
| `/new-adr <title>` | Drafts an ADR and lists it in the decisions index, after approval |
| `/verify-docs` | Runs the full docs check and explains fixes |
| `/update-template` | Reports template updates, read-only |
| `/check-context` | Runs the context test (below) |

### Subagents

`docs-reviewer` reviews documents against the architecture checklist. `decision-researcher` researches a PDR's options on the web and returns a comparison table.
Both are read-only.

### Path-scoped rules

`.claude/rules/` holds short rules that load only when you touch matching files: the API registry, decisions and diagrams, requirements and tickets.

### Hooks

| When | What |
|---|---|
| Session start | States the project name, phase and status |
| Before an Edit or Write | Blocks hand edits to `.template-lock`, and removal of IDs from `docs/id-registry.txt` |
| After an Edit or Write on a Markdown file | Runs the link check, and the ID check for documents under `docs/`, and tells the AI what to fix |

!!! warning "Trust the folder once"
    Claude Code ignores a project's `.claude/settings.json`, including its hooks and permissions, until you trust the folder.
    Run `claude` in the repo once and accept the trust dialog. The hooks also need `jq`, and do nothing without it.

### MCP servers

`.mcp.json.example` holds a GitHub server entry. To use it, copy it to `.mcp.json`, set `GITHUB_PAT` in your environment and approve the server when asked.
Never put a token in the file. For Jira and Confluence, use Atlassian's current MCP instructions: the address and sign-in change, so they are not copied here.

## The context test

Does the AI really understand the project? `./scripts/check-context.sh` asks every question in `.ai/context-test.md` in a fresh headless Claude session
that can see **only** the four Tier-1 files, and grades each answer by expected words. A stale or vague file fails, and "NOT IN CONTEXT" shows what is missing.

```bash
./scripts/check-context.sh --dry-run     # show the questions, spend nothing
./scripts/check-context.sh               # run them (about 5 to 10 cents per question)
```

Replace the four starter questions with ones that matter for your project. A manual CI job (`context-test.yml`) can run it with an API key.

## Cursor

`.cursor/rules/` has an always-on rule that loads the context files first, and a rule for the API registry.

## Other tools

Paste the starter prompt from [Get started](getting-started.md). `AGENTS.md` is the shared source of truth.

## Stack profiles

A profile turns the blank project-specific rules into real ones. The first is **Spring Boot with DDD layers**.

```bash
./scripts/apply-profile.sh spring-boot-ddd
```

It fills the rules block, copies standards into `docs/standards/` and adds two starter ADRs. See [Stack profiles](profiles/README.md).

## Code repo kit

Your code lives in other repos. `./scripts/export-code-kit.sh ../my-project-api` copies a short `CLAUDE.md`, a pull request template and a check that every
pull request has a `Docs:` line into a code repo, so the code repo's AI sessions read this context repo and its pull requests name the matching documentation change.
