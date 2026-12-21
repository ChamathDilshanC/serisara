# 0006: No stored Google Maps content

**Status:** Superseded by [ADR 0008](0008-geoapify-for-places-and-routes.md) on 2026-12-21: Serisara no longer uses Google Maps content. Answered OQ-003. Narrowed [ADR 0005](0005-upstash-for-rate-limiting-and-cache.md) and the offline scope of the first plan.

## Context

The first design cached routes and place details, stored a trip's last route, and wanted it available offline. Google's official terms, read on 2026-12-17, allow storing place IDs without a limit and latitude and longitude for up to 30 consecutive days. Everything else, such as route lines, durations, names and addresses, may not be stored.

## Decision

No part of Serisara stores Google Maps content, neither the backend nor the app. Routes are computed on request. Place IDs are kept. Positions from Google are kept for 29 days and then cleared.

The backend's rules, sources and quotes are in its ADR 0002, `docs/ADR/0002-google-maps-terms-compliance.md`.

## Alternatives

- **Mapbox for routes and maps:** allows offline packs, but its traffic quality in Sri Lanka is unverified. Still the option for a later version.
- **Ask Google for an exception:** slow and uncertain for a project without usage.

## Consequences

- Offline covers our own places, guides and photos, and the stops of saved trips. Routes need a connection.
- Google cost follows usage. Rate limits, debouncing, session tokens, field masks and quotas are the controls.
- Public terms of use and a privacy policy that refer to the Google Maps End User Additional Terms and the Google Privacy Policy are needed before launch ([OQ-005](../PRD.md#open-questions)).

Sources: [platform terms](https://cloud.google.com/maps-platform/terms), [Service Specific Terms](https://cloud.google.com/maps-platform/terms/maps-service-terms), [Routes API policies](https://developers.google.com/maps/documentation/routes/policies), [Places API policies](https://developers.google.com/maps/documentation/places/web-service/policies).
