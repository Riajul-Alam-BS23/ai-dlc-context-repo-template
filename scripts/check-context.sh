#!/usr/bin/env bash
# Check that an AI that loads the Tier-1 files can answer questions about the project correctly.
#
# Each question in .ai/context-test.md runs in a fresh headless Claude Code session (claude -p) that may only read files.
# The answer is graded by looking for expected words, so a stale or vague hot file fails the check.
#
# It uses your Claude Code login or ANTHROPIC_API_KEY, and costs a little per question. It is not part of verify-project-docs.sh.
#
# Usage: ./scripts/check-context.sh [--dry-run] [--bare] [--file PATH] [--model NAME] [--max-turns N] [--max-budget-usd N] [--root DIR]
#   --dry-run   print the questions and the prompt, run nothing
#   --bare      pass --bare to claude (needs ANTHROPIC_API_KEY; skips hooks and CLAUDE.md, best for CI)
# Exit codes: 0 all answers passed, 1 an answer failed, 2 claude is not available
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
file=".ai/context-test.md"
model="" max_turns=8 budget=1 bare=0 dry=0
claude_bin="${CLAUDE_BIN:-claude}"

while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --file) file="$2"; shift 2 ;;
    --model) model="$2"; shift 2 ;;
    --max-turns) max_turns="$2"; shift 2 ;;
    --max-budget-usd) budget="$2"; shift 2 ;;
    --bare) bare=1; shift ;;
    --dry-run) dry=1; shift ;;
    -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; exit 1 ;;
  esac
done

cd "$root" || exit 1
[ -f "$file" ] || { echo "error: no $file" >&2; exit 1; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Questions as tab-separated records: Q, E (expect) and F (forbid) lines.
awk '
  /^### / { sub(/^### +/, ""); print "Q\t" $0; next }
  /^- expect:/ { sub(/^- expect: */, ""); print "E\t" $0; next }
  /^- forbid:/ { sub(/^- forbid: */, ""); print "F\t" $0; next }
' "$file" > "$tmp/questions"

nq="$(grep -c '^Q' "$tmp/questions" || true)"
[ "$nq" -gt 0 ] || { echo "error: no questions (### lines) in $file" >&2; exit 1; }

prompt_for() { # question
  printf '%s' "You are starting a new session on this project. Read these files in order: AGENTS.md, PROJECT-INDEX.md, .ai/context/project-overview.md, .ai/AI-ASSISTANT-RULES.md. Do not read any other file. Answer the question using only what they say, in at most three sentences. If they do not say, reply exactly: NOT IN CONTEXT. Do not change anything. Question: $1"
}

# The AI only sees the four Tier-1 files: a sandbox with copies of them, so it cannot read the questions or anything else.
sandbox="$tmp/sandbox"
mkdir -p "$sandbox"
for f in AGENTS.md PROJECT-INDEX.md .ai/context/project-overview.md .ai/AI-ASSISTANT-RULES.md; do
  if [ -f "$f" ]; then
    mkdir -p "$sandbox/$(dirname "$f")"
    cp "$f" "$sandbox/$f"
  fi
done

if [ "$dry" = 1 ]; then
  echo "Context test (dry run): $nq question(s) from $file"
  grep '^Q' "$tmp/questions" | cut -f2 | while IFS= read -r q; do
    echo ""
    echo "Q: $q"
  done
  echo ""
  echo "Prompt used for each question:"
  prompt_for "<question>"
  echo ""
  exit 0
fi

command -v "$claude_bin" >/dev/null 2>&1 || {
  echo "error: '$claude_bin' not found. Install Claude Code, or set CLAUDE_BIN. Use --dry-run to see the questions." >&2
  exit 2
}

# Pull the answer and the cost out of claude's JSON output.
json_field() { # field file
  if command -v jq >/dev/null 2>&1; then
    jq -r ".$1 // empty" "$2" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c "import json,sys; d=json.load(open(sys.argv[2])); v=d.get(sys.argv[1]); print('' if v is None else v)" "$1" "$2" 2>/dev/null
  else
    echo "error: jq or python3 is needed to read claude's output" >&2
    return 1
  fi
}

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

# True when text $1 contains any of the |-separated alternatives in $2.
has_any() {
  local text alts alt
  text="$(lower "$1")"
  alts="$2"
  while [ -n "$alts" ]; do
    alt="${alts%%|*}"
    if [ "$alts" = "$alt" ]; then alts=""; else alts="${alts#*|}"; fi
    alt="$(lower "$alt" | sed 's/^ *//; s/ *$//')"
    [ -n "$alt" ] || continue
    case "$text" in *"$alt"*) return 0 ;; esac
  done
  return 1
}

passed=0 failed=0 total_cost=0 n=0
question="" ; expects=() ; forbids=()

grade() { # runs for the question collected so far
  [ -n "$question" ] || return 0
  n=$((n + 1))
  local out="$tmp/out-$n.json" answer cost reasons="" e f
  local args=(-p "$(prompt_for "$question")" --output-format json --max-turns "$max_turns"
              --allowedTools Read --disallowedTools Edit Write Bash --no-session-persistence --max-budget-usd "$budget")
  [ -z "$model" ] || args+=(--model "$model")
  [ "$bare" = 0 ] || args+=(--bare)

  if ! (cd "$sandbox" && "$claude_bin" "${args[@]}") > "$out" 2> "$tmp/err-$n"; then
    failed=$((failed + 1))
    echo "FAIL  $question"
    echo "      claude exited with an error: $(head -c 300 "$tmp/err-$n")"
    return 0
  fi
  answer="$(json_field result "$out")"
  cost="$(json_field total_cost_usd "$out")"
  [ -z "$cost" ] || total_cost="$(awk -v a="$total_cost" -v b="$cost" 'BEGIN { printf "%.4f", a + b }')"

  # NOT IN CONTEXT counts only when it is the answer itself, not a phrase inside one.
  if printf '%s' "$answer" | sed 's/^[[:space:]"*]*//' | grep -qi '^not in context'; then
    reasons="the files do not say it (NOT IN CONTEXT)"
  fi
  if [ "${#expects[@]}" -gt 0 ]; then
    for e in "${expects[@]}"; do
      has_any "$answer" "$e" || reasons="${reasons:+$reasons; }missing: $e"
    done
  fi
  if [ "${#forbids[@]}" -gt 0 ]; then
    for f in "${forbids[@]}"; do
      ! has_any "$answer" "$f" || reasons="${reasons:+$reasons; }must not contain: $f"
    done
  fi

  if [ -z "$reasons" ]; then
    passed=$((passed + 1)); echo "ok    $question"
  else
    failed=$((failed + 1)); echo "FAIL  $question"; echo "      $reasons"
    echo "      answer: $(printf '%s' "$answer" | tr '\n' ' ' | head -c 300)"
  fi
}

echo "Context test: $nq question(s) from $file"
while IFS="$(printf '\t')" read -r kind text; do
  case "$kind" in
    Q) grade; question="$text"; expects=(); forbids=() ;;
    E) expects+=("$text") ;;
    F) forbids+=("$text") ;;
  esac
done < "$tmp/questions"
grade

echo ""
echo "Context test RESULT: $([ "$failed" -eq 0 ] && echo PASSED || echo FAILED) ($passed passed, $failed failed, cost about \$$total_cost)"
[ "$failed" -eq 0 ]
