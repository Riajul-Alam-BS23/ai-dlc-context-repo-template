#!/usr/bin/env bash
# See what the template changed since your project started, and apply the safe updates.
#
# Default is a read-only report. It never commits, pushes or deletes, and never touches files that are yours.
#
# Usage:
#   ./scripts/update-from-template.sh                    report
#   ./scripts/update-from-template.sh --apply-safe       apply safe updates and add new managed files
#   ./scripts/update-from-template.sh --add-seeds        also copy new seed files (with --apply-safe)
#   ./scripts/update-from-template.sh --diff <file>      show how one file differs from upstream
#   ./scripts/update-from-template.sh --check            report, and exit 1 if anything needs attention
#   ./scripts/update-from-template.sh --adopt --name "My Project" --version 1.0.0
#                                                        create .template-lock for a project made before locks existed
# Options: --source <folder|url>  use another template source (default: the one in .template-lock)
#          --ref <tag|branch>     with a url source, take this version
#          --force-dirty          apply even with uncommitted changes
#
# Classes (see .template-manifest):
#   safe update   template changed it, you did not          -> offered, applied by --apply-safe
#   conflict      both changed it                           -> never overwritten; use --diff
#   kept          only you changed it                       -> left alone
#   new managed   a file the template added                 -> added by --apply-safe
#   new seed      a starter file the template added         -> listed; copied by --add-seeds
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/template-lib.sh
. "$here/lib/template-lib.sh"

root="$(cd "$here/.." && pwd)"
source_arg="" ref="" diff_file="" adopt_name="" adopt_version="" adopt_date=""
apply=0 add_seeds=0 check=0 adopt=0 force=0

while [ $# -gt 0 ]; do
  case "$1" in
    --root) root="$2"; shift 2 ;;
    --source) source_arg="$2"; shift 2 ;;
    --ref) ref="$2"; shift 2 ;;
    --apply-safe) apply=1; shift ;;
    --add-seeds) add_seeds=1; shift ;;
    --check) check=1; shift ;;
    --force-dirty) force=1; shift ;;
    --diff) diff_file="$2"; shift 2 ;;
    --adopt) adopt=1; shift ;;
    --name) adopt_name="$2"; shift 2 ;;
    --version) adopt_version="$2"; shift 2 ;;
    --date) adopt_date="$2"; shift 2 ;;
    -h|--help) sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) tpl_die "unknown option: $1" ;;
  esac
done

lock="$root/.template-lock"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Where the template comes from.
if [ -n "$source_arg" ]; then
  src="$source_arg"
elif [ -f "$lock" ]; then
  src="$(tpl_lock_get template "$lock")"
else
  src="$TPL_DEFAULT_SOURCE"
fi

if [ -d "$src" ]; then
  up="$src"
else
  command -v git >/dev/null 2>&1 || tpl_die "git is needed to fetch $src"
  up="$tmp/upstream"
  if [ -n "$ref" ]; then
    git clone -q --depth 1 --branch "$ref" "$src" "$up" || tpl_die "could not fetch $src at $ref"
  else
    git clone -q --depth 1 "$src" "$up" || tpl_die "could not fetch $src"
  fi
fi

[ -f "$up/.template-manifest" ] || tpl_die "$src does not look like the template (no .template-manifest)"
[ -f "$up/TEMPLATE-VERSION" ] || tpl_die "$src does not look like the template (no TEMPLATE-VERSION)"
up_version="$(tr -d '[:space:]' < "$up/TEMPLATE-VERSION")"

# --adopt: record the current state as the starting point.
if [ "$adopt" = 1 ]; then
  [ -n "$adopt_name" ] && [ -n "$adopt_version" ] || tpl_die "--adopt needs --name and --version (the version you started from)"
  [ ! -f "$lock" ] || tpl_die ".template-lock already exists"
  [ -f "$root/.template-manifest" ] || cp "$up/.template-manifest" "$root/.template-manifest"
  adopt_kebab="$(printf '%s' "$adopt_name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"
  [ -n "$adopt_date" ] || adopt_date="$(date -u +%Y-%m-%d)"
  "$here/write-template-lock.sh" --root "$root" --name "$adopt_name" --kebab "$adopt_kebab" --date "$adopt_date" \
    --version "$adopt_version" --source "$src"
  echo "Files you already changed are now treated as the template's version. Review any you know you edited."
  exit 0
