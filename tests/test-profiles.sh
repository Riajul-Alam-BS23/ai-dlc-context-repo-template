#!/usr/bin/env bash
# Tests for scripts/apply-profile.sh and the spring-boot-ddd profile.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

echo "apply-profile"

P="$T/project"
copy_template "$ROOT" "$P"
"$P/scripts/init.sh" "Test Co" >/dev/null

"$P/scripts/apply-profile.sh" > "$T/out" 2>&1
assert_exit 1 $? "no profile name is an error"
assert_contains "$T/out" 'spring-boot-ddd' "lists the available profiles"

"$P/scripts/apply-profile.sh" nope > "$T/out" 2>&1
assert_exit 1 $? "an unknown profile is an error"

"$P/scripts/apply-profile.sh" spring-boot-ddd > "$T/out" 2>&1
assert_exit 0 $? "applies the profile"
RULES="$P/.ai/AI-ASSISTANT-RULES.md"
assert_contains "$RULES" 'Keep dependencies pointing inward' "profile rules are in the rules file"
assert_not_contains "$RULES" 'e\.g\. bypass the application layer' "the blank examples are replaced"
assert_contains "$RULES" 'Never rename a published' "the universal section is kept"
assert_contains "$RULES" 'profile:start' "the markers stay, so it can be re-applied"
for f in architecture api-conventions database-design testing security tech-stack; do
  assert_file "$P/docs/standards/$f.md" "standards: $f.md copied"
done
assert_file "$P/docs/03-architecture/decisions/ADR-001-stack-spring-boot.md" "ADR-001 starter copied"
assert_file "$P/docs/03-architecture/decisions/ADR-002-ddd-layers-light-cqrs.md" "ADR-002 starter copied"
assert_contains "$P/docs/03-architecture/decisions/README.md" '\| ADR-001 \| \[Spring Boot, PostgreSQL and Flyway\]\(ADR-001-stack-spring-boot.md\)' "ADR-001 row is filled in the index"
assert_contains "$P/docs/03-architecture/decisions/README.md" 'ADR-002-ddd-layers-light-cqrs.md' "ADR-002 is listed in the index"
assert_not_contains "$P/docs/03-architecture/decisions/README.md" '\{Platform and stack\}' "the placeholder row is gone"

# The profile leaves a project that still passes every check.
"$P/scripts/check-doc-links.sh" > "$T/out" 2>&1
assert_exit 0 $? "links still resolve after applying"
"$P/scripts/verify-project-docs.sh" > "$T/out" 2>&1
assert_exit 0 $? "verify passes after applying"

# Re-applying is safe, keeps your edits to standards, and refreshes the rules block.
echo "My own note." >> "$P/docs/standards/testing.md"
echo "stray line" >> "$RULES"
"$P/scripts/apply-profile.sh" spring-boot-ddd > "$T/out" 2>&1
assert_exit 0 $? "applying twice works"
assert_contains "$T/out" 'kept .*docs/standards/testing.md' "existing standards are kept"
assert_contains "$P/docs/standards/testing.md" 'My own note' "your edit to a standard survives"
assert_contains "$P/docs/03-architecture/decisions/README.md" 'ADR-001-stack-spring-boot.md' "index row is still there"
count="$(grep -c 'ADR-001-stack-spring-boot.md' "$P/docs/03-architecture/decisions/README.md")"
[ "$count" = "1" ] && pass "the index row is not duplicated" || fail "the index row is duplicated ($count)"
"$P/scripts/apply-profile.sh" spring-boot-ddd --force > "$T/out" 2>&1
assert_not_contains "$P/docs/standards/testing.md" 'My own note' "--force replaces the standards"

# A profile with no markers in the rules file is refused.
Q="$T/nomarkers"
copy_template "$ROOT" "$Q"
sed -i.bak '/profile:/d' "$Q/.ai/AI-ASSISTANT-RULES.md"
"$Q/scripts/apply-profile.sh" spring-boot-ddd > "$T/out" 2>&1
assert_exit 1 $? "missing markers are refused"
assert_contains "$T/out" 'profile:start' "explains the markers"

# The profile is generic: no domain terms from any one project.
if grep -rniE 'freight|shipment job|\bTMS\b|G[0-8] ' "$ROOT/profiles" >/dev/null 2>&1; then
  fail "the profile mentions a specific project"
else
  pass "the profile has no project-specific terms"
fi

finish
