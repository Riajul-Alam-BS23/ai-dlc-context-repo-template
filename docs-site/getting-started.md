# Get started

From template to your first AI session in about 20 minutes.

!!! tip "Before you begin"
    You need a GitHub account, Git, and an AI assistant (Claude Code, Cursor, Copilot or a chat tool). No other tools.

## 1. Create your context repo

1. Open the template on GitHub and click **Use this template**, then **Create a new repository**.
2. Name it `{project}-architecture` (lowercase, hyphens). Choose private for a private project.
3. Clone it **next to** your code repos, never inside one:

```text
projects/
  my-project-architecture/   <- this context repo
  my-project-api/            <- your code
  my-project-web/            <- your code
```

## 2. Fill in the placeholders

=== "macOS / Linux / Git Bash"

    ```bash
    ./scripts/init.sh "My Project"
    ```

=== "Windows PowerShell"

    ```powershell
    ./scripts/init.ps1 -ProjectName "My Project"
    ```

It replaces the project name, the kebab-case name and the date in every Markdown file. Then delete the "Template note" at the top of `README.md`.

## 3. Write the hot files

These four files load into every AI session, so keep them short and true.

| File | What to put in it |
|---|---|
| `AGENTS.md` | Works as is. Edit only if your team's rules differ. |
| `PROJECT-INDEX.md` | Name, phase, status, modules, decisions. |
| `.ai/context/project-overview.md` | Vision, users, stack, architecture, constraints, out of scope. |
| `.ai/AI-ASSISTANT-RULES.md` | Replace the examples with your stack's ALWAYS and NEVER rules. |

!!! tip "Tool setup is included"
    The repo already has config for the two most common AI tools. Both only point at `AGENTS.md`, so the rules live in one place.

    - **Claude Code:** `CLAUDE.md` imports the four context files, with skills (`/load-context`, `/impact-analysis`, `/new-adr`, `/verify-docs`, `/doc-sync`), two read-only subagents, hooks and path-scoped rules.
    - **Cursor:** rules in `.cursor/rules/` that load the context files first and protect the API registry.

    Using another tool (Copilot, ChatGPT)? Paste the starter prompt in step 5 instead. Details: [AI tool setup](ai-tools.md).

## 4. Work through the phases

Start with **Phase 0** (`docs/00-project-context/PROJECT-CONTEXT.md`). Each phase has a template and an exit check in `PROJECT-INDEX.md`.

!!! note "You can skip phases"
    A small project can do phases 0, 1, 2 and one module of phase 5. A brownfield project spends most effort on phase 0. See the [worked example](examples/desk-booking/README.md).

## 5. Run your first AI session

Open a **new chat** for each task. In Claude Code the four files load automatically; run `/load-context` to confirm the AI understood them. In Cursor, the always-on rule loads them for you. Otherwise paste:

```text
I'm working on My Project. Load, in order: AGENTS.md, PROJECT-INDEX.md,
.ai/context/project-overview.md, .ai/AI-ASSISTANT-RULES.md.
Confirm the project, architecture, phase and rules before we start.
```

!!! warning "Check the answer"
    If the AI's summary is wrong, stop and fix the file or reload. Never continue on a wrong picture. See [context recovery](CONTEXT-RECOVERY.md).

Then add the task's own context (the module doc, API entries, ADRs), state what you want, and approve the AI's plan before it edits anything.

## 6. Keep it in sync

- Change code and docs in the same pull request ([PR checklist](docs/process/PR-CHECKLIST.md)).
- Before schema, API or shared-interface changes, do an [impact analysis](docs/process/IMPACT-ANALYSIS.md).
- Record decisions as ADRs, open questions as PDRs ([workflows](ai/workflows/README.md)).
- Run `./scripts/verify-project-docs.sh` before a big docs merge. It checks links, IDs and front matter, and CI runs it on every pull request.
- Pull the template's newer scripts and guides with `./scripts/update-from-template.sh`. See [Staying up to date](staying-up-to-date.md).

## Where next

- [Project index template](PROJECT-INDEX.md)
- [AI session guide](AI-SESSION-GUIDE.md)
- [Glossary](docs/GLOSSARY.md) and [FAQ](docs/FAQ.md)
