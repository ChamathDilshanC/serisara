# Claude Code project instructions

@AGENTS.md

## Operating rules

- Read and follow the canonical `AGENTS.md` before making changes. If the import above did not load, open the file directly.
- When working in `apps/backend`, also read `apps/backend/AGENTS.md` and `apps/backend/CLAUDE.md`. That directory is a separate Git repository: branch, commit and open pull requests there, then bump the pointer here.
- Follow the source header, docstring, branching, validation, documentation, commit, pull request, merge and branch preservation policies for every changed file.
- Author everything as ChamathDilshanC. Do not add co-author trailers or generated-by text, even where a tool default suggests it.
- Do not start the mobile app, create a Brand Book, deploy to production or run hosted migrations without an explicit request.
- If instructions conflict, investigate and report the conflict before the affected operation.

## Commands

```bash
bash scripts/bootstrap.sh                 # submodules, packages, local Supabase and Redis
bash scripts/bump.sh <topic>              # pin the newest merged backend commit
python scripts/check_docs.py              # validate Markdown links
```

Backend commands are listed in `apps/backend/CLAUDE.md`.
