# 0001: Separate repositories joined by Git submodules

**Status:** Accepted. Backend submodule implemented; mobile submodule proposed.

## Context

The backend and the mobile app have different toolchains, release cycles and deploy targets: Vercel deploys the API, EAS builds the app. We still need to know which versions were tested together.

## Decision

Keep `serisara-backend` and (later) `serisara-mobile` as independent repositories. The main `serisara` repository pins one commit of each under `apps/` and holds shared documentation.

## Alternatives

- **Monorepo:** atomic cross-service changes and one history, but CI path filters, deploy filters and mixed toolchains.
- **Unlinked repositories:** simplest, but nothing records compatible versions.

## Consequences

- Each repository deploys without cloning the others.
- Every backend delivery needs a second pull request to move the pointer.
- Contributors must learn the submodule workflow ([AGENTS.md, section 6](../../AGENTS.md#6-submodule-workflow)).
- CI in the main repository needs a credential to read the private submodule.
