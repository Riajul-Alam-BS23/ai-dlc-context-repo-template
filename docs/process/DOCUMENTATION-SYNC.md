# Documentation Sync

Documentation changes ship in the same pull request as the code change that made them necessary.

## Source of truth

| Fact | Lives in |
|---|---|
| Status, phase, ADR index | `PROJECT-INDEX.md` |
| How the system works | `.ai/context/project-overview.md` |
| Requirements | `docs/02-specification/SPECIFICATION.md` |
| Decisions | `docs/03-architecture/decisions/` |
| Endpoints | `docs/05-breakdown/backend/BACKEND-INDEX.md` |

Write each fact once and link to it.

## Light pass (every PR that touches docs)

- [ ] "Last updated" in `PROJECT-INDEX.md` reflects material changes.
- [ ] New or changed ADRs and PDRs appear in `docs/03-architecture/decisions/README.md`.
- [ ] `./scripts/check-doc-links.sh` passes if many links changed.
- [ ] `./scripts/verify-project-docs.sh` passes before a big docs merge.

## Deep pass (quarterly or before a major release)

Owner: a Doc DRI named per quarter. About 60-90 minutes.

- Compare technology statements across project context, ADRs, diagrams and the overview.
- Check every module doc still matches the specification and `BACKEND-INDEX.md`.
- Close or promote old PDRs.

## Do not automate

Deciding what a change means for the docs. Scripts check links, not truth.

## Audit trail

Do not keep a parallel changelog. Git history is the audit trail.
