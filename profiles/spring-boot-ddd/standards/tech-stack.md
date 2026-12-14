# Tech stack standards

Set real versions here and in the root build file, then record them in ADR-001. Never override a version in a module.

| Area | Choice | Version |
|---|---|---|
| Language | Java | {…} |
| Framework | Spring Boot, Spring Cloud | {…} |
| Web | Spring MVC for business services. Spring Cloud Gateway (WebFlux) for the gateway only | |
| Persistence | Spring Data JPA, PostgreSQL | {…} |
| Migrations | Flyway, one history per service | |
| Boilerplate | Lombok for getters, builders and constructors. No `@Data` on JPA entities | |
| Mapping | MapStruct (keep the annotation processor order: Lombok, lombok-mapstruct-binding, MapStruct) | {…} |
| Config | Spring Cloud Config client | |
| Observability | Actuator (`health`, `info`). Add more only with a reason | |
| API docs | springdoc-openapi | {…} |
| Build | Maven or Gradle through the wrapper. Do not install it globally | |
| Tests | JUnit 5, AssertJ, Testcontainers, ArchUnit | {…} |

## Dependency rules

- Add a dependency only when the code needs it. Check whether a plain API is enough first.
- Do not add a dependency to the shared library unless every service needs it.
- Do not change a module's annotation processor paths: it silently disables MapStruct. Add a test that catches it.
- Versions go in the root build file's dependency management or properties.

## Java style

- Records for DTOs and value objects. Classes for entities and services.
- `Optional` only as a return type, never a field or parameter.
- `Instant` for time, `BigDecimal` for money, `UUID` for ids.
- No wildcard imports, no unused imports.
- Small methods and early returns. Keep a class focused on one use case or one concept.
