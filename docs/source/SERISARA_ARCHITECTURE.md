# Serisara: system architecture

Dec 17, 2026 · @Chamath

## Overview and MVP scope

Serisara is an Expo (React Native) app that plans multi-stop trips across Sri Lanka with live traffic, alternative routes and ETAs, backed by a FastAPI service on Vercel and Supabase (Postgres + PostGIS). The backend owns every call to paid map APIs, so keys, rate limits and cost stay under server control.

**Goals**

- Plan a trip with 2 to 10 stops, reorder them by drag, or let the app optimise the order.
- Show the fastest route under current traffic, up to 2 alternatives (“shortcuts”), and traffic colour on each segment.
- Show distance, travel time, ETA per stop and the delay caused by traffic.
- Discover hidden places and local tips from our own curated database, not only Google results.
- Keep saved trips, place guides and the last computed routes usable without a connection.

**MVP features (v1)**

| Area | Feature | Priority |
| --- | --- | --- |
| Auth | Email OTP and Google sign-in through Supabase Auth | Must |
| Search | Place autocomplete and search, biased to the user’s location | Must |
| Trip planner | Add, remove, reorder stops; optimise order | Must |
| Routing | Traffic-aware route, alternatives, per-segment traffic, ETA | Must |
| Navigation | Route preview and step list; hand-off to Google Maps or Waze for turn-by-turn | Must |
| Discover | Hidden places with photos, tips, categories, nearby search | Must |
| Offline | Saved trips, routes and guides cached on the device | Should |
| Social | Reviews, ratings, favourites | Should |
| Languages | English, Sinhala, Tamil | Should |
| Later | In-app turn-by-turn voice navigation, offline map tiles, bookings | Could |

**Out of scope for v1:** our own turn-by-turn voice navigation. It needs a dedicated navigation SDK and is billed per trip; the hand-off keeps v1 cheap and safe.

## High-level architecture

*Diagram: Only the FastAPI backend calls the paid map APIs (system architecture · app, backend, providers, Supabase)*

The app talks to Supabase directly only for sign-in and its own RLS-protected rows; every paid call (routes, places) goes through FastAPI, which checks the JWT, applies rate limits and caches results in Redis before calling Google.

## Repository structure (Git submodules)

Serisara lives in three Git repositories: `serisara-mobile` and `serisara-backend` each build, test and deploy on their own, and the main repo `serisara` pins one tested commit of each as a Git submodule, next to shared docs and scripts.

| Repo | Holds | Deploys to | CI checks |
| --- | --- | --- | --- |
| `serisara` (main) | `.gitmodules`, docs, shared scripts, release tags | Nothing directly | Submodules resolve, API contract between the pinned commits |
| `serisara-mobile` | Expo app | EAS Build, Submit, Update | `tsc`, ESLint, Jest |
| `serisara-backend` | FastAPI app, Supabase migrations and seed | Vercel, Supabase | Ruff, mypy, pytest, pip-audit, migration check |

```
serisara/                        # main repo
  .gitmodules
  apps/
    mobile/                      # submodule -> serisara-mobile
    backend/                     # submodule -> serisara-backend
  docs/
    architecture.md              # link to these docs
    adr/                         # architecture decision records
  scripts/
    bootstrap.sh                 # clone submodules, install deps, start local Supabase
    gen-api-types.sh             # backend openapi.json -> mobile schema.d.ts
    bump.sh                      # move submodule pointers to latest main
  .github/workflows/contract.yml
  README.md
```

**Set up the main repo (once)**

```bash
mkdir serisara && cd serisara && git init
git submodule add git@github.com:<org>/serisara-mobile.git apps/mobile
git submodule add git@github.com:<org>/serisara-backend.git apps/backend
git commit -m "Add mobile and backend submodules"
```

**Daily commands**

```bash
git clone --recurse-submodules git@github.com:<org>/serisara.git   # new machine
git config submodule.recurse true          # pull and checkout also update submodules
git config push.recurseSubmodules check    # refuse to push a pointer to an unpushed commit
git submodule update --remote --merge      # move both submodules to their latest main
```

**Workflow rules**

