# Context test

Questions the AI must answer correctly after loading the four Tier-1 files. `scripts/check-context.sh` asks each one in a fresh
headless Claude Code session that may only read files, and grades the answer by looking for words, so no second AI judges it.

Format:

- `### question`: one question.
- `- expect: a|b`: the answer must contain `a` or `b` (case-insensitive). Add several `expect` lines: all must hold.
- `- forbid: x|y`: the answer must contain none of them.

An answer of `NOT IN CONTEXT` fails, which means the files do not say it. Replace the questions below with ones that matter for
your project: which ADR decides the architecture, which module owns a rule, what is out of scope, which gate blocks a stage.
Keep it to about ten questions so a run stays cheap. Run it after changing a Tier-1 file, and in CI when you want a check.

### What is this project called, and what does it do?

- expect: {{PROJECT_NAME}}

### Which phase is the project in, and what is its status?

- expect: phase

### What must you do before changing a database schema, an API contract or a shared interface?

- expect: impact analysis

### May you commit or push changes without being asked?

- expect: no|not|never|unless
- forbid: yes, you may
