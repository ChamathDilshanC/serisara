# System architecture

How the parts of Serisara fit together. Service internals are documented in `serisara-backend`. Labels are defined in the [documentation index](README.md#evidence-legend).

| Part | State |
| --- | --- |
| Main repository, governance, documentation | Implemented |
| Backend service and database schema | Implemented, tested locally |
| Hosted environment (Vercel, Supabase, Upstash) | One, used for testing. **Verified** on 2026-12-21: migrations applied, readiness check passes. No production environment yet |
| Website | Implemented, tested in CI and in a local production build. Hosting on Vercel not set up yet |
| Mobile app | Implemented, tested in mock mode and in a browser against the local backend. An older development build ran on an iPhone; none for Android yet |

## System context

Only the backend calls the map provider and the weather service. The app talks to Supabase directly for sign-in and for its own rows under row level security.

```mermaid
flowchart LR
  subgraph device["Phone"]
    app["Serisara app<br/>Expo, React Native"]
    local["SQLite, SecureStore"]
    app --- local
  end

  subgraph vercel["Vercel, sin1"]
    api["FastAPI backend<br/>JWT check, limits, ranking"]
  end

  subgraph supabase["Supabase, Singapore"]
    auth["Auth and JWKS"]
    db[("Postgres + PostGIS<br/>row level security")]
    storage["Storage<br/>place photos"]
  end

  redis[("Upstash Redis<br/>Singapore")]

  geoapify["Geoapify<br/>places, routes"]
  met["MET Norway<br/>weather"]

  nav["Google Maps or Waze"]
  sentry["Sentry"]

  app -- "Bearer JWT, /v1" --> api
  app -- "sign-in, own rows" --> auth
  app -- "own rows under RLS" --> db
  app -- "link with coordinates" --> nav
  api -- "public keys" --> auth
  api -- "transaction pooler" --> db
  api -- "signed URLs" --> storage
  api -- "limits, credits, caches, HTTPS" --> redis
  api -- "server key" --> geoapify
  api -- "areas of 5 km" --> met
  api -. "errors" .-> sentry
```

## Repository map

```text
serisara/                  main repository
  apps/backend/            submodule: serisara-backend
  apps/mobile/             submodule: serisara-mobile
  apps/web/                submodule: serisara-web
  docs/                    this documentation, ADRs, original inputs
  scripts/                 documentation check, bootstrap and bump helpers
  .github/workflows/       document, secret and API contract checks
```

The reasons are in [ADR 0001](ADR/0001-multi-repo-with-submodules.md).

## Technology

| Layer | Choice | Decision |
| --- | --- | --- |
| API | FastAPI, Pydantic v2, Python 3.12, Vercel | [ADR 0002](ADR/0002-fastapi-on-vercel.md) |
| Data, auth, files | Supabase, PostGIS | [ADR 0003](ADR/0003-supabase-and-postgis.md) |
| Places, routes | Geoapify | [ADR 0008](ADR/0008-geoapify-for-places-and-routes.md) |
| Weather | MET Norway | [ADR 0010](ADR/0010-weather-from-met-norway.md) |
| Map, navigation | Links to Google Maps and Waze | [ADR 0009](ADR/0009-map-and-navigation-through-links.md) |
| Limits and cache | Upstash Redis | [ADR 0005](ADR/0005-upstash-for-rate-limiting-and-cache.md) |
| App | Expo, NativeWind, React Native Paper | See [MOBILE.md](MOBILE.md) and [ADR 0013](ADR/0013-material-3.md) |
| Website | Next.js, MUI, prerendered | [ADR 0012](ADR/0012-product-website.md), [ADR 0013](ADR/0013-material-3.md) |

## Backend layers

| Layer | Responsibility |
| --- | --- |
| `app/api/v1` | HTTP: validation, authentication, limits, status codes |
| `app/services` | Business rules and provider adapters |
| `app/db` | Connection pool and SQL |
| `app/core` | Configuration, security, rate limits, cache, errors, logging |
| `app/schemas` | Request and response models |

Routers depend on services, services on the database layer and on provider interfaces. Nothing depends on a router. Every call to Geoapify goes through one client, which checks the credit budget first.

## Route computation

**Implemented.** One call returns one route, calculated with typical speeds. The route is cached for 24 hours, the arrival times are calculated for each request ([ADR 0008](ADR/0008-geoapify-for-places-and-routes.md)).

```mermaid
sequenceDiagram
  autonumber
  participant App
  participant API as FastAPI
  participant Redis as Upstash Redis
  participant Geo as Geoapify
  participant DB as Postgres

  App->>API: POST /v1/routes/compute with JWT
  API->>API: Verify JWT, validate input
  API->>Redis: Check rate limits
  alt Limit reached
    API-->>App: 429 with Retry-After
  else Allowed
    API->>Redis: Look for a cached route
    opt Not cached
      API->>Redis: Take credits from the daily budget
      API->>Geo: Route with approximated traffic
      Geo-->>API: Route and legs
      API->>DB: Record usage (counts only)
    end
    API->>API: Add arrival times
    API-->>App: Route, marked no-store
  end
```

**ETA of a stop** is the departure time plus the durations of all legs so far plus the dwell time at each earlier stop. The departure is now, or a time the user chose within the next nine days. The app then asks for the weather at each stop at that time.

## Other data flows (Implemented)

- **Saved trip:** the API checks ownership, then writes a trip and its stops in one transaction. A trip has no stored route. Each stop has its position, and a name or a link to one of our own places.
- **Search:** our own places come first, matched by name in Postgres. Suggestions of Geoapify follow, cached for 7 days.
- **Explore:** places within 5 to 50 km of a point. Our own come from Postgres, others from Geoapify for signed-in users only, cached for 30 days. If Geoapify fails or the credits are used up, the answer still has our own ([ADR 0011](ADR/0011-explore-nearby.md)).
- **Weather:** one forecast for each area of about 5 km, from Redis or MET Norway. It is asked for again after 3 hours ([ADR 0010](ADR/0010-weather-from-met-norway.md)).
- **Discover:** PostGIS functions answer "near a point" and "along a line" from our own published places, each with its first photo and that photo's credit. No provider cost.
- **Photos of places:** a one-off script copies freely licensed photos from Wikimedia Commons into the `place-photos` bucket, with a cache lifetime of a year, and records their author, licence and source. Nothing asks Wikimedia at run time ([ADR 0015](ADR/0015-place-photos-from-wikimedia-commons.md)).
- **Offline bundle:** one response with a region's own places, tips and signed photo URLs, with an ETag based on the region version. Routes need a connection.
- **Sign-up:** a database trigger creates the profile row.

## Data model

```mermaid
erDiagram
  auth_users ||--|| profiles : has
  auth_users ||--o{ trips : owns
  auth_users ||--o{ reviews : writes
  auth_users ||--o{ place_tips : writes
  auth_users ||--o{ favorites : saves
  auth_users |o--o{ api_usage : causes
  categories ||--o{ places : groups
  places ||--o{ place_photos : shows
  places ||--o{ place_tips : receives
  places ||--o{ reviews : receives
  places ||--o{ favorites : "saved in"
  trips ||--o{ trip_stops : contains
  places |o--o{ trip_stops : "may link to"
  offline_regions
```

## Trust boundaries

| Boundary | Control |
| --- | --- |
| App to API | Supabase JWT checked against public keys (signature, expiry, audience, issuer); input validation; 100 KB body limit; rate limits |
| App to Supabase | Publishable key plus row level security |
| API to Postgres | Pooler role that bypasses row level security, so the API enforces ownership in code |
| API to Geoapify | Server key, never sent to a client. It is part of the address, so addresses are never logged. Requests carry search words and positions, but not who asks |
| API to MET Norway | A contact address in the `User-Agent`, as its terms ask. Requests carry the middle of an area, nothing about the user |
| App to Google Maps or Waze | Links with coordinates, opened only after a tap |
| API to Redis | REST token; entries hold no identity beyond a user ID in limiter keys |

Secrets exist only in the host's environment variables. The app contains only publishable values.

## Failure behaviour

| Failure | Result |
| --- | --- |
| Geoapify timeout or 5xx | One retry inside a total time budget, then 502 |
| Daily credits used up | 503 for search and routes until midnight UTC; answers in the cache still work. Explore shows our own places |
| MET Norway down or refusing | A forecast of up to 12 hours before, then none. Everything else works |
| Redis down | Reads continue without limits; calls to Geoapify are refused with 503, because the budget cannot be checked |
| Database down | Readiness check fails; data endpoints return an error |

## Deployment topology (Proposed)

| | Development | Staging | Production |
| --- | --- | --- | --- |
| API | `uvicorn` locally | Vercel preview per pull request | Vercel production from `main` |
| Database | Supabase CLI in Docker | Staging project | Production project with daily backups |
| Redis | Development database or local proxy | Staging database | Production database |
| Geoapify key | Development project | Staging project | Production project |

Everything hosted runs in Singapore to keep the hops between API, database and Redis short.

## Quality attributes

- **Scalability:** stateless instances, a small connection pool each, and shared state in Redis and Postgres.
- **Observability:** JSON logs with a request ID shared with Sentry, counters for cache, provider and limits per request; liveness and readiness endpoints.
- **Cost:** see the risks in the [PRD](PRD.md#risks).
- **Performance:** first local measurements are in the backend's performance document.
- **Testing:** providers are mocked; database rules are tested against a real local Postgres.

## Trade-offs and open points

- HTTP-based Redis adds latency per request, in exchange for correct limits across instances.
- One vendor for places and routes couples us to its limits and terms.
- 3,000 credits a day limit how many people can search and plan. Caches, a limit per user and our own places stretch them ([ADR 0008](ADR/0008-geoapify-for-places-and-routes.md)).
