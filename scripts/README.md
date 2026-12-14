# Scripts

Run from the repository root. The bash scripts work with bash 3.2 or newer, so the macOS default is fine. On Windows use Git Bash or WSL, or the PowerShell init script.

| Script | Purpose |
|---|---|
| `init.sh` | Fill the template placeholders once, after "Use this template", and write `.template-lock`. `./scripts/init.sh "My Project"` |
| `init.ps1` | Same as `init.sh` for PowerShell. `./scripts/init.ps1 -ProjectName "My Project"` |
| `update-from-template.sh` | Report what the template changed, and apply the safe updates with `--apply-safe`. Read-only by default |
| `write-template-lock.sh` | Writes `.template-lock`. Called by `init.sh` and `update-from-template.sh --adopt` |
| `check-doc-links.sh` | Check that relative Markdown links point to existing files |
| `check-traceability.sh` | Follow `FR`, ticket, QA, `api:*`, ADR and PDR IDs. `--update-registry` records published IDs |
| `check-context-health.sh` | Front matter, review age, ADR and PDR statuses, size of the files loaded every session |
| `check-context.sh` | The context test: asks Claude the questions in `.ai/context-test.md` and grades the answers. Costs a little. `--dry-run` spends nothing |
| `apply-profile.sh` | Apply a stack profile from `profiles/` to the rules, standards and starter ADRs |
| `export-code-kit.sh` | Copy `kits/code-repo/` into a code repo |
| `verify-project-docs.sh` | Full sweep: links, required files, ADR index, placeholders, IDs, context health |
| `build-site.sh` | Build the documentation site (needs `docs-site/requirements.txt`) |

Run before a big docs merge or the quarterly deep pass:

```
./scripts/verify-project-docs.sh
```

These scripts do not prove the docs match the code. Follow a green run with a human or AI review.

See [../docs/process/DOCUMENTATION-SYNC.md](../docs/process/DOCUMENTATION-SYNC.md).
