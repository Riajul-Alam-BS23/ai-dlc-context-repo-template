# ADR-001: Spring Boot, PostgreSQL and Flyway

- Status: Proposed
- Date: YYYY-MM-DD
- Decision makers: {names / roles}
- Supersedes: none
- Superseded by: none

Draft from the spring-boot-ddd profile. Edit it to match what your team decides, then set the status to Accepted.

## Context

We need backend services that the team can build and run reliably: typed, well supported, with strong tooling for persistence,
migrations and testing. {Add your team size, existing skills, hosting and timeline.}

## Decision

We will build services in Java with Spring Boot (Spring MVC for business services), Spring Data JPA over PostgreSQL, Flyway for schema
changes, MapStruct for mapping and Lombok for boilerplate. Versions are pinned in the root build file and listed in
`docs/standards/tech-stack.md`. Tests use JUnit 5, AssertJ, Testcontainers and ArchUnit.

## Alternatives considered

### Alternative 1: Another JVM framework (for example Quarkus or Micronaut)

- Pros: fast start-up, small memory use
- Cons: a smaller ecosystem for our needs and less team experience
- Why not chosen: {your reason}

### Alternative 2: Node.js with TypeScript

- Pros: one language across frontend and backend
- Cons: weaker fit for our domain model and transaction needs, less team experience
- Why not chosen: {your reason}

## Consequences

- Positive: a mature ecosystem, strong tooling and one well-known way to do persistence and testing.
- Negative: heavier start-up and memory use than lighter frameworks.
- Neutral: the team must keep dependency versions current (see the standards).

## References

- docs/standards/tech-stack.md
