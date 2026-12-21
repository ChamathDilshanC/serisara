# 0004: Google Maps Platform for v1

**Status:** Superseded by [ADR 0008](0008-geoapify-for-places-and-routes.md) and [ADR 0009](0009-map-and-navigation-through-links.md) on 2026-12-21. The caching question below was answered by [ADR 0006](0006-no-stored-google-content.md).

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
- Whether route lines, durations and place names may be cached was open when this was decided. They may not: see [ADR 0006](0006-no-stored-google-content.md).

Sources: [Maps Service Specific Terms](https://cloud.google.com/maps-platform/terms/maps-service-terms), [Routes API policies](https://developers.google.com/maps/documentation/routes/policies), [Routes API billing](https://developers.google.com/maps/documentation/routes/usage-and-billing).
