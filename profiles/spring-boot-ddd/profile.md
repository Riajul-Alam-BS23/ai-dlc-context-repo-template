# Profile: Spring Boot with DDD layers

For backend services built with Spring Boot, Spring Data JPA and PostgreSQL, organised as bounded contexts with DDD layers and
light CQRS (commands and queries share one database).

## What it sets

| Area | Rule in short |
|---|---|
| Layers | `presentation` to `application` to `domain`, and `infrastructure` to `domain`. The domain imports no framework |
| CQRS (light) | Commands change data through aggregates; queries read data for screens. One database, no event sourcing |
| Controllers | Validate and map only. Records as DTOs, mapped with MapStruct, never JPA entities |
| Errors | Every error is an RFC 9457 `ProblemDetail` with a stable `code` and a correlation ID |
| API | `/api/v1`, `POST` to create, `PATCH` for fields, `POST .../command` for state changes, `If-Match` and `Idempotency-Key` |
| Data | Flyway only, UTC `timestamptz`, money as `numeric` plus currency, audit columns, optimistic locking, no hard deletes |
| Security | Deny by default, roles checked on the server, no secrets in the repo, no personal data in INFO logs |
| Tests | JUnit 5, AssertJ, Testcontainers PostgreSQL, ArchUnit layer rules, a `@WebMvcTest` per controller |

## Files

- [rules.md](rules.md): the block inserted into `.ai/AI-ASSISTANT-RULES.md`
- `standards/`: architecture, API conventions, database design, testing, security, tech stack
- `adr/`: ADR-001 (platform and stack) and ADR-002 (architecture pattern), both Proposed

## Apply and adapt

```bash
./scripts/apply-profile.sh spring-boot-ddd
```

Then:

1. Set real versions in `docs/standards/tech-stack.md` and accept or change the two ADRs.
2. Add your domain language (a glossary of the terms to use in code, APIs and tickets) to your rules.
3. Add your business rules, such as approval thresholds or stage gates. The profile has none on purpose. Test each on both sides of the rule.
4. Replace the example package name in `docs/standards/architecture.md` with yours.

## What it does not cover

Frontend, infrastructure and deployment, and any domain rules. Add those in your own rules or a second profile.
