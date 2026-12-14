---
paths:
  - "docs/03-architecture/**/*.md"
---

# Decisions and diagrams

- An open question is a PDR in `docs/03-architecture/decisions/pending/`. A decided one is an ADR. Never delete a PDR: mark it Decided and link the ADR.
- Every ADR has a `Status:` line (Proposed, Accepted, Deprecated or Superseded), a date, decision makers, at least two alternatives and the consequences.
- List every ADR and PDR file in `docs/03-architecture/decisions/README.md`.
- Never reuse or renumber an ADR or PDR ID.
- ADR-001 (platform and stack) and ADR-002 (architecture pattern) must be Accepted before the breakdown phase.
- When a decision changes the architecture, update the diagrams (`docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md`).
