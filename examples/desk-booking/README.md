# Example: Desk Booking

A small, filled-in context repo to show the **shape** of each document. It is fictional. Do not copy its content: copy its structure, its IDs and the way documents trace to each other.

| File here | Phase | Real path in your context repo |
|---|---|---|
| [PROJECT-CONTEXT.md](PROJECT-CONTEXT.md) | 0 | `docs/00-project-context/PROJECT-CONTEXT.md` |
| [PROJECT-INDEX.md](PROJECT-INDEX.md) | 0, updated each phase | `PROJECT-INDEX.md` |
| [CONCEPT-NOTE.md](CONCEPT-NOTE.md) | 1 | `docs/01-concept/CONCEPT-NOTE.md` |
| [SPECIFICATION.md](SPECIFICATION.md) | 2 | `docs/02-specification/SPECIFICATION.md` |
| [ADR-001-stack.md](ADR-001-stack.md) | 3 | `docs/03-architecture/decisions/ADR-001-stack.md` |
| [MODULE-01-booking.md](MODULE-01-booking.md) | 5 | `docs/05-breakdown/modules/01-booking.md` |

Phase 4 is skipped (the project is small); the skip is recorded in the index.

What to notice:

- Every requirement has a stable ID (`FR-BOOKING-001`) and testable acceptance criteria.
- Every ticket points back to the requirements it implements.
- The ADR lists real alternatives and why they lost.
- The index shows the project's phase and status honestly.
