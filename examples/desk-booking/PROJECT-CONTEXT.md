---
status: approved
owner: Priya
last_reviewed: 2026-03-02
---

# Project Context: Desk Booking

Phase 0. Owner: Priya (tech lead). Last updated: 2026-03-02

## Problem domain

Our office has 40 desks for 70 people on a hybrid schedule. People arrive and find no free desk, or find their usual desk taken.

## Project type

- [x] Greenfield
- [ ] Brownfield
- [ ] Hybrid

## Technology stack

| Component | Choice | Rationale |
|---|---|---|
| Frontend | Single-page web app | Works on laptops and phones, no install |
| Backend | REST API | Simple, team knows it |
| Database | PostgreSQL | Relational data, team knows it |
| Auth | Company single sign-on | No new passwords |

Final choices are recorded in ADR-001.

## Integrations

| Integration | Provider | Purpose |
|---|---|---|
| Single sign-on | Company identity provider | Who is booking |
| Email | Company mail relay | Booking confirmations |

## Team and repositories

| Repo | Purpose |
|---|---|
| `desk-booking-architecture` | this context repo |
| `desk-booking-api` | backend |
| `desk-booking-web` | frontend |

## Constraints

- Technical: runs on the existing company cloud account; no new vendors.
- Business: first release in 8 weeks; the office manager approves scope.
- Timeline: pilot with one floor first.

## Known technical debt

None yet (greenfield).

## Risks

| Level | Risk | Mitigation |
|---|---|---|
| Medium | Single sign-on team is slow to give access | Ask in week 1 |

## Open questions

1. Do people book for a whole day or for half days? (PDR-001)
