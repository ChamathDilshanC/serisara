# Mobile app

**Implemented**, but not yet built for Android or iOS. The app lives in [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile), mounted at `apps/mobile`. Its README has the status of each phase. This page holds what matters across repositories; the app's own documents hold the rest.

| Topic | Where |
| --- | --- |
| Layers, state, offline, places of the map provider | `docs/MOBILE_ARCHITECTURE.md` in the app repository |
| Tokens, components, accessibility | `docs/DESIGN_SYSTEM.md` in the app repository |
| Commands and thresholds | `docs/QUALITY_GATES.md` in the app repository |
| First test on a phone | `docs/PHONE_TEST_PLAN.md` in the app repository, `docs/PHONE_TESTING.md` in the backend repository |
| Review of the Sinhala and Tamil texts | `i18n-review/` in both repositories |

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
- Open Google Maps and Waze with coordinates only ([ADR 0009](ADR/0009-map-and-navigation-through-links.md)).

## Not in the app yet

The API offers these, the app does not use them: hidden places along a route, writing reviews, step instructions, and a departure time other than now. Users cannot send tips either.

The API refuses guests for search, routes and guide packs, so the app asks them to sign in there.

## Offline behaviour

Offline means our own places, guides and photos, and the stops of saved trips. It does not mean a map or routes: a route needs a connection, because its arrival times count from now. Edits go to an outbox and sync on reconnect.

## Keys in the app

The Supabase URL and publishable key. Optionally the public keys of Sentry and PostHog. Nothing else.
