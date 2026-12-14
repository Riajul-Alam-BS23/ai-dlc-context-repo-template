# Database design standards

| Topic | Rule |
|---|---|
| Engine | PostgreSQL |
| Layout | One database, one schema per service. Services never query each other's schema |
| Cross-service links | Plain UUID columns, no foreign keys across schemas |
| Migrations | Flyway, one history per service: `V1__init.sql`, `V2__add_x.sql`. Never edit a merged one |
| Primary keys | `uuid`, default `gen_random_uuid()` |
| Business references | Readable codes, unique per table (`SH-26-0412`), from a per-type sequence |
| Money | `numeric(14,2)` plus `currency char(3)` (ISO 4217). `BigDecimal` in Java. Never `float` or `double` |
| Status and type fields | `varchar` with a `CHECK` constraint, not a Postgres `ENUM` |
| Timestamps | `timestamptz`, stored in UTC. `Instant` in Java. Never `LocalDateTime` for an event |
| Time zones | When a time depends on a place or user, add `<column>_zone` with an IANA id (`Europe/London`), never an abbreviation |
| Naming | `snake_case`, plural table names, `<table>_id` for foreign keys |
| Deletes | No hard deletes on business data. A status moves to a closed value |

## Audit columns

Every business table ends with these. Join tables are exempt.

| Column | Type | Null | Notes |
|---|---|---|---|
| `created_at` | timestamptz | no | Set once |
| `created_by` | uuid | no | User id |
| `updated_at` | timestamptz | no | Set on every update |
| `updated_by` | uuid | no | User id |
| `version` | int | no | Default 0. JPA `@Version` |

## Tables worth adding early

- An idempotency table: principal, key, request hash, stored response, created time. Replay for 24 hours.
- An outbox table when you start publishing events, written in the same transaction as the change.
- Append-only history tables (status or stage history) for anything that needs an audit trail. They need no audit columns.

## Checks and indexes

- Value objects are stored whole or not at all: a `CHECK` that all columns of the group are set or all are null.
- Index the columns that lists filter and sort by, and every foreign key.
- Use partial indexes for "not deleted" and "open" lookups.

## Open decisions to record as ADRs

One database or one per service; address storage (`jsonb` or columns); the reference number format.
