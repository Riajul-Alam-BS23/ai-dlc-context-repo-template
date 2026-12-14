#!/usr/bin/env bash
# Collect findings and print them the same way in every check. Sourced, never run.
#   rep_init
#   rep_add ERROR|WARN <file> <line> <message>     (line 0 when there is none; avoid | in messages)
#   rep_print <title> <strict>                     prints the report, returns 1 when the check failed

REP_FILE=""

rep_init() {
  REP_FILE="$(mktemp)"
}

rep_add() {
  printf '%s|%s|%s|%s\n' "$1" "$2" "$3" "$4" >> "$REP_FILE"
}

rep_count() { # level
  local n
  n="$(grep -c "^$1|" "$REP_FILE" 2>/dev/null || true)"
  echo "${n:-0}"
}

rep_print() {
  local title="$1" strict="${2:-0}" errors warns
  errors="$(rep_count ERROR)"
  warns="$(rep_count WARN)"
  if [ -s "$REP_FILE" ]; then
    LC_ALL=C sort -t'|' -k1,1 -k2,2 -k3,3n "$REP_FILE" | awk -F'|' '{
      loc = $2
      if ($3 != "" && $3 != "0") loc = loc ":" $3
      msg = $4
      for (i = 5; i <= NF; i++) msg = msg "|" $i
      printf "%-5s  %s  %s\n", $1, loc, msg
    }'
    echo ""
  fi
  rm -f "$REP_FILE"
  if [ "$errors" -gt 0 ] || { [ "$strict" = 1 ] && [ "$warns" -gt 0 ]; }; then
    echo "$title RESULT: FAILED ($errors errors, $warns warnings)"
    return 1
  fi
  echo "$title RESULT: PASSED ($warns warnings)"
  return 0
}
