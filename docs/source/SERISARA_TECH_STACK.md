# Serisara: technologies, libraries and APIs

Dec 17, 2026 · @Chamath

## Tech stack summary

The stack is Expo + NativeWind on the phone, FastAPI on Vercel in the middle, Supabase for data and auth, Upstash Redis for rate limits and cache, and Google Maps Platform for maps, routes and places. Architecture and data flow are in the companion doc, Serisara: system architecture.

| Layer | Choice | Version to start with | Why |
| --- | --- | --- | --- |
| Mobile framework | Expo (React Native), TypeScript | Latest stable Expo SDK (56 or newer) | One codebase for Android and iOS, EAS builds and over-the-air updates |
| Navigation | Expo Router | Bundled with the SDK | File-based routes, deep links for shared trips |
| Styling | NativeWind + Tailwind CSS | NativeWind 4.2.x with Tailwind 3.4 | Stable release; move to v5 (Tailwind 4) once it leaves release candidate |
| Maps (display) | `react-native-maps` with Google provider | Bundled with the SDK | Google map tiles match Google route data |
| Server state | TanStack Query v5 | 5.x | Caching, retries, offline persistence |
| Client state | Zustand | 5.x | Small, no boilerplate |
| Local storage | `react-native-mmkv`, `expo-sqlite`, `expo-secure-store` | Latest | Fast key-value, offline tables, secure tokens |
| Backend | FastAPI + Pydantic v2 on Python 3.12 | Latest FastAPI | Async, automatic OpenAPI docs, Vercel zero-config |
| Hosting (API) | Vercel Functions, Fluid compute | Hobby for dev, Pro for launch | Git-based deploys, preview per pull request |
| Database | Supabase Postgres + PostGIS | Managed | Auth, RLS, storage and geo queries in one place |
| Auth | Supabase Auth (email OTP, Google) | Managed | JWT verified by FastAPI through JWKS |
| Rate limit + cache | Upstash Redis + `upstash-ratelimit` | Latest | HTTP-based, works across serverless instances |
| Routing + traffic | Google Routes API | v2 (`computeRoutes`, `computeRouteMatrix`) | Live traffic, alternatives, traffic on polyline |
| Places | Google Places API (New) | v1 | Autocomplete, details, photos |
| Monitoring | Sentry, PostHog, Vercel logs | Latest | Errors, product analytics, request logs |
| CI/CD | GitHub Actions, EAS Build, EAS Submit, EAS Update | Latest | Automated checks and store releases |

Pin exact versions in `package.json` and `pyproject.toml` on day one; check each library’s changelog before upgrading the Expo SDK.

## Mobile libraries (React Native + Expo)

The app needs a development build, not Expo Go, because the map and MMKV use native code; every library below works with EAS Build.

