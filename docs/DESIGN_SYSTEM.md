# Design system

The app's visual design, its tokens, components, states and accessibility rules are documented with the code, in `docs/DESIGN_SYSTEM.md` of [`serisara-mobile`](https://github.com/ChamathDilshanC/serisara-mobile). This page covers what both repositories share.

## Principles

1. **Time first.** Arrival time and travel time are the most prominent values on a route.
2. **Honest data.** Say that times are estimates without live traffic, show when the app is offline, and leave out a rating that does not exist.
3. **Readable in three languages.** Layouts allow for longer Sinhala and Tamil text and taller line heights.
4. **Colour is never the only signal.** Text or an icon always says the same.

Both follow Material 3 with the same colour roles and fonts ([ADR 0013](ADR/0013-material-3.md)): MUI on the website, React Native Paper in the app. The logo, the colour roles and the fonts are in the short [brand guide](BRAND.md). The [Brand Book](BRAND_BOOK.md), requested by the maintainer on 2026-12-23, is the complete reference; it changes only on an explicit request ([AGENTS.md](../AGENTS.md#brand-book-strictly-opt-in)).

## API interface conventions

Detailed behaviour belongs to the backend's API specification.

- JSON fields are `snake_case`, and units are in the name: `distance_m`, `duration_s`, `dwell_minutes`.
- Times are ISO 8601 with an offset. ETAs use Asia/Colombo.
- Travel modes are upper case (`DRIVE`, `TWO_WHEELER`); other labels are lower case (`popular`).
- Errors use one shape and carry a stable machine-readable `type` and a `request_id` that a user can quote to support.
- User-facing text is the app's job. API `detail` strings are for developers and are in English.
