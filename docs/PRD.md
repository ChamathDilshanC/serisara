# Product requirements

Status labels are defined in the [documentation index](README.md#evidence-legend). Targets in this document are goals, not measurements.

## Summary

Serisara is a travel guide and route planner for Sri Lanka. It plans multi-stop trips with live traffic, alternative routes and an ETA per stop, and helps travellers find hidden places from a curated local database. Trips and guides stay usable without a connection.

**Problem.** Planning a day with several stops in Sri Lanka means juggling a map app, blog posts and messages from friends. General map apps handle multi-stop timing poorly, rarely surface lesser-known places, and are weak where coverage drops, such as the hill country. (**Assumption**: not yet validated with user research.)

**Vision.** One place to plan a Sri Lankan trip that holds up on the road.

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
- Keep saved trips, guides and last routes usable offline.

**Non-goals for v1:** our own turn-by-turn voice navigation (the app hands off to Google Maps or Waze), offline map tiles, and bookings.

## Functional requirements

"Backend" is the state of the API and database. Implemented means: in the repository and tested locally, with Google replaced by a mock. No hosted environment and no real Google call has been tested yet. The mobile part of every requirement is **Proposed**.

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
| FR-016 | Saved trips and last route offline | Should | Implemented | The API returns a trip with its last saved route in one call |
| FR-017 | English, Sinhala and Tamil | Should | Partly: category names exist, native review is open | Category names exist in all three languages |
| FR-018 | Usage tracking of billable calls | Must | Implemented | Every successful billable provider call is recorded |

## Non-functional requirements

| ID | Requirement | State |
| --- | --- | --- |
| NFR-001 | Coordinates are limited to Sri Lanka plus a margin | Implemented |
| NFR-002 | API answers in under 10 s in all cases; p95 below 3 s | Proposed target. Provider calls are cut off after 9 s; production latency is not measured |
| NFR-003 | Per-user and global rate limits protect provider cost | Implemented |
| NFR-004 | Trips are private by default; logs and analytics never carry raw user coordinates | Implemented in the backend |
| NFR-005 | Row level security on every table | Implemented, Verified by tests |
| NFR-006 | API errors use one format (RFC 9457) with a request ID | Implemented |
| NFR-007 | App meets WCAG 2.2 AA contrast, supports screen readers and text scaling | Proposed |
| NFR-008 | All three languages render correctly, including long Sinhala and Tamil strings | Proposed |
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
3. **Go offline:** download a region pack, open a saved trip without a connection, edit it, sync later with an idempotency key.

## Edge cases

- A single route with no alternatives; ties on time or distance; no measurable traffic.
- Departure in the past, or days ahead (no live traffic is requested).
- No road between two points.
- Provider timeout, error or exhausted quota.
- The same create request sent twice.
- A trip whose stops changed after its route was saved.

## Dependencies and constraints

Google Maps Platform (Routes, Places), Supabase, Upstash and Vercel. Google route and place data must be shown on a Google map. Vercel's Hobby plan is for non-commercial use only, so production needs Pro.

## Risks

| Risk | Effect | Mitigation |
| --- | --- | --- |
| Google cost grows with users | Bill outgrows revenue | Caching, field masks, quotas, near-term traffic only, daily cap per user |
| Caching goes beyond Google's terms | Account suspension | Cache lifetimes are configurable down to zero; resolve OQ-003 before launch |
| Thin traffic data on rural roads | Less accurate ETAs | Tell the user when traffic data is limited |
| Users expect offline tiles | Poor reviews | Say clearly what works offline; keep Mapbox as a v2 option |
| Serverless cold starts | Slow first request | Small bundle, lazy connections |
| Poor hidden-place data | Wrong or unsafe locations | Draft status and admin review before publishing |

## Open questions

| ID | Question |
| --- | --- |
| OQ-001 | Free, ad-supported or premium? This decides how strict daily caps are. |
| OQ-002 | Who curates the first hidden places, and how many are needed for launch? |
| OQ-003 | Google's published terms expressly allow caching place IDs and, for up to 30 days, coordinates. They do not expressly allow caching route lines, durations or place names. Are the planned caches, saved routes and offline copies acceptable, or must they be reduced? |
| OQ-004 | Which licence, if any, should the repositories carry? |

## Success indicators

**Proposed**, with no baseline yet: trips created per active user, share of trips with a computed route, offline packs downloaded, provider cost per active user, and 30-day retention.

Phases are in the [roadmap](ROADMAP.md).
