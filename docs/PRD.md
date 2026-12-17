# Product requirements

Status labels are defined in the [documentation index](README.md#evidence-legend). Targets in this document are goals, not measurements.

## Summary

Serisara is a travel guide and route planner for Sri Lanka. It plans multi-stop trips with live traffic, alternative routes and an ETA per stop, and helps travellers find hidden places from a curated local database. Saved stops and guides stay usable without a connection; routes need one.

**Problem.** Planning a day with several stops in Sri Lanka means juggling a map app, blog posts and messages from friends. General map apps handle multi-stop timing poorly, rarely surface lesser-known places, and are weak where coverage drops, such as the hill country. (**Assumption**: not yet validated with user research.)

**Vision.** One place to plan a Sri Lankan trip that holds up on the road.

**Price.** Version 1 is free, without advertisements, purchases or subscriptions ([ADR 0007](ADR/0007-free-app-for-v1.md)).

## Users

All personas are **Assumptions**.

| Persona | Needs |
| --- | --- |
| Local weekend traveller | Fast multi-stop planning, traffic delay, something new nearby, Sinhala or Tamil |
| Foreign visitor | Trustworthy places with tips, realistic travel times, offline guides |
| Local contributor | Share a place or tip and see it help others |
| Curator (admin) | Review places before they are published |

## Goals and non-goals

**Goals**

- Plan a trip with 2 to 10 stops, reorder them, or have the order optimised.
- Show the fastest route in current traffic, up to 2 alternatives, and traffic per segment.
- Show distance, time, ETA per stop and the delay caused by traffic.
- Discover hidden places and local tips from our own database.
- Keep our hidden places, guides, photos and the stops of saved trips usable offline. Computing or showing a route needs a connection.

**Non-goals for v1:** our own turn-by-turn voice navigation (the app hands off to Google Maps or Waze), offline map tiles, offline routes, and bookings.

## Functional requirements

"Backend" is the state of the API and database. Implemented means: in the repository and tested locally, with Google replaced by a mock. No hosted environment and no real Google call has been tested yet. The status of the app is in the [mobile README](https://github.com/ChamathDilshanC/serisara-mobile#status), and what it leaves out in [Mobile](MOBILE.md#not-in-the-app-yet).

| ID | Requirement | Priority | Backend | Acceptance criteria |
| --- | --- | --- | --- | --- |
| FR-001 | Sign in with email OTP or Google through Supabase Auth | Must | Implemented: token check. Sign-in providers are set up per hosted project | A valid Supabase JWT is accepted; expired, forged, wrong-audience or wrong-issuer tokens get 401 |
| FR-002 | Place autocomplete biased to the user's location | Must | Implemented | Suggestions for a typed query are limited to Sri Lanka, and one search session can share one billing token |
| FR-003 | Place details | Must | Implemented | Details for a Google place ID return only the fields the app shows |
| FR-004 | Create, read, update and delete trips with ordered stops | Must | Implemented | At most 10 stops; only the owner can access a trip through the API; a retried create never duplicates a trip |
| FR-005 | Optimise stop order | Must | Implemented | Runs only when asked; the response gives the new order |
| FR-006 | Traffic-aware route with alternatives | Must | Implemented | Up to 3 ranked, labelled routes; alternatives only when there are no intermediate stops (provider limit) |
| FR-007 | Traffic per segment and delay | Must | Implemented | Segments carry a speed class; delay is duration minus traffic-free duration |
| FR-008 | ETA per stop | Must | Implemented | Includes planned dwell time; expressed in Asia/Colombo time |
| FR-009 | Travel-time matrix between points | Should | Implemented | Returns a time and distance for each reachable pair |
| FR-010 | Route preview, step list and hand-off to Google Maps or Waze | Must | Implemented | Step instructions are available on request; the hand-off itself is app-only |
| FR-011 | Hidden places near a point, filtered by category | Must | Implemented | Only published places, nearest first |
| FR-012 | Hidden places along a route | Must | Implemented | Published hidden gems within the requested distance of the route line |
| FR-013 | Reviews and ratings | Should | Implemented | Rating 1 to 5; one review per user per place |
| FR-014 | Favourites and local tips | Should | Implemented: tables and access rules | Stored under row level security; the app uses Supabase directly |
| FR-015 | Offline region guide packs | Should | Implemented | Versioned bundle with places, tips and photo URLs; unchanged packs answer 304 |
| FR-016 | Stops of saved trips offline | Should | Implemented | The API returns a trip with its stops in one call. Routes are never stored, because Google's terms forbid it |
| FR-017 | English, Sinhala and Tamil | Should | Implemented: category names, texts of the app. Native review is open | Category names and the app's texts exist in all three languages |
| FR-018 | Usage tracking of billable calls | Must | Implemented | Every successful billable provider call is recorded |
| FR-019 | Account deletion in the app and on the web | Must | Implemented | After a code by email, the account and everything that belongs to it are gone at once. The web page works without the app |
| FR-020 | Terms of use and privacy policy in the app and on the web | Must | Implemented: pages and links. The texts are drafts until the owner approves them | Both open without signing in, in all three languages |

## Non-functional requirements

| ID | Requirement | State |
| --- | --- | --- |
| NFR-001 | Coordinates are limited to Sri Lanka plus a margin | Implemented |
| NFR-002 | API answers in under 10 s in all cases; p95 below 3 s | Proposed target. Provider calls are cut off after 9 s; production latency is not measured |
| NFR-003 | Per-user and global rate limits protect provider cost | Implemented |
| NFR-004 | Trips are private by default; logs and analytics never carry raw user coordinates | Implemented. Statistics and error reports of the app were checked for positions |
| NFR-005 | Row level security on every table | Implemented, Verified by tests |
| NFR-006 | API errors use one format (RFC 9457) with a request ID | Implemented |
| NFR-007 | App meets WCAG 2.2 AA contrast, supports screen readers and text scaling | Implemented. Verified with axe-core in a browser; not tested with TalkBack or VoiceOver |
| NFR-008 | All three languages render correctly, including long Sinhala and Tamil strings | Implemented. Verified in a browser, also with text 1.3 times as large; not tested on a phone |
| NFR-009 | Stateless backend that scales across serverless instances | Implemented; not yet run on Vercel |

## Roles

| Role | Can do |
| --- | --- |
| Anonymous | Browse published places, nearby and along a route |
| Signed-in user | Everything above, plus search, routing, own trips, reviews, tips, favourites and guide packs |
| Admin (`app_metadata.role = admin`) | Create, edit and publish places, categories, photos and regions |

## Main workflows

1. **Plan a trip:** search, add stops, reorder or optimise, choose options, compute, compare cards, save, hand off to navigation.
2. **Discover:** open the feed or map, filter by category, open a place, add it to a trip.
3. **Go offline:** download a region pack, open the stops of a saved trip without a connection, edit them, sync later with an idempotency key. The route is computed again once online.

## Edge cases

- A single route with no alternatives; ties on time or distance; no measurable traffic.
- Departure in the past, or days ahead (no live traffic is requested).
- No road between two points.
- Provider timeout, error or exhausted quota.
- The same create request sent twice.
- A saved stop whose position came from Google and expired after 30 days.
- A saved place that no longer exists on Google Maps.

## Dependencies and constraints

Google Maps Platform (Routes, Places), Supabase, Upstash and Vercel. Google route and place data must not be shown on or next to another map, needs Google attribution, and may not be stored except for place IDs and, for up to 30 days, positions. Vercel's Hobby plan is for non-commercial use only, so production needs Pro.

## Risks

| Risk | Effect | Mitigation |
| --- | --- | --- |
| Google cost grows with users | A bill without any income, because the app is free | Nothing may be cached, so: rate limits and daily limits per user, debounce, session tokens, field masks, near-term traffic only, quotas and budget alerts |
| Storing Google content against its terms | Account suspension | Nothing is stored except place IDs and, for 29 days, positions; a backend test checks it |
| Thin traffic data on rural roads | Less accurate ETAs | Tell the user when traffic data is limited |
| Users expect offline maps and routes | Poor reviews | Say clearly what works offline; keep Mapbox as a v2 option |
| Serverless cold starts | Slow first request | Small bundle, lazy connections |
| Poor hidden-place data | Wrong or unsafe locations | Draft status and admin review before publishing |

## Open questions

| ID | Question |
| --- | --- |
| OQ-002 | Who curates the first hidden places, and how many are needed for launch? |
| OQ-004 | Which licence, if any, should the repositories carry? |

Answered on 2026-12-17:

- **OQ-001** (how is the app paid for?): version 1 is free, without advertisements, purchases or subscriptions. See [ADR 0007](ADR/0007-free-app-for-v1.md).
- **OQ-005** (who writes the terms of use and the privacy policy, and where are they?): drafts are written in three languages, and the owner's review is pending. The backend serves them at `/legal/terms` and `/legal/privacy`. Its `legal/README.md` lists what has to happen before launch.
- **OQ-003** (may Google content be cached?): no. See [ADR 0006](ADR/0006-no-stored-google-content.md).

## Success indicators

**Proposed**, with no baseline yet: trips created per active user, share of trips with a computed route, offline packs downloaded, provider cost per active user, and 30-day retention.

Phases are in the [roadmap](ROADMAP.md).
