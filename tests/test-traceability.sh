#!/usr/bin/env bash
# Tests for scripts/check-traceability.sh. The Desk Booking example is the "should pass" case.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
CHECK="$ROOT/scripts/check-traceability.sh"
EX="$ROOT/examples/desk-booking"

echo "check-traceability"

# A project tree built from the example, laid out like a real context repo.
build() { # dir
  local d="$1"
  mkdir -p "$d/docs/02-specification" "$d/docs/05-breakdown/modules" "$d/docs/05-breakdown/backend" \
           "$d/docs/03-architecture/decisions"
  cp "$EX/PROJECT-INDEX.md" "$d/PROJECT-INDEX.md"
  cp "$EX/SPECIFICATION.md" "$d/docs/02-specification/SPECIFICATION.md"
  cp "$EX/MODULE-01-booking.md" "$d/docs/05-breakdown/modules/01-booking.md"
  cp "$EX/ADR-001-stack.md" "$d/docs/03-architecture/decisions/ADR-001-stack.md"
  cat > "$d/docs/03-architecture/decisions/README.md" <<'E'
# Decisions

| ID | Title | Status |
|---|---|---|
| ADR-001 | Web app with REST API | Accepted |

| ID | Title |
|---|---|
| PDR-001 | Whole-day or half-day bookings |
E
  cat > "$d/docs/05-breakdown/backend/BACKEND-INDEX.md" <<'E'
# Backend API Index

| ID | Feature | Method + path | Status |
|---|---|---|---|
| api:booking:list-desks | List desks | `GET /desks` | verified |
| api:booking:create | Book a desk | `POST /bookings` | verified |
| api:booking:cancel | Cancel a booking | `DELETE /bookings/{id}` | verified |
E
  sed -i.bak 's/| api:booking:list-desks | pending |/| api:booking:list-desks | verified |/; s/| api:booking:create | pending |/| api:booking:create | verified |/; s/| api:booking:cancel | pending |/| api:booking:cancel | verified |/' "$d/docs/05-breakdown/modules/01-booking.md"
  rm -f "$d/docs/05-breakdown/modules/01-booking.md.bak"
}

run() { # dir args... -> output in $T/out, exit code in $?
  local d="$1"; shift
  "$CHECK" --root "$d" "$@" > "$T/out" 2>&1
}

# 1. The template itself has no requirements yet.
"$CHECK" --root "$ROOT" > "$T/out" 2>&1
assert_exit 0 $? "the template skips cleanly"
assert_contains "$T/out" 'SKIPPED' "template reports SKIPPED"

# 2. A clean project passes.
A="$T/a"; build "$A"
run "$A"
assert_exit 0 $? "clean project passes"
assert_contains "$T/out" 'Traceability: 5 requirements, 5 tickets, 4 QA scenarios, 3 api IDs, 1 ADRs, 1 PDRs' "counts every kind of ID"
assert_contains "$T/out" 'RESULT: PASSED \(0 warnings\)' "clean project has no warnings"

# 3. A reference to an undefined requirement fails.
B="$T/b"; build "$B"
echo "Also covers FR-BOOKING-099." >> "$B/docs/05-breakdown/modules/01-booking.md"
run "$B"
assert_exit 1 $? "undefined requirement fails"
assert_contains "$T/out" 'ERROR .*01-booking.md:[0-9]+  FR-BOOKING-099 is referenced but not defined in SPECIFICATION.md' "names the file, line and ID"

# 4. An undefined API fails.
C="$T/c"; build "$C"
echo "| api:booking:refund | verified |" >> "$C/docs/05-breakdown/modules/01-booking.md"
run "$C"
assert_exit 1 $? "undefined api ID fails"
assert_contains "$T/out" 'api:booking:refund is referenced but not defined in BACKEND-INDEX.md' "names the api ID"