| Purpose | Library | Notes |
| --- | --- | --- |
| Routing and screens | `expo-router` | Tabs, stacks, typed routes, deep links |
| Styling | `nativewind@^4.2`, `tailwindcss@^3.4` | Add `global.css`, Babel and Metro config; dark mode with `useColorScheme` |
| Animations | `react-native-reanimated`, `react-native-gesture-handler` | Needed by bottom sheets and drag lists |
| Bottom sheet | `@gorhom/bottom-sheet` | Map screen sheet with route cards |
| Map | `react-native-maps` (`PROVIDER_GOOGLE`) | Markers, `Polyline` with per-segment colours |
| Polyline decode | `@googlemaps/polyline-codec` | Decode the encoded route polyline |
| Location | `expo-location` | Current position, permission prompts |
| Drag to reorder stops | `react-native-draggable-flatlist` | Trip planner stop list |
| Server state | `@tanstack/react-query`, `@tanstack/query-async-storage-persister` | Persist cache to MMKV for offline |
| Client state | `zustand` | `tripDraft`, `mapUi`, `settings` stores |
| Storage | `react-native-mmkv`, `expo-sqlite`, `expo-secure-store` | Preferences, offline tables, auth session |
| Files | `expo-file-system` | Offline guide photos |
| Network status | `@react-native-community/netinfo` | Offline banner, pause requests |
| Backend + auth | `@supabase/supabase-js` | Auth session; RLS reads |
| API types | `openapi-typescript`, `openapi-fetch` | Typed client generated from FastAPI’s `/openapi.json` |
| Forms + validation | `react-hook-form`, `zod` | Trip options, reviews |
| Images | `expo-image` | Caching, placeholders |
| Icons | `lucide-react-native` | One consistent icon set |
| Languages | `i18next`, `react-i18next`, `expo-localization` | English, Sinhala, Tamil |
| Dates | `date-fns`, `date-fns-tz` | ETA in Asia/Colombo |
| Deep links out | `expo-linking` | Open route in Google Maps or Waze |
| Notifications | `expo-notifications` | Trip reminders, departure alerts |
| Errors | `@sentry/react-native` | Crash and error reports |
| Analytics | `posthog-react-native` | Events, funnels |
| Updates | `expo-updates` | Over-the-air JS fixes |
| Testing | `jest-expo`, `@testing-library/react-native`, Maestro | Unit, component and end-to-end flows |
| Quality | TypeScript strict, ESLint, Prettier | Run in CI |

**Create the project**

```bash
npx create-expo-app@latest serisara-mobile
cd serisara-mobile
npx expo install react-native-maps expo-location expo-sqlite expo-secure-store expo-file-system expo-image expo-linking expo-notifications expo-localization expo-updates react-native-reanimated react-native-gesture-handler
npm i nativewind@^4.2 @tanstack/react-query zustand react-native-mmkv @supabase/supabase-js @gorhom/bottom-sheet react-native-draggable-flatlist @googlemaps/polyline-codec openapi-fetch react-hook-form zod i18next react-i18next date-fns date-fns-tz lucide-react-native @react-native-community/netinfo @sentry/react-native posthog-react-native
npm i -D tailwindcss@^3.4 openapi-typescript
npx tailwindcss init
```

Use `npx expo install` for anything with native code so versions match the SDK.

## Maps, routing and traffic APIs

Use Google Maps Platform for v1: Google Routes API for traffic-aware routes, Places API (New) for search, and the Google map in the app. Keep Mapbox as the v2 option if offline map tiles become a must-have, and use OSRM or GraphHopper only for free non-traffic estimates.

