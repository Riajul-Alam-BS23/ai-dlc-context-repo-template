# Changelog

Changes to the template itself, newest first. Versions follow semver:

- **Major:** a folder move or a change that needs manual migration.
- **Minor:** new files or features.
- **Patch:** fixes and wording.

`scripts/update-from-template.sh` reads this file to show a project what changed since the version it started from.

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
