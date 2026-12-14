#!/usr/bin/env bash
# Tests for scripts/check-context-health.sh.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
CHECK="$ROOT/scripts/check-context-health.sh"
EX="$ROOT/examples/desk-booking"

echo "check-context-health"

run() { # dir args...
  local d="$1"; shift
  "$CHECK" --root "$d" "$@" > "$T/out" 2>&1
}

# A project tree built from the example.
build() { # dir
  local d="$1"
  mkdir -p "$d/docs/00-project-context" "$d/docs/01-concept" "$d/docs/02-specification" \
           "$d/docs/05-breakdown/modules" "$d/docs/03-architecture/decisions"
  cp "$EX/PROJECT-INDEX.md" "$d/PROJECT-INDEX.md"
  cp "$EX/PROJECT-CONTEXT.md" "$d/docs/00-project-context/PROJECT-CONTEXT.md"
  cp "$EX/CONCEPT-NOTE.md" "$d/docs/01-concept/CONCEPT-NOTE.md"
  cp "$EX/SPECIFICATION.md" "$d/docs/02-specification/SPECIFICATION.md"
  cp "$EX/MODULE-01-booking.md" "$d/docs/05-breakdown/modules/01-booking.md"
  cp "$EX/ADR-001-stack.md" "$d/docs/03-architecture/decisions/ADR-001-stack.md"
}

# 1. The template passes; its date placeholders are warnings, not errors.
run "$ROOT"
assert_exit 0 $? "the template passes"
assert_contains "$T/out" 'last_reviewed is still a placeholder' "template dates are warned about"
assert_not_contains "$T/out" '^ERROR' "template has no errors"

# 2. After init there are no warnings.
P="$T/project"
copy_template "$ROOT" "$P"
"$P/scripts/init.sh" "Test Co" >/dev/null
run "$P"
assert_exit 0 $? "an initialised project passes"
assert_contains "$T/out" 'RESULT: PASSED \(0 warnings\)' "init fills the dates, so no warnings"

# 3. The example passes on the date it was written.
A="$T/a"; build "$A"
run "$A" --today 2026-04-25
assert_exit 0 $? "the example passes"
assert_contains "$T/out" 'RESULT: PASSED \(0 warnings\)' "the example has no warnings"
assert_contains "$T/out" '1 decision records' "the ADR status is checked"

# 4. Stale documents warn.
run "$A" --today 2026-09-01
assert_exit 0 $? "stale documents warn but do not fail"
assert_contains "$T/out" 'WARN .*PROJECT-INDEX.md:1  last reviewed [0-9]+ days ago \(limit 90\)' "warns about an old review"
run "$A" --today 2026-09-01 --strict
assert_exit 1 $? "--strict fails on a stale document"
run "$A" --today 2026-09-01 --max-age 400
assert_contains "$T/out" 'RESULT: PASSED \(0 warnings\)' "--max-age raises the limit"

# 5. Missing front matter fails.
B="$T/b"; build "$B"
awk 'BEGIN { skip = 0 } NR == 1 && $0 == "---" { skip = 1; next } skip && $0 == "---" { skip = 0; next } !skip { print }' "$EX/CONCEPT-NOTE.md" > "$B/docs/01-concept/CONCEPT-NOTE.md"
run "$B" --today 2026-04-25
assert_exit 1 $? "missing front matter fails"
assert_contains "$T/out" 'ERROR .*CONCEPT-NOTE.md:1  no front matter' "names the document"

# 6. An invalid status fails.
C="$T/c"; build "$C"
sed -i.bak 's/^status: approved/status: finished/' "$C/PROJECT-INDEX.md"
run "$C" --today 2026-04-25
assert_exit 1 $? "invalid status fails"
assert_contains "$T/out" "status 'finished' is not one of" "names the bad status"

# 7. Review or approval needs an owner.
D="$T/d"; build "$D"
sed -i.bak 's/^owner: Priya/owner:/' "$D/docs/00-project-context/PROJECT-CONTEXT.md"
run "$D" --today 2026-04-25
assert_exit 1 $? "approved without an owner fails"
assert_contains "$T/out" 'status is approved but owner is empty' "explains the owner rule"

# 8. A bad date fails.
E="$T/e"; build "$E"
sed -i.bak 's/^last_reviewed: 2026-03-23/last_reviewed: yesterday/' "$E/docs/02-specification/SPECIFICATION.md"
run "$E" --today 2026-04-25
assert_exit 1 $? "a bad date fails"
assert_contains "$T/out" "last_reviewed 'yesterday' is not a date" "names the bad date"

# 9. Approved with placeholders left fails.
F="$T/f"; build "$F"
echo "TODO: {…}" >> "$F/docs/01-concept/CONCEPT-NOTE.md"
run "$F" --today 2026-04-25
assert_exit 1 $? "approved with placeholders fails"
assert_contains "$T/out" 'status is approved but placeholders' "explains the placeholder rule"

# 10. ADR and PDR status lines.
G="$T/g"; build "$G"
sed -i.bak 's/^- Status: Accepted/- Status: Finished/' "$G/docs/03-architecture/decisions/ADR-001-stack.md"
run "$G" --today 2026-04-25
assert_exit 1 $? "an invalid ADR status fails"
assert_contains "$T/out" "Status 'Finished' is not one of: Proposed Accepted Deprecated Superseded" "lists the valid ADR statuses"
mkdir -p "$G/docs/03-architecture/decisions/pending"
printf '# PDR-002: Something\n\n- Status: Pending | Decided | Abandoned\n' > "$G/docs/03-architecture/decisions/pending/PDR-002-something.md"
run "$G" --today 2026-04-25
assert_contains "$T/out" 'Status still lists every option' "an unfilled PDR status fails"
printf '# PDR-003: Other\n\n- Status: Decided\n' > "$G/docs/03-architecture/decisions/pending/PDR-003-other.md"
run "$G" --today 2026-04-25
assert_not_contains "$T/out" 'PDR-003' "a valid PDR status passes"

# 11. The size budget for the files loaded every session.
H="$T/h"; build "$H"
mkdir -p "$H/.ai"
awk 'BEGIN { for (i = 0; i < 500; i++) print "word word word word word word word word word word" }' > "$H/AGENTS.md"
run "$H" --today 2026-04-25
assert_exit 0 $? "a large hot file warns but does not fail"
assert_contains "$T/out" 'over the budget of 4000' "warns when the files loaded every session are too large"
run "$H" --today 2026-04-25 --budget 20000
assert_not_contains "$T/out" 'over the budget' "--budget raises the limit"

# 12. An empty folder is not an error.
mkdir -p "$T/empty"
"$CHECK" --root "$T/empty" > "$T/out" 2>&1
assert_exit 0 $? "an empty folder is not an error"

finish
