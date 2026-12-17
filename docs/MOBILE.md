# Mobile app plan

**Proposed, not started.** There is no mobile repository or code. This page condenses the plan from the original [architecture](source/SERISARA_ARCHITECTURE.md) and [tech stack](source/SERISARA_TECH_STACK.md) inputs. Recheck every version when the phase starts.

## Shape

An Expo (React Native) app in TypeScript, in a future `serisara-mobile` repository mounted at `apps/mobile`. It needs a development build rather than Expo Go, because the map and MMKV use native code.

```text
app/                  Expo Router screens: (auth), (tabs), trip/[id], place/[id]
src/features/         map, search, trip-planner, routing, discover, offline, auth
src/components/ui/    Shared NativeWind components
src/lib/              Typed API client, Supabase client, query client, MMKV, SQLite, i18n
src/stores/           Zustand: tripDraft, mapUi, settings
src/theme/            Tokens and dark mode
```

1. Screens compose feature components and never call `fetch`.
2. Feature hooks wrap TanStack Query and own cache keys.
3. The API client is generated from the backend's OpenAPI schema.

| State | Home |
| --- | --- |
| Server data | TanStack Query, in memory only for Google content |
| Trip being edited, map UI | Zustand |
| Session | Supabase client with SecureStore |
| Offline guides and stops of saved trips | SQLite |

## Main libraries

| Purpose | Choice |
| --- | --- |
| Navigation, styling | `expo-router`; NativeWind 4.2 with Tailwind 3.4 |
| Map | `react-native-maps` with the Google provider; `@googlemaps/polyline-codec` |
| Interaction | `react-native-reanimated`, `react-native-gesture-handler`, `@gorhom/bottom-sheet`, `react-native-draggable-flatlist` |
| Data | `@tanstack/react-query`, `zustand`, `react-native-mmkv`, `expo-sqlite`, `expo-secure-store` |
| Backend access | `@supabase/supabase-js`; `openapi-typescript` with `openapi-fetch` |
| Languages and dates | `i18next`, `expo-localization`, `date-fns-tz` |
| Quality | TypeScript strict, ESLint, Jest, Maestro; Sentry and PostHog |

## What the app must do with the API

- Send the Supabase access token as `Authorization: Bearer`.
- Debounce autocomplete by 300 ms and reuse one session token until a place is chosen.
- Draw traffic segments from index ranges on the decoded route line.
- Respect `Retry-After`, and log `X-Request-ID` with every error.
- Send an `Idempotency-Key` when creating trips, so the offline outbox can retry safely.
- Never write Google routes, names, addresses or suggestions to the device. Only place IDs may be kept.
- Never prefill the label of a stop with a name from Google.
- Show Google data on a Google map, or with the text "Google Maps" next to it where there is no map.

## Offline behaviour

Offline means our own places, guides and photos, and the stops of saved trips. It does not mean map tiles or routes: Google's terms forbid storing routes, so they need a connection ([ADR 0006](ADR/0006-no-stored-google-content.md)). Edits go to an outbox table and sync on reconnect. The last write wins per trip by `updated_at`, with a warning if the server copy was newer.

## Keys in the app

The Supabase URL and publishable key, and a Maps SDK key restricted to the Android package and SHA-1 or the iOS bundle ID. Nothing else.

## Environment variables

`EXPO_PUBLIC_API_URL`, `EXPO_PUBLIC_SUPABASE_URL`, `EXPO_PUBLIC_SUPABASE_ANON_KEY`, `EXPO_PUBLIC_SENTRY_DSN`, `EXPO_PUBLIC_POSTHOG_KEY`, plus `GOOGLE_MAPS_ANDROID_KEY` and `GOOGLE_MAPS_IOS_KEY` through EAS secrets.

## First steps when the phase starts

1. Create `serisara-mobile` and add it as a submodule at `apps/mobile`.
2. Add `scripts/gen-api-types.sh` and the type check in the contract workflow.
3. Build the shell, sign-in and one end-to-end route calculation before anything else.
