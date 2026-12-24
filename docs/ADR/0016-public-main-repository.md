# 0016: The main repository is public, the app repositories stay private

**Status:** Accepted on 2026-12-24. `serisara` was made public that day at the maintainer's request. `serisara-backend`, `serisara-mobile` and `serisara-web` stay private.

## Context

The maintainer asked to make the repositories public. Before any change, a check of every commit of all four repositories found no keys, tokens or personal email addresses in files. It did find a font, Company, whose commercial licence allows its use on the web but not its publication:

- `serisara-backend` still contains it in `app/api/pages/company.woff2`.
- `serisara-mobile` and `serisara-web` removed it on 2026-12-22, but it stays in their history.

Rewriting that history is forbidden here ([AGENTS.md](../../AGENTS.md#17-prohibited-operations)), and it would not help: GitHub keeps the commits of every pull request, which cannot be deleted. The main repository never contained the font.

## Decision

- `serisara` is public. It holds the documents, the decisions, the brand files and the pointers.
- The three app repositories stay private.
- The Android app is still downloadable for everyone. Each release of `serisara-mobile` builds an APK on Expo's servers and also attaches it to a release `app-vX.Y.Z` here. The newest one is always at `releases/latest/download/serisara.apk`. How this works is in `docs/RELEASING.md` of the app repository.

## Alternatives

- **Make all four public:** this would publish the font against its licence.
- **New public repositories holding only today's files:** possible once the backend no longer uses the font. It changes the addresses of the submodules, CI and hosting, so it is left for a later request.
- **Keep everything private:** nobody outside could see the project or download the app.

## Consequences

- Visitors can read everything here, but the links to the app repositories end on a "not found" page for them. That includes the pictures in [SCREENS.md](../../SCREENS.md), which come from the app repository.
- The contract check still needs the secret `SUBMODULES_TOKEN` to read the private submodules.
- The name and email address of the author of every commit here are public.
- The project has no licence, so others may read the code but not reuse it.
- Every release of the app publishes an APK in mock mode here. That needs the secrets `EXPO_TOKEN` and `PUBLIC_RELEASE_TOKEN` in `serisara-mobile`.
