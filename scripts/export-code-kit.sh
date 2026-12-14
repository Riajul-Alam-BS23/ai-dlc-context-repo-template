#!/usr/bin/env bash
# Copy the code repo kit (kits/code-repo/) into a code repo, filling in this context repo's name.
# Existing files are never overwritten (use --force to replace them).
#
# Usage: ./scripts/export-code-kit.sh <code-repo-folder> [--context-repo NAME] [--force]
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/template-lib.sh
. "$here/lib/template-lib.sh"

root="$(cd "$here/.." && pwd)"
target="" ctx="" force=0
while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --context-repo) ctx="$2"; shift 2 ;;
    --force) force=1; shift ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) tpl_die "unknown option: $1" ;;
    *) target="$1"; shift ;;
  esac
done

[ -n "$target" ] || tpl_die "usage: export-code-kit.sh <code-repo-folder>"
[ -d "$target" ] || tpl_die "$target is not a folder"
kit="$root/kits/code-repo"
[ -d "$kit" ] || tpl_die "no kits/code-repo in $root"

# The context repo's folder name: given, or the folder this script lives in.
[ -n "$ctx" ] || ctx="$(basename "$root")"
ctx_escaped="$(printf '%s' "$ctx" | sed -e 's/[\\&|]/\\&/g')"

( cd "$kit" && find . -type f ! -name README.md | sed 's#^\./##' | LC_ALL=C sort ) | while IFS= read -r f; do
  dest="$target/$f"
  if [ -e "$dest" ] && [ "$force" != 1 ]; then
    echo "  kept     $f (exists; use --force to replace)"
    continue
  fi
  mkdir -p "$(dirname "$dest")"
  sed "s|{{CONTEXT_REPO}}|$ctx_escaped|g" "$kit/$f" > "$dest"
  echo "  copied   $f"
done

echo ""
echo "Done. Context repo name used: $ctx. Review the files in $target, then commit them in the code repo."