1. Change code inside the submodule (`apps/backend` or `apps/mobile`), open the pull request in that repo, and merge it there.
2. In the main repo, commit the new pointer with a clear message, for example `bump backend to a1b2c3d (trips API)`.
3. A backend change that alters the API ships in this order: backend merged and deployed, mobile types regenerated and merged, then one main-repo commit that bumps both.
4. Tag releases in the main repo (`v1.2.0`): the tag records exactly which mobile and backend commits shipped together.
5. Vercel connects to `serisara-backend` and EAS builds from `serisara-mobile` directly, so deploys never need to clone submodules.
6. Never edit files inside a submodule from the main repo and commit them there; a submodule left on a detached HEAD loses work. Run `git switch main` inside it before editing.

## Mobile app architecture

The app is feature-sliced: each feature owns its screens, hooks, API calls and types, and shared code lives in `lib/` and `components/`. Server data goes through TanStack Query; only UI and trip-draft state lives in Zustand.

```
serisara-mobile/               # repo; apps/mobile in the main repo
  app/                         # Expo Router (file-based routes)
    (auth)/sign-in.tsx
    (tabs)/_layout.tsx
    (tabs)/index.tsx           # Map + search
    (tabs)/discover.tsx        # Hidden places
    (tabs)/trips.tsx           # Saved trips
    (tabs)/profile.tsx
    trip/[id].tsx              # Trip planner + route result
    place/[id].tsx             # Place details
    _layout.tsx                # Providers: Query, Auth, Theme, i18n
  src/
    features/
      map/          # MapView wrapper, markers, route polyline, traffic colours
      search/       # Autocomplete, recent searches
      trip-planner/ # Stops list (drag to reorder), options, compute route
      routing/      # Route summary cards, alternatives, step list
      discover/     # Hidden places, categories, nearby
      offline/      # Download/sync saved trips and guides
      auth/         # Supabase session, sign-in screens
    components/ui/  # Button, Card, Sheet, Chip, Skeleton (NativeWind)
    lib/
      api/          # Typed fetch client for FastAPI (generated from OpenAPI)
      supabase.ts   # Supabase client with secure session storage
      query.ts      # QueryClient + persistence
      storage.ts    # MMKV instance
      db/           # expo-sqlite schema for offline data
      i18n/         # en, si, ta
    stores/         # Zustand: tripDraft, mapUi, settings
    theme/          # Tailwind tokens, dark mode
  app.config.ts
  tailwind.config.js
  eas.json
```

**Layers**

1. **Screens** (Expo Router) compose feature components and never call `fetch` directly.
2. **Feature hooks** (`useComputeRoute`, `useTrip`, `useNearbyPlaces`) wrap TanStack Query and own cache keys.
3. **API client** is generated from the backend’s OpenAPI schema with `openapi-typescript`, so request and response types never drift.
4. **Storage:** Supabase session in SecureStore, preferences and query cache in MMKV, offline trips and places in SQLite.

**State rules**

| State | Where it lives | Example |
| --- | --- | --- |
| Server data | TanStack Query (persisted to MMKV) | Trips, places, route results |
| Trip being edited | Zustand `tripDraft` | Stops, order, options before saving |
| Map UI | Zustand `mapUi` | Camera, selected marker, sheet position |
| Auth session | Supabase client + SecureStore | Access and refresh tokens |
| Offline content | SQLite | Downloaded trips, guides, last routes |

**Key screens:** Map home with a search bar and bottom sheet; trip planner with a draggable stops list; route result with alternative cards (time, distance, traffic delay) and the polyline coloured green, amber or red per segment; place detail; discover feed; saved trips.

## Backend architecture

The backend is a stateless FastAPI app that Vercel runs as Python Functions with Fluid compute; all state lives in Supabase and Upstash Redis. It is a thin “backend for frontend”: it authenticates the user, enforces rate limits, calls map providers, caches results and reads or writes Supabase.

