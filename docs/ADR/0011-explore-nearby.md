# 0011: Explore nearby with our own places first

**Status:** Accepted on 2026-12-21 by the maintainer, implemented in the backend and the app.

## Context

People want to see what is around them or around a town they will visit, not only search by name. Our own places are few so far. Geoapify ([ADR 0008](0008-geoapify-for-places-and-routes.md)) knows many more from OpenStreetMap, but its free plan has 3,000 credits a day for all users together, and one search costs 3 to 6.

## Decision

1. The app gets a fifth tab, Explore: an area, a distance of 5, 10, 25 or 50 kilometres, a kind of place, and an order.
2. **Our own places always stand first**, under their own heading. Those of Geoapify follow under "More places" with its credit. This includes waterfalls, which the maintainer first wanted from our own places only and then allowed from both.
3. Guests see our own places only, because every credit belongs to a signed-in user.
4. If the credits are used up or Geoapify is down, our own places remain, with a sentence that says why there are no others.
5. The backend rounds the centre to about 1 kilometre and keeps an answer for 30 days, so neighbours share it.
6. The app keeps the last answer on the device for use without a connection, and deletes it when the user signs out.
7. There is still no map in the app ([ADR 0009](0009-map-and-navigation-through-links.md)). Google Maps opens the area through a link with its position.

## Alternatives

- **Only our own places:** no cost, but an almost empty screen in most of the country.
- **Copying OpenStreetMap into our database:** no credits, but its licence asks for sharing the combined database under the same terms.
- **Google Places:** needs billing, and its content must not be stored.

## Consequences

- In "All", temples come from our own places only, because the provider knows thousands. **The Temple of the Tooth and other famous temples have to be added as places of our own.** The first 32 places followed on 2026-12-21.
- Quality depends on OpenStreetMap. Entries without a name, statues and duplicates are left out.
- A user has credits for about 50 new searches a day, less what routes and place search use.
- **Not verified:** the screen on a phone, and a search on the hosted API as a signed-in user.

Details of the service are in the backend's `docs/ADR/0006-explore-places-around-a-point.md`.
