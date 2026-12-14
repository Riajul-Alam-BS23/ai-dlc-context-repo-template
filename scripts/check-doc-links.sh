#!/usr/bin/env bash
# Check that relative Markdown links point to existing files.
# Usage: ./scripts/check-doc-links.sh
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
status=0

while IFS= read -r -d '' file; do
  dir="$(dirname "$file")"
  # Extract the target of every [text](target) link.
  grep -oE '\]\([^)]+\)' "$file" | sed -E 's/^\]\(//; s/\)$//' | while IFS= read -r target; do
    case "$target" in
      http://*|https://*|mailto:*|\#*) continue ;;
    esac
    path="${target%%#*}"
    [ -z "$path" ] && continue
    if [ ! -e "$dir/$path" ]; then
      echo "BROKEN: ${file#"$root"/} -> $target"
      echo 1 > "$root/.link-check-failed"
    fi
  done
done < <(find "$root" -type f -name '*.md' -not -path '*/.git/*' -not -path '*/docs-site/*' -not -path '*/site-src/*' -not -path '*/site/*' -print0)

if [ -f "$root/.link-check-failed" ]; then
  rm -f "$root/.link-check-failed"
  exit 1
fi
echo "All relative links resolve."
exit $status
