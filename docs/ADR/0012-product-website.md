# 0012: A product website in its own repository

**Status:** Accepted. Implemented in `serisara-web`, pinned as `apps/web`. Hosting on Vercel is set up by the owner. The UI library is replaced by MUI in [ADR 0013](0013-material-3.md).

## Context

People need a page that explains Serisara before it is in the stores, and the stores need public addresses for the privacy policy and the terms of use. The backend already serves the legal texts, but a product page is a different job: it changes with marketing and design, not with the API.

## Decision

Build the website with Next.js (App Router, TypeScript, Tailwind CSS, shadcn/ui) in a third private repository, `serisara-web`, pinned here as the submodule `apps/web` like the backend and the app ([ADR 0001](0001-multi-repo-with-submodules.md)). It is fully prerendered, has no server code, and calls no service. It collects nothing: no analytics, cookies, forms or third-party scripts.

The legal texts stay in the backend. The website builds `/privacy` and `/terms` from a copy (`content/legal.json`), made by `scripts/sync-legal.mjs`. The contract workflow of this repository fails if the copy differs from the pinned backend.

## Alternatives

- **Pages served by the backend:** one deployment less, but marketing changes would deploy the API, and the API would carry fonts, pictures and page code.
- **The app's web build:** the app's browser version is a development aid, not a supported platform, and it is not a page for search engines.
- **A hosted site builder:** quick to start, but the brand, the legal texts and the review process would live outside the repositories.

## Consequences

- One more repository, deployment and pointer bump.
- The heading font is licensed for the web but must not be published, so `serisara-web` stays private.
- A change of the legal texts in the backend needs `npm run legal:sync` in the website, then a bump of both pointers.
