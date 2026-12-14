# {{PROJECT_NAME}} Context Repo

> Template note: this repo is a template. After "Use this template", run `./scripts/init.sh "My Project"`,
> then delete this note.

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

## Layout

```
.ai/                       AI hot files: rules, session protocol, project overview
docs/
  00-project-context/      Phase 0  problem, stack, constraints
  01-concept/              Phase 1  concept note
  02-specification/        Phase 2  requirements with FR-* IDs
  03-context/              Phase 3  business and technical context, pending decisions
  03-architecture/         ADRs and diagrams
  04-context-directories/  Phase 4  optional domain slices
  05-breakdown/            Phase 5  modules, sprints, backend API registry
  06-development/          Phase 6  test context per module
  process/                 impact analysis, doc sync, PR checklist
templates/                 copy-paste scaffolds (tickets)
scripts/                   init and link check
AGENTS.md  CLAUDE.md       rules every AI tool follows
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
3. Run `./scripts/init.sh "My Project"` to fill the placeholders, then delete the init note above.
4. Work through the phases in [PROJECT-INDEX.md](PROJECT-INDEX.md). Skip phases that do not apply
   (greenfield 0-1-2-3-(4)-5-6, brownfield heavy 0 then deltas, proof of concept 0-2 plus one module).
5. Replace the example rules in `.ai/AI-ASSISTANT-RULES.md` with your stack's rules.

## Credit

Structure adapted from the AI-DLC Playbook: https://mirrayan.github.io/AI-DLC-playbook/
(https://github.com/MirRayan/AI-DLC-playbook). Text here is written for this template.