| Option | Live traffic | Multi-stop | Order optimisation | Offline map tiles | Cost model | Fit |
| --- | --- | --- | --- | --- | --- | --- |
| [Google Routes API](https://developers.google.com/maps/documentation/routes/usage-and-billing) | Yes (`TRAFFIC_AWARE`, `TRAFFIC_AWARE_OPTIMAL`), traffic on polyline | Yes; up to 10 intermediate stops at the Essentials tier | Yes (`optimizeWaypointOrder`, higher tier) | No | Pay per request by SKU tier, monthly free cap per SKU | **v1 choice** |
| Mapbox Directions + `@rnmapbox/maps` | Yes (`driving-traffic` profile) | Yes, fewer stops with the traffic profile | Separate Optimization API | Yes, offline packs | Per request and per monthly active user | v2 if offline maps matter |
| OSRM or GraphHopper (self-hosted, OpenStreetMap) | No | Yes | GraphHopper yes | With own tile server | Server cost only | Fallback and offline estimates |

**Google Routes API billing facts that shape the design**

- Requests are billed by SKU tier: Essentials covers basic requests with at most 10 intermediate waypoints; any traffic-aware request is billed at the Pro tier; Enterprise covers features such as two-wheeler routing. [Routes API usage and billing](https://developers.google.com/maps/documentation/routes/usage-and-billing)
- Each SKU has a monthly no-cost cap on global pricing: 10,000 events for Essentials, 5,000 for Pro, 1,000 for Enterprise. [Routes API usage and billing](https://developers.google.com/maps/documentation/routes/usage-and-billing)
- A `computeRouteMatrix` request is billed per element (origins × destinations), and `TRAFFIC_AWARE_OPTIMAL` matrices are capped at 100 elements.
- Per-1,000 prices change; read the [Google Maps Platform pricing list](https://developers.google.com/maps/billing-and-pricing/pricing) before launch and put the numbers in the cost model.

**Google APIs to enable**

| API | Used for | Called from |
| --- | --- | --- |
| Routes API (`computeRoutes`, `computeRouteMatrix`) | Routes, alternatives, ETA, best stop order | Backend only |
| Places API (New): Autocomplete, Place Details, Place Photos | Search box, place pages | Backend only |
| Maps SDK for Android, Maps SDK for iOS | Map display in the app | App, key restricted to the app |

**Terms to respect:** Google route and place data must be shown on a Google map, not on Mapbox or OSM tiles, and caching is limited to what the terms allow (place ids can be stored long-term). Read the Google Maps Platform terms before launch.

## Backend: FastAPI on Vercel

Vercel finds a FastAPI instance named `app` and runs it on its Python runtime with no start command; the runtime defaults to Python 3.12 and also offers 3.13 and 3.14, pinned with a `.python-version` file. [Vercel FastAPI guide](https://vercel.com/kb/guide/ship-a-fastapi-app-on-vercel)

**Python libraries**

| Purpose | Package | Notes |
| --- | --- | --- |
| Web framework | `fastapi` | Routers, dependencies, OpenAPI at `/docs` and `/redoc` |
| Models + validation | `pydantic` v2, `pydantic-settings` | Request schemas, typed env config |
| HTTP client | `httpx` | Async calls to Google; timeouts and retries |
| Postgres | `asyncpg` | Through Supabase transaction pooler, `statement_cache_size=0` |
| Supabase admin | `supabase` (supabase-py) | Storage signed URLs, admin tasks |
| JWT | `PyJWT[crypto]` | Verify Supabase tokens with `PyJWKClient` |
| Rate limit | `upstash-ratelimit`, `upstash-redis` | Async variants; HTTP so no TCP pool needed |
| Polyline | `polyline` | Decode for along-route queries |
| Errors | `sentry-sdk[fastapi]` | Traces with request id |
| Logging | `structlog` | JSON logs readable in Vercel |
| Tests | `pytest`, `pytest-asyncio`, `respx`, `httpx` test client | Mock Google with `respx` |
| Quality | `ruff`, `mypy`, `pip-audit` | Lint, types, vulnerable packages |
| Packaging | `uv` | Fast installs, lock file |

**Vercel limits to know:** Hobby functions run up to 300 s; Pro can be configured up to 800 s; memory is 2 GB on Hobby and 4 GB on Pro. [Vercel Functions limits](https://vercel.com/docs/functions/limitations), [Hobby plan](https://vercel.com/docs/plans/hobby). Our endpoints should finish in seconds, so these are a ceiling, not a target.

**`app/main.py`**

```python
from fastapi import FastAPI
from app.api.v1 import routes, places, trips, discover, offline, health
from app.core.errors import register_error_handlers
from app.core.config import settings

app = FastAPI(
    title="Serisara API",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
    openapi_tags=[{"name": "routes"}, {"name": "places"}, {"name": "trips"}],
)
register_error_handlers(app)
for r in (health, routes, places, trips, discover, offline):
    app.include_router(r.router, prefix="/v1")
```

**`app/core/security.py`: verify the Supabase JWT**

```python
import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from app.core.config import settings

bearer = HTTPBearer(auto_error=False)
jwks = jwt.PyJWKClient(f"{settings.supabase_url}/auth/v1/.well-known/jwks.json")

async def current_user(cred: HTTPAuthorizationCredentials | None = Depends(bearer)) -> dict:
    if not cred:
        raise HTTPException(401, "Missing token")
    try:
        key = jwks.get_signing_key_from_jwt(cred.credentials).key
        claims = jwt.decode(cred.credentials, key, algorithms=["ES256", "RS256"],
                            audience="authenticated", issuer=f"{settings.supabase_url}/auth/v1")
    except jwt.PyJWTError:
        raise HTTPException(401, "Invalid token")
    return {"id": claims["sub"], "role": claims.get("role")}
```

**`app/core/ratelimit.py`: per-user sliding window**

```python
from fastapi import Depends, HTTPException, Request, Response
from upstash_redis.asyncio import Redis
from upstash_ratelimit.asyncio import Ratelimit, SlidingWindow

redis = Redis.from_env()  # UPSTASH_REDIS_REST_URL, UPSTASH_REDIS_REST_TOKEN
LIMITS = {
    "routes": Ratelimit(redis, SlidingWindow(max_requests=30, window=60), prefix="rl:routes"),
    "places": Ratelimit(redis, SlidingWindow(max_requests=120, window=60), prefix="rl:places"),
}

def rate_limit(group: str):
    async def dep(request: Request, response: Response, user=Depends(current_user_optional)):
        ident = user["id"] if user else request.client.host
        res = await LIMITS[group].limit(ident)
        response.headers["RateLimit-Limit"] = str(res.limit)
        response.headers["RateLimit-Remaining"] = str(res.remaining)
        if not res.allowed:
            raise HTTPException(429, "Too many requests", headers={"Retry-After": "60"})
    return dep
```

`current_user_optional` is the same check as `current_user` but returns `None` instead of 401. Check the exact `upstash-ratelimit` response fields against its current docs when you implement it.

**Deployment files**

```toml
# pyproject.toml (excerpt)
[project]
name = "serisara-api"
requires-python = ">=3.12"
dependencies = ["fastapi", "pydantic-settings", "httpx", "asyncpg", "PyJWT[crypto]",
                "upstash-redis", "upstash-ratelimit", "polyline", "sentry-sdk[fastapi]", "structlog"]
```

```json
// vercel.json
{
  "fluid": true,
  "regions": ["sin1"]
}
```

Put the function in Vercel’s Singapore region (`sin1`), the closest to Sri Lanka, and create the Supabase and Upstash databases in Singapore too, so the three hops stay in one region.

## Supabase: services and libraries

Supabase gives us Postgres with PostGIS, Auth, Storage and Row Level Security in one project; the full schema is in the architecture doc’s database section.

| Supabase service | Used for | Client |
| --- | --- | --- |
| Postgres + PostGIS | Places, trips, stops, saved routes, geo queries | Backend: `asyncpg`; app: `supabase-js` for RLS-safe reads |
| Auth | Email OTP, Google sign-in, JWT | App: `supabase-js`; backend verifies JWT through JWKS |
| Storage | Bucket `place-photos` (public read), `user-uploads` (private) | App uploads with signed URLs from the backend |
| Database functions (RPC) | `nearby_places`, `places_along_route` | Called from the backend |
| Extensions | `postgis`, `pg_trgm`, `pg_cron` | Geo, fuzzy search, nightly cleanup |
| CLI | Migrations, local stack, type generation | `supabase` CLI with Docker |

**Example: PostGIS nearby query**

```sql
create extension if not exists postgis;

create table public.places (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category_id int references public.categories(id),
  location geography(Point, 4326) not null,
  is_hidden_gem boolean default false,
  status text default 'draft'
);
create index places_location_idx on public.places using gist (location);
alter table public.places enable row level security;
create policy "published places are public" on public.places
  for select using (status = 'published');

create or replace function public.nearby_places(lat float, lng float, radius_m int)
returns setof public.places language sql stable as $$
  select * from public.places
  where status = 'published'
    and st_dwithin(location, st_point(lng, lat)::geography, radius_m)
  order by location <-> st_point(lng, lat)::geography
  limit 50;
$$;
```

**App client with a secure session**

```ts
import { createClient } from '@supabase/supabase-js';
import * as SecureStore from 'expo-secure-store';

export const supabase = createClient(
  process.env.EXPO_PUBLIC_SUPABASE_URL!,
  process.env.EXPO_PUBLIC_SUPABASE_ANON_KEY!,
  { auth: { storage: secureStoreAdapter, autoRefreshToken: true, persistSession: true, detectSessionInUrl: false } }
);
```

`secureStoreAdapter` wraps `SecureStore.getItemAsync`, `setItemAsync` and `deleteItemAsync`. SecureStore limits value size, so if the session grows too large, store an encryption key in SecureStore and the encrypted session in MMKV.

**Connection settings for serverless**

- Backend connects through the transaction pooler (port 6543) with `statement_cache_size=0`; a direct connection per Vercel instance would exhaust Postgres connections.
- Pool size 5 per instance; connections open at app startup and are reused while the instance is warm.
- The service role key stays in the backend; the app uses only the anon key under RLS.

## Other services

Everything outside the core stack has a free or low tier that covers development and an early launch; set budget alerts on each before inviting testers.

| Need | Service | Used for |
| --- | --- | --- |
| Rate limit + cache | [Upstash Redis](https://upstash.com/docs/redis/sdks/ratelimit-py/overview) | Connectionless (HTTP) rate limiting built for serverless runtimes such as Vercel |
| Push notifications | Expo Push Service via `expo-notifications` | Trip reminders, “leave now” alerts; device tokens stored in a `push_tokens` table |
| Crash and error reporting | Sentry (app + backend) | Errors, performance traces, release health |
| Product analytics | PostHog | Trips created, routes computed, offline downloads, retention |
| Builds and store release | EAS Build, EAS Submit | Android App Bundle and iOS builds in the cloud |
| Over-the-air updates | EAS Update | JavaScript fixes without a store review |
| CI | GitHub Actions | Lint, type check, tests, OpenAPI client check |
| API docs | FastAPI Swagger UI and ReDoc | `/docs`, `/redoc`; export `/openapi.json` to the app repo |
| Uptime | Better Stack or UptimeRobot | Ping `/v1/health` every minute |
| Secrets | Vercel environment variables, EAS secrets, GitHub secrets | Never commit keys |

**GitHub Actions jobs**

```yaml
# serisara-backend/.github/workflows/ci.yml (outline)
jobs:
  test:
    steps: [checkout, setup-uv, "uv sync", "ruff check .", "mypy app", "pytest -q", "pip-audit"]
  openapi:
    steps: ["uv run python -c 'import json; from app.main import app; print(json.dumps(app.openapi()))' > openapi.json",
            "upload openapi.json as a build artifact"]

# serisara-mobile/.github/workflows/ci.yml (outline)
jobs:
  test:
    steps: [checkout, setup-node, "npm ci", "npx tsc --noEmit", "npx eslint .", "npx jest"]

# serisara/.github/workflows/contract.yml (main repo)
jobs:
  contract:
    steps: ["checkout with submodules: recursive",
            "cd apps/backend && uv sync && uv run python scripts/export_openapi.py > ../../openapi.json",
            "npx openapi-typescript openapi.json -o apps/mobile/src/lib/api/schema.d.ts",
            "git -C apps/mobile diff --exit-code"]
```

The main repo’s contract job fails a submodule bump when the pinned backend’s API no longer matches the pinned mobile’s generated types. Private submodules need a deploy key or a GitHub App token in the main repo’s checkout step.

## Environment variables and setup

Only variables prefixed `EXPO_PUBLIC_` reach the app bundle, so anything secret stays in the backend’s Vercel settings.

**Mobile (serisara-`mobile/.env`)**

| Variable | Secret? | Example value |
| --- | --- | --- |
| `EXPO_PUBLIC_API_URL` | No | `https://api.example.lk/v1` |
| `EXPO_PUBLIC_SUPABASE_URL` | No | `https://<project>.supabase.co` |
| `EXPO_PUBLIC_SUPABASE_ANON_KEY` | No (RLS protects data) | Publishable key |
| `GOOGLE_MAPS_ANDROID_KEY`, `GOOGLE_MAPS_IOS_KEY` | Restricted | Set in `app.config.ts` through EAS secrets |
| `EXPO_PUBLIC_SENTRY_DSN`, `EXPO_PUBLIC_POSTHOG_KEY` | No | Project keys |

**Backend (Vercel project settings)**

| Variable | Secret? | Purpose |
| --- | --- | --- |
| `SUPABASE_URL` | No | JWKS and issuer for JWT checks |
| `SUPABASE_SERVICE_ROLE_KEY` | Yes | Admin writes, storage signed URLs |
| `DATABASE_URL` | Yes | Transaction pooler URL, port 6543 |
| `GOOGLE_MAPS_SERVER_KEY` | Yes | Routes and Places, restricted by API |
| `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` | Yes | Rate limits and cache |
| `ROUTING_PROVIDER` | No | `google` (default) or `mapbox` |
| `SENTRY_DSN` | No | Backend errors |
| `ENV` | No | `dev`, `staging`, `production` |

**Setup, step by step**

```bash
# 0. Repos: create serisara, serisara-mobile, serisara-backend on GitHub, then
git clone --recurse-submodules git@github.com:<org>/serisara.git
cd serisara
git config submodule.recurse true
# (first time only: git submodule add ... apps/mobile and apps/backend; see the architecture doc)

# 1. Backend (serisara-backend, at apps/backend)
cd apps/backend && git switch main
uv init && uv add fastapi pydantic-settings httpx asyncpg "PyJWT[crypto]" upstash-redis upstash-ratelimit polyline "sentry-sdk[fastapi]" structlog
uv add --dev pytest pytest-asyncio respx ruff mypy pip-audit
echo "3.12" > .python-version
uv run uvicorn app.main:app --reload        # http://localhost:8000/docs

# 2. Supabase (local, lives in serisara-backend/supabase)
npx supabase init
npx supabase start
npx supabase migration new init_schema     # write tables, RLS, functions
npx supabase db reset                      # apply migrations + seed

# 3. Deploy backend: connect the serisara-backend repo (not the main repo) to Vercel
npm i -g vercel
vercel link
vercel env pull .env.local
vercel                                      # preview
vercel --prod                               # production

# 4. Mobile (serisara-mobile, at apps/mobile)
cd ../mobile && git switch main
npx expo prebuild                           # native projects for the dev build
npx expo run:android                        # or: eas build --profile development
../../scripts/gen-api-types.sh              # openapi.json -> src/lib/api/schema.d.ts

# 5. Release (from serisara-mobile)
eas build --profile production --platform all
eas submit --platform android
eas update --branch production --message "Fix ETA rounding"

# 6. Pin the release in the main repo
cd ../.. && git add apps/mobile apps/backend
git commit -m "Release v1.0.0: bump mobile and backend" && git tag v1.0.0 && git push --follow-tags
```

## Sources

- [Google Routes API usage and billing](https://developers.google.com/maps/documentation/routes/usage-and-billing)
- [Google Maps Platform pricing list](https://developers.google.com/maps/billing-and-pricing/pricing)
- [Deploy a FastAPI app on Vercel](https://vercel.com/kb/guide/ship-a-fastapi-app-on-vercel)
- [Vercel Functions limits](https://vercel.com/docs/functions/limitations)
- [Vercel Hobby plan](https://vercel.com/docs/plans/hobby)
- [Upstash rate limit for Python](https://upstash.com/docs/redis/sdks/ratelimit-py/overview)
- [NativeWind v5 installation (release candidate)](https://www.nativewind.dev/v5/getting-started/installation)
- [Expo SDK 56 release](https://expo.dev/sdk/56)
- [rnmapbox OfflineManager](https://rnmapbox.github.io/docs/components/offlineManager)
