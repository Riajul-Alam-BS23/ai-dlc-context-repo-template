#!/usr/bin/env bash
# Tests for init.sh's lock and scripts/update-from-template.sh. No network needed.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

V="$(tr -d '[:space:]' < "$ROOT/TEMPLATE-VERSION")"   # the version this template ships
NEWV="9.9.0"                                          # a newer version for the simulated upstream
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
UP="$T/upstream"
P="$T/project"

echo "update-from-template"

copy_template "$ROOT" "$UP"
copy_template "$ROOT" "$P"
"$P/scripts/init.sh" "Test Co" >/dev/null
assert_file "$P/.template-lock" "init writes .template-lock"
assert_contains "$P/.template-lock" '^project_kebab=test-co$' "lock records the kebab name"
assert_contains "$P/.template-lock" "^version=${V}$" "lock records the template version"
assert_contains "$P/.template-lock" 'sha256 [0-9a-f]{64}  scripts/update-from-template.sh' "lock hashes managed files"
assert_not_contains "$P/.template-lock" '  PROJECT-INDEX.md$' "lock leaves seed files out"
git -C "$P" init -q
git_commit_all "$P" "initial"

# 1. Nothing changed upstream.
"$P/scripts/update-from-template.sh" --source "$UP" > "$T/r1" 2>&1
assert_contains "$T/r1" 'Nothing to update' "unchanged upstream reports nothing to update"
assert_contains "$T/r1" 'UP TO DATE: [0-9]+ files' "files count as up to date"
assert_not_contains "$T/r1" 'CONFLICTS' "no conflicts at the start"

# 2. Change things on both sides.
echo "- [ ] upstream added check" >> "$UP/docs/process/PR-CHECKLIST.md"                     # safe update
echo "- upstream impact line" >> "$UP/docs/process/IMPACT-ANALYSIS.md"                       # conflict ...
echo "- local impact line" >> "$P/docs/process/IMPACT-ANALYSIS.md"                           # ... with this
echo "Local FAQ note." >> "$P/docs/FAQ.md"                                                   # kept
echo "# New guide" > "$UP/docs/process/NEW-GUIDE.md"                                         # new managed
mkdir -p "$UP/docs/07-new" && echo "# New phase" > "$UP/docs/07-new/README.md"              # new seed
rm "$UP/templates/commit-message-template.md"                                               # removed upstream
rm "$P/.ai/workflows/design-review-workflow.md"                                             # deleted locally
echo "$NEWV" > "$UP/TEMPLATE-VERSION"
# New changelog entry above 1.1.0.
printf '## [%s] - 2027-01-10\n\n- Something new.\n' "$NEWV" > "$T/changelog-head"
awk 'NR==FNR { head = head $0 "\n"; next } /^## \[/ && !done { printf "%s\n", head; done = 1 } { print }' "$T/changelog-head" "$UP/CHANGELOG.md" > "$T/changelog" && cp "$T/changelog" "$UP/CHANGELOG.md"
git_commit_all "$P" "local edits"

"$P/scripts/update-from-template.sh" --source "$UP" > "$T/r2" 2>&1
assert_contains "$T/r2" 'SAFE UPDATES.*: 1' "one safe update"
assert_contains "$T/r2" '    docs/process/PR-CHECKLIST.md' "safe update names the file"
assert_contains "$T/r2" 'CONFLICTS.*: 1' "one conflict"
assert_contains "$T/r2" '    docs/process/IMPACT-ANALYSIS.md' "conflict names the file"
assert_contains "$T/r2" 'KEPT.*: 1' "one kept file"
assert_contains "$T/r2" '    docs/FAQ.md' "kept names the file"
assert_contains "$T/r2" 'NEW MANAGED FILES.*: 1' "one new managed file"
assert_contains "$T/r2" '    docs/process/NEW-GUIDE.md' "new managed names the file"
assert_contains "$T/r2" 'NEW SEED FILES.*: 1' "one new seed file"
assert_contains "$T/r2" '    docs/07-new/README.md' "new seed names the file"
assert_contains "$T/r2" 'REMOVED UPSTREAM.*: 1' "one removed upstream"
assert_contains "$T/r2" '    templates/commit-message-template.md' "removed names the file"
assert_contains "$T/r2" 'DELETED LOCALLY.*: 1' "one deleted locally"
assert_contains "$T/r2" "latest  : template ${NEWV}" "shows the latest version"
assert_contains "$T/r2" "Changes since ${V}" "shows the changelog since the locked version"
assert_contains "$T/r2" 'Something new' "changelog text is shown"
assert_not_contains "$T/r2" "\\[${V}\\] - 2026" "changelog shows only versions newer than the locked one"

