# 0009: Map and navigation through Google Maps links

**Status:** Accepted on 2026-12-21 by the maintainer, implemented in the app.

## Context

Without Google Maps Platform ([ADR 0008](0008-geoapify-for-places-and-routes.md)) the app cannot use Google's map. Travellers still need a map, live traffic and turn-by-turn navigation on the road. Google Maps URLs open the Google Maps app or website, and need no key, no Google Cloud project and no payment.

## Decision

1. The app draws no map. The route screen shows distance, estimated times and stops as text.
2. Google Maps shows the map, live traffic and other routes, and navigates. Waze can be chosen for the destination. Both open through links, and only after a tap.
3. Links carry coordinates only. They never contain a Geoapify place ID, which Google does not know.
4. Trips with more than 5 stops can be opened in parts, because browsers on phones accept only 3 stops in between.

## Alternatives

- **A map in the app with tiles from Geoapify or OpenStreetMap:** possible later, but a native library, more credits and another credit line for something Google Maps already does well.
- **Google's Maps SDK:** needs a Google Cloud project with billing.

## Consequences

- One native library less, and no map key in the app.
- The times in Google Maps can differ from ours, because Google knows the live traffic.
- When a link is opened, Google or Waze receives the coordinates of the stops. The privacy policy says so.
- A person who has neither app sees the route in the browser.
- **Verified** on 2026-12-21 by the maintainer on an iPhone: the links open Google Maps. From Colombo to Kandy it offered two routes, by hand three, which is good enough. Android and trips with stops in between are **not verified**. The app's `docs/PHONE_TEST_PLAN.md` has the tests.

Source: [Google Maps URLs](https://developers.google.com/maps/documentation/urls/get-started).
