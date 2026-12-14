# Changelog

Changes to the template itself, newest first. Versions follow semver:

- **Major:** a folder move or a change that needs manual migration.
- **Minor:** new files or features.
- **Patch:** fixes and wording.

`scripts/update-from-template.sh` reads this file to show a project what changed since the version it started from.

## [1.2.0] - 2026-12-14

A Claude Code layer, stack profiles, and a way to test that the AI really understands the project.

### Added

- `scripts/check-context.sh` and `.ai/context-test.md`: the context test. It asks Claude the questions in the file, in a sandbox that holds only the four Tier-1 files, and grades the answers by expected words. Costs a few cents per question. `.github/workflows/context-test.yml` runs it by hand in CI.
- Stack profiles: `profiles/` and `scripts/apply-profile.sh`. The first profile is `spring-boot-ddd` (rules, standards, two starter ADRs).
- Claude Code skills in `.claude/skills/`: `load-context`, `impact-analysis` (auto), `new-adr`, `verify-docs`, `doc-sync` (auto), `update-template`, `check-context`.
- Claude Code subagents `docs-reviewer` and `decision-researcher`, and path-scoped rules in `.claude/rules/`.
- Claude Code hooks in `.claude/hooks/`: project status at session start, a guard for `.template-lock` and the ID registry, and doc checks after a Markdown edit. They need `jq`.
- `@` imports in `CLAUDE.md`, so the four Tier-1 files load into every Claude Code session.
- `.mcp.json.example`: a GitHub MCP server entry to copy.
- `kits/code-repo/` and `scripts/export-code-kit.sh`: a `CLAUDE.md`, a pull request template and a `Docs:` line check for a code repo.
- Markers in `.ai/AI-ASSISTANT-RULES.md` for the profile block.

### Changed

- The slash commands in `.claude/commands/` became skills with the same names (`/load-context`, `/impact-analysis`, `/new-adr`, `/verify-docs`).
- `.claude/settings.json` now has hooks, and allows the new read-only checks.

### Upgrade notes

- Delete `.claude/commands/`. The skills replace it, and a skill wins over a command of the same name.
- `.claude/settings.json`, `CLAUDE.md`, `.ai/AI-ASSISTANT-RULES.md` and the context test are seed files, so the update script will not change them. Merge by hand: the `hooks` block from `.claude/settings.json`, the `@` imports from `CLAUDE.md`, the `<!-- profile:start -->` and `<!-- profile:end -->` markers around the project-specific section of the rules file, and a copy of `.ai/context-test.md`.
- Claude Code ignores a project's `.claude/settings.json`, hooks included, until you trust the folder. Run `claude` in it once and accept the trust dialog.

## [1.1.0] - 2026-12-14

Staying up to date, and checks that keep the documents honest.

### Added

- `TEMPLATE-VERSION`, this changelog, `.template-manifest` and `.template-lock` (written by `init.sh`).
- `scripts/update-from-template.sh`: reports what changed upstream and applies the safe updates. It never commits, pushes or deletes.
- `scripts/check-traceability.sh` and `docs/id-registry.txt`: follow `FR`, ticket, QA, `api:*`, ADR and PDR IDs and fail on broken or renamed ones.
- `scripts/check-context-health.sh`: front matter, review age, ADR and PDR statuses, and a size budget for the files the AI loads first.
- Front matter (`status`, `owner`, `last_reviewed`) on the hot files, phase documents and module templates.
- `.github/workflows/docs-check.yml`: runs the checks on every pull request.
- `tests/`: tests for the scripts.
- Docs: a "Staying up to date" page, glossary and FAQ entries.

### Changed

- `scripts/verify-project-docs.sh` now also runs the traceability and context-health checks.
- `scripts/init.sh` writes `.template-lock`.

### Upgrade notes

Projects created before 1.1.0 have no lock. Run
`./scripts/update-from-template.sh --adopt --name "Project Name" --version 1.0.0` once, then use the script normally.
Add front matter to your hot files and phase documents, or the new health check reports them.

## [1.0.0] - 2026-12-14

First complete version: phase documents, `AGENTS.md`, AI session and recovery guides, workflows, ADR and PDR templates,
API registry, process checklists, worked example, glossary, FAQ, Claude Code commands, Cursor rules, init and verify scripts,
and the documentation site.
