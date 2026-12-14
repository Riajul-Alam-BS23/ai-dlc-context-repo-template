# AI Session Guide (for humans)

How to work with an AI assistant on {{PROJECT_NAME}} so its answers match the project.

## Every session, no exceptions

1. Open a new chat for each task (one feature, one bug, one review).
2. Load the Tier-1 files in order: `AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md`, `.ai/AI-ASSISTANT-RULES.md`.
   An agentic tool reads them by path. In a plain chat, paste them.
3. Ask it to state the project, architecture, current phase and the ALWAYS/NEVER rules.
4. **Check the answer.** If it is wrong, stop and reload. Do not continue on a wrong picture.
5. Load task context: the module doc, API entries, relevant ADRs.
6. State your intent, get a short plan, approve it, then let it edit.

Starter prompt:

```
I'm working on {{PROJECT_NAME}}. Load, in order: AGENTS.md, PROJECT-INDEX.md,
.ai/context/project-overview.md, .ai/AI-ASSISTANT-RULES.md.
Confirm the project, architecture, phase and rules before we start.
```

## Session types

| Type | Also load | Ask for |
|---|---|---|
| Feature | module doc, `FR-*` spec entries, API entries | plan, then file-change table, then implementation |
| Bug fix | module doc, the failing test or log | cause first, then the smallest fix |
| Architecture | ADRs, `BUSINESS-TECH-CONTEXT.md` | options with trade-offs, then a draft ADR |
| Review | the diff, `PR-CHECKLIST.md` | findings by severity |
| Refactor | module doc, tests | impact analysis before edits |
| Testing | `TEST-CONTEXT-{MODULE}.md` | scenarios mapped to `{MODULE}-QA-NNN` |

## During the session

- Reload the Tier-1 files after about 100 messages or when answers drift.
- Let the AI read files rather than pasting them.
- Record a decision in an ADR or PDR immediately, not later.

## Stop signals

Stop and reload if the AI invents an endpoint, a module or a rule, edits the wrong repo, skips the plan, or contradicts an ADR.

## End of session

- [ ] Plan matched what was done.
- [ ] Docs updated in the same change (index, ADRs, `BACKEND-INDEX.md`).
- [ ] Open questions written down as a PDR.
- [ ] Nothing committed without you asking.
