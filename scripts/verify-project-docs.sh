#!/usr/bin/env bash
# Full mechanical check of the context repo. Run before a big docs merge or the quarterly deep pass.
# It cannot prove the docs match the code: follow it with a human or AI review.
#
# Checks:
#   1  Relative Markdown links resolve
#   2  Required files exist
#   3  Every ADR file is listed in docs/03-architecture/decisions/README.md
#   4  Template placeholders left over (warning: expected before init.sh)
#   5  TODO, FIXME and TBD counts under docs/ (information)
#   6  Traceability: FR, ticket, QA, api, ADR and PDR IDs are defined, unique and never lost (check-traceability.sh)
#   7  Context health: front matter, ADR and PDR statuses, review age, size of the files loaded every session
#   8  Reminders for the API registry and diagrams
#
# Add project-specific required files in the REQUIRED list below.
# Usage: ./scripts/verify-project-docs.sh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

FAIL=0
WARN=0

echo "=== 1. Links ==="
if [ -x "$ROOT/scripts/check-doc-links.sh" ]; then
  if "$ROOT/scripts/check-doc-links.sh"; then
    echo "OK"
  else
    echo "FAILED"
    FAIL=1
  fi
else
  echo "scripts/check-doc-links.sh missing or not executable"
  FAIL=1
fi
echo ""

echo "=== 2. Required files ==="
REQUIRED=(
  "AGENTS.md"
  "PROJECT-INDEX.md"
  "AI-SESSION-GUIDE.md"
  "CONTEXT-RECOVERY.md"
  ".ai/AI-ASSISTANT-RULES.md"
  ".ai/SESSION-PROTOCOL.md"
  ".ai/context/project-overview.md"
  "docs/03-architecture/decisions/README.md"
)
for f in "${REQUIRED[@]}"; do
  if [ ! -f "$ROOT/$f" ]; then
    echo "  MISSING: $f"
    FAIL=1
  fi
done
[ "$FAIL" -eq 0 ] && echo "OK"
echo ""

echo "=== 3. ADR index ==="
ADR_DIR="$ROOT/docs/03-architecture/decisions"
ADR_README="$ADR_DIR/README.md"
if [ -f "$ADR_README" ]; then
  p3_fail=0
  while IFS= read -r -d '' f; do
    base="$(basename "$f")"
    if ! grep -qF "$base" "$ADR_README"; then
      echo "  NOT LISTED in decisions/README.md: $base"
      p3_fail=1
      FAIL=1
    fi
  done < <(find "$ADR_DIR" -type f \( -name 'ADR-*.md' -o -name 'PDR-*.md' \) ! -name 'ADR-TEMPLATE.md' ! -name 'PDR-TEMPLATE.md' -print0)
  [ "$p3_fail" -eq 0 ] && echo "OK"
else
  echo "  (no decisions/README.md)"
fi
echo ""

echo "=== 4. Placeholders ==="
left=$(grep -rl '{{PROJECT_' "$ROOT" --include='*.md' --exclude-dir=.git 2>/dev/null | wc -l | tr -d ' ')
if [ "$left" -gt 0 ]; then
  echo "  WARN: $left file(s) still contain template placeholders. Run ./scripts/init.sh \"Project Name\" if this is a new project."
  WARN=$((WARN + 1))
else
  echo "OK"
fi
echo ""

echo "=== 5. TODO, FIXME, TBD under docs/ (information) ==="
if [ -d "$ROOT/docs" ]; then
  n=$(grep -rlE 'TODO|FIXME|TBD' "$ROOT/docs" --include='*.md' 2>/dev/null | wc -l | tr -d ' ')
  echo "  Files with markers: $n"
fi
echo ""

echo "=== 6. Traceability (IDs) ==="
if [ -x "$ROOT/scripts/check-traceability.sh" ]; then
  "$ROOT/scripts/check-traceability.sh" || FAIL=1
else
  echo "  scripts/check-traceability.sh missing or not executable"
  FAIL=1
fi
echo ""

echo "=== 7. Context health (front matter, decisions, size) ==="
if [ -x "$ROOT/scripts/check-context-health.sh" ]; then
  "$ROOT/scripts/check-context-health.sh" || FAIL=1
else
  echo "  scripts/check-context-health.sh missing or not executable"
  FAIL=1
fi
echo ""

echo "=== 8. Reminders ==="
echo "  Changed an endpoint? Update docs/05-breakdown/backend/BACKEND-INDEX.md (docs/process/AGENT-RULES-BACKEND-API.md)."
echo "  Changed architecture? Follow docs/03-architecture/diagrams/DIAGRAM-UPDATE-PROTOCOL.md."
echo ""

if [ "$FAIL" -ne 0 ]; then
  echo "RESULT: FAILED, fix the items above"
  exit 1
fi
echo "RESULT: PASSED (warnings: $WARN)"
