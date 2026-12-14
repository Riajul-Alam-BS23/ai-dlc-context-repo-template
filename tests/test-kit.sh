#!/usr/bin/env bash
# Tests for the code repo kit and scripts/export-code-kit.sh.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

echo "code repo kit"

P="$T/my-project-architecture"
copy_template "$ROOT" "$P"
CODE="$T/my-project-api"
mkdir -p "$CODE"

"$P/scripts/export-code-kit.sh" "$CODE" > "$T/out" 2>&1
assert_exit 0 $? "export succeeds"
assert_file "$CODE/CLAUDE.md" "CLAUDE.md copied"
assert_file "$CODE/.github/PULL_REQUEST_TEMPLATE.md" "pull request template copied"
assert_file "$CODE/.github/workflows/docs-sync.yml" "workflow copied"
assert_no_file "$CODE/README.md" "the kit README is not copied"
assert_contains "$CODE/CLAUDE.md" '\.\./my-project-architecture/AGENTS\.md' "the context repo name is filled in (default: its folder name)"
assert_contains "$CODE/CLAUDE.md" 'claude --add-dir \.\./my-project-architecture' "the add-dir hint uses the name"
assert_not_contains "$CODE/CLAUDE.md" '\{\{' "no placeholders are left"
assert_not_contains "$CODE/.github/PULL_REQUEST_TEMPLATE.md" '\{\{' "no placeholders are left in the template"

# Existing files are kept.
echo "my own" > "$CODE/CLAUDE.md"
"$P/scripts/export-code-kit.sh" "$CODE" > "$T/out" 2>&1
assert_contains "$T/out" 'kept .*CLAUDE.md' "an existing file is kept"
assert_contains "$CODE/CLAUDE.md" '^my own$' "the existing file is untouched"
"$P/scripts/export-code-kit.sh" "$CODE" --force --context-repo other-context > "$T/out" 2>&1
assert_contains "$CODE/CLAUDE.md" 'other-context' "--force replaces it, with --context-repo"

# Errors.
"$P/scripts/export-code-kit.sh" "$T/nope" > "$T/out" 2>&1
assert_exit 1 $? "a missing target folder is an error"

# The workflow's check: the same regex the workflow uses, against sample descriptions.
RE='^[[:space:]]*Docs:[[:space:]]*(https?://[^[:space:]]+|none needed|[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+#[0-9]+)'
grep -qF "$RE" "$CODE/.github/workflows/docs-sync.yml" && pass "the workflow uses the tested pattern" || fail "the workflow uses the tested pattern"
ok_body() { printf '%s\n' "$1" | grep -Eiq "$RE"; }
ok_body $'## What\nSomething\n\nDocs: https://github.com/org/ctx/pull/12' && pass "a link passes" || fail "a link passes"
ok_body $'Docs: org/ctx#12' && pass "a short reference passes" || fail "a short reference passes"
ok_body $'Docs: none needed' && pass "'none needed' passes" || fail "'none needed' passes"
ok_body $'  docs: NONE NEEDED' && pass "case and indentation are ignored" || fail "case and indentation are ignored"
ok_body $'Updated the docs' && fail "no Docs line fails" || pass "no Docs line fails"
ok_body $'Docs:' && fail "an empty Docs line fails" || pass "an empty Docs line fails"
ok_body $'Docs: soon' && fail "a vague Docs line fails" || pass "a vague Docs line fails"
ok_body '' && fail "an empty description fails" || pass "an empty description fails"

# The description reaches the script through the environment, never by string substitution.
grep -q 'PR_BODY: \${{ github.event.pull_request.body }}' "$CODE/.github/workflows/docs-sync.yml" && pass "the body is passed through env" || fail "the body is passed through env"
grep -q 'run:.*github\.event' "$CODE/.github/workflows/docs-sync.yml" && fail "no event data in the run script" || pass "no event data in the run script"

finish
