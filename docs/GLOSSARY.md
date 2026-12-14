# Glossary

Terms used in this repo. Use Ctrl-F or Cmd-F to find one.

## AI collaboration

| Term | Meaning |
|---|---|
| AI-DLC | AI-Driven Development Lifecycle: an AI assistant writes most of the code and documents; humans direct, decide and verify. |
| AI assistant | A tool that answers written instructions with text or code (Claude, ChatGPT, Cursor, Copilot). |
| Agentic tool | An AI assistant that can read and edit files and run commands in your folder. With a plain chat tool you paste file contents instead. |
| AI session | One conversation, from a new chat until you close it. The AI remembers nothing from earlier sessions, so each one starts by loading context. |
| Prompt | Any message you send to the AI. |
| Context window | The AI's limited working memory for one session. When it fills, the oldest parts are forgotten. |
| Context loading | Giving the AI the project files it needs at the start of a session. |
| Hot file / Tier-1 file | A file loaded into every session: `AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md`, `.ai/AI-ASSISTANT-RULES.md`. |
| Context recovery tiers | How much to reload when context is lost: Emergency, Standard, Task, Full. Not the same as Tier-1. See `CONTEXT-RECOVERY.md`. |
| Rules file | Standing ALWAYS and NEVER instructions for the AI: `.ai/AI-ASSISTANT-RULES.md`. |
| Plan-before-act | The AI presents a plan and file-change table and waits for approval before editing. Defined in `AGENTS.md`. |
| Drift | Two things that should match grow apart, usually docs and code. |

## Artifacts

| Term | Meaning |
|---|---|
| Context repo | The versioned repo holding docs, specs, decisions and AI rules. No application code. Named `{project}-architecture`. |
| Code repo | A repo with application code, tests and CI. A sibling of the context repo. |
| PROJECT-INDEX | The master index: phase, status, modules, key decisions. First file read each session. |
| AGENTS | The tool-agnostic policy file: plan-before-act and doc sync. |
| BACKEND-INDEX | The API registry: every endpoint's `api:*` ID and readiness status. |
| Concept note | Phase 1 document: what and why, before the spec. |
| Specification (spec) | Phase 2 document: numbered requirements with acceptance criteria. |
| ADR | Architecture Decision Record: one accepted decision, why, and the rejected alternatives. |
| PDR | Pending Decision Record: an open decision being researched. Becomes an ADR when decided. |
| Breakdown | Phase 5: the spec split into modules, sprints and tickets. |
| Module | A bounded feature area with its own breakdown doc and tickets. |

## Lifecycle and process

| Term | Meaning |
|---|---|
| The spine | The five rules every team keeps: central context repo, stable IDs, context-loaded sessions, impact analysis, docs synced with code. |
| Phases 0 to 6 | Project context, concept, specification, business and tech context, context directories (optional), breakdown, development. |
| Exit gate | A checklist a phase must pass before the next starts. |
| Bootstrap | Creating a new context repo from this template. |
| Day 0 | The first day of a project, before any code. |
| Sprint | A short fixed block of work with an agreed set of tickets. |
| Ticket | One small implementable unit with its own ID and acceptance criteria. |
| Acceptance criteria | The "done when" checks for a requirement or ticket. |
| Impact analysis | Listing everything a change touches before editing: schema, API, clients, tests, docs. |
| Blast radius | Everything a change can affect, including what the prompt never named. |
| Doc sync | Docs change in the same PR as the code that made them necessary. |
| DRI | Directly responsible individual: the one named owner of an artifact, for example the Doc DRI for `PROJECT-INDEX.md`. |
| Greenfield | A new project with no existing code or docs. |
| Brownfield | An existing codebase adopting AI-DLC; early phases capture the current state. |
| PoC | Proof of concept: a small build to test an idea; runs a light lifecycle. |

## Git and tooling

| Term | Meaning |
|---|---|
| Repository (repo) | A folder tracked by Git. |
| Clone | Download a full copy of a repo. |
| Branch | A parallel line of work. |
| Commit | A saved snapshot with a message. |
| Push | Upload commits to the shared server. |
| Pull request (PR) | A request to merge a branch, and the place for review and doc sync. |
| Merge | Combine one branch into another. |
| CI | Continuous integration: automatic tests and checks on every push. |
| Verify script | `scripts/verify-project-docs.sh`, the full mechanical docs check. |

## IDs and naming

| Term | Format | Example |
|---|---|---|
| FR ID | `FR-{MODULE}-{NNN}` | `FR-BOOKING-004` |
| Ticket ID | `{MODULE}-{NNN}` | `BOOK-003` |
| QA ticket ID | `{MODULE}-QA-{NNN}` | `BOOK-QA-001` |
| API registry ID | `api:{domain}:{slug}` | `api:auth:otp-send` |
| ADR / PDR | `ADR-{NNN}` / `PDR-{NNN}` | `ADR-001` |

IDs are never renamed once published. ADR-001 records the platform and stack, ADR-002 the architecture pattern, and both must be Accepted before Phase 5.

API registry statuses: `verified` (smoke-tested), `pending` (agreed, not confirmed), `not_deployed` (documented, missing), `deprecated` (replaced).

## Keeping it in sync

| Term | Meaning |
|---|---|
| Template version | The version in `TEMPLATE-VERSION` (semver). A project records the version it last synced with in `.template-lock`. |
| Changelog | `CHANGELOG.md`: what changed in each template version, with upgrade notes. |
| Template manifest | `.template-manifest`: marks each template file managed, seed or ignored. |
| Managed file | A file the template owns, such as scripts and process docs. `update-from-template.sh` may update it. |
| Seed file | A starter file copied once, then yours, such as `PROJECT-INDEX.md`. Never updated automatically. |
| Template lock | `.template-lock`: the version and the hash of each managed file as shipped. It lets the update script tell your edits from the template's. |
| Traceability | Following an ID from requirement to ticket, QA scenario and API, to prove nothing is missing or orphaned. `scripts/check-traceability.sh`. |
| ID registry | `docs/id-registry.txt`: the published IDs. A listed ID that disappears fails the check, which enforces "never rename an ID". |
| Front matter | The `status`, `owner` and `last_reviewed` block at the top of a document, between `---` lines. |
| Context health | The checks on front matter, decision statuses, review age and the size of the files loaded every session. `scripts/check-context-health.sh`. |
| Skill | A Claude Code instruction file (`.claude/skills/<name>/SKILL.md`) run with `/name`, or started by Claude when the task matches. |
| Subagent | A Claude Code helper with its own instructions and limited tools (`.claude/agents/`). |
| Hook | A script Claude Code runs at an event, such as session start or after an edit (`.claude/settings.json`). |
| Context test | Questions about the project asked in a fresh AI session that sees only the Tier-1 files, graded by expected words. `scripts/check-context.sh`. |
| Stack profile | A folder under `profiles/` that turns the blank project rules into real ones for a stack, plus standards and starter ADRs. |
| Code repo kit | Files for a code repo that point its AI sessions at this context repo and check for a `Docs:` line in pull requests. |
| Context budget | The word limit for the Tier-1 files. They load into every session, so they must stay small. |
