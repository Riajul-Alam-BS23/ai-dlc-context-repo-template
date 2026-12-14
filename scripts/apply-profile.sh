#!/usr/bin/env bash
# Apply a stack profile from profiles/<name>/ to this project.
#
#   1. Replace the block between the profile markers in .ai/AI-ASSISTANT-RULES.md with the profile's rules.md.
#   2. Copy the profile's standards into docs/standards/ (existing files are kept unless --force).
#   3. Copy the starter ADRs into docs/03-architecture/decisions/ and list them in the decisions index.
#
# Usage: ./scripts/apply-profile.sh <name> [--force] [--root DIR]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/template-lib.sh
. "$here/lib/template-lib.sh"

root="$(cd "$here/.." && pwd)"
name="" force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --force) force=1; shift ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) tpl_die "unknown option: $1" ;;
    *) name="$1"; shift ;;
  esac
done

if [ -z "$name" ]; then
  echo "Profiles:" >&2
  ls "$root/profiles" 2>/dev/null | grep -v '\.md$' | sed 's/^/  /' >&2 || true
  tpl_die "usage: apply-profile.sh <name>"
fi

profile="$root/profiles/$name"
[ -d "$profile" ] || tpl_die "no profile named $name in profiles/"
[ -f "$profile/rules.md" ] || tpl_die "profile $name has no rules.md"

rules="$root/.ai/AI-ASSISTANT-RULES.md"
[ -f "$rules" ] || tpl_die "no .ai/AI-ASSISTANT-RULES.md"
grep -q '<!-- profile:start -->' "$rules" && grep -q '<!-- profile:end -->' "$rules" ||
  tpl_die "$rules has no <!-- profile:start --> and <!-- profile:end --> markers"

# 1. Rules block.
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
awk -v rules="$profile/rules.md" '
  /<!-- profile:start -->/ { print; print ""; while ((getline line < rules) > 0) print line; skipping = 1; next }
  /<!-- profile:end -->/ { skipping = 0; print ""; print; next }
  !skipping { print }
' "$rules" > "$tmp"
cp "$tmp" "$rules"
echo "  rules      .ai/AI-ASSISTANT-RULES.md (profile block replaced)"

# 2. Standards.
if [ -d "$profile/standards" ]; then
  mkdir -p "$root/docs/standards"
  for f in "$profile/standards"/*.md; do
    base="$(basename "$f")"
    if [ -f "$root/docs/standards/$base" ] && [ "$force" != 1 ]; then
      echo "  kept       docs/standards/$base (exists; use --force to replace)"
    else
      cp "$f" "$root/docs/standards/$base"
      echo "  standards  docs/standards/$base"
    fi
  done
fi

# 3. Starter ADRs, listed in the decisions index.
if [ -d "$profile/adr" ]; then
  dec="$root/docs/03-architecture/decisions"
  mkdir -p "$dec"
  for f in "$profile/adr"/ADR-*.md; do
    [ -f "$f" ] || continue
    base="$(basename "$f")"
    id="$(printf '%s' "$base" | sed -E 's/^(ADR-[0-9]+).*/\1/')"
    if [ -f "$dec/$base" ] && [ "$force" != 1 ]; then
      echo "  kept       decisions/$base (exists)"
      continue
    fi
    # Do not add a second file for an ADR number that already has one.
    existing="$(find "$dec" -maxdepth 1 -name "$id-*.md" ! -name "$base" | head -1)"
    if [ -n "$existing" ]; then
      echo "  skipped    decisions/$base ($id already has $(basename "$existing"))"
      continue
    fi
    cp "$f" "$dec/$base"
    echo "  adr        decisions/$base"
    title="$(sed -n '1s/^# ADR-[0-9]*: //p' "$f")"
    index="$dec/README.md"
    if [ -f "$index" ] && ! grep -Fq "$base" "$index"; then
      # Replace the unfilled placeholder row, or add a new row.
      if grep -q "^| $id | {" "$index"; then
        sed -i.bak "s#^| $id | {.*#| $id | [$title]($base) | Proposed | |#" "$index"
        rm -f "$index.bak"
      else
        # Add a row after the last ADR row.
        awk -v row="| $id | [$title]($base) | Proposed | |" '
          { lines[NR] = $0; if ($0 ~ /^\| ADR-[0-9]+ \|/) last = NR }
          END { for (i = 1; i <= NR; i++) { print lines[i]; if (i == last) print row } }
        ' "$index" > "$tmp"
        cp "$tmp" "$index"
      fi
    fi
  done
fi

echo ""
echo "Profile $name applied. Next: read profiles/$name/profile.md (\"Apply and adapt\"), set versions in docs/standards/tech-stack.md,"
echo "then accept or change ADR-001 and ADR-002."
