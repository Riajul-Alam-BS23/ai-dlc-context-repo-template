# Code repo kit

Small files for a **code repo** that sits next to this context repo. They point the code repo's AI sessions at the context repo and
make a pull request say which documents it changes.

| File | Purpose |
|---|---|
| `CLAUDE.md` | Tells Claude Code where the rules, decisions and requirements live |
| `.github/PULL_REQUEST_TEMPLATE.md` | Adds a "Docs" line to every pull request |
| `.github/workflows/docs-sync.yml` | Fails a pull request whose description has no `Docs:` line |

## Use

From the context repo:

```bash
./scripts/export-code-kit.sh ../my-project-api
```

It copies the files into the code repo (skipping any that already exist) and fills in the context repo's name. Then commit them in the code repo.

## What the check enforces

The pull request description must contain a line that starts with `Docs:` followed by one of:

- a link to the matching pull request in the context repo (`Docs: https://github.com/org/my-project-architecture/pull/12`),
- a short reference (`Docs: org/my-project-architecture#12`),
- or `Docs: none needed`, which says the change needs no documentation update.

The check cannot tell whether the documents really match the code. It makes sure someone decided.

Work with both repos open, so the AI can read the context repo: `claude --add-dir ../{{CONTEXT_REPO}}`.