```
serisara-backend/              # repo; apps/backend in the main repo
  app/
    main.py                  # FastAPI() instance named `app`, routers, middleware
    core/
      config.py              # pydantic-settings: env vars, typed
      security.py            # Verify Supabase JWT (JWKS), current_user dependency
      ratelimit.py           # Upstash rate limit dependency
      cache.py               # Redis get/set helpers, cache keys
      errors.py              # Problem-details (RFC 9457) handlers
      logging.py             # JSON logs, request id
    api/v1/
      routes.py              # /v1/routes/*
      places.py              # /v1/places/*
      trips.py               # /v1/trips/*
      discover.py            # /v1/discover/*
      offline.py             # /v1/offline/*
      health.py
    services/
      routing/
        base.py              # RoutingProvider protocol
        google_routes.py     # Google Routes API adapter
        mapbox.py            # Fallback adapter (optional)
        ranking.py           # Pick fastest, label shortcuts, traffic delay
      places/google_places.py
      trips.py
      discover.py
    db/
      pool.py                # asyncpg pool via Supabase transaction pooler
      queries/               # SQL files or query functions
    schemas/                 # Pydantic v2 request/response models
  supabase/                    # migrations, seed.sql, config.toml
  tests/
  pyproject.toml
  .python-version            # 3.12
  vercel.json
```

**Design rules**

- **Provider interface.** Routers depend on `RoutingProvider`, never on Google directly, so a provider can be swapped by config (`ROUTING_PROVIDER=google|mapbox`).
- **Async all the way.** `httpx.AsyncClient` for providers, `asyncpg` for Postgres; one client per warm instance, created at startup.
- **Stateless.** No in-memory rate limits or caches that must be shared; Vercel runs many instances, so both live in Redis.
- **Short requests.** Every endpoint answers in under 10 s; provider calls carry a 6 s timeout and one retry on 5xx.
- **Database connections.** Serverless instances multiply connections, so the backend uses Supabase’s transaction pooler (port 6543) with prepared-statement caching turned off, and a small pool (max 5) per instance.
- **Supabase direct from the app.** Simple owned-data reads (profile, favourites) may go straight from the app to Supabase under RLS; anything that touches a paid API or business rules goes through FastAPI.

## Route planning flow

One `POST /v1/routes/compute` call returns up to three ranked routes with per-segment traffic and an ETA for every stop; a repeat of the same request within 5 minutes is served from Redis without a billable Google call.

*Diagram: A cached route skips Google; a new one is ranked first (route compute flow · 7 steps, 1 cache decision)*

**What the backend asks Google for**

- `routingPreference: TRAFFIC_AWARE` (or `TRAFFIC_AWARE_OPTIMAL` for the most accurate ETA on long trips), `departureTime` = now or the planned time.
- `computeAlternativeRoutes: true` for up to 2 alternatives; Google returns alternatives only for trips without intermediate stops, so multi-stop trips get one route.
- `extraComputations: TRAFFIC_ON_POLYLINE`, which returns speed readings (normal, slow, jam) for stretches of the polyline; the app colours them green, amber and red.
- `optimizeWaypointOrder: true` only when the user taps “Best order”; the response gives the new stop order.
- `routeModifiers` for avoid tolls, highways, ferries.
- A field mask listing only duration, static duration, distance, polyline, legs, travel advisory and optimised order.

**How routes are ranked and labelled**

| Label | Rule | What the user sees |
| --- | --- | --- |
| Fastest | Lowest `duration` (with traffic) | Top card, selected by default |
| Shortcut | Shortest `distance_m` among the rest, if at least 5 percent shorter than the fastest | “2.4 km shorter, 6 min slower” |
| Less traffic | Smallest traffic delay (`duration - static_duration`) when it differs from the fastest | “Avoids 12 min of jams” |

Traffic delay per route = duration with traffic minus duration without traffic. ETA per stop = departure time + cumulative leg durations + each stop’s planned `dwell_minutes`.

**Turn-by-turn:** the app opens the chosen route in Google Maps or Waze through a deep link with the stops in order; in-app voice navigation is a later phase.

## Database design (Supabase)

Supabase Postgres holds users’ trips and our curated places; PostGIS `geography(Point, 4326)` columns with GiST indexes answer “places near me” and “places along this route” in one query. Every table has Row Level Security on.

**Tables**

