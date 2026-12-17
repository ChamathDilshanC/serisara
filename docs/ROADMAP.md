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

- Publish terms of use and a privacy policy that meet Google's requirements ([OQ-005](PRD.md#open-questions)).
- Create hosted Supabase, Upstash and Vercel projects per environment, in Singapore.
- Set the daily Google Cloud quotas listed in the backend's deployment document, and budget alerts at 50, 80 and 100 percent. The app is free, so they are the last limit on its cost.
- Move from Vercel Hobby to Pro.
- Run the backend's manual smoke test once against the real Google APIs.
- Build the app for Android and iOS, and test the map, offline guides, sign-in and screen readers on real phones.
- Have native speakers review the Sinhala and Tamil texts of the app and the category names.
- Offer account deletion inside the app. Both stores require it, and the API has no endpoint for it yet.
- Set up sign-in in the hosted Supabase project: email templates with a 6-digit code, an SMTP service, the redirect URL and a Google client.
- Name Sentry and PostHog in the privacy policy before their keys are set, and decide whether users are asked first.
- Check how long Vercel keeps request logs, because some query strings contain coordinates.
- Curate and publish real places. Seed data is sample data in draft.

## Later (Proposed)

In-app voice navigation, offline map tiles through Mapbox, bookings, push notifications (needs a `push_tokens` table), an admin web app, and a weekly cost report from `api_usage`.
