# Product requirements

Status labels are defined in the [documentation index](README.md#evidence-legend). Targets in this document are goals, not measurements.

## Summary

Serisara is a travel guide and route planner for Sri Lanka. It plans multi-stop trips with an estimated arrival time per stop, opens Google Maps or Waze for the map, live traffic and navigation, and helps travellers find hidden places from a curated local database. It shows the weather at places and at the stops of a trip. Saved stops and guides stay usable without a connection; routes need one.

**Problem.** Planning a day with several stops in Sri Lanka means juggling a map app, blog posts and messages from friends. General map apps handle multi-stop timing poorly, rarely surface lesser-known places, and are weak where coverage drops, such as the hill country. (**Assumption**: not yet validated with user research.)

**Vision.** One place to plan a Sri Lankan trip that holds up on the road.

**Price.** Version 1 is free, without advertisements, purchases or subscriptions ([ADR 0007](ADR/0007-free-app-for-v1.md)).

## Users

All personas are **Assumptions**.

| Persona | Needs |
| --- | --- |
| Local weekend traveller | Fast multi-stop planning, something new nearby, Sinhala or Tamil |
| Foreign visitor | Trustworthy places with tips, realistic travel times, offline guides |
| Local contributor | Share a place or tip and see it help others |
| Curator (admin) | Review places before they are published |

## Goals and non-goals

**Goals**

- Plan a trip with 2 to 10 stops, reorder them, or have the order optimised.
- Show distance, time and ETA per stop, clearly marked as estimates without live traffic.
- Hand over to Google Maps or Waze for the map, live traffic and other routes.
- Discover hidden places and local tips from our own database.
- Keep our hidden places, guides, photos and the stops of saved trips usable offline. Computing or showing a route needs a connection.

**Non-goals for v1:** a map in the app, live traffic and alternative routes of our own, our own turn-by-turn voice navigation (Google Maps and Waze do all of these), offline map tiles, offline routes, and bookings.

## Functional requirements

"Backend" is the state of the API and database. Implemented means: in the repository and tested automatically, with Geoapify replaced by a mock. Real answers of Geoapify and MET Norway were checked with a script on 2026-12-21. The API runs in one hosted environment for testing. There, its readiness, the weather, and Explore as a guest were checked with real requests. The status of the app is in the [mobile README](https://github.com/ChamathDilshanC/serisara-mobile#status), and what it leaves out in [Mobile](MOBILE.md#not-in-the-app-yet).

| ID | Requirement | Priority | Backend | Acceptance criteria |
| --- | --- | --- | --- | --- |
| FR-001 | Sign in with email OTP or Google through Supabase Auth | Must | Implemented: token check. Sign-in providers are set up per hosted project | A valid Supabase JWT is accepted; expired, forged, wrong-audience or wrong-issuer tokens get 401 |
| FR-002 | Place autocomplete biased to the user's location | Must | Implemented | Suggestions for a typed query are limited to Sri Lanka. Our own places come first, found by English, Sinhala and Tamil names |
| FR-003 | Place details | Must | Implemented | Details for a place ID of the provider return only the fields the app shows |
| FR-004 | Create, read, update and delete trips with ordered stops | Must | Implemented | At most 10 stops; only the owner can access a trip through the API; a retried create never duplicates a trip |
| FR-005 | Optimise stop order | Must | Implemented | Runs only when asked; the response gives the new order |
| FR-006 | Route through all stops | Must | Implemented | One route with typical speeds, labelled as an estimate without live traffic |
| FR-007 | Traffic per segment and delay | Dropped | Removed on 2026-12-21 ([ADR 0008](ADR/0008-geoapify-for-places-and-routes.md)) | Google Maps shows live traffic after the hand-off |
| FR-008 | ETA per stop | Must | Implemented | Includes planned dwell time; expressed in Asia/Colombo time |
| FR-009 | Travel-time matrix between points | Dropped | Removed on 2026-12-21, no part of the app used it | |
| FR-010 | Route preview, step list and hand-off to Google Maps or Waze | Must | Implemented | Step instructions are available on request; the hand-off itself is app-only |
| FR-011 | Hidden places near a point, filtered by category | Must | Implemented | Only published places, nearest first |
| FR-012 | Hidden places along a route | Must | Implemented | Published hidden gems within the requested distance of the route line |
| FR-013 | Reviews and ratings | Should | Implemented | Rating 1 to 5; one review per user per place |
| FR-014 | Favourites and local tips | Should | Implemented: tables and access rules | Stored under row level security; the app uses Supabase directly |
| FR-015 | Offline region guide packs | Should | Implemented | Versioned bundle with places, tips and photo URLs; unchanged packs answer 304 |
| FR-016 | Stops of saved trips offline | Should | Implemented | The API returns a trip with its stops, their names and positions in one call. Routes need a connection |
| FR-017 | English, Sinhala and Tamil | Should | Implemented: category names, texts of the app. Native review is open | Category names and the app's texts exist in all three languages |
| FR-018 | Usage tracking and daily limit of provider calls | Must | Implemented | Every provider call is recorded, and none is made once the day's credits are used up |
| FR-019 | Account deletion in the app and on the web | Must | Implemented | After a code by email, the account and everything that belongs to it are gone at once. The web page works without the app |
| FR-020 | Terms of use and privacy policy in the app and on the web | Must | Implemented: pages and links. The texts are drafts until the owner approves them | Both open without signing in, in all three languages |
| FR-021 | Weather at a place, in lists and at each stop of a route | Should | Implemented | Now, 24 hours and up to 7 days, with rain in millimetres and in words. A stop shows the weather at its arrival time. Without a forecast, everything else works |
| FR-022 | Explore: places around the user or a town | Should | Implemented | Within 5, 10, 25 or 50 km, by kind. Our own places first. Guests and used-up credits still get our own places |
| FR-023 | Start time of a trip | Should | Implemented | Now, or a time within the next nine days. Arrival times count from it, and it is saved with the trip |

## Non-functional requirements

| ID | Requirement | State |
| --- | --- | --- |
| NFR-001 | Coordinates are limited to Sri Lanka plus a margin | Implemented |
| NFR-002 | API answers in under 10 s in all cases; p95 below 3 s | Proposed target. Provider calls are cut off after 9 s; production latency is not measured |
| NFR-003 | Rate limits and a daily credit budget, per user and for everyone, protect the provider's free plan | Implemented |
| NFR-004 | Trips are private by default; logs and analytics never carry raw user coordinates | Implemented. Statistics and error reports of the app were checked for positions |
| NFR-005 | Row level security on every table | Implemented, Verified by tests |
| NFR-006 | API errors use one format (RFC 9457) with a request ID | Implemented |
| NFR-007 | App meets WCAG 2.2 AA contrast, supports screen readers and text scaling | Implemented. Verified with axe-core in a browser; not tested with TalkBack or VoiceOver |
| NFR-008 | All three languages render correctly, including long Sinhala and Tamil strings | Implemented. Verified in a browser, also with text 1.3 times as large; not tested on a phone |
| NFR-009 | Stateless backend that scales across serverless instances | Implemented. Runs on Vercel for testing; scaling is not measured |

## Roles

| Role | Can do |
| --- | --- |
| Anonymous | Browse published places, nearby and along a route, and see the weather |
| Signed-in user | Everything above, plus search, routing, own trips, reviews, tips, favourites and guide packs |
| Admin (`app_metadata.role = admin`) | Create, edit and publish places, categories, photos and regions |

## Main workflows

1. **Plan a trip:** search, add stops, reorder or optimise, choose options, compute, save, hand off to navigation.
2. **Discover:** open the feed or Explore, choose an area and a kind, open a place, add it to a trip.
3. **Go offline:** download a region pack, open the stops of a saved trip without a connection, edit them, sync later with an idempotency key. The route is computed again once online.

## Edge cases

- Departure in the past, or days ahead.
- No road between two points.
- A stop so far ahead that there is no forecast.
- Provider timeout, error or used-up credits.
- The same create request sent twice.
- A search in Sinhala or Tamil that finds nothing: the app suggests the English name.

## Dependencies and constraints

Geoapify (places and routes, with OpenStreetMap data), MET Norway (weather), Supabase, Upstash and Vercel. Geoapify's free plan allows 3,000 credits a day and needs visible credits for Geoapify and OpenStreetMap. MET Norway needs a visible credit and a contact address. Google Maps and Waze are opened through links and need no account of ours. Vercel's Hobby plan is for non-commercial use only, so production needs Pro.

## Risks

| Risk | Effect | Mitigation |
| --- | --- | --- |
| Many users share 3,000 free credits a day | Search and routes stop until the next day | Caches, a limit per user, our own places first, a pause before each search; then a paid plan as a deliberate decision |
| Missing or wrong places in OpenStreetMap, above all for Sinhala names | People do not find a place | Our own places with names in three languages, a minimum confidence, a hint to try the English name |
| No live traffic in our times | Late arrivals at rush hour | Label every time as an estimate, and open Google Maps for live traffic |
| The forecast is wrong, above all in the hill country | People get wet, or stay at home for nothing | Rain in millimetres and words, no false precision, and the name of the source |
| Users expect offline maps and routes | Poor reviews | Say clearly what works offline |
| Serverless cold starts | Slow first request | Small bundle, lazy connections |
| Poor hidden-place data | Wrong or unsafe locations | Draft status and admin review before publishing |

## Open questions

| ID | Question |
| --- | --- |
| OQ-002 | Who curates the first hidden places, and how many are needed for launch? |
| OQ-004 | Which licence, if any, should the repositories carry? |

Answered on 2026-12-17, updated on 2026-12-21:

- **OQ-001** (how is the app paid for?): version 1 is free, without advertisements, purchases or subscriptions. See [ADR 0007](ADR/0007-free-app-for-v1.md).
- **OQ-005** (who writes the terms of use and the privacy policy, and where are they?): drafts are written in three languages, and the owner's review is pending. The backend serves them at `/legal/terms` and `/legal/privacy`. Its `legal/README.md` lists what has to happen before launch.
- **OQ-003** (may content of the map provider be stored?): Google did not allow it. Geoapify does, so this no longer limits the app. See [ADR 0008](ADR/0008-geoapify-for-places-and-routes.md).

## Success indicators

**Proposed**, with no baseline yet: trips created per active user, share of trips with a computed route, offline packs downloaded, provider cost per active user, and 30-day retention.

Phases are in the [roadmap](ROADMAP.md).