fi

[ -f "$lock" ] || tpl_die "no .template-lock. Create one with: $0 --adopt --name \"Your Project\" --version <version you started from>"

name="$(tpl_lock_get project_name "$lock")"
kebab="$(tpl_lock_get project_kebab "$lock")"
idate="$(tpl_lock_get init_date "$lock")"
cur_version="$(tpl_lock_get version "$lock")"
up_manifest="$up/.template-manifest"

# --diff: one file against upstream.
if [ -n "$diff_file" ]; then
  [ -f "$up/$diff_file" ] || tpl_die "$diff_file does not exist upstream"
  [ -f "$root/$diff_file" ] || tpl_die "$diff_file does not exist in this project"
  tpl_render "$up/$diff_file" "$name" "$kebab" "$idate" > "$tmp/theirs"
  diff -u --label "yours: $diff_file" --label "template $up_version: $diff_file" "$root/$diff_file" "$tmp/theirs" || true
  exit 0
fi

# Classify every file.
: > "$tmp/safe"; : > "$tmp/conflict"; : > "$tmp/kept"; : > "$tmp/new"; : > "$tmp/newseed"
: > "$tmp/removed"; : > "$tmp/deleted"; : > "$tmp/same"; : > "$tmp/relock"

while IFS= read -r path; do
  cls="$(tpl_class "$up_manifest" "$path")"
  case "$cls" in
    managed)
      theirs="$(tpl_hash_rendered "$up/$path" "$name" "$kebab" "$idate")"
      base="$(tpl_lock_hash "$lock" "$path")"
      if [ ! -f "$root/$path" ]; then
        if [ -n "$base" ]; then echo "$path" >> "$tmp/deleted"; else echo "$path" >> "$tmp/new"; fi
        continue
      fi
      ours="$(tpl_hash_file "$root/$path")"
      if [ "$ours" = "$theirs" ]; then
        echo "$path" >> "$tmp/same"
        [ "$base" = "$theirs" ] || echo "$path" >> "$tmp/relock"
      elif [ -z "$base" ]; then
        echo "$path" >> "$tmp/conflict"
      elif [ "$ours" = "$base" ]; then
        echo "$path" >> "$tmp/safe"
      elif [ "$theirs" = "$base" ]; then
        echo "$path" >> "$tmp/kept"
      else
        echo "$path" >> "$tmp/conflict"
      fi
      ;;
    seed)
      [ -f "$root/$path" ] || echo "$path" >> "$tmp/newseed"
      ;;
  esac
done < <(tpl_list_files "$up")

# Files the lock tracks that upstream no longer ships as managed.
while IFS= read -r path; do
  if [ ! -f "$up/$path" ] || [ "$(tpl_class "$up_manifest" "$path")" != "managed" ]; then
    echo "$path" >> "$tmp/removed"
  fi
done < <(awk '$1 == "sha256" { print $3 }' "$lock")

count() { grep -c . "$1" 2>/dev/null || true; }
list() { sed 's/^/    /' "$1"; }
n_safe="$(count "$tmp/safe")"; n_conflict="$(count "$tmp/conflict")"; n_kept="$(count "$tmp/kept")"
n_new="$(count "$tmp/new")"; n_newseed="$(count "$tmp/newseed")"; n_removed="$(count "$tmp/removed")"
n_deleted="$(count "$tmp/deleted")"; n_same="$(count "$tmp/same")"

echo "Template update check"
echo "  project : $name"
echo "  yours   : template $cur_version"
echo "  latest  : template $up_version"
echo "  source  : $src"
echo ""

section() { # title, file, count
  [ "$3" -gt 0 ] || return 0
  echo "$1: $3"
  list "$2"
  echo ""
}
section "SAFE UPDATES (the template changed these, you did not)" "$tmp/safe" "$n_safe"
section "CONFLICTS (both changed; never overwritten, use --diff <file>)" "$tmp/conflict" "$n_conflict"
section "KEPT (only you changed these)" "$tmp/kept" "$n_kept"
section "NEW MANAGED FILES (added by --apply-safe)" "$tmp/new" "$n_new"
section "NEW SEED FILES (starter files, copied only with --add-seeds)" "$tmp/newseed" "$n_newseed"
section "REMOVED UPSTREAM (your copy is kept)" "$tmp/removed" "$n_removed"
section "DELETED LOCALLY (stays deleted)" "$tmp/deleted" "$n_deleted"
echo "UP TO DATE: $n_same files"
echo ""

