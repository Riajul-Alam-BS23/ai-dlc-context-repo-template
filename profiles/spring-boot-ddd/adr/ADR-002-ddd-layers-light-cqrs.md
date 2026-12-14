# ADR-002: DDD layers with light CQRS

- Status: Proposed
- Date: YYYY-MM-DD
- Decision makers: {names / roles}
- Supersedes: none
- Superseded by: none

Draft from the spring-boot-ddd profile. Edit it to match what your team decides, then set the status to Accepted.

## Context

The domain has real business rules, several teams will work in parallel, and we want module boundaries that tests can enforce.
{Add your domain, team structure and expected change rate.}

## Decision

Each module is a bounded context with four layers: `presentation`, `application`, `domain` and `infrastructure`. Dependencies point
inward and the domain imports no framework. The application layer separates commands (change data through aggregates) from queries
(read data for screens). Both use one PostgreSQL database: no event sourcing and no separate read database. ArchUnit tests enforce the
layer rules in every service.

## Alternatives considered

### Alternative 1: Plain layered CRUD (controller, service, repository)

- Pros: the simplest to start with, the least code
- Cons: business rules spread across services, and boundaries are not enforced
- Why not chosen: {your reason}

### Alternative 2: Full CQRS with event sourcing

- Pros: a complete audit trail, scalable reads
- Cons: much more infrastructure and complexity, eventual consistency everywhere
- Why not chosen: {your reason}

## Consequences

- Positive: rules live in the domain, modules stay separable, and layer violations fail the build.
- Negative: more classes and mapping code than plain CRUD.
- Neutral: new team members need a short introduction to the layers.

## References

- docs/standards/architecture.md
