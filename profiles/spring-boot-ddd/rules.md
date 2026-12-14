### ALWAYS

- Keep dependencies pointing inward: `presentation` to `application` to `domain`, and `infrastructure` to `domain`. The domain imports no Spring, JPA or servlet classes.
- Separate commands (change data through aggregates) from queries (read data for screens). Same database, no event sourcing.
- Let controllers validate and map only. They take and return record DTOs mapped with MapStruct.
- Put `@Transactional` on the application layer, never on controllers or repositories.
- Return every error as an RFC 9457 `ProblemDetail` with a stable `code` and the correlation ID (`docs/standards/api-conventions.md`).
- Use `Instant` in Java and `timestamptz` in the database. Read time through a clock abstraction, never `Instant.now()` directly.
- Hold money as `BigDecimal` with a currency code (`numeric(14,2)` plus `char(3)`).
- Change the schema through Flyway only. Add a new migration; never edit a merged one.
- Give every business table `created_at`, `created_by`, `updated_at`, `updated_by` and `version` (optimistic locking).
- Check business rules and gates in the backend, never only in the frontend, and test each rule on both sides.
- Check roles on the server for every request. Deny by default.
- Read the module doc and its `FR-*` entries before coding a change.

### NEVER

- Return or accept a JPA entity in a controller.
- Use field injection, or Lombok `@Data` on an entity.
- Use `float` or `double` for money or percentages.
- Hard-delete business data.
- Query another service's schema. Reference its data by ID only.
- Put a secret in the repository, or personal data or financial values in an INFO log.
- Build SQL by string concatenation.
- Expose a stack trace, SQL or a class name in a response.
- Disable a failing test to get a green build, or use H2 for persistence tests (use Testcontainers with PostgreSQL).
- Override a dependency version in a module. Versions live in the root build file.

### Architecture and code standards

- Layout: `<base package>.<service>.<module>.{presentation,application,domain,infrastructure}`; entities in `domain/entities`.
- One `@RestControllerAdvice` per service turns every exception into a `ProblemDetail`.
- Java style: records for DTOs and value objects, `Optional` only as a return type, no wildcard imports.
- Full standards: `docs/standards/` (architecture, API conventions, database design, testing, security, tech stack).

### Pre-commit checklist

- [ ] The full build passes, including tests (`./mvnw clean verify` or your equivalent).
- [ ] New or changed endpoints are in `docs/05-breakdown/backend/BACKEND-INDEX.md`.
- [ ] Docs updated in the same change (index, ADR, module doc).
- [ ] No secrets, generated files or local config.
