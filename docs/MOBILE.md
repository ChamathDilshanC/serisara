# Mobile app

**Implemented**, but not yet built for Android or iOS. The app lives in [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile), mounted at `apps/mobile`. Its README has the status of each phase. This page holds what matters across repositories; the app's own documents hold the rest.

| Topic | Where |
| --- | --- |
| Layers, state, offline, Google content | `docs/MOBILE_ARCHITECTURE.md` in the app repository |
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
- Debounce autocomplete by 300 ms and reuse one session token until a place is chosen.
- Draw traffic segments from index ranges on the decoded route line.
- Respect `Retry-After`, and show the request ID of unexpected errors.
- Send an `Idempotency-Key` when creating trips, so the offline outbox can retry safely.
- Never write Google routes, names, addresses, suggestions or positions to the device. Only place IDs may be kept ([ADR 0006](ADR/0006-no-stored-google-content.md)).
- Never prefill the label of a stop with a name from Google.
- Show Google data on a Google map, or with the text "Google Maps" next to it where there is no map.

## Not in the app yet

The API offers these, the app does not use them: hidden places along a route, writing reviews, the travel-time matrix, step instructions, and a departure time other than now. Users cannot send tips either.

The API refuses guests for Google search, routes and guide packs, so the app asks them to sign in there.

## Offline behaviour

Offline means our own places, guides and photos, and the stops of saved trips. It does not mean map tiles or routes: Google's terms forbid storing routes, so they need a connection. Edits go to an outbox and sync on reconnect.

## Keys in the app

The Supabase URL and publishable key, and a Maps SDK key restricted to the Android package and SHA-1 or the iOS bundle ID. Optionally the public keys of Sentry and PostHog. Nothing else.
