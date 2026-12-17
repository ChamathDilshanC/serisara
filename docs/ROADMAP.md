# Roadmap

Four product phases, each ending with something testers can use. No dates are set.

| Phase | Backend and database | Mobile app |
| --- | --- | --- |
| 1. Foundation | Service skeleton, health checks, schema, auth, CI | App shell with tabs and NativeWind |
| 2. Routing core | Autocomplete, routes with traffic and alternatives, rate limits | Trip planner, coloured route line |
| 3. Discover and offline | Nearby, along-route, trips API, guide bundles | Discover feed, saved trips, offline packs, outbox sync |
| 4. Launch polish | Reviews, load test, observability | Sinhala and Tamil, analytics, store listings |

The **Backend and database** column is **Implemented** and tested locally; nothing is deployed. The mobile column is **in progress**; its status per phase is in the [mobile README](https://github.com/ChamathDilshanC/serisara-mobile#status).

## Before launch

- Publish terms of use and a privacy policy that meet Google's requirements ([OQ-005](PRD.md#open-questions)).
- Create hosted Supabase, Upstash and Vercel projects per environment, in Singapore.
- Set Google Cloud quotas and budget alerts at 50, 80 and 100 percent.
- Move from Vercel Hobby to Pro.
- Run the backend's manual smoke test once against the real Google APIs.
- Have native speakers review the Sinhala and Tamil category names.
- Check how long Vercel keeps request logs, because some query strings contain coordinates.
- Curate and publish real places. Seed data is sample data in draft.

## Later (Proposed)

In-app voice navigation, offline map tiles through Mapbox, bookings, push notifications (needs a `push_tokens` table), an admin web app, and a weekly cost report from `api_usage`.
