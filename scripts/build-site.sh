#!/usr/bin/env bash
# Assemble the documentation site source from the repo's own Markdown, then build it.
# Needs: pip install -r docs-site/requirements.txt
# Usage: ./scripts/build-site.sh          (assemble and build into ./site)
#        ./scripts/build-site.sh --assemble-only
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="$root/site-src"

rm -rf "$out"
mkdir -p "$out/scripts"

cp "$root/README.md" "$out/index.md"
for f in AGENTS.md PROJECT-INDEX.md AI-SESSION-GUIDE.md CONTEXT-RECOVERY.md; do
  cp "$root/$f" "$out/$f"
done
cp -R "$root/docs" "$out/docs"
# MkDocs drops a folder named templates by default, so it is published as starter-templates.
cp -R "$root/templates" "$out/starter-templates"
cp -R "$root/examples" "$out/examples"
# MkDocs skips dot folders, so .ai is published as ai and links to it are rewritten.
cp -R "$root/.ai" "$out/ai"
cp "$root/scripts/README.md" "$out/scripts/README.md"

find "$out" -name '.gitkeep' -delete
find "$out" -name '*.md' -print0 |
  while IFS= read -r -d '' file; do
    # Placeholders not yet filled by init.sh read as plain text on the site.
    sed -i.bak -E \
      -e 's#\]\(((\.\./|\./)*)\.ai/#](\1ai/#g' \
      -e 's#\{\{PROJECT_NAME\}\}#Your Project#g' \
      -e 's#\{\{PROJECT_KEBAB\}\}#your-project#g' \
      -e 's#\{\{DATE\}\}#YYYY-MM-DD#g' \
      "$file"
    rm -f "$file.bak"
  done

if [ "${1:-}" = "--assemble-only" ]; then
  echo "Assembled $out"
  exit 0
fi

cd "$root"
mkdocs build --clean
echo "Built $root/site"
