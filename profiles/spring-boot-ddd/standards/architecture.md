# Architecture standards

Applies to every service. Adapt the names; keep the shape.

## Modules and packages

- One build module per service, each with its own application class, configuration and tests.
- A shared library holds only generic cross-cutting web code (correlation ID filter, security baseline, error handler, paging).
  It holds no business code and no database code.
- A service never depends on another service's code. Share through an API.

Base package `com.example.<service>`. Each business module is a direct sub-package, so Spring Modulith (or ArchUnit) detects it:

```
com.example.orders
├── OrdersApplication
└── shipments/                 one bounded context
    ├── presentation/          controllers, request and response records
    ├── application/           commands/, queries/, usecases, ports
    ├── domain/                enums and domain rules
    │   └── entities/          aggregate root and entities
    └── infrastructure/        Spring Data repositories, mappers
```

Do not add a package that is not a business module (such as `core`) as a direct sub-package.

## Layers

Dependencies point inward: `presentation` to `application` to `domain`, and `infrastructure` to `domain`. The domain imports no
Spring, JPA or servlet classes. A module depends on another module only through that module's base package, never its sub-packages.
An ArchUnit test in each service enforces this.

## CQRS (light)

`application/commands` changes data through aggregates. `application/queries` reads data for screens. Both use the same database.
No event sourcing and no separate read database.

## Controllers

- Validate and map only. Take and return record DTOs, mapped with MapStruct. Never return a JPA entity.
- Constructor injection only.
- Validate input with Bean Validation on the DTO.

## Errors

One `@RestControllerAdvice` per service returns an RFC 9457 `ProblemDetail` for every error, with a stable `code`. Never expose stack
traces, SQL or class names. Status codes and codes are in [api-conventions.md](api-conventions.md).

## Persistence

- Flyway only. Name migrations `V<n>__<short_description>.sql`. Never edit a merged migration.
- Each service owns its schema and never queries another's. Other services' data is referenced by ID.
- Lazy loading off by default. Fetch what a use case needs with a query or an entity graph.

## Transactions

`@Transactional` goes on the application layer. Keep transactions short. Do not call other services inside one when you can avoid it.

## Cross-service calls

Call another service through a client in the calling service. Store only its IDs.
