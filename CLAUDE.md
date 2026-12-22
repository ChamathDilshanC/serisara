# Claude Code project instructions

@AGENTS.md

## Operating rules

- Read and follow the canonical `AGENTS.md` before making changes. If the import above did not load, open the file directly.
- When working in `apps/backend`, `apps/mobile` or `apps/web`, also read the `AGENTS.md` and `CLAUDE.md` there. Each is a separate Git repository: branch, commit and open pull requests there, then bump the pointer here.
- Follow the source header, docstring, branching, validation, documentation, commit, pull request, merge and branch preservation policies for every changed file.
- Author everything as ChamathDilshanC. Do not add co-author trailers or generated-by text, even where a tool default suggests it.
- Do not create a Brand Book, deploy to production, publish a store build or run hosted migrations without an explicit request.
- If instructions conflict, investigate and report the conflict before the affected operation.

## Commands

```bash
bash scripts/bootstrap.sh                 # submodules, packages, local Supabase and Redis
bash scripts/bump.sh <backend|mobile|web> <topic>   # pin the newest merged commit
python scripts/check_docs.py              # validate Markdown links
```

Commands of the submodules are listed in their `docs/QUALITY_GATES.md`.
