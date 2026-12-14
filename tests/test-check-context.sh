#!/usr/bin/env bash
# Tests for scripts/check-context.sh, using a fake claude so nothing is spent.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/tests/lib.sh"

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
CHECK="$ROOT/scripts/check-context.sh"

echo "check-context"

# A fake claude: prints the JSON the real one prints, with the answer taken from $FAKE_ANSWER (or a file per question).
cat > "$T/fake-claude" <<'E'
#!/usr/bin/env bash
echo "$@" > "${FAKE_ARGS_FILE:-/dev/null}"
if [ "${FAKE_FAIL:-0}" = 1 ]; then echo "boom" >&2; exit 1; fi
printf '{"type":"result","result":"%s","total_cost_usd":0.02,"session_id":"x"}\n' "${FAKE_ANSWER:-}"
E
chmod +x "$T/fake-claude"

mkproject() { # dir
  mkdir -p "$1/.ai"
  cat > "$1/.ai/context-test.md" <<'E'
# Context test

### What is this project called?

- expect: Desk Booking

### Which database?

- expect: postgres|postgresql
- expect: flyway
- forbid: mongodb
E
}

P="$T/p"; mkproject "$P"

# 1. Dry run prints the questions and runs nothing.
"$CHECK" --root "$P" --dry-run > "$T/out" 2>&1
assert_exit 0 $? "dry run succeeds"
assert_contains "$T/out" 'Q: What is this project called\?' "dry run lists the questions"
assert_contains "$T/out" 'Q: Which database\?' "dry run lists every question"
assert_contains "$T/out" 'at most three sentences' "dry run shows the prompt"

# 2. No claude installed.
CLAUDE_BIN="$T/does-not-exist" "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 2 $? "missing claude exits 2"
assert_contains "$T/out" 'not found' "missing claude is explained"

# 3. All answers pass. (The same fake answer must satisfy both questions.)
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="Desk Booking uses PostgreSQL with Flyway migrations." "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 0 $? "matching answers pass"
assert_contains "$T/out" 'RESULT: PASSED \(2 passed, 0 failed, cost about \$0.04' "summary counts the passes and the cost"

# 4. A missing fact fails.
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="Desk Booking uses PostgreSQL." "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 1 $? "a missing expected word fails"
assert_contains "$T/out" 'missing: flyway' "names the missing word"
assert_contains "$T/out" 'answer: Desk Booking uses PostgreSQL' "shows the answer that failed"

# 5. A forbidden word fails.
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="Desk Booking uses PostgreSQL, Flyway and MongoDB." "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 1 $? "a forbidden word fails"
assert_contains "$T/out" 'must not contain: mongodb' "names the forbidden word"

# 6. NOT IN CONTEXT fails.
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="NOT IN CONTEXT" "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 1 $? "NOT IN CONTEXT fails"
assert_contains "$T/out" 'the files do not say it' "explains NOT IN CONTEXT"

# 6b. The phrase inside a longer answer is not a failure by itself.
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="Desk Booking uses PostgreSQL and Flyway. Anything else is not in context." "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 0 $? "NOT IN CONTEXT inside a correct answer does not fail it"

# 6c. The AI runs in a sandbox that holds only the Tier-1 files, never the question file.
printf '# agents\n' > "$P/AGENTS.md"; echo "secret" > "$P/other.md"
cat > "$T/spy-claude" <<'E'
#!/usr/bin/env bash
{ pwd; find . -type f | LC_ALL=C sort; } > "$SPY_FILE"
printf '{"result":"Desk Booking PostgreSQL Flyway","total_cost_usd":0}\n'
E
chmod +x "$T/spy-claude"
CLAUDE_BIN="$T/spy-claude" SPY_FILE="$T/spy" "$CHECK" --root "$P" > /dev/null 2>&1
assert_contains "$T/spy" '^\./AGENTS.md$' "the sandbox has a Tier-1 file"
assert_not_contains "$T/spy" 'context-test' "the sandbox has no question file"
assert_not_contains "$T/spy" 'other.md' "the sandbox has no other file"

# 7. A claude error fails the question, not the script.
CLAUDE_BIN="$T/fake-claude" FAKE_FAIL=1 "$CHECK" --root "$P" > "$T/out" 2>&1
assert_exit 1 $? "a claude error fails"
assert_contains "$T/out" 'claude exited with an error: boom' "shows the error"

# 8. It runs claude read-only, once per question, and passes the options.
CLAUDE_BIN="$T/fake-claude" FAKE_ANSWER="Desk Booking PostgreSQL Flyway" FAKE_ARGS_FILE="$T/args" "$CHECK" --root "$P" --model sonnet --bare --max-turns 5 > /dev/null 2>&1
assert_contains "$T/args" '--output-format json' "asks for JSON"
assert_contains "$T/args" '--allowedTools Read' "allows only Read"
assert_contains "$T/args" '--disallowedTools Edit Write Bash' "blocks edits and shell"
assert_contains "$T/args" '--no-session-persistence' "does not keep the session"
assert_contains "$T/args" '--max-turns 5' "passes --max-turns"
assert_contains "$T/args" '--model sonnet' "passes --model"
assert_contains "$T/args" '--bare' "passes --bare"

# 9. A file with no questions is an error.
echo "# nothing" > "$P/.ai/empty.md"
"$CHECK" --root "$P" --file .ai/empty.md --dry-run > "$T/out" 2>&1
assert_exit 1 $? "a file with no questions is an error"

# 10. The shipped file has questions and a placeholder the init fills.
"$CHECK" --root "$ROOT" --dry-run > "$T/out" 2>&1
assert_exit 0 $? "the template's own question file parses"
assert_contains "$ROOT/.ai/context-test.md" 'expect: \{\{PROJECT_NAME\}\}' "the first question uses the project name"

finish
