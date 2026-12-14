# Scripts

Run from the repository root. Bash scripts need bash 4 or newer; on Windows use Git Bash or WSL, or the PowerShell init script.

| Script | Purpose |
|---|---|
| `init.sh` | Fill the template placeholders once, after "Use this template". `./scripts/init.sh "My Project"` |
| `init.ps1` | Same as `init.sh` for PowerShell. `./scripts/init.ps1 -ProjectName "My Project"` |
| `check-doc-links.sh` | Check that relative Markdown links point to existing files |
| `verify-project-docs.sh` | Full sweep: links, required files, ADR index, leftover placeholders, TODO counts |

Run before a big docs merge or the quarterly deep pass:

```
./scripts/verify-project-docs.sh
```

These scripts do not prove the docs match the code. Follow a green run with a human or AI review.

See [../docs/process/DOCUMENTATION-SYNC.md](../docs/process/DOCUMENTATION-SYNC.md).
