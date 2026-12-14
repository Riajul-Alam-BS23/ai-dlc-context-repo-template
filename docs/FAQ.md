# FAQ

Terms are defined in [GLOSSARY.md](GLOSSARY.md).

## General

**Do I put application code in the context repo?** No. It holds documents, decisions and AI rules. Code lives in sibling code repos.

**Which files does the AI load every session?** `AGENTS.md`, `PROJECT-INDEX.md`, `.ai/context/project-overview.md`, `.ai/AI-ASSISTANT-RULES.md`, in that order.

**How is this different from Jira or Confluence?** Jira tracks sprints and assignees. Confluence is a wiki for people. The context repo is versioned, structured by phase, tied to code PRs, and written for the AI to load. They complement each other.

**Who updates `PROJECT-INDEX.md`?** The Doc DRI, plus whoever ships a milestone or an API readiness change. Not every developer on every PR, but the status must stay honest.

## Setup

**What do the double-brace placeholders in the template mean?** They are filled by `scripts/init.sh` (or `init.ps1` on Windows): the project name, a kebab-case name for repo names, and today's date. Single-brace text such as `{module}` is for you to fill by hand.

**`init.sh` failed. What now?** Do it by hand: replace the three placeholders with your editor's search and replace across the folder, then run `git init` if needed. Or ask your AI tool to do the same replacement and review the result.

**Can I rename the context repo?** Yes. Kebab-case, ending in `-architecture` or `-context`. Rename it on the host too and update links in other repos.

**A folder is empty. Is that a problem?** No. Empty phase folders are fine. Do not load them into AI sessions. Fill them when the phase needs them.

**We have no HTTP API. Do we need `BACKEND-INDEX.md`?** No. Delete `docs/05-breakdown/backend/` and `docs/process/AGENT-RULES-BACKEND-API.md`, and remove them from `scripts/verify-project-docs.sh` if you listed them as required.

## Documentation

**Can I rename an `FR-*` or `api:*` ID?** Avoid renaming an `FR-*` once the breakdown refers to it. Never rename a published `api:*` ID: add a new one and mark the old one `deprecated` with a pointer.

**Docs drifted from code. How do I recover?**

1. Name a DRI for a deep pass (`docs/process/DOCUMENTATION-SYNC.md`).
2. Run `./scripts/verify-project-docs.sh`.
3. Bring `PROJECT-INDEX.md` and `project-overview.md` up to date.
4. Fix the API registry and spec gaps before the next sprint.

**Where does a decision go?** Open question: a PDR under `docs/03-architecture/decisions/pending/`. Decided: an ADR in `docs/03-architecture/decisions/`. Both are listed in `decisions/README.md`.

## AI sessions

**Should I start a new chat for each task?** Yes, when you switch task, module, feature or repo. Load the Tier-1 files and add only the new task's context. Continue the same chat only for the same ticket on the same day.

**When is impact analysis required?** Before changes to schema, API contracts, shared interfaces or cross-cutting config, even when the prompt sounds small. If other parts rely on the thing you change, do it. See `docs/process/IMPACT-ANALYSIS.md`.

**The AI only changed the column I named. Is that enough?** No. It usually misses migrations, serializers, clients, tests and docs. Ask for a full impact analysis before merging.

**New chat or context refresh?** New chat for a new ticket or feature. Context refresh (reload the hot files in the same chat) for the same ticket in a long session or when the AI drifts.

**The AI gets project facts wrong after loading the Tier-1 files.** Stop. Fix `project-overview.md` or `AI-ASSISTANT-RULES.md`, then reload. Do not code on bad context.

**The AI wants to edit the wrong repo.** Say it: code changes go in the code repo, doc changes in the context repo. Give the paths in your request.

**The session context is too large.** Use the recovery tiers in `CONTEXT-RECOVERY.md`. Load the module doc and the relevant API entries, not the whole `docs/` tree.

## Roles

**PM: do I need to understand ADRs?** Read the summary in `PROJECT-INDEX.md`. Read full ADRs when you judge feasibility or scope impact.

**Developer: do I write the specification?** Usually not; the PM owns `FR-*`. Propose spec changes through a PR the PM reviews.

**Architect: do I write module tickets?** The dev lead writes the breakdown. The architect checks it against the ADRs and the API registry.

## Example

A small worked project is in [../examples/desk-booking/README.md](../examples/desk-booking/README.md).