# Changelog entries newer than the version this project has.
if [ -f "$up/CHANGELOG.md" ] && tpl_version_gt "$up_version" "$cur_version"; then
  echo "Changes since $cur_version:"
  sed -n 's/^## \[\([0-9][0-9.]*\)\].*/\1/p' "$up/CHANGELOG.md" | while IFS= read -r v; do
    if tpl_version_gt "$v" "$cur_version"; then
      awk -v v="$v" '$0 ~ "^## \\[" v "\\]" { p = 1; print; next } /^## \[/ { p = 0 } p' "$up/CHANGELOG.md"
    fi
  done | sed 's/^/    /'
  echo ""
fi

attention=$((n_safe + n_conflict + n_new))

if [ "$apply" = 0 ]; then
  if [ "$attention" -gt 0 ] || [ "$n_newseed" -gt 0 ]; then
    echo "Nothing was changed. Next: review the lists above, then run $0 --apply-safe"
  else
    echo "Nothing to update."
  fi
  if [ "$check" = 1 ] && [ "$attention" -gt 0 ]; then exit 1; fi
  exit 0
fi

# Apply. Needs a clean tree so every change shows up in one diff you can review or undo.
if [ "$force" != 1 ]; then
  if git -C "$root" rev-parse --git-dir >/dev/null 2>&1; then
    [ -z "$(git -C "$root" status --porcelain --untracked-files=no)" ] ||
      tpl_die "uncommitted changes. Commit or stash them first, or use --force-dirty."
  else
    tpl_die "not a git repository. Use --force-dirty to apply anyway."
  fi
fi

install_file() { # path
  mkdir -p "$(dirname "$root/$1")"
  tpl_render "$up/$1" "$name" "$kebab" "$idate" > "$root/$1"
  if [ -x "$up/$1" ]; then chmod +x "$root/$1"; fi
}

: > "$tmp/relock_all"
while IFS= read -r path; do
  [ -n "$path" ] || continue
  install_file "$path"
  echo "$path" >> "$tmp/relock_all"
  echo "  updated  $path"
done < <(cat "$tmp/safe" "$tmp/new")

if [ "$add_seeds" = 1 ]; then
  while IFS= read -r path; do
    [ -n "$path" ] || continue
    install_file "$path"
    echo "  added    $path (seed)"
  done < "$tmp/newseed"
fi

# Rewrite the lock: new base hashes for what we updated or found identical, same as before for the rest.
cat "$tmp/relock" >> "$tmp/relock_all"
new_lock="$tmp/new-lock"
{
  tpl_lock_header "$(tpl_lock_get template "$lock")" "$up_version" "$name" "$kebab" "$idate"
  {
    awk '$1 == "sha256" { print $3 "\t" $2 }' "$lock" | while IFS="$(printf '\t')" read -r path hash; do
      if grep -Fxq -- "$path" "$tmp/relock_all"; then continue; fi
      if [ ! -f "$up/$path" ] || [ "$(tpl_class "$up_manifest" "$path")" != "managed" ]; then continue; fi
      printf '%s\t%s\n' "$path" "$hash"
    done
    while IFS= read -r path; do
      [ -n "$path" ] || continue
      printf '%s\t%s\n' "$path" "$(tpl_hash_file "$root/$path")"
    done < "$tmp/relock_all"
  } | LC_ALL=C sort | while IFS="$(printf '\t')" read -r path hash; do
    printf 'sha256 %s  %s\n' "$hash" "$path"
  done
} > "$new_lock"
cp "$new_lock" "$lock"

echo ""
echo "Applied $((n_safe + n_new)) update(s). Conflicts ($n_conflict) and your own edits ($n_kept) were not touched."
echo "Review with: git diff    Undo with: git checkout . && git clean -fd"
