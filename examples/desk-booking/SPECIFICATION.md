---
status: approved
owner: Marco
last_reviewed: 2026-03-23
---

# Specification: Desk Booking

Phase 2. Author: Marco, reviewed by Priya. Status: Approved. Last updated: 2026-03-23

## ID scheme

`FR-BOOKING-NNN`. IDs are never renamed or reused once assigned.

## Module: Booking

### FR-BOOKING-001: See free desks for a day

- Priority: Must have
- Description: A signed-in user picks a date and sees which desks are free and which are taken.
- Acceptance criteria:
  - [ ] The user can pick any date from today up to 14 days ahead
  - [ ] Each desk shows free or taken
  - [ ] A date in the past, or more than 14 days ahead, is refused with a clear message

### FR-BOOKING-002: Book a desk

- Priority: Must have
- Description: A user books one free desk for one whole day.
- Acceptance criteria:
  - [ ] A free desk can be booked and the user sees a confirmation
  - [ ] A desk already taken for that day cannot be booked, even by two people at the same moment
  - [ ] A user has at most one booking per day

### FR-BOOKING-003: Cancel a booking

- Priority: Must have
- Description: A user cancels their own booking.
- Acceptance criteria:
  - [ ] The user can cancel until midnight before the booked day
  - [ ] A cancelled desk becomes free again at once
  - [ ] A user cannot cancel someone else's booking

### FR-BOOKING-004: See my bookings

- Priority: Must have
- Description: A user sees their upcoming bookings.
- Acceptance criteria:
  - [ ] Bookings are listed by date, soonest first
  - [ ] Cancelled bookings are not shown

### FR-BOOKING-005: Occupancy view for the office manager

- Priority: Should have
- Description: The office manager sees, per day, how many desks are booked.
- Acceptance criteria:
  - [ ] Only the office manager role can open it
  - [ ] It shows booked and total desks for each of the next 14 days
- Dependencies: FR-BOOKING-002

## Explicitly out of scope

Meeting rooms, payments, visitors, half-day bookings (decided in PDR-001).
