# Mobile app

**In progress.** The app lives in [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile), mounted at `apps/mobile`. Its README has the status of each phase. This page holds what matters across repositories; the app's own documents hold the rest.

| Topic | Where |
| --- | --- |
| Layers, state, offline, Google content | `docs/MOBILE_ARCHITECTURE.md` in the app repository |
| Tokens, components, accessibility | `docs/DESIGN_SYSTEM.md` in the app repository |
| Commands and thresholds | `docs/QUALITY_GATES.md` in the app repository |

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

## Offline behaviour

Offline means our own places, guides and photos, and the stops of saved trips. It does not mean map tiles or routes: Google's terms forbid storing routes, so they need a connection. Edits go to an outbox and sync on reconnect.

## Keys in the app

The Supabase URL and publishable key, and a Maps SDK key restricted to the Android package and SHA-1 or the iOS bundle ID. Nothing else.
