# 0010: Weather from MET Norway, through our backend

**Status:** Accepted on 2026-12-21 by the maintainer, who has read MET Norway's terms. Implemented in the backend and the app.

## Context

Travellers in Sri Lanka plan around rain. The app shall show the weather at a place, in lists, and at each stop of a route at the time of arrival. Version 1 is free ([ADR 0007](0007-free-app-for-v1.md)), so the source has to be free too, must allow commercial use later, and must allow storing answers.

## Decision

1. MET Norway is the only source. It needs no key, covers about 9 days, and its data has the licence CC BY 4.0.
2. The app asks our backend, never MET Norway. The backend sends the middle of an area of about 5 kilometres, and nothing about the user.
3. Rain is shown in millimetres with a word: light, moderate or heavy. There is no chance of rain, because MET Norway has none for Sri Lanka.
4. Weather is an extra. If it fails, places, lists and routes work without it.
5. The credit "MET Norway, CC BY 4.0, adapted" with links stands wherever a forecast is shown.
6. The icons are animations of Meteocons (MIT licence), drawn by Lottie. They stand still if the user has reduced motion.
7. A trip can start now, or at a time within the next nine days, so that the weather at its stops means something.

## Alternatives

- **Open-Meteo:** has a chance of rain, but its free plan excludes commercial use.
- **OpenWeather and similar:** need a key and mostly a payment card.
- **Asking from the app:** every phone would send its position and IP address to MET Norway, and nobody could keep its request limits.

## Consequences

- A contact address in the backend's configuration (`MET_NORWAY_CONTACT`) is required by the terms. Without it there is no weather.
- Lottie is a native library, so the app needs a new development build once.
- In the hill country the temperature can be off by a few degrees, because an area covers different heights.
- **Assumption:** the forecast is good enough for Sri Lanka. MET Norway's best models cover northern Europe only.
- **Not verified:** the animations on a phone.

Details of the service are in the backend's `docs/ADR/0005-met-norway-for-weather.md`.
