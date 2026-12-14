# Stack profiles

A profile turns the blank project-specific section of `.ai/AI-ASSISTANT-RULES.md` into real rules, and adds the standards
documents and starter decisions for a stack.

| Profile | For |
|---|---|
| [spring-boot-ddd](spring-boot-ddd/profile.md) | Spring Boot services with DDD layers, light CQRS, PostgreSQL and Flyway |

## Apply one

```bash
./scripts/apply-profile.sh spring-boot-ddd
```

It does three things, and never touches anything outside them:

1. Replaces the text between `<!-- profile:start -->` and `<!-- profile:end -->` in `.ai/AI-ASSISTANT-RULES.md` with the profile's rules. Run it again to refresh that block.
2. Copies the profile's standards into `docs/standards/` (existing files are kept unless you pass `--force`).
3. Copies the starter ADRs (status Proposed) into `docs/03-architecture/decisions/` and lists them in the decisions index.

Then edit the result: the profile is a starting point, not a rulebook to obey blindly. Change a rule in your project's copy and record why in an ADR.

## Add a profile

Make a folder `profiles/<name>/` with:

| File | Purpose |
|---|---|
| `profile.md` | What the profile covers, who it is for, how to adapt it |
| `rules.md` | The block that goes between the markers: ALWAYS, NEVER, standards, pre-commit checklist |
| `standards/*.md` | Standards documents, copied to `docs/standards/` |
| `adr/ADR-001-*.md`, `adr/ADR-002-*.md` | Starter decisions with `Status: Proposed` |

Keep a profile to rules that are true for every project on that stack. Put project-specific rules in the project's own copy.