| Table | Key columns | Notes |
| --- | --- | --- |
| `profiles` | `id` (= `auth.users.id`), `display_name`, `avatar_url`, `locale`, `created_at` | Created by a trigger on sign-up |
| `categories` | `id`, `slug`, `name_en`, `name_si`, `name_ta`, `icon` | Beach, waterfall, temple, hike, food |
| `places` | `id`, `name`, `description`, `category_id`, `location geography`, `district`, `google_place_id`, `is_hidden_gem`, `status`, `created_by` | Our curated places; `status` = draft, published |
| `place_photos` | `id`, `place_id`, `storage_path`, `credit` | Files in Supabase Storage bucket `place-photos` |
| `place_tips` | `id`, `place_id`, `user_id`, `body`, `lang`, `upvotes` | Local tips |
| `reviews` | `id`, `place_id`, `user_id`, `rating 1-5`, `body`, `created_at` | One review per user per place |
| `favorites` | `user_id`, `place_id`, `created_at` | Composite primary key |
| `trips` | `id`, `user_id`, `title`, `travel_mode`, `depart_at`, `options jsonb`, `is_public`, `updated_at` | `options` = avoid tolls, highways, ferries |
| `trip_stops` | `id`, `trip_id`, `position`, `label`, `location geography`, `google_place_id`, `place_id`, `dwell_minutes` | Ordered by `position` |
| `trip_routes` | `id`, `trip_id`, `provider`, `polyline`, `distance_m`, `duration_s`, `static_duration_s`, `legs jsonb`, `computed_at` | Last computed route, kept for offline use |
| `offline_regions` | `id`, `name`, `bbox geography`, `places_count`, `version`, `updated_at` | Downloadable guide packs per area |
| `api_usage` | `id`, `user_id`, `endpoint`, `provider_sku`, `created_at` | Daily cost tracking and abuse checks |

**Indexes**

- `places USING GIST (location)`, `trip_stops USING GIST (location)`
- `trips (user_id, updated_at DESC)`, `trip_stops (trip_id, position)`
- `places (category_id, status)`; trigram index on `places.name` for fuzzy search (`pg_trgm`)

**Database functions (RPC)**

- `nearby_places(lat, lng, radius_m, category)` uses `ST_DWithin` and orders by `ST_Distance`.
- `places_along_route(encoded_polyline, buffer_m)` decodes the line and finds hidden gems within the buffer.

**Row Level Security**

- `trips`, `trip_stops`, `trip_routes`, `favorites`: owner only (`user_id = auth.uid()`); public trips readable by anyone when `is_public`.
- `places`, `categories`, `place_photos`, `offline_regions`: read for everyone where `status = 'published'`; writes only by the `admin` role claim.
- `reviews`, `place_tips`: read for everyone; insert, update, delete by the author.
- `api_usage`: no client access; written by the backend with the service role.

**Migrations:** Supabase CLI (`supabase migration new`, `supabase db push`), committed to the serisara-backend repo under supabase/migrations; seed data for categories and the first hidden places in `supabase/seed.sql`.

## API design

All endpoints sit under `/v1`, take and return JSON, and are documented automatically by FastAPI’s OpenAPI schema: Swagger UI at `/docs`, ReDoc at `/redoc`, raw schema at `/openapi.json`. The mobile client’s types are generated from that schema in CI.

**Endpoints**

| Method | Path | Auth | Purpose |
| --- | --- | --- | --- |
| GET | `/v1/health` | None | Liveness and dependency check |
| POST | `/v1/routes/compute` | User | Route for origin, destination and up to 10 stops; traffic, alternatives, optional order optimisation |
| POST | `/v1/routes/matrix` | User | Travel times between several points (for “which stop first”) |
| GET | `/v1/places/autocomplete` | User | Suggestions for a typed query, biased to `lat`, `lng` |
| GET | `/v1/places/{google_place_id}` | User | Place details, cached 24 h |
| GET | `/v1/discover/nearby` | Optional | Our hidden places near a point, by category |
| GET | `/v1/discover/along-route` | Optional | Hidden places within a buffer of a route |
| GET | `/v1/trips` | User | List my trips, paginated |
| POST | `/v1/trips` | User | Create a trip with stops |
| GET, PATCH, DELETE | `/v1/trips/{id}` | Owner | Read, update, delete a trip |
| PUT | `/v1/trips/{id}/stops` | Owner | Replace the ordered stop list |
| POST | `/v1/trips/{id}/route` | Owner | Compute and save the route for a trip |
| GET | `/v1/offline/regions` | User | Downloadable guide packs and versions |
| GET | `/v1/offline/regions/{id}/bundle` | User | Places, photos URLs and tips for one region |
| POST | `/v1/places/{id}/reviews` | User | Add a review |

