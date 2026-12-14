---
description: Run the context test, which asks Claude questions about the project and grades the answers. Costs a few cents per question.
disable-model-invocation: true
allowed-tools: Bash(./scripts/check-context.sh *)
---

The context test starts a fresh headless Claude session per question in .ai/context-test.md, with only the four Tier-1 files visible, and grades each answer by expected words. It uses my Claude login and costs about 5 to 10 cents per question.

1. Tell me how many questions there are (`./scripts/check-context.sh --dry-run`) and the likely cost. Wait for my go-ahead.
2. Run ./scripts/check-context.sh and show the result.
3. For each failed question, say which Tier-1 file should say the missing fact, and propose the smallest edit. Do not edit anything without my approval.
