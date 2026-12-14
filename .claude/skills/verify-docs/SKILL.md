---
description: Run the full docs check (links, IDs, front matter, decisions) and explain what to fix.
disable-model-invocation: true
allowed-tools: Bash(./scripts/verify-project-docs.sh) Bash(./scripts/check-doc-links.sh) Bash(./scripts/check-traceability.sh) Bash(./scripts/check-context-health.sh)
---

Run ./scripts/verify-project-docs.sh from the repository root and show the result.

For every failure or warning, name the file and say the smallest fix. Do not edit anything. Ask me before making a change.

Remind me that a green run does not prove the docs match the code, and suggest the next review step from docs/process/DOCUMENTATION-SYNC.md.
