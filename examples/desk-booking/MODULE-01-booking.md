---
status: approved
owner: Priya
last_reviewed: 2026-04-20
---

# 01-booking

| Field | Value |
|---|---|
| Sprint | S1 (weeks 1-2) |
| Spec refs | FR-BOOKING-001, 002, 003, 004 |
| Dependencies | ADR-001 |
| Platform | Backend and web |
| Out of scope | Occupancy view (FR-BOOKING-005, sprint 2) |

## Data layer

| ID | Ticket | Points |
|---|---|---|
| BOOK-001 | Desks and bookings tables, unique on (desk, day) | 3 |

## Domain

### BOOK-002: Book a desk

Implements FR-BOOKING-002. Depends on BOOK-001.

As a signed-in user, I want to book a free desk for a day, so that I have somewhere to sit.

Done when:

- [ ] A free desk is booked and the response confirms it
- [ ] Booking a taken desk returns a conflict and changes nothing
- [ ] Two simultaneous requests for one desk: exactly one succeeds
- [ ] A second booking by the same user for the same day is refused

### BOOK-003: Cancel a booking

Implements FR-BOOKING-003. Depends on BOOK-002.

Done when:

- [ ] Own booking cancels until midnight before the day
- [ ] Cancelling frees the desk at once
- [ ] Cancelling someone else's booking is refused

## UI

Design status: Pending

| ID | Ticket | Points |
|---|---|---|
| BOOK-004 | Day picker with free and taken desks (FR-BOOKING-001) | 5 |
| BOOK-005 | My bookings list (FR-BOOKING-004) | 3 |

## QA

| ID | Scenario | Covers |
|---|---|---|
| BOOK-QA-001 | Two users book the same desk at once | FR-BOOKING-002 |
| BOOK-QA-002 | Cancel after the cutoff is refused | FR-BOOKING-003 |
| BOOK-QA-003 | A date outside the next 14 days is refused | FR-BOOKING-001 |
| BOOK-QA-004 | Cancelled bookings are not listed | FR-BOOKING-004 |

## Backend dependencies

| API ID | Status |
|---|---|
| api:booking:list-desks | pending |
| api:booking:create | pending |
| api:booking:cancel | pending |
