#!/usr/bin/env bash
# Follow the IDs across the documents and report broken or renamed ones.
#
#   FR-*      requirements        defined in docs/02-specification/SPECIFICATION.md
#   tickets   {MODULE}-NNN        defined in docs/05-breakdown/modules/
#   QA        {MODULE}-QA-NNN     defined in module documents and docs/06-development/
#   api:*     endpoints           defined in docs/05-breakdown/backend/BACKEND-INDEX.md
#   ADR, PDR  decisions           a file, or a row in docs/03-architecture/decisions/README.md
#
# Errors (the run fails):
#   an ID is referenced but not defined, defined twice, or malformed;
#   an ID listed in docs/id-registry.txt is gone (IDs are never renamed or removed).
# Warnings: a requirement no module covers, a must-have with no QA scenario, a module that cites no requirement,
#           a module that uses an API that is pending, not deployed or deprecated.
#
# Usage: ./scripts/check-traceability.sh [--strict] [--update-registry] [--root DIR]
#   --strict           warnings fail the run too
#   --update-registry  add the IDs now defined to docs/id-registry.txt (it never removes one)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/report.sh
. "$here/lib/report.sh"

root="$(cd "$here/.." && pwd)"
strict=0
update=0
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --strict) strict=1; shift ;;
    --update-registry) update=1; shift ;;
    -h|--help) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; exit 1 ;;
  esac
done

cd "$root"

files=()
[ ! -f PROJECT-INDEX.md ] || files+=("PROJECT-INDEX.md")
while IFS= read -r f; do
  files+=("$f")
done < <(find docs .ai/context -type f \( -name '*.md' -o -name 'id-registry.txt' \) 2>/dev/null | LC_ALL=C sort |
  grep -vE 'TEMPLATE|/GLOSSARY\.md$|/FAQ\.md$|^docs/process/' || true)

if [ "${#files[@]}" -eq 0 ]; then
  echo "Traceability: no documents found under $root."
  exit 0
fi

registry="docs/id-registry.txt"
hasreg=0
[ ! -f "$registry" ] || hasreg=1

out="$(mktemp)"
trap 'rm -f "$out"' EXIT
awk -v hasreg="$hasreg" -v update="$update" -f "$here/lib/traceability.awk" "${files[@]}" > "$out"

if grep -q '^INFO|SKIP|' "$out"; then
  sed -n 's/^INFO|SKIP|//p' "$out"
  echo "Traceability RESULT: SKIPPED"
  exit 0
fi

sed -n 's/^INFO|COUNTS|/Traceability: /p' "$out"

if [ "$update" = 1 ]; then
  new_ids="$(sed -n 's/^REG|//p' "$out" | LC_ALL=C sort -u)"
  added=0
  [ -z "$new_ids" ] || added="$(printf '%s\n' "$new_ids" | grep -c .)"
  if [ ! -f "$registry" ]; then
    mkdir -p docs
    {
      echo "# Published IDs. Never rename or remove one: mark it deprecated instead."
      echo "# Add new IDs with: ./scripts/check-traceability.sh --update-registry"
      echo "# One ID per line: FR-*, api:*, ADR-*, PDR-*."
    } > "$registry"
  fi
  if [ "$added" -gt 0 ]; then
    printf '%s\n' "$new_ids" >> "$registry"
    # Keep the comment header, sort the IDs.
    { grep '^#' "$registry" || true; grep -v '^#' "$registry" | grep . | LC_ALL=C sort -u; } > "$registry.tmp"
    mv "$registry.tmp" "$registry"
  fi
  echo "Registry updated: $added ID(s) added to $registry."
fi

rep_init
while IFS='|' read -r level file line msg; do
  case "$level" in
    ERROR|WARN) rep_add "$level" "$file" "$line" "$msg" ;;
  esac
done < <(grep -E '^(ERROR|WARN)\|' "$out")

rep_print "Traceability" "$strict"
