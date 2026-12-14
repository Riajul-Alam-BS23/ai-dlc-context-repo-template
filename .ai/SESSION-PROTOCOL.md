# Session Protocol

How an AI session starts, runs and ends. Keep as is; tool-specific notes go in `CLAUDE.md` or the tool's own config.

## Session types

| Type | Goal | Output |
|---|---|---|
| Planning | decide approach | plan, ADR or PDR draft |
| Implementation | change code or docs | approved file changes |
| Review | check a change | findings by severity |
| Research | answer a question | summary with sources, no edits |

## Lifecycle

### Start

1. Load Tier-1 files (`AGENTS.md`).
2. AI states project, architecture, phase and rules. Human verifies.
3. Human states the goal. AI loads task context.

### Active work

1. AI presents a plan and a file-change table. Human approves.
2. AI works in small steps and tracks multi-step tasks (three or more steps) as a checklist.
3. Decisions are written down at once: ADR for decided, PDR for open. Do not defer documentation.

### End

1. Summarise what changed and what is left.
2. Confirm docs are in sync (`PR-CHECKLIST.md`).
3. List open questions as PDRs.
4. Leave committing to the human.

## Do and don't

- Do let the AI read files by path rather than pasting.
- Do start a new chat per task.
- Don't continue after a wrong context summary. Reload.
- Don't let one session span unrelated tasks.

## Interruptions

If a session is cut off, start a new one with Emergency recovery (`CONTEXT-RECOVERY.md`) and paste a short status: goal, done, next.
