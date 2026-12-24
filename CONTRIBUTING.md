# Contributing to Serisara - සැරිසරා

ChamathDilshanC is the sole listed maintainer. The full policy is in [AGENTS.md](AGENTS.md); Claude Code users also load [CLAUDE.md](CLAUDE.md). This page is the short working guide.

## Prerequisites and setup

Git, Python 3.12 (or uv, which installs it), [uv](https://docs.astral.sh/uv/), Node.js with `npx`, and Docker. Clone with `--recurse-submodules` as shown in the [README](README.md), then follow the backend README in `apps/backend`.

Set your identity per repository, never globally for this project:

```bash
git config --local user.name "<your GitHub username>"
git config --local user.email "<an email linked to your GitHub account>"
```

## Where a change belongs

| Change | Repository |
| --- | --- |
| API, database, backend docs | `serisara-backend`, then a pointer bump here |
| Product, system architecture, ADRs, shared scripts | `serisara` |
| App and its docs | `serisara-mobile`, then a pointer bump here |
| Product website | `serisara-web`, then a pointer bump here |

## Workflow

1. Classify the task: `feat`, `fix`, `docs`, `refactor`, `perf`, `test`, `chore`, `security`, `ci`, `build` or `hotfix`.
2. Update `main` with `git pull --ff-only`, then create `<type>/<kebab-case-name>`.
3. Make the change with tests, file headers and docstrings.
4. Update the affected docs in the same branch.
5. Run the checks: `python scripts/check_docs.py` here (CI also runs ShellCheck and Gitleaks), and the commands in the submodule's quality gates document there.
6. Stage explicit paths and commit, for example `docs(architecture): describe route caching`.
7. Push and open a pull request with every section listed in [AGENTS.md, section 15](AGENTS.md#15-pull-requests-and-merging).
8. Merge with a merge commit once CI and required reviews pass: `gh pr merge <n> --merge --delete-branch=false`.

Never push to `main`, force-push, rewrite history, or delete a task branch, locally or on GitHub.

## Move a submodule pointer

After a pull request in a submodule is merged:

```bash
bash scripts/bump.sh <backend|mobile|web> <topic>
```

It creates `chore/bump-<name>-<topic>`, commits the newest merged commit and prints what changed. It pushes nothing; continue with step 7.

If the bump changes the app's `SCREENS.md` or `docs/screens/`, write [SCREENS.md](SCREENS.md) here again, so that it shows the pictures of the pinned commit:

```bash
sha=$(git -C apps/mobile rev-parse HEAD)
node --experimental-strip-types apps/mobile/scripts/screens/build.ts --markdown SCREENS.md \
  --image-base "https://github.com/ChamathDilshanC/serisara-mobile/raw/$sha/docs/screens"
```

## Contract check in CI

The [Contract workflow](.github/workflows/contract.yml) checks out the pinned submodules, confirms that their commits are merged, exports and validates the backend's OpenAPI document, and fails if the mobile app's generated types or the website's copy of the legal texts do not match the backend. The submodules are private, so the workflow needs a secret:

1. On GitHub, open Settings, Developer settings, Fine-grained tokens, and create a token with access to **only** `serisara`, `serisara-backend`, `serisara-mobile` and `serisara-web`, and the single permission **Contents: Read-only**.
2. In the `serisara` repository, open Settings, Secrets and variables, Actions, and add it as `SUBMODULES_TOKEN`.
3. Note the expiry date. An expired token makes the job fail.

Without the secret, the job is skipped with a warning. A skipped job is **not a pass**: run the same check locally in `apps/backend`.

```bash
uv run python scripts/export_openapi.py openapi.json
uv run openapi-spec-validator openapi.json
cd ../mobile && npm run api:types ../backend/openapi.json && git diff --exit-code   # from the second mobile phase on
```

## Standards

- Code style, error handling and testing rules: [AGENTS.md](AGENTS.md#7-implementation-standards) and the backend's coding standards.
- Docs use the evidence labels Implemented, Verified, Proposed, Assumption and Open Question.
- Add user-visible or operational changes to [CHANGELOG.md](CHANGELOG.md) under Unreleased. Do not invent versions or dates.

## Issues and sensitive data

Open a GitHub issue with the steps, expected result and actual result. Never put keys, tokens, personal data or exact user locations in issues, commits or logs. No private vulnerability channel has been set up yet, so contact the maintainer directly through GitHub and leave exploit details out of public issues.