"$P/scripts/update-from-template.sh" --source "$UP" --check > /dev/null 2>&1
assert_exit 1 $? "--check exits 1 when something needs attention"

# 3. Report mode changed nothing.
assert_not_contains "$P/docs/process/PR-CHECKLIST.md" 'upstream added check' "report mode does not edit files"

# 4. Applying needs a clean tree.
echo "scratch" >> "$P/AGENTS.md"
"$P/scripts/update-from-template.sh" --source "$UP" --apply-safe > "$T/r3" 2>&1
assert_exit 1 $? "apply refuses a dirty tree"
assert_contains "$T/r3" 'uncommitted changes' "dirty tree message"
git -C "$P" checkout -q -- AGENTS.md

# 5. Apply.
"$P/scripts/update-from-template.sh" --source "$UP" --apply-safe > "$T/r4" 2>&1
assert_exit 0 $? "apply succeeds on a clean tree"
assert_contains "$P/docs/process/PR-CHECKLIST.md" 'upstream added check' "safe update was applied"
assert_not_contains "$P/docs/process/IMPACT-ANALYSIS.md" 'upstream impact line' "conflicting file was not overwritten"
assert_contains "$P/docs/process/IMPACT-ANALYSIS.md" 'local impact line' "your edit is still there"
assert_contains "$P/docs/FAQ.md" 'Local FAQ note' "kept file still has your edit"
assert_file "$P/docs/process/NEW-GUIDE.md" "new managed file was added"
assert_no_file "$P/docs/07-new/README.md" "new seed file was not added without --add-seeds"
assert_file "$P/templates/commit-message-template.md" "removed upstream file was not deleted"
assert_no_file "$P/.ai/workflows/design-review-workflow.md" "locally deleted file stayed deleted"
assert_contains "$P/.template-lock" "^version=${NEWV}$" "lock moved to the new version"
assert_contains "$T/r4" 'Applied 2 update' "summary counts the applied updates"

# 6. After applying: the conflict remains visible, the rest is settled.
git_commit_all "$P" "apply template updates"
"$P/scripts/update-from-template.sh" --source "$UP" > "$T/r5" 2>&1
assert_not_contains "$T/r5" 'SAFE UPDATES' "no safe updates left"
assert_contains "$T/r5" 'CONFLICTS.*: 1' "the conflict is still reported"
assert_contains "$T/r5" '    docs/process/IMPACT-ANALYSIS.md' "the same file is still the conflict"
assert_contains "$T/r5" 'NEW SEED FILES.*: 1' "the new seed file is still listed"

# 7. --diff shows the difference for one file.
"$P/scripts/update-from-template.sh" --source "$UP" --diff docs/process/IMPACT-ANALYSIS.md > "$T/r6" 2>&1
assert_contains "$T/r6" '^\+- upstream impact line' "diff shows the upstream line"
assert_contains "$T/r6" '^-- local impact line' "diff shows your line"

# 8. --add-seeds copies new seed files.
"$P/scripts/update-from-template.sh" --source "$UP" --apply-safe --add-seeds > /dev/null 2>&1
assert_file "$P/docs/07-new/README.md" "--add-seeds copies the new seed file"

# 9. A project with no lock can adopt one.
rm "$P/.template-lock"
"$P/scripts/update-from-template.sh" --source "$UP" > "$T/r7" 2>&1
assert_exit 1 $? "no lock: the report explains how to adopt"
assert_contains "$T/r7" '--adopt' "no lock message mentions --adopt"
"$P/scripts/update-from-template.sh" --source "$UP" --adopt --name "Test Co" --version 1.1.0 > /dev/null 2>&1
assert_file "$P/.template-lock" "--adopt creates the lock"
assert_contains "$P/.template-lock" '^version=1\.1\.0$' "adopted lock has the version you gave"

# 10. Version comparison and names with special characters.
Q="$T/special"
copy_template "$ROOT" "$Q"
"$Q/scripts/init.sh" "R&D / Cargo" >/dev/null
assert_contains "$Q/.template-lock" '^project_name=R&D / Cargo$' "special characters survive in the lock"
"$Q/scripts/update-from-template.sh" --source "$UP" > "$T/r8" 2>&1
assert_contains "$T/r8" 'project : R&D / Cargo' "report shows the project name"

finish
