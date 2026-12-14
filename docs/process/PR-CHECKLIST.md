# PR Checklist

## Always

- [ ] Plan was approved before edits (`AGENTS.md`).
- [ ] No published `FR-*`, `api:*`, `ADR-*` or `PDR-*` ID was renamed.
- [ ] If an HTTP endpoint was added, removed or changed, `BACKEND-INDEX.md` is updated.
- [ ] Impact analysis was done for schema, API or shared-interface changes.
- [ ] Links checked (`./scripts/check-doc-links.sh`) if many were edited.
- [ ] `./scripts/verify-project-docs.sh` passes (links, IDs, front matter, decisions). CI runs it on the pull request.
- [ ] New `FR-*`, `api:*`, ADR or PDR IDs are published: `./scripts/check-traceability.sh --update-registry`.
- [ ] `last_reviewed` (and `status`, `owner`) updated on every document you reviewed.

## Architecture or spec changes

- [ ] `PROJECT-INDEX.md` "Last updated" and status are current.
- [ ] `.ai/context/project-overview.md` updated if how the system works changed.
- [ ] New ADRs and PDRs are in `docs/03-architecture/decisions/README.md`; decided PDRs are marked Decided.
- [ ] Diagrams updated if the architecture changed (`docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md`).

## Code PRs (in the code repo)

- [ ] The PR links the `FR-*` IDs it implements.
- [ ] Docs in this repo are updated in a matching PR, or the PR says why not.