**Example: compute a route**

```json
POST /v1/routes/compute
{
  "origin": {"lat": 6.9271, "lng": 79.8612},
  "destination": {"lat": 7.2906, "lng": 80.6337},
  "stops": [{"lat": 7.0873, "lng": 80.0144}],
  "travel_mode": "DRIVE",
  "departure_time": "now",
  "traffic": true,
  "alternatives": true,
  "optimize_order": false,
  "avoid": {"tolls": false, "highways": false}
}
```

```json
200 OK
{
  "routes": [
    {
      "id": "r0",
      "label": "fastest",
      "distance_m": 118400,
      "duration_s": 11220,
      "static_duration_s": 9600,
      "traffic_delay_s": 1620,
      "polyline": "encoded...",
      "traffic_segments": [{"start": 0, "end": 42, "speed": "NORMAL"}],
      "legs": [{"distance_m": 31000, "duration_s": 3300, "eta": "2026-12-17T11:05:00+05:30"}],
      "stop_order": [0]
    }
  ],
  "provider": "google",
  "cached": false,
  "computed_at": "2026-12-17T10:00:00+05:30"
}
```

The numbers above are an illustration of the shape, not real measurements.

**Conventions**

- **Versioning:** breaking changes go to `/v2`; `/v1` stays for at least 6 months after a new app release drops it.
- **Errors:** RFC 9457 problem details, for example `{"type": "rate_limited", "title": "Too many requests", "status": 429, "detail": "...", "request_id": "..."}`.
- **Status codes:** 400 validation, 401 no or bad token, 403 not the owner, 404, 409 conflict, 422 Pydantic errors, 429 rate limited, 502 provider failed, 503 provider quota exhausted.
- **Pagination:** cursor based, `?limit=20&cursor=<opaque>`; response carries `next_cursor`.
- **Headers:** every response carries `X-Request-ID`; limited endpoints also carry `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`, and `Retry-After` on 429.
- **Idempotency:** `POST /v1/trips` accepts an `Idempotency-Key` header so offline retries never create duplicates.

## Rate limiting, caching and cost control

Rate limits run in Upstash Redis through the `upstash-ratelimit` Python SDK, because it talks to Redis over HTTP and works across Vercel’s many short-lived instances; an in-memory limiter would give each instance its own count. Limits apply per user id when signed in and per IP otherwise.

**Limits (starting values, tune from real usage)**

| Endpoint group | Signed-in user | Anonymous (per IP) | Algorithm |
| --- | --- | --- | --- |
| `/v1/routes/*` | 30 per minute, 300 per day | Blocked | Sliding window + daily fixed window |
| `/v1/places/autocomplete` | 120 per minute | 30 per minute | Sliding window |
| `/v1/places/{id}` | 60 per minute | 20 per minute | Sliding window |
| `/v1/discover/*` | 120 per minute | 60 per minute | Sliding window |
| `/v1/trips*` writes | 60 per minute | Blocked | Sliding window |
| Everything, global | 2,000 per minute across all users |  | Fixed window, protects the provider budget |

**How it is enforced**

1. A FastAPI dependency `rate_limit("routes")` builds the key `rl:{group}:{user_id or ip}` and calls `limit()`.
2. On success it sets the `RateLimit-*` headers; on failure it returns 429 with `Retry-After`.
3. The app reads `Retry-After` and shows a friendly “try again in N seconds” message instead of retrying in a loop.
4. Vercel’s firewall rules add an IP-level limit in front of the function for bot floods.

**Caching (Redis)**

| What | Key | TTL | Why |
| --- | --- | --- | --- |
| Route results | hash of rounded coordinates (4 decimals ≈ 11 m), stop order, options, 5-minute time bucket | 5 min | Traffic changes; repeated taps cost nothing |
| Routes without traffic | same, no time bucket | 24 h | Static result |
| Autocomplete | query prefix + rounded location | 1 h | Most typing repeats |
| Place details | `google_place_id` + field mask | 24 h | Within provider caching terms; check them |
| Nearby hidden places | rounded point + radius + category | 10 min | Our own data |

