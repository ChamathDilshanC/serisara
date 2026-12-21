# 0008: Geoapify for places and routes

**Status:** Accepted on 2026-12-21 by the maintainer, implemented in the backend and the app. Supersedes [ADR 0004](0004-google-maps-platform-for-v1.md) and [ADR 0006](0006-no-stored-google-content.md), and replaces what [ADR 0007](0007-free-app-for-v1.md) says about the cost of Google Maps.

## Context

Version 1 is free and has no income. Google Maps Platform needs a billing account with a payment card, and its budget alerts do not stop the spending. Its terms also forbid storing almost everything, so every request was billed and saved trips could not keep their names.

Geoapify has a free plan without a card: 3,000 credits a day. Its data comes mainly from OpenStreetMap, and it allows storing results. It needs visible credits for both.

## Decision

1. Places and routes come from Geoapify. No part of Serisara uses a Google Maps Platform API, SDK or key. Only the backend calls Geoapify.
2. Routes use typical speeds. Every time is labelled as an estimate without live traffic, and there are no alternative routes.
3. Our own places come first, and are found by their names in English, Sinhala and Tamil.
4. Suggestions with a low confidence are left out: below 1 for searches in Sinhala, below 0.5 for all others.
5. Stops are saved with their name and position. Answers are cached for a limited time.
6. "Powered by Geoapify" and "© OpenStreetMap contributors" are shown as links wherever this data appears.

How the backend does this, and the test results behind the numbers, are in its ADR 0004, `docs/ADR/0004-geoapify-for-places-and-routes.md`. The map and navigation are in [ADR 0009](0009-map-and-navigation-through-links.md).

## Alternatives

- **Stay with Google and set a budget alert:** better data and live traffic, but it needs a card, and an alert does not stop a bill.
- **OpenStreetMap's public servers:** their usage policies exclude autocomplete and the traffic of an app.
- **Our own search and routing servers:** no limits, but servers to pay for and maintain.

## Consequences

- Places and routes can no longer cause a bill. When the day's credits are used up, search and routes stop until the next day, and everything else works.
- Live traffic, traffic colours, alternative routes and the travel-time matrix are gone from version 1. Times can be wrong at rush hour.
- Saved trips can be read and changed without a connection. Routes still need one.
- Geoapify knows few Sinhala names, so every curated place needs its names in Sinhala and Tamil.
- The privacy policy, the store forms and the legal texts name Geoapify and OpenStreetMap.
