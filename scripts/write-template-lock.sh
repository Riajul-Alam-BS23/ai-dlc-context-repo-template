#!/usr/bin/env bash
# Write .template-lock for the current state of the project.
# Called by init.sh, and by update-from-template.sh --adopt.
# Usage: ./scripts/write-template-lock.sh --name "My Project" --kebab my-project --date YYYY-MM-DD [--version 1.1.0] [--source URL] [--root DIR]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/template-lib.sh
. "$here/lib/template-lib.sh"

root="$(cd "$here/.." && pwd)"
name="" kebab="" date="" version="" source=""

while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --name) name="$2"; shift 2 ;;
    --kebab) kebab="$2"; shift 2 ;;
    --date) date="$2"; shift 2 ;;
    --version) version="$2"; shift 2 ;;
    --source) source="$2"; shift 2 ;;
    *) tpl_die "unknown option: $1" ;;
  esac
done

[ -n "$name" ] && [ -n "$kebab" ] && [ -n "$date" ] || tpl_die "--name, --kebab and --date are required"
manifest="$root/.template-manifest"
[ -f "$manifest" ] || tpl_die "no .template-manifest in $root"

if [ -z "$version" ]; then
  [ -f "$root/TEMPLATE-VERSION" ] || tpl_die "no TEMPLATE-VERSION; pass --version"
  version="$(tr -d '[:space:]' < "$root/TEMPLATE-VERSION")"
fi
[ -n "$source" ] || source="$(tpl_manifest_source "$manifest")"
[ -n "$source" ] || source="$TPL_DEFAULT_SOURCE"

out="$root/.template-lock"
tmp="$out.tmp"
{
  tpl_lock_header "$source" "$version" "$name" "$kebab" "$date"
  tpl_list_files "$root" | while IFS= read -r path; do
    if [ "$(tpl_class "$manifest" "$path")" = "managed" ]; then
      printf 'sha256 %s  %s\n' "$(tpl_hash_file "$root/$path")" "$path"
    fi
  done
} > "$tmp"
mv "$tmp" "$out"

echo "Wrote .template-lock (version $version, $(grep -c '^sha256 ' "$out") managed files)."
