# Context Recovery

When an AI session loses or corrupts context, reload in tiers. Stop at the first tier that fixes it.

| Tier | Time | Load |
|---|---|---|
| Emergency | 1 min | `PROJECT-INDEX.md`, `.ai/AI-ASSISTANT-RULES.md` |
| Standard | 3 min | Emergency + `.ai/context/project-overview.md`, `AGENTS.md` |
| Task | 5 min | Standard + the module doc, API entries, ADRs for the task |
| Full | 10 min | Task + `docs/00-` to `docs/03-` phase documents |

## Verification questions

After loading, ask the AI:

1. What is the project, and what phase is it in?
2. What is the architecture and which ADR decides it?
3. Name three NEVER rules.
4. Which module and which `FR-*` IDs does this task touch?
5. What is out of scope?

A wrong answer means reload. Do not patch it with more chat.

## Load by session type

| Session | Add to Standard |
|---|---|
| New feature | module doc, spec entries, `BACKEND-INDEX.md` |
| Bug | module doc, logs, related test context |
| Architecture | ADRs, `BUSINESS-TECH-CONTEXT.md`, diagrams |
| Review | diff, `docs/process/PR-CHECKLIST.md` |
| Refactor | module doc, `docs/process/IMPACT-ANALYSIS.md` |

## When context is corrupted

Symptoms: invented paths, renamed IDs, contradicting an ADR, wrong repo.
Fix: start a new chat, load Emergency then Task, run the verification questions, then restate the task.

## Keep it healthy

- Prefer one canonical write-up over copying facts into many files.
- Keep hot files short. Move detail into `docs/` and link to it.
- Run `./scripts/check-doc-links.sh` after restructuring.
