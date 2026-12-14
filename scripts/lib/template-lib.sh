#!/usr/bin/env bash
# Shared helpers for the template scripts. Sourced, never run.
# Written for bash 3.2 (macOS): no associative arrays, no mapfile.

TPL_DEFAULT_SOURCE="https://github.com/Riajul-Alam-BS23/ai-dlc-context-repo-template"

tpl_die() {
  echo "error: $*" >&2
  exit 1
}

# Hash standard input (sha256).
tpl_sha() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum | cut -d' ' -f1
  else
    shasum -a 256 | cut -d' ' -f1
  fi
}

# Hash a file ignoring carriage returns, so line endings do not look like edits.
tpl_hash_file() {
  tr -d '\r' < "$1" | tpl_sha
}

# Fill the init placeholders. Standard input to standard output.
# Arguments: project name, kebab name, date.
tpl_substitute() {
  local name_escaped
  name_escaped="$(printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g')"
  sed -e "s|{{PROJECT_NAME}}|$name_escaped|g" \
      -e "s|{{PROJECT_KEBAB}}|$2|g" \
      -e "s|{{DATE}}|$3|g"
}

# Render a template file the way init.sh writes it: Markdown gets the placeholders filled, the rest is copied.
# Arguments: file, project name, kebab name, date.
tpl_render() {
  case "$1" in
    *.md) tpl_substitute "$2" "$3" "$4" < "$1" ;;
    *) cat "$1" ;;
  esac
}

tpl_hash_rendered() {
  tpl_render "$1" "$2" "$3" "$4" | tr -d '\r' | tpl_sha
}

# Class of a path: ignore, managed, seed, or project. Arguments: manifest, path.
tpl_class() {
  local manifest="$1" path="$2" cls pat
  while read -r cls pat; do
    case "$cls" in
      ''|'#'*|source) continue ;;
    esac
    case "$pat" in
      */)
        case "$path" in
          "$pat"*) echo "$cls"; return 0 ;;
        esac
        ;;
      *)
        # shellcheck disable=SC2254
        case "$path" in
          $pat) echo "$cls"; return 0 ;;
        esac
        ;;
    esac
  done < "$manifest"
  echo project
}

# Upstream address recorded in a manifest.
tpl_manifest_source() {
  sed -n 's/^source[[:space:]][[:space:]]*//p' "$1" | head -1
}

# All files under a folder, relative, sorted, without .git.
tpl_list_files() {
  (cd "$1" && find . -type f -not -path './.git/*' | sed 's#^\./##' | LC_ALL=C sort)
}

# Read a key=value line from a lock file.
tpl_lock_get() {
  sed -n "s/^$1=//p" "$2" | head -1
}

# Hash recorded for a path in a lock file.
tpl_lock_hash() {
  awk -v p="$2" '$1 == "sha256" && $3 == p { print $2; exit }' "$1"
}

# Write the lock header to standard output.
# Arguments: source, version, project name, kebab name, date.
tpl_lock_header() {
  echo "# Written by init.sh and update-from-template.sh. Do not edit by hand."
  echo "# Records the template version this project last synced with and the hash of each managed file as shipped."
  echo "template=$1"
  echo "version=$2"
  echo "project_name=$3"
  echo "project_kebab=$4"
  echo "init_date=$5"
  echo ""
}

# True when version $1 is newer than version $2 (dot-separated numbers).
tpl_version_gt() {
  awk -v a="$1" -v b="$2" 'BEGIN {
    na = split(a, x, "."); nb = split(b, y, ".")
    n = (na > nb) ? na : nb
    for (i = 1; i <= n; i++) {
      xi = x[i] + 0; yi = y[i] + 0
      if (xi > yi) exit 0
      if (xi < yi) exit 1
    }
    exit 1
  }'
}
