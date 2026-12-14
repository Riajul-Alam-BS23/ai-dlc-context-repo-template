#!/usr/bin/env bash
# PostToolUse hook for Edit and Write. After a Markdown edit, run the fast doc checks.
# On a failure it exits 2 and prints the findings to stderr, which the AI sees and can fix.
# Needs jq. Without it the hook does nothing.
set -u
command -v jq >/dev/null 2>&1 || exit 0

file="$(jq -r '.tool_input.file_path // ""')"
case "$file" in
  *.md) ;;
  *) exit 0 ;;
esac

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
[ -x scripts/check-doc-links.sh ] || exit 0

problems=""
if ! out="$(./scripts/check-doc-links.sh 2>&1)"; then
  problems="$problems
Broken links:
$out"
fi

case "$file" in
  */docs/* | docs/* | */PROJECT-INDEX.md)
    if [ -x scripts/check-traceability.sh ]; then
      if ! out="$(./scripts/check-traceability.sh 2>&1)"; then
        problems="$problems
ID problems:
$(printf '%s\n' "$out" | grep -E '^ERROR' | head -10)"
      fi
    fi
    ;;
esac

if [ -n "$problems" ]; then
  printf 'The edit to %s left the docs inconsistent. Fix this before going on:%s\n' "$file" "$problems" >&2
  exit 2
fi
exit 0
