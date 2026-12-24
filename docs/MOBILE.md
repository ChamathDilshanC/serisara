# Mobile app

**Implemented**. An older development build ran on an iPhone. The next one has to be made, because the weather icons need a native library. The app lives in [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile), mounted at `apps/mobile`. Its README has the status of each phase. This page holds what matters across repositories; the app's own documents hold the rest.

| Topic | Where |
| --- | --- |
| Layers, state, offline, places of the map provider | `docs/MOBILE_ARCHITECTURE.md` in the app repository |
| Tokens, components, accessibility | `docs/DESIGN_SYSTEM.md` in the app repository |
| Commands and thresholds | `docs/QUALITY_GATES.md` in the app repository |
| First test on a phone | `docs/PHONE_TEST_PLAN.md` in the app repository, `docs/PHONE_TESTING.md` in the backend repository |
| Review of the Sinhala and Tamil texts | `i18n-review/` in both repositories |
| Every screen in a phone, with its name and what it does | [SCREENS.md](../SCREENS.md) here, and `SCREENS.md` with `docs/screens/` in the app repository |
| Versions and the APK of each release | `docs/RELEASING.md` in the app repository, and the [releases](https://github.com/ChamathDilshanC/serisara/releases) here |

## Gallery of the screens

**Implemented.** The app repository makes a picture of each screen with `npm run screens` and keeps them in `docs/screens/`; how is in its design system. The pictures are not copied here: [SCREENS.md](../SCREENS.md) shows them from the app repository at the commit that `apps/mobile` pins, so the gallery always matches the pinned app. This repository is public and the app repository private ([ADR 0016](ADR/0016-public-main-repository.md)), so the pictures show only to people who may read the app repository. Everyone else sees the names and descriptions.

When a bump brings a new gallery, write the list again for the new commit (see [CONTRIBUTING.md](../CONTRIBUTING.md#move-a-submodule-pointer)).

## The APK of each release

**Implemented, not run yet.** Publishing a release `vX.Y.Z` in the app repository builds the APK of its `preview` profile (mock mode) on Expo's servers. The app's workflow attaches `serisara.apk` to that release and to a release `app-vX.Y.Z` here, because only this repository is public. The newest is always at [releases/latest/download/serisara.apk](https://github.com/ChamathDilshanC/serisara/releases/latest/download/serisara.apk). The workflow needs an Expo project and the secrets `EXPO_TOKEN` and `PUBLIC_RELEASE_TOKEN` in the app repository; until they exist, it skips the build with a warning.

## Contract with the backend

1. A backend change is merged first.
2. The app regenerates `src/lib/api/schema.d.ts` from the OpenAPI document and is merged.
3. One commit here bumps both pointers. The contract workflow compares the generated types with the pinned backend.

The app must also:

- Send the Supabase access token as `Authorization: Bearer`.
- Request suggestions from three letters on, half a second after the last one, because the daily credits are limited.
- Label every time "Estimate without live traffic".
- Respect `Retry-After`, and show the request ID of unexpected errors.
- Send an `Idempotency-Key` when creating trips, so the offline outbox can retry safely.
- Show "Powered by Geoapify" and "© OpenStreetMap contributors" as links wherever places or routes of the provider appear ([ADR 0008](ADR/0008-geoapify-for-places-and-routes.md)).
- Show our own places above those of the provider.
- Show "MET Norway" and "CC BY 4.0" as links, and the word "adapted", wherever weather appears ([ADR 0010](ADR/0010-weather-from-met-norway.md)).
- Work without the weather if the API has none.
- Open Google Maps and Waze with coordinates only ([ADR 0009](ADR/0009-map-and-navigation-through-links.md)).

## Not in the app yet

The API offers these, the app does not use them: hidden places along a route, writing reviews, and step instructions. Users cannot send tips either.

The API refuses guests for search, routes and guide packs, so the app asks them to sign in there. In Explore, guests see our own places only.

## Offline behaviour

Offline means our own places, guides and photos, the stops of saved trips, and the last answer of Explore. It does not mean a map or routes: a route needs a connection, because it is calculated on the server. Edits go to an outbox and sync on reconnect.

## Keys in the app

The Supabase URL and publishable key. Optionally the public keys of Sentry and PostHog. Nothing else.
