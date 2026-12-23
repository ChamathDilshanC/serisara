# Roadmap

Four product phases and one addition, each ending with something testers can use. No dates are set.

| Phase | Backend and database | Mobile app |
| --- | --- | --- |
| 1. Foundation | Service skeleton, health checks, schema, auth, CI | App shell with tabs and NativeWind |
| 2. Routing core | Search, routes, rate limits and a credit budget | Trip planner, estimated times, hand-over to Google Maps and Waze |
| 3. Discover and offline | Nearby, along-route, trips API, guide bundles | Discover feed, saved trips, offline packs, outbox sync |
| 3b. Explore and weather | Places around a point, forecasts of MET Norway | Tab Explore, weather at places and stops, start time of a trip |
| 4. Launch polish | Reviews, load test, observability | Sinhala and Tamil, analytics, store listings |

The **Backend and database** column is **Implemented** and runs in one hosted environment for testing. The **Mobile app** column is **Implemented** except for the store listings, and the newest parts, Explore, weather and start time, have not run on a phone yet. What the app does not offer yet is listed in [Mobile](MOBILE.md#not-in-the-app-yet).

## Before launch

- Review the drafts of the terms of use and the privacy policy, ideally with a lawyer, and fill in the owner's details. The steps are in the backend's `legal/README.md`.
- Create separate hosted Supabase, Upstash and Vercel projects for production, in Singapore.
- Give each environment its own Geoapify project, and watch the daily credits in the first weeks.
- Move from Vercel Hobby to Pro.
- Test search and routes of the app against the hosted backend with real answers of Geoapify. The backend's smoke script has already passed.
- Build the app and work through the app's `docs/PHONE_TEST_PLAN.md` on a real Android phone. The build profiles are ready. The same is then needed for iOS.
- Have native speakers review the Sinhala and Tamil texts, and the Tamil names of places. The review files are ready in `i18n-review/` of both repositories.
- Set up sign-in in the hosted Supabase project: email templates with a 6-digit code, an SMTP service, the redirect URL and a Google client.
- Before the keys of Sentry and PostHog are set, change the privacy policy, which says that both are switched off, and decide whether users are asked first.
- Add more places, and photos for the four places that have none: Ella Rock, Lipton's Seat, Nilaveli Beach and Yala (Palatupana entrance). The other 28 got 84 photos from Wikimedia Commons on 2026-12-23, shown with their author and licence ([ADR 0015](ADR/0015-place-photos-from-wikimedia-commons.md)). Check the first photo of each place; Bentota's may show a hotel.

## Later (Proposed)

In-app voice navigation, a map in the app, live traffic, bookings, push notifications (needs a `push_tokens` table), an admin web app, and a weekly cost report from `api_usage`.