**Cost controls**

- Debounce autocomplete on the app (300 ms) and use session tokens so one search session is billed once.
- Use field masks on every Google request: only the fields we show, since extra fields move a request to a higher SKU.
- Ask for traffic only when the user departs within the next few hours; planned trips days ahead use the cheaper non-traffic call.
- Order optimisation is opt-in, because it bills at a higher SKU.
- Set Google Cloud quotas per API per day and budget alerts at 50, 80 and 100 percent; the backend returns 503 `quota_exhausted` before the bill runs away.
- Write every billable call to `api_usage` and chart cost per active user weekly.

## Security and auth

Supabase Auth issues the user’s JWT; the app sends it as `Authorization: Bearer <token>` and FastAPI verifies it against the project’s JWKS (asymmetric signing keys), so the backend never stores passwords or a shared JWT secret.

**Auth flow**

1. The app signs in with Supabase (email OTP or Google) and stores the session in SecureStore.
2. The Supabase client refreshes the access token automatically.
3. Each API call attaches the current access token.
4. FastAPI’s `current_user` dependency checks signature, `exp`, `aud = authenticated` and issuer, then exposes `user_id` and role.
5. JWKS are cached in memory per warm instance and refetched when an unknown `kid` appears.

**Secrets and keys**

- Google Maps server key, Supabase service role key, Upstash token live only in Vercel environment variables, never in the app bundle.
- The app ships only the Supabase URL, the anon (publishable) key, and a map display key restricted to the app’s Android package and SHA-1 and iOS bundle id.
- The server key is restricted by API (Routes, Places only) and rotated every 6 months.

**Other controls**

- RLS on every table; the service role is used only inside the backend for admin and usage writes.
- Pydantic validation on every input: coordinates inside Sri Lanka’s bounding box plus a margin, at most 10 stops, string lengths capped.
- CORS limited to the admin web origin; the mobile app does not need CORS.
- Request size limit 100 KB; no user-supplied URLs fetched by the server.
- Location data: trips are private by default; analytics never receive raw coordinates, only district-level areas.
- Dependency scanning (GitHub Dependabot) and `pip-audit` in CI.

## Offline strategy

v1 makes trips and guides work offline, not the map tiles: the Google Maps SDK cannot download map regions, and Google’s terms do not allow showing Google route data on another provider’s map. Offline map tiles are a v2 decision (see Roadmap and risks).

**What works offline in v1**

| Content | How it is stored | Refreshed |
| --- | --- | --- |
| Saved trips and stops | SQLite (`trips`, `trip_stops`) | On every successful sync |
| Last computed route per trip | SQLite: encoded polyline, legs, steps, ETA snapshot | When the trip is opened online |
| Region guide packs | SQLite + photos in the file system | When `offline_regions.version` changes |
| Favourites and recent searches | MMKV | On change |
| API responses already seen | TanStack Query cache persisted to MMKV, 24 h | On next fetch |

**Offline behaviour**

- With no network, the trip screen shows the saved route polyline on whatever tiles the map SDK still has in its cache, plus the full step list and distances; ETA is marked “last updated at …”.
- Edits made offline (new trip, reordered stops) go into an outbox table and sync when online, with `Idempotency-Key` so retries do not duplicate.
- Conflicts: last write wins per trip, using `updated_at`; the app warns if the server copy was newer.
- `@react-native-community/netinfo` drives an offline banner and pauses route requests instead of failing them.

**v2 option: real offline maps**

If offline tiles become a must-have, move map display and routing to Mapbox together: `@rnmapbox/maps` has an offline manager that downloads map regions as packs, and the backend’s `RoutingProvider` already supports a Mapbox adapter. Check Mapbox’s live traffic quality in Colombo and Kandy before that switch.

## Deployment, environments, CI/CD and monitoring

Three environments keep work separate: `dev` (local), `staging` (Vercel preview + a staging Supabase project), `production`. Each has its own Supabase project, Redis database and Google key.

