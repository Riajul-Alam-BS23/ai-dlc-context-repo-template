#!/usr/bin/env bash
# SessionStart hook: tell the AI the project's state. Plain stdout is added to the session as context.
# State facts only, so the AI is not given instructions by a script. Needs no jq.
set -u
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
[ -f PROJECT-INDEX.md ] || exit 0

fact() { # label
  awk -F'|' -v k="$1" '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    trim($2) == k { print trim($3); exit }' PROJECT-INDEX.md
}

echo "Context repo status, read from PROJECT-INDEX.md when this session started:"
echo "- Project: $(fact Name)"
echo "- Current phase: $(fact 'Current phase')"
echo "- Status: $(fact Status)"

reviewed="$(sed -n 's/^last_reviewed:[[:space:]]*//p' PROJECT-INDEX.md | head -1)"
[ -z "$reviewed" ] || echo "- PROJECT-INDEX.md last reviewed: $reviewed"

if [ -f .template-lock ]; then
  echo "- Template version this repo last synced with: $(sed -n 's/^version=//p' .template-lock | head -1)"
fi
exit 0
