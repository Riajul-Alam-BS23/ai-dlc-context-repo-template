#!/usr/bin/env bash
# Check that the documents an AI loads are in good shape.
#
# Front matter on the hot files, phase documents, module documents and test contexts:
#     ---
#     status: draft            draft | review | approved | deprecated
#     owner: Priya             required once status is review or approved
#     last_reviewed: 2026-12-14
#     ---
# Errors: missing front matter, invalid status, no owner on a reviewed or approved document, a bad date,
#         an approved document that still has placeholders, an ADR or PDR with a missing or invalid Status.
# Warnings: a document not reviewed for more than --max-age days, an unfilled date placeholder,
#           and the files loaded every session growing past --budget words.
#
# Usage: ./scripts/check-context-health.sh [--strict] [--max-age 90] [--budget 4000] [--today YYYY-MM-DD] [--root DIR]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/report.sh
. "$here/lib/report.sh"

root="$(cd "$here/.." && pwd)"
strict=0 max_age=90 budget=4000 today=""
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --strict) strict=1; shift ;;
    --max-age) max_age="$2"; shift 2 ;;
    --budget) budget="$2"; shift 2 ;;
    --today) today="$2"; shift 2 ;;
    -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "error: unknown option: $1" >&2; exit 1 ;;
  esac
done
[ -n "$today" ] || today="$(date -u +%Y-%m-%d)"

cd "$root"
rep_init

# Front matter lines between the first two --- lines. Fails when there is none.
fm_block() {
  awk 'NR == 1 { if ($0 != "---") exit 1; next } $0 == "---" { found = 1; exit 0 } { print } END { if (!found) exit 1 }' "$1"
}

fm_get() { # block key
  printf '%s\n' "$1" | awk -F: -v k="$2" '$1 == k { sub(/^[^:]*:[ \t]*/, ""); sub(/[ \t]+$/, ""); print; exit }'
}

# Days from date $2 to date $1 (YYYY-MM-DD).
days_between() {
  awk -v a="$1" -v b="$2" '
    function dn(y, m, d,   era, yoe, mp, doy, doe) {
      if (m <= 2) y -= 1
      era = int(y / 400)
      yoe = y - era * 400
      mp = (m > 2) ? m - 3 : m + 9
      doy = int((153 * mp + 2) / 5) + d - 1
      doe = yoe * 365 + int(yoe / 4) - int(yoe / 100) + doy
      return era * 146097 + doe - 719468
    }
    BEGIN {
      split(a, x, "-"); split(b, y, "-")
      print dn(x[1] + 0, x[2] + 0, x[3] + 0) - dn(y[1] + 0, y[2] + 0, y[3] + 0)
    }'
}

check_front_matter() {
  local f="$1" block status owner reviewed age
  if ! block="$(fm_block "$f")"; then
    rep_add ERROR "$f" 1 "no front matter. Add status, owner and last_reviewed between --- lines"
    return
  fi
  status="$(fm_get "$block" status)"
  owner="$(fm_get "$block" owner)"
  reviewed="$(fm_get "$block" last_reviewed)"

  case "$status" in
    draft|review|approved|deprecated) ;;
    '') rep_add ERROR "$f" 1 "front matter has no status (draft, review, approved or deprecated)" ;;
    *) rep_add ERROR "$f" 1 "status '$status' is not one of draft, review, approved, deprecated" ;;
  esac

  if [ -z "$owner" ] && { [ "$status" = "review" ] || [ "$status" = "approved" ]; }; then
    rep_add ERROR "$f" 1 "status is $status but owner is empty. Name the person who owns this document"
  fi

  if [ -z "$reviewed" ]; then
    rep_add ERROR "$f" 1 "front matter has no last_reviewed date"
  elif printf '%s' "$reviewed" | grep -Fq '{{'; then
    rep_add WARN "$f" 1 "last_reviewed is still a placeholder. Run ./scripts/init.sh, or set the date"
  elif ! printf '%s' "$reviewed" | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
    rep_add ERROR "$f" 1 "last_reviewed '$reviewed' is not a date (YYYY-MM-DD)"
  else
    age="$(days_between "$today" "$reviewed")"
    if [ "$age" -lt 0 ]; then
      rep_add WARN "$f" 1 "last_reviewed $reviewed is in the future"
    elif [ "$age" -gt "$max_age" ] && [ "$status" != "deprecated" ]; then
      rep_add WARN "$f" 1 "last reviewed $age days ago (limit $max_age). Review it and update last_reviewed"
    fi
  fi

  if [ "$status" = "approved" ] && { grep -Fq '{…}' "$f" || grep -Fq '{{' "$f"; }; then
    rep_add ERROR "$f" 1 "status is approved but placeholders ({…} or double braces) remain"
  fi
}

# Documents that need front matter.
checked=0
files=()
for f in PROJECT-INDEX.md .ai/context/project-overview.md .ai/AI-ASSISTANT-RULES.md \
         docs/00-project-context/PROJECT-CONTEXT.md docs/01-concept/CONCEPT-NOTE.md \
         docs/02-specification/SPECIFICATION.md docs/03-context/BUSINESS-TECH-CONTEXT.md; do
  [ ! -f "$f" ] || files+=("$f")
done
while IFS= read -r f; do
  files+=("$f")
done < <(find docs/05-breakdown/modules docs/06-development -type f -name '*.md' 2>/dev/null | LC_ALL=C sort |
  grep -v 'TEMPLATE' || true)

if [ "${#files[@]}" -gt 0 ]; then
  for f in "${files[@]}"; do
    check_front_matter "$f"
    checked=$((checked + 1))
  done
fi

# ADRs and PDRs keep their own Status line.
decisions=0
while IFS= read -r f; do
  decisions=$((decisions + 1))
  base="$(basename "$f")"
  line="$(sed -n 's/^[-*]*[[:space:]]*\**Status:\**[[:space:]]*//p' "$f" | head -1)"
  if [ -z "$line" ]; then
    rep_add ERROR "$f" 1 "no Status line"
    continue
  fi
  if printf '%s' "$line" | grep -Fq '|'; then
    rep_add ERROR "$f" 1 "Status still lists every option. Pick one"
    continue
  fi
  word="$(printf '%s' "$line" | sed 's/[^A-Za-z].*//')"
  case "$base" in
    ADR-*) valid="Proposed Accepted Deprecated Superseded" ;;
    *) valid="Pending Decided Abandoned" ;;
  esac
  case " $valid " in
    *" $word "*) ;;
    *) rep_add ERROR "$f" 1 "Status '$word' is not one of: $valid" ;;
  esac
done < <(find docs/03-architecture/decisions -type f \( -name 'ADR-*.md' -o -name 'PDR-*.md' \) 2>/dev/null | LC_ALL=C sort |
  grep -v 'TEMPLATE' || true)

# Size of what every session loads.
words=0
for f in AGENTS.md PROJECT-INDEX.md .ai/context/project-overview.md .ai/AI-ASSISTANT-RULES.md; do
  if [ -f "$f" ]; then
    w="$(wc -w < "$f" | tr -d ' ')"
    words=$((words + w))
  fi
done
tokens=$((words * 4 / 3))
if [ "$words" -gt "$budget" ]; then
  rep_add WARN "AGENTS.md" 0 "the files loaded every session hold $words words (about $tokens tokens), over the budget of $budget. Move detail into docs/ and link to it"
fi

echo "Context health: $checked documents and $decisions decision records checked. Files loaded every session: $words words (budget $budget)."
rep_print "Context health" "$strict"
