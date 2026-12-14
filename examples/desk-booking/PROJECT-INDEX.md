---
status: approved
owner: Priya
last_reviewed: 2026-04-20
---

# Desk Booking: Project Index

Last updated: 2026-04-20

## Quick facts

| Item | Value |
|---|---|
| Name | Desk Booking |
| Type | Greenfield |
| Architecture | Web app plus REST API (ADR-001) |
| Code repos | `desk-booking-api`, `desk-booking-web` |
| Current phase | 5, breakdown |
| Status | Active |

## Phases

| Phase | Status | Document |
|---|---|---|
| 0 Project context | Done | PROJECT-CONTEXT.md |
| 1 Concept note | Approved | CONCEPT-NOTE.md |
| 2 Specification | Approved | SPECIFICATION.md |
| 3 Business and tech context | Done | ADR-001-stack.md |
| 4 Context directories | Skipped: project is small | none |
| 5 Breakdown | In progress | MODULE-01-booking.md |
| 6 Development | Not started | none |

## Modules

| # | Module | Spec refs | Sprint | Status |
|---|---|---|---|---|
| 01 | Booking | FR-BOOKING-001 to 005 | S1 | Planned |

## Decisions

| ID | Title | Status |
|---|---|---|
| ADR-001 | Web app with REST API and PostgreSQL | Accepted |
| PDR-001 | Whole-day or half-day bookings | Decided: whole day only, recorded in the spec |

## Current work

- In progress: Booking module tickets
- Blocked: single sign-on access (asked on 2026-03-04)
