# 0004: Google Maps Platform for v1

**Status:** Accepted. The caching question below is open.

## Context

The product depends on credible live traffic in Sri Lanka, multi-stop routing and place search. Google's terms require its route and place data to be shown on a Google map, so maps, routing and search have to be chosen together.

## Decision

Use the Google Routes API, Places API (New) and Google map tiles for v1. Only the backend calls the paid web services. Routing sits behind a `RoutingProvider` interface. Offline map tiles are deferred; Mapbox is the v2 option if they become essential.

## Alternatives

- **Mapbox:** offline tile packs, but its traffic quality in Sri Lanka is unverified, and it takes fewer stops with traffic.
- **OSRM or GraphHopper on OpenStreetMap:** no per-request fee, but no live traffic.

## Consequences

- Cost follows usage and SKU tier. Traffic-aware requests bill at the Pro tier, two-wheeler routes at Enterprise, and a matrix bills per origin-destination pair.
- Google returns no alternatives when a route has intermediate stops.
- Stop-order optimisation cannot be combined with `TRAFFIC_AWARE_OPTIMAL`.
- No map tiles offline.
- **Open Question ([OQ-003](../PRD.md#open-questions)):** the published terms, checked on 2026-12-17, expressly permit caching place IDs indefinitely and coordinates for 30 days. They do not expressly permit caching route lines, durations or place names. Cache lifetimes are therefore configurable down to zero, and this must be settled before launch.

Sources: [Maps Service Specific Terms](https://cloud.google.com/maps-platform/terms/maps-service-terms), [Routes API policies](https://developers.google.com/maps/documentation/routes/policies), [Routes API billing](https://developers.google.com/maps/documentation/routes/usage-and-billing).
