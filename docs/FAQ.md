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

**How do I get the template's newer scripts and guides into my project?** Run `./scripts/update-from-template.sh` for a read-only report, then `--apply-safe` on a clean git tree. It updates only files the template owns and you did not change, lists conflicts for you to merge, and never commits or deletes. See the "Staying up to date" page on the site.

**My repo was made before the lock existed.** Run `./scripts/update-from-template.sh --adopt --name "My Project" --version 1.0.0` once, using the version you started from.

**The traceability check says an ID is "gone". What now?** A published ID (listed in `docs/id-registry.txt`) is no longer defined. Restore it, or keep its row and mark it `deprecated`. IDs are never renamed. If you truly never published it, remove it from the registry by hand and say why in the PR.

**Why does the health check want an owner?** A document that is `review` or `approved` needs a named person, so someone is responsible for keeping it true. `draft` documents may have no owner yet.

**The Tier-1 size warning keeps appearing.** The four files loaded every session are over the word budget. Move detail into `docs/` and link to it. Raise the limit with `--budget` only if the extra content really belongs in every session.

**Claude Code ignores my hooks and permissions.** It ignores a project's `.claude/settings.json` until you trust the folder. Run `claude` in the repo once and accept the trust dialog. The hooks also need `jq`.

**What does the context test cost, and when do I run it?** About 5 to 10 cents per question, using your Claude login. Run it after changing a Tier-1 file. Start with `--dry-run`. Keep it to about ten questions.

**The context test says NOT IN CONTEXT.** The four Tier-1 files do not contain that fact. Add it to the right file (briefly), or link to where it lives, then run the test again.

**How do I use the Spring Boot profile?** `./scripts/apply-profile.sh spring-boot-ddd`, then set versions in `docs/standards/tech-stack.md` and accept or change ADR-001 and ADR-002. It fills the block between the profile markers in `.ai/AI-ASSISTANT-RULES.md`, so keep those markers.

**How do I connect my code repo?** `./scripts/export-code-kit.sh ../my-project-api` copies a `CLAUDE.md`, a pull request template and a `Docs:` line check into it.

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
