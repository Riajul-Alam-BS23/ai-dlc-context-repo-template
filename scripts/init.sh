#!/usr/bin/env bash
# Fill the template placeholders. Run once after "Use this template".
# Usage: ./scripts/init.sh "My Project"
set -euo pipefail

if [ $# -ne 1 ] || [ -z "$1" ]; then
  echo "Usage: $0 \"Project Name\"" >&2
  exit 1
fi

name="$1"
# Escape characters that are special in a sed replacement.
name_escaped="$(printf '%s' "$name" | sed -e 's/[\\&|]/\\&/g')"
kebab="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
today="$(date -u +%Y-%m-%d)"
root="$(cd "$(dirname "$0")/.." && pwd)"

if ! grep -rq '{{PROJECT_NAME}}' "$root" --include='*.md' --exclude-dir=.git; then
  echo "No {{PROJECT_NAME}} placeholders left. Already initialised?" >&2
  exit 1
fi

# BSD (macOS) and GNU sed both accept -i with a suffix argument.
find "$root" -type f -name '*.md' -not -path '*/.git/*' -print0 |
  while IFS= read -r -d '' file; do
    sed -i.bak \
      -e "s|{{PROJECT_NAME}}|$name_escaped|g" \
      -e "s|{{PROJECT_KEBAB}}|$kebab|g" \
      -e "s|{{DATE}}|$today|g" \
      "$file"
    rm -f "$file.bak"
  done

# Record the template version and the hash of each managed file, so update-from-template.sh can tell your edits from upstream's.
"$root/scripts/write-template-lock.sh" --root "$root" --name "$name" --kebab "$kebab" --date "$today" >/dev/null

echo "Initialised for \"$name\" (repo prefix: $kebab)."
echo "Next: delete the template note in README.md, then fill PROJECT-INDEX.md and Phase 0."
