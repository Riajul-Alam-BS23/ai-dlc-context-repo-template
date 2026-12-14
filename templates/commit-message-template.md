# Commit message template

Agree one convention per project and write it in `.ai/AI-ASSISTANT-RULES.md`. Two levels are suggested.

## Everyday commits: one line

```
type(scope): summary
```

- `type`: feat, fix, docs, refactor, test, chore.
- `scope`: the module or area, optional.
- Summary: imperative, present tense, at most 72 characters, no full stop.

Examples:

```
docs(adr): accept ADR-003 token format
docs(breakdown): add booking module tickets
```

## Architecture commits: with a body

For a commit that lands several ADRs, a new service or a phase completion.

```
type(scope): summary

What was done and why, in two to four short paragraphs.
Mention the trade-offs accepted.

Decisions:
- ADR-NNN: {title}, {one-line summary}

Impact:
- {services, teams, docs or diagrams affected; breaking changes}

Next steps:
- {action}
```

Rules:

- List every ADR the commit adds or changes.
- Say what is affected, not only what changed.
- Do not put secrets, personal data or internal URLs in a message.
- Add any tool or co-author trailers only if your team's rules ask for them.

Bad: `updated files`, `architecture work`. Good: `docs(adr): finalise payment and monitoring decisions`.