| Part | Dev | Staging | Production |
| --- | --- | --- | --- |
| Mobile | Expo dev build on device | EAS `preview` build, internal testers | EAS `production` build, Play Store and App Store |
| Backend | `vercel dev` or `uvicorn` | Vercel preview deployment per pull request | Vercel production (`main` branch) |
| Database | Supabase local (Docker) via CLI | Supabase staging project | Supabase production project, daily backups |
| Redis | Upstash dev database | Upstash staging | Upstash production |

**Vercel notes**

- Vercel detects the FastAPI `app` instance and runs it on the Python runtime; pin Python with `.python-version`.
- Fluid compute is on by default for new projects; our endpoints stay far below the function time limit.
- The Hobby plan is for personal, non-commercial use; move to Pro before the app earns money.
- Keep the bundle small: list only runtime packages, exclude tests and docs.

**CI/CD (GitHub Actions)**

1. On every pull request: `ruff`, `mypy`, `pytest` for the backend; `tsc`, `eslint`, `jest` for the app; check the OpenAPI client is regenerated.
2. Vercel builds a preview of the backend for the pull request; Supabase migrations are checked against staging.
3. Merge to `main`: Vercel deploys production; `supabase db push` runs migrations.
4. App release: `eas build` then `eas submit`; JavaScript-only fixes ship with `eas update` to the matching runtime version.

**Pipelines per repo:** steps 1 and 2 run in `serisara-backend` and `serisara-mobile` separately. The main repo’s `contract.yml` checks out both pinned commits, exports `openapi.json` from the backend and fails if the mobile’s generated `schema.d.ts` no longer matches.

**Monitoring**

- Sentry in the app and the backend, sharing the `X-Request-ID` to trace one request end to end.
- Vercel logs and function metrics; alert on 5xx rate above 2 percent or p95 latency above 3 s.
- Upstash dashboard for rate-limit hits; a spike means abuse or a limit set too low.
- Google Cloud budget alerts and the weekly `api_usage` cost report.
- PostHog product analytics: trips created, routes computed, offline packs downloaded.

## Roadmap and risks

Build in four phases, each ending with something testers can use; no dates are set yet.

1. **Foundation:** repos, Expo app shell with tabs and NativeWind, FastAPI on Vercel with `/v1/health`, Supabase schema and auth, CI.
2. **Routing core:** search and autocomplete, trip planner with stops, `/v1/routes/compute` with traffic and alternatives, coloured polyline, rate limits and caching.
3. **Discover and offline:** hidden places, nearby and along-route, saved trips, region guide packs, outbox sync.
4. **Launch polish:** reviews, Sinhala and Tamil, analytics, store listings, cost dashboard, load test.

**Risks**

| Risk | Effect | Mitigation |
| --- | --- | --- |
| Google API cost grows with users | Bill outgrows revenue | Caching, field masks, quotas, traffic only for near-term trips, per-user daily cap |
| Traffic data thin on rural roads | ETAs less accurate outside cities | Show “traffic data limited” when the traffic delay is zero on long routes |
| Provider terms (mixing maps, caching) | Account suspension | One provider per screen; cache only what the terms allow; review terms before launch |
| Offline tiles expected by users | Bad reviews | Say clearly what works offline; plan the Mapbox option for v2 |
| Serverless cold starts | Slow first request | Small bundle, lazy imports, keep endpoints light |
| Hidden-place data quality | Wrong or unsafe locations | Admin review before publish, user reports, photo checks |

**Open questions**

- Free app, ads, or paid premium (offline packs, unlimited routes)? This sets how strict the daily caps are.
- Who curates the first hidden places, and how many are needed for launch?

## Sources

- [Google Routes API usage and billing](https://developers.google.com/maps/documentation/routes/usage-and-billing)
- [Deploy a FastAPI app on Vercel](https://vercel.com/kb/guide/ship-a-fastapi-app-on-vercel)
- [Vercel Hobby plan](https://vercel.com/docs/plans/hobby)
- [Upstash rate limit for Python](https://upstash.com/docs/redis/sdks/ratelimit-py/overview)
- [rnmapbox OfflineManager](https://rnmapbox.github.io/docs/components/offlineManager)
- Companion doc: Serisara: technologies, libraries and APIs
