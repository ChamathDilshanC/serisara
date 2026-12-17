# Design system

The app's visual design, its tokens, components, states and accessibility rules are documented with the code, in `docs/DESIGN_SYSTEM.md` of [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile). This page covers what both repositories share.

## Principles

1. **Time first.** Arrival time and traffic delay are the most prominent values on a route.
2. **Honest data.** Show when traffic data is limited, when the app is offline, and leave out a rating that does not exist.
3. **Readable in three languages.** Layouts allow for longer Sinhala and Tamil text and taller line heights.
4. **Colour is never the only signal.** Traffic colours always come with text.

There is no Brand Book. Creating one needs an explicit request ([AGENTS.md](../AGENTS.md#brand-book-strictly-opt-in)).

## API interface conventions

Detailed behaviour belongs to the backend's API specification.

- JSON fields are `snake_case`, and units are in the name: `distance_m`, `duration_s`, `dwell_minutes`.
- Times are ISO 8601 with an offset. ETAs use Asia/Colombo.
- Enumerations from a provider keep upper case (`DRIVE`, `TRAFFIC_JAM`); our own labels are lower case (`fastest`).
- Errors use one shape and carry a stable machine-readable `type` and a `request_id` that a user can quote to support.
- User-facing text is the app's job. API `detail` strings are for developers and are in English.
