# {Service name}

Copy to `.ai/context/services/{service-name}.md`. Fill what applies, mark the rest N/A, and delete this line.
Must have: overview, boundaries, technical spec, API. Should have: business rules, security, performance, monitoring.

| Field | Value |
|---|---|
| Type | Core / Optional / Infrastructure / Integration |
| Status | Planned / In development / Production / Deprecated |
| Owner | {team or person} |
| Last updated | {YYYY-MM-DD} |

## Overview

Purpose in one or two sentences, then key responsibilities.

- {responsibility}

## Boundaries

**Does:** {core functions}

**Does not (and who does):** {out-of-scope function: other service}

## Dependencies

| Direction | Service or system | For |
|---|---|---|
| Upstream (we call) | {name} | {purpose} |
| Downstream (calls us) | {name} | {capability} |

## Technology

| Component | Technology | Version | Decided in |
|---|---|---|---|
| Language | | | ADR-001 |
| Framework | | | |
| Database | | | |

## Data

One block per table or collection: purpose, key fields, indexes, relationships. Name the schema or database this service owns.
Other services' data is referenced by ID only.

## API

Reference `api:*` IDs from `docs/05-breakdown/backend/BACKEND-INDEX.md`; do not repeat paths here.

| API ID | Purpose | Auth |
|---|---|---|

## Events

| Event | Trigger | Payload | Consumers |
|---|---|---|---|

Consumed events: event, source, action taken.

## Business logic

One block per workflow: trigger, steps (with validations and rules), success criteria, error handling.

Business rules: name, what it enforces, how it is checked, exceptions.

## Security

- Authentication method and token checks
- Roles and what each may do
- Sensitive data and how it is protected
- Data isolation, retention and audit

## Performance

Expected load, scaling strategy, and targets (for example p95 response time) with how they are measured.

## Monitoring

Metrics (application, business, infrastructure), log format and levels, alerts (condition, severity, action).

## Testing

Unit coverage target and focus, integration scope, critical end-to-end flows.

## Deployment

Configuration (names of environment variables, never values), build, runtime, scaling.

## Related

- ADRs: {ADR-NNN}
- API docs: {link}
- Runbooks: {link}

## Version history

| Version | Date | Author | Changes |
|---|---|---|---|
