# Roadmap

Four product phases, each ending with something testers can use. No dates are set.

| Phase | Backend and database | Mobile app |
| --- | --- | --- |
| 1. Foundation | Service skeleton, health checks, schema, auth, CI | App shell with tabs and NativeWind |
| 2. Routing core | Autocomplete, routes with traffic and alternatives, rate limits | Trip planner, coloured route line |
| 3. Discover and offline | Nearby, along-route, trips API, guide bundles | Discover feed, saved trips, offline packs, outbox sync |
| 4. Launch polish | Reviews, load test, observability | Sinhala and Tamil, analytics, store listings |

The **Backend and database** column is **Implemented** and tested locally; nothing is deployed. The **Mobile app** column is **Implemented** except for the store listings, and has not run on a phone yet. What the app does not offer yet is listed in [Mobile](MOBILE.md#not-in-the-app-yet).

## Before launch

- Review the drafts of the terms of use and the privacy policy, ideally with a lawyer, and fill in the owner's details. The steps are in the backend's `legal/README.md`.
- Create hosted Supabase, Upstash and Vercel projects per environment, in Singapore.
- Set the daily Google Cloud quotas listed in the backend's deployment document, and budget alerts at 50, 80 and 100 percent. The app is free, so they are the last limit on its cost.
- Move from Vercel Hobby to Pro.
- Run the backend's manual smoke test once against the real Google APIs.
- Build the app and work through the app's `docs/PHONE_TEST_PLAN.md` on a real Android phone. The build profiles are ready. The same is then needed for iOS.
- Have native speakers review the Sinhala and Tamil texts. The review files are ready in `i18n-review/` of both repositories.
- Set up sign-in in the hosted Supabase project: email templates with a 6-digit code, an SMTP service, the redirect URL and a Google client.
- Before the keys of Sentry and PostHog are set, change the privacy policy, which says that both are switched off, and decide whether users are asked first.
- Curate and publish real places. Seed data is sample data in draft.

## Later (Proposed)

In-app voice navigation, offline map tiles through Mapbox, bookings, push notifications (needs a `push_tokens` table), an admin web app, and a weekly cost report from `api_usage`.
