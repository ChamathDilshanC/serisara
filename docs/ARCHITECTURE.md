# System architecture

How the parts of Serisara fit together. Service internals are documented in `serisara-backend`. Labels are defined in the [documentation index](README.md#evidence-legend).

| Part | State |
| --- | --- |
| Main repository, governance, documentation | Implemented |
| Backend service and database schema | Implemented, tested locally |
| Hosted environments (Vercel, Supabase, Upstash, Google) | Proposed, nothing is deployed |
| Mobile app | Implemented, tested in mock mode and in a browser against the local backend. Not yet built for Android or iOS |

## System context

Only the backend calls the paid map APIs. The app talks to Supabase directly for sign-in and for its own rows under row level security.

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

  subgraph google["Google Maps Platform"]
    routes["Routes API"]
    places["Places API (New)"]
    sdk["Maps SDK tiles"]
  end

  nav["Google Maps or Waze"]
  sentry["Sentry"]

  app -- "Bearer JWT, /v1" --> api
  app -- "sign-in, own rows" --> auth
  app -- "own rows under RLS" --> db
  app --> sdk
  app -- "deep link" --> nav
  api -- "public keys" --> auth
  api -- "transaction pooler" --> db
  api -- "signed URLs" --> storage
  api -- "limits, nearby places, HTTPS" --> redis
  api --> routes
  api --> places
  api -. "errors" .-> sentry
```

## Repository map

```text
serisara/                  main repository
  apps/backend/            submodule: serisara-backend
  apps/mobile/             submodule: serisara-mobile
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
| Maps, routes, places | Google Maps Platform | [ADR 0004](ADR/0004-google-maps-platform-for-v1.md) |
| Limits and cache | Upstash Redis | [ADR 0005](ADR/0005-upstash-for-rate-limiting-and-cache.md) |
| App | Expo, NativeWind | See [MOBILE.md](MOBILE.md) |

## Backend layers

| Layer | Responsibility |
| --- | --- |
| `app/api/v1` | HTTP: validation, authentication, limits, status codes |
| `app/services` | Business rules and provider adapters |
| `app/db` | Connection pool and SQL |
| `app/core` | Configuration, security, rate limits, cache, errors, logging |
| `app/schemas` | Request and response models |

Routers depend on services, services on the database layer and on provider interfaces. Nothing depends on a router. Routing goes through a `RoutingProvider` protocol, so another provider needs one new adapter. Only the Google adapter exists.

## Route computation

**Implemented.** One call returns up to three ranked routes. Every call reaches Google and nothing from its answer is stored ([ADR 0006](ADR/0006-no-stored-google-content.md)).

```mermaid
sequenceDiagram
  autonumber
  participant App
  participant API as FastAPI
  participant Redis as Upstash Redis
  participant Google as Google Routes API
  participant DB as Postgres

  App->>API: POST /v1/routes/compute with JWT
  API->>API: Verify JWT, validate input
  API->>Redis: Check user, daily and global limits
  alt Limit reached
    API-->>App: 429 with Retry-After
  else Allowed
    API->>Google: computeRoutes with strict field mask
    Google-->>API: Routes, legs, traffic intervals
    API->>API: Rank, label, add delays and ETAs
    API-->>App: Routes, marked no-store
    API->>DB: Record billable usage (counts only)
  end
```

**Ranking.** `fastest` has the lowest duration in traffic. `shortcut` is the shortest of the rest, if at least 5 percent shorter than the fastest. `less_traffic` has the smallest traffic delay, if it is smaller than the fastest route's.

**ETA of a stop** is the departure time plus the durations of all legs so far plus the dwell time at each earlier stop.

## Other data flows (Implemented)

- **Saved trip:** the API checks ownership, then writes a trip and its stops in one transaction. A trip has no stored route. Positions that came from Google are marked, cleared by a daily database job after 29 days, and looked up again by place ID when the trip is routed.
- **Discover:** PostGIS functions answer "near a point" and "along a line" from our own published places. No provider cost.
- **Offline bundle:** one response with a region's own places, tips and signed photo URLs, with an ETag based on the region version. It holds no Google content. Routes need a connection.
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
| API to Google | Server key restricted to the Routes and Places APIs; never sent to a client. Answers are passed on and not stored |
| API to Redis | REST token; entries hold no identity beyond a user ID in limiter keys |

Secrets exist only in the host's environment variables. The app contains only publishable values.

## Failure behaviour

| Failure | Result |
| --- | --- |
| Google timeout or 5xx | One retry inside a total time budget, then 502 |
| Google quota exhausted | 503 |
| Redis down | Reads continue without limits; paid routing endpoints refuse with 503 |
| Database down | Readiness check fails; data endpoints return an error |

## Deployment topology (Proposed)

| | Development | Staging | Production |
| --- | --- | --- | --- |
| API | `uvicorn` locally | Vercel preview per pull request | Vercel production from `main` |
| Database | Supabase CLI in Docker | Staging project | Production project with daily backups |
| Redis | Development database or local proxy | Staging database | Production database |
| Google key | Development key | Staging key | Production key with budget alerts |

Everything hosted runs in Singapore to keep the hops between API, database and Redis short.

## Quality attributes

- **Scalability:** stateless instances (not yet run on Vercel), a small connection pool each, and shared state in Redis and Postgres.
- **Observability:** JSON logs with a request ID shared with Sentry, counters for cache, provider and limits per request; liveness and readiness endpoints.
- **Cost:** see the risks in the [PRD](PRD.md#risks).
- **Performance:** first local measurements are in the backend's performance document.
- **Testing:** providers are mocked; database rules are tested against a real local Postgres.

## Trade-offs and open points

- HTTP-based Redis adds latency per request, in exchange for correct limits across instances.
- One routing vendor couples us to its price and terms. The provider interface limits the code impact, not the product impact.
- Without a route cache, Google cost follows usage directly, and limits are the main control ([ADR 0006](ADR/0006-no-stored-google-content.md)).