# 5. An undefined ADR fails.
D="$T/d"; build "$D"
echo "Depends on ADR-007." >> "$D/docs/05-breakdown/modules/01-booking.md"
run "$D"
assert_exit 1 $? "undefined ADR fails"
assert_contains "$T/out" 'ADR-007 is referenced but not defined' "names the ADR"

# 6. A duplicate requirement fails.
E="$T/e"; build "$E"
printf '\n### FR-BOOKING-001: Duplicate\n' >> "$E/docs/02-specification/SPECIFICATION.md"
run "$E"
assert_exit 1 $? "duplicate requirement fails"
assert_contains "$T/out" 'FR-BOOKING-001 is defined twice' "reports the duplicate"

# 7. A malformed requirement fails.
F="$T/f"; build "$F"
printf '\n### FR-BOOKING-7: Bad id\n' >> "$F/docs/02-specification/SPECIFICATION.md"
run "$F"
assert_exit 1 $? "malformed requirement fails"
assert_contains "$T/out" 'FR-BOOKING-7 is not a valid requirement ID' "reports the bad format"

# 8. Warnings: uncovered requirement and a must-have without a QA scenario.
G="$T/g"; build "$G"
printf '\n### FR-BOOKING-006: Waiting list\n\n- Priority: Must have\n' >> "$G/docs/02-specification/SPECIFICATION.md"
run "$G"
assert_exit 0 $? "warnings alone do not fail"
assert_contains "$T/out" 'FR-BOOKING-006 is not referenced by any module document' "warns about an uncovered requirement"
assert_contains "$T/out" 'FR-BOOKING-006 is a must-have with no QA scenario' "warns about a missing QA scenario"
run "$G" --strict
assert_exit 1 $? "--strict fails on warnings"

# 9. Using an API that is not ready warns.
H="$T/h"; build "$H"
sed -i.bak 's/^\(| api:booking:create .*\)verified/\1pending/' "$H/docs/05-breakdown/backend/BACKEND-INDEX.md"
rm -f "$H/docs/05-breakdown/backend/BACKEND-INDEX.md.bak"
run "$H"
assert_contains "$T/out" 'uses api:booking:create whose status is pending' "warns when a module uses a pending API"

# 10. The registry makes "never rename an ID" a check.
I="$T/i"; build "$I"
printf '# registry\n' > "$I/docs/id-registry.txt"
run "$I"
assert_contains "$T/out" 'not in the registry yet' "warns about unregistered IDs when a registry exists"
run "$I" --update-registry
assert_contains "$T/out" 'Registry updated: 1[0-9] ID' "--update-registry adds the IDs"
assert_contains "$I/docs/id-registry.txt" '^FR-BOOKING-001$' "registry lists a requirement"
assert_contains "$I/docs/id-registry.txt" '^api:booking:create$' "registry lists an api ID"
assert_contains "$I/docs/id-registry.txt" '^ADR-001$' "registry lists an ADR"
assert_contains "$I/docs/id-registry.txt" '^# registry$' "registry keeps its comment header"
run "$I"
assert_exit 0 $? "a registered project passes"
assert_contains "$T/out" 'RESULT: PASSED \(0 warnings\)' "no warnings once registered"
# Rename a published requirement.
sed -i.bak 's/FR-BOOKING-005/FR-BOOKING-050/g' "$I/docs/02-specification/SPECIFICATION.md" "$I/docs/05-breakdown/modules/01-booking.md"
run "$I"
assert_exit 1 $? "renaming a published ID fails"
assert_contains "$T/out" 'published ID FR-BOOKING-005 is gone' "names the missing published ID"
# Running update never removes an ID.
run "$I" --update-registry
assert_contains "$I/docs/id-registry.txt" '^FR-BOOKING-005$' "--update-registry never removes an ID"

# 11. A tree with no documents at all is not an error.
mkdir -p "$T/empty"
"$CHECK" --root "$T/empty" > "$T/out" 2>&1
assert_exit 0 $? "an empty folder is not an error"

finish
