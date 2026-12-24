# Serisara - සැරිසරා documentation

System-level documentation for product, architecture and engineering decisions. Service details live with each service, in `serisara-backend`, `serisara-mobile` and `serisara-web`.

## Reading order

1. [AGENTS.md](../AGENTS.md): engineering policy ([CLAUDE.md](../CLAUDE.md) is the Claude Code entry point)
2. [Root README](../README.md): overview and setup
3. [PRD](PRD.md): what we are building and the status of each requirement
4. [Architecture](ARCHITECTURE.md): how the parts fit together
5. [Design system](DESIGN_SYSTEM.md): shared principles and interface conventions for the API, the [brand guide](BRAND.md): logo, colours and type, and the [Brand Book](BRAND_BOOK.md): the complete reference for logo, colour, type, photography, motion and voice
6. [Roadmap](ROADMAP.md): phases
7. [Mobile](MOBILE.md): the app and its contract with the backend, and [every screen](../SCREENS.md) in a phone
8. [Contributing](../CONTRIBUTING.md), [contributors](../CONTRIBUTORS.md), [changelog](../CHANGELOG.md)

## Evidence legend

| Label | Meaning |
| --- | --- |
| **Implemented** | Present in a repository |
| **Verified** | Confirmed by a check that was actually run |
| **Proposed** | Recommended, not built |
| **Assumption** | Reasonable but unconfirmed |
| **Open Question** | Needs a decision |

## Decisions

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](ADR/0001-multi-repo-with-submodules.md) | Separate repositories joined by Git submodules | Accepted |
| [0002](ADR/0002-fastapi-on-vercel.md) | FastAPI on Vercel Functions | Accepted |
| [0003](ADR/0003-supabase-and-postgis.md) | Supabase Postgres with PostGIS | Accepted |
| [0004](ADR/0004-google-maps-platform-for-v1.md) | Google Maps Platform for v1 | Superseded by 0008 and 0009 |
| [0005](ADR/0005-upstash-for-rate-limiting-and-cache.md) | Upstash Redis for rate limiting and cache | Accepted, caching changed by 0008 |
| [0006](ADR/0006-no-stored-google-content.md) | No stored Google Maps content | Superseded by 0008 |
| [0007](ADR/0007-free-app-for-v1.md) | Version 1 is free, without ads or purchases | Accepted, cost part replaced by 0008 |
| [0008](ADR/0008-geoapify-for-places-and-routes.md) | Geoapify for places and routes | Accepted |
| [0009](ADR/0009-map-and-navigation-through-links.md) | Map and navigation through Google Maps links | Accepted |
| [0010](ADR/0010-weather-from-met-norway.md) | Weather from MET Norway | Accepted |
| [0011](ADR/0011-explore-nearby.md) | Explore nearby, our own places first | Accepted |
| [0012](ADR/0012-product-website.md) | A product website in its own repository | Accepted, UI library replaced by 0013 |
| [0013](ADR/0013-material-3.md) | Material 3 with MUI on the website and React Native Paper in the app | Accepted, colours replaced by 0014 |
| [0014](ADR/0014-brand-palette.md) | The brand palette on white | Accepted |
| [0015](ADR/0015-place-photos-from-wikimedia-commons.md) | Photos of places from Wikimedia Commons, stored by us | Accepted |
| [0016](ADR/0016-public-main-repository.md) | The main repository is public, the app repositories stay private | Accepted |

Decisions that only affect the service are recorded in the backend repository under `docs/ADR/`.

## Backend documents

In `apps/backend` after `git submodule update --init`, or on [GitHub](https://github.com/ChamathDilshanC/serisara-backend/tree/main/docs): API specification, database schema, security, performance, deployment, testing strategy, coding standards and quality gates.

## Mobile documents

In `apps/mobile` after `git submodule update --init`, or on [GitHub](https://github.com/ChamathDilshanC/serisara-mobile/tree/main/docs): architecture, design system, testing strategy, coding standards and quality gates.

## Website documents

In `apps/web` after `git submodule update --init`, or on [GitHub](https://github.com/ChamathDilshanC/serisara-web): README with the Vercel setup, quality gates and agent rules.

## Design inputs

The documents this project started from, stored unchanged: [architecture](source/SERISARA_ARCHITECTURE.md) and [tech stack](source/SERISARA_TECH_STACK.md). Where they differ from the documents above, the documents above win.
