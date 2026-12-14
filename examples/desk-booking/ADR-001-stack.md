# ADR-001: Web app with REST API and PostgreSQL

- Status: Accepted
- Date: 2026-04-06
- Decision makers: Priya (tech lead), Marco (PM)
- Supersedes: none
- Superseded by: none

## Context

We need a booking tool for about 70 people, live in 8 weeks, built by three developers who know web and REST. It must work on phones and laptops without installing anything. Two people must never book the same desk for the same day.

## Decision

We will build a single-page web app that calls a REST API, backed by PostgreSQL. A unique constraint on (desk, day) enforces that a desk is booked once per day.

## Alternatives considered

### Alternative 1: Native mobile apps

- Pros: good phone experience
- Cons: two apps to build, store review, installs
- Why not chosen: too slow for 8 weeks, and a web app already works on phones

### Alternative 2: Spreadsheet with a form

- Pros: no development
- Cons: double bookings, no cancel rules, no occupancy view
- Why not chosen: fails FR-BOOKING-002

### Alternative 3: Buy a desk-booking product

- Pros: no build
- Cons: monthly cost per user, no company single sign-on without a higher plan
- Why not chosen: cost and the integration limit

## Consequences

- Positive: one codebase, no installs, the database guarantees no double bookings.
- Negative: no offline use. Mitigation: not required for an office tool.
- Neutral: a second reviewer is needed for database migrations.

## References

- PROJECT-CONTEXT.md, SPECIFICATION.md (FR-BOOKING-002)
