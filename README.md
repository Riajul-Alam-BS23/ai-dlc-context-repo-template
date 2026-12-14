# {{PROJECT_NAME}} Context Repo

> Template note: this repo is a template. After "Use this template", run `./scripts/init.sh "My Project"`,
> then delete this note. Docs site: https://riajul-alam-bs23.github.io/ai-dlc-context-repo-template/
> To publish your own project's site, see the comment at the top of `.github/workflows/pages.yml`.

The context repo holds what a person or an AI assistant must know about **{{PROJECT_NAME}}** before touching code:
scope, specification, decisions, module breakdown, API registry and working rules. It holds **no application code**.
Code lives in sibling repos (for example `{{PROJECT_KEBAB}}-api`, `{{PROJECT_KEBAB}}-web`).

## Start here

| You are | Read |
|---|---|
| Anyone | [PROJECT-INDEX.md](PROJECT-INDEX.md) |
| Starting an AI session | [AI-SESSION-GUIDE.md](AI-SESSION-GUIDE.md) |
| AI lost context | [CONTEXT-RECOVERY.md](CONTEXT-RECOVERY.md) |
| Opening a PR | [docs/process/PR-CHECKLIST.md](docs/process/PR-CHECKLIST.md) |
| Looking for a term or an answer | [docs/GLOSSARY.md](docs/GLOSSARY.md), [docs/FAQ.md](docs/FAQ.md) |
| Wanting to see a finished example | [examples/desk-booking/README.md](examples/desk-booking/README.md) |
| Running a decision, review or task breakdown | [.ai/workflows/README.md](.ai/workflows/README.md) |

## Layout

```
.ai/                       AI hot files: rules, session protocol, project overview
  workflows/               decision, review, task breakdown, design and API mapping procedures
  context/services/        per-service context template
docs/
  GLOSSARY.md  FAQ.md      terms and common questions
  00-project-context/      Phase 0  problem, stack, constraints
  01-concept/              Phase 1  concept note
  02-specification/        Phase 2  requirements with FR-* IDs
  03-context/              Phase 3  business and technical context, pending decisions
  03-architecture/         ADRs and diagrams
  04-context-directories/  Phase 4  optional domain slices
  05-breakdown/            Phase 5  modules, sprints, backend API registry
  06-development/          Phase 6  test context per module
  process/                 impact analysis, doc sync, PR checklist
templates/                 copy-paste scaffolds (tickets, API reference, commit messages)
examples/desk-booking/     a small filled-in example of the main documents
profiles/                  stack profiles (rules, standards, starter ADRs)
kits/code-repo/            files for a code repo that sits next to this one
scripts/                   init, template update, link/ID/health checks, full docs verify
tests/                     tests for the scripts (template maintainers)
TEMPLATE-VERSION  CHANGELOG.md  .template-manifest   versioning and the upgrade path
AGENTS.md  CLAUDE.md       rules every AI tool follows
.claude/                   Claude Code: skills, subagents, hooks, path rules, shared settings
.cursor/rules/             Cursor: rules that point to AGENTS.md
```

## The five rules (the spine)

1. One central context repo, separate from code.
2. Stable requirement and API IDs. Never rename a published ID.
3. Every AI session loads the hot files first, and the human checks the AI understood.
4. Impact analysis before schema, API or shared-interface changes.
5. Docs change in the same PR as the code.

## Using the template

1. Click **Use this template**. Name the new repo `{project}-architecture`.
2. Clone it next to your code repos. Never nest code inside it.
3. Run `./scripts/init.sh "My Project"` (or `./scripts/init.ps1 -ProjectName "My Project"` on Windows) to fill the placeholders, then delete the init note above.
4. Work through the phases in [PROJECT-INDEX.md](PROJECT-INDEX.md). Skip phases that do not apply
   (greenfield 0-1-2-3-(4)-5-6, brownfield heavy 0 then deltas, proof of concept 0-2 plus one module).
5. Replace the example rules in `.ai/AI-ASSISTANT-RULES.md` with your stack's rules.
