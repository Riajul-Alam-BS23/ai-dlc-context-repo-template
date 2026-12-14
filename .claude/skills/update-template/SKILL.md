---
description: Check for newer template versions and explain what would change. Use to see whether this project's scripts, workflows and process docs are out of date.
disable-model-invocation: true
allowed-tools: Bash(./scripts/update-from-template.sh) Bash(./scripts/update-from-template.sh --diff *)
---

Run ./scripts/update-from-template.sh (a read-only report) and summarise it:

- The version this project has and the latest version, and what the changelog says changed.
- Safe updates, conflicts, new files and removed files, one line each.
- For each conflict, run the script with `--diff <file>` and say what differs and how to merge it.

Do not apply anything. If there is something safe to apply, tell me the command (`./scripts/update-from-template.sh --apply-safe`, which needs a clean git tree) and wait for my go-ahead. Never commit.
