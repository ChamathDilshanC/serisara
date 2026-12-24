# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Nothing has been released yet.

## [Unreleased]

### Changed

- The brand palette on white, chosen on 2026-12-23: deep blue `#1B4EF5`, blue `#3874FF`, sky `#5996FF` and blossom `#F4CEFF`, with buttons in `#1D6FF4`, because the `#2373F4` asked for gives white text only 4.35:1 ([ADR 0014](docs/ADR/0014-brand-palette.md)). Smaller text in the app. Popular places are morphing cards in a row that moves by itself, and the main action of Trips and the trip planner sits at the bottom. The website uses the same colours and new pictures of the app. Pinned: app `6fe41cc`, website `163b336`.

- Material 3 look in the app and on the website, chosen on 2026-12-23 in place of the frosted glass: colour roles made from the brand blue, flat tonal surfaces, pill buttons, and Plus Jakarta Sans for titles with Inter for text. The website uses MUI instead of Tailwind CSS and shadcn/ui, the app React Native Paper ([ADR 0013](docs/ADR/0013-material-3.md)). The logo is unchanged. Pinned: app `7cfef0d`, website `723edc5`.
- Redesign of the app and the website, approved on 2026-12-22: light skies, frosted glass, weather skies, an intro on first launch and a code entered in boxes. Montserrat for titles and Inter for text replace Company, with Noto Sans Sinhala and Noto Sans Tamil for those languages. The wordmark of the logo and the social image are redrawn in Montserrat; the mark is unchanged. See [docs/BRAND.md](docs/BRAND.md). Pinned: app `4ead855`, website `b7b4ee7`.
- Places and routes come from Geoapify and OpenStreetMap instead of Google, without a payment card or a possible bill ([ADR 0008](docs/ADR/0008-geoapify-for-places-and-routes.md)). Pinned: backend `cefaa1a`, app `594cf05`.
- The map, live traffic and navigation open in Google Maps or Waze through links with coordinates ([ADR 0009](docs/ADR/0009-map-and-navigation-through-links.md)).
- Search finds our own places by their English, Sinhala and Tamil names. Saved trips can be read and changed without a connection.
- Version 1 is free, without advertisements, purchases or subscriptions ([ADR 0007](docs/ADR/0007-free-app-for-v1.md)).
- Mobile app: all planned phases are implemented. The documents list what is missing before a launch and what the app does not offer yet.
- Offline means our own places, guides and photos, and the stops of saved trips. Routes need a connection.

### Removed

- Google Maps Platform, the map in the app, live traffic, alternative routes and the travel-time matrix.

### Fixed

- The pinned app no longer warns when a loading shape disappears, and shows these shapes in browsers.
- The pinned backend no longer stores Google Maps content, which Google's terms forbid. See [ADR 0006](docs/ADR/0006-no-stored-google-content.md).

### Added

- This repository is public since 2026-12-24. The backend, the app and the website stay private, because a font that may not be published is in their history ([ADR 0016](docs/ADR/0016-public-main-repository.md)).
- Release 0.1.0 of the backend, the app and the website. A new workflow of the app builds an APK in mock mode on Expo's servers for each release and attaches it there and to a release `app-vX.Y.Z` here, where anyone can download it; it waits for two secrets. Pinned: backend `74ba5a7`, app `1b6dfb4`, website `4483a14`.
- [SCREENS.md](SCREENS.md): every screen of the app in a tilted phone, with its name and what it does, 28 pictures in seven groups. The pictures stay in the app repository and are shown from the pinned commit. Pinned: app `2db84e1`.
- The [Brand Book](docs/BRAND_BOOK.md), requested by the maintainer on 2026-12-23, with a picture of the palette in `brand/palette.svg`.
- Photos of the curated places from Wikimedia Commons, stored by us and shown with their author and licence ([ADR 0015](docs/ADR/0015-place-photos-from-wikimedia-commons.md)). The import ran on the hosted database on 2026-12-23 with the maintainer's authorization: 84 photos for 28 of 32 places. Pinned: backend `0d75d82`.
- The product website `serisara-web` in `apps/web`: the app's features and screens, questions and answers, and the legal texts of the backend in three languages ([ADR 0012](docs/ADR/0012-product-website.md)). The contract workflow checks that its copy of the legal texts matches the backend.
- The backend serves a page at `/` that explains the service with its live status. Its interactive API documentation is closed in production unless `API_DOCS` opens it. Pinned: backend `0a35686`.
- The app uses the new logo, icons and heading font. Pinned: app `4c4fd3e`.
- Logo, app icons, favicons and share image in `brand/`, with a short [brand guide](docs/BRAND.md).
- The first 32 places of our own across Sri Lanka, with names in English, Sinhala and Tamil, aliases and descriptions. Their Tamil names need a review, and they have no photos yet. Pinned: backend `f11bd95`.
- Explore: places around the user or a town, our own first, then those of Geoapify ([ADR 0011](docs/ADR/0011-explore-nearby.md)). First pinned with backend `f0115b6` and app `2567140`.
- Weather from MET Norway at places, in Explore and at each stop of a route ([ADR 0010](docs/ADR/0010-weather-from-met-norway.md)).
- A start time for trips: now, or a time within the next nine days.
- Files for a review of the Sinhala and Tamil texts by native speakers, and build profiles, guides and a test plan for a first test on a phone, in the pinned backend and app.
- Account deletion in the app and on the web, and drafts of the terms of use and the privacy policy, in the pinned backend and app.
- Mobile app pinned at `8d08207`: home, search, place details, trip planner and routes, sign-in, saved places and trips, offline guides, three languages. Details are in the app's changelog.
- `serisara-mobile` added as a Git submodule at `apps/mobile`. `bootstrap.sh` prepares it, `bump.sh` takes the submodule's name, and the contract workflow compares the app's generated API types with the backend.
- The pinned backend returns details, ratings, sorting and a suggested visit time for curated places, which the app's first screens need.
- Repository created with one bootstrap commit made directly on `main` (`chore: initialize repository`), because an empty repository has no branch to open a pull request against. Every later change goes through a task branch and pull request.
- Project governance in `AGENTS.md` and `CLAUDE.md`.
- System documentation: PRD, architecture, design system, roadmap, planned mobile app, and ADRs 0001 to 0005.
- `scripts/check_docs.py` to validate relative links in Markdown files.
- `scripts/bootstrap.sh` to prepare a fresh clone and `scripts/bump.sh` to move the backend pointer.
- Contract workflow: links, shell scripts, secret scan, and the OpenAPI document of the pinned backend. The last one is skipped until `SUBMODULES_TOKEN` is configured.
- Backend version 1 foundation pinned at `236d7b6`: database, sign-in checks, limits and cache, routing, places, discovery, reviews, trips, offline packs, observability and a load test. Details are in the backend's changelog.
- `serisara-backend` added as a Git submodule at `apps/backend`.
