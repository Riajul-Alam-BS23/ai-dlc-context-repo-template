# Staying up to date

Two things change over time: the template (new guides, better scripts) and your own documents. This page covers both.

## Pull updates from the template

A repo made from a template never hears about later improvements. This one can.

```bash
./scripts/update-from-template.sh
```

It is a **read-only report** by default. It compares your files with the newest template and sorts them:

| Result | Meaning | What happens |
|---|---|---|
| Safe update | The template changed it, you did not | Applied by `--apply-safe` |
| Conflict | Both changed it | Never overwritten. Use `--diff <file>` and merge by hand |
| Kept | Only you changed it | Left alone |
| New managed file | The template added a file it owns | Added by `--apply-safe` |
| New seed file | A new starter file | Listed. Copied only with `--add-seeds` |
| Removed upstream | The template dropped it | Your copy stays |

```bash
./scripts/update-from-template.sh --apply-safe     # needs a clean git tree, so one diff shows every change
git diff                                           # review
```

The script never commits, pushes or deletes anything.

!!! info "Which files can be updated?"
    `.template-manifest` marks each file **managed** (the template owns it: scripts, workflows, process docs, glossary, FAQ, Claude and Cursor config) or **seed** (copied once, then yours: `AGENTS.md`, the index, the phase documents, your rules).
    Your project content is never touched.

**Made your repo before 1.1.0?** Create the lock once, with the version you started from:

```bash
./scripts/update-from-template.sh --adopt --name "My Project" --version 1.0.0
```

See the [changelog](changelog.md) for what changed in each version.

## Checks that keep documents honest

Run everything with `./scripts/verify-project-docs.sh`. It includes these checks, which you can also run alone.

### Traceability: `check-traceability.sh`

Follows the IDs across your documents:

- **Fails** when an `FR-*`, `api:*`, ADR or PDR ID is used but never defined, is defined twice, or is malformed.
- **Fails** when a published ID disappears. IDs listed in `docs/id-registry.txt` are never renamed or removed.
- **Warns** about a requirement no module covers, a must-have with no QA scenario, and a module that uses an API that is `pending`, `not_deployed` or `deprecated`.

Once an ID is published, record it:

```bash
./scripts/check-traceability.sh --update-registry
```

The check stays quiet until you define your first requirement.

### Context health: `check-context-health.sh`

Checks the documents the AI relies on:

- **Front matter** on the hot files, phase documents and module documents:

  ```yaml
  ---
  status: draft            # draft | review | approved | deprecated
  owner: Priya             # required once status is review or approved
  last_reviewed: 2026-12-14
  ---
  ```

- ADRs and PDRs have a valid `Status:` line.
- A document is not **approved** while placeholders remain.
- A document not reviewed for 90 days gets a warning, matching the quarterly doc pass.
- The files loaded every session stay under a word budget, so the AI's starting context stays lean.

### On every pull request

`.github/workflows/docs-check.yml` runs the same checks in CI, so documents are checked in the same pull request as the code change that needs them. Adjust it in your project as you like.

## Where next

- [PR checklist](docs/process/PR-CHECKLIST.md)
- [Documentation sync](docs/process/DOCUMENTATION-SYNC.md)
- [Glossary](docs/GLOSSARY.md) and [FAQ](docs/FAQ.md)
