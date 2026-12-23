# 0014: The brand palette on white

**Status:** Accepted on 2026-12-23. Implemented in `serisara-mobile` and `serisara-web`. Replaces the colour roles of [ADR 0013](0013-material-3.md), which were made from the blue `#1E5FBF`; the rest of that decision stands.

## Context

The maintainer chose a palette from Color Hunt, `#1B4EF5`, `#3874FF`, `#5996FF` and `#F4CEFF`, asked for the app to be white with these colours, and for buttons in `#2373F4`. White text on `#2373F4` reaches 4.35:1, below the 4.5:1 that WCAG AA asks of normal text, which the app's tests and the website's axe checks enforce.

## Decision

- Surfaces are white, with cool tints of the blue for containers.
- `primary` is `#1D6FF4`: the hue of `#2373F4`, darkened until white text reaches 4.53:1. The maintainer chose it over `#2373F4` and over the deep blue.
- The deep blue `#1B4EF5` is the text on blue containers and the second role, and the blossom `#F4CEFF`, with `#4A1460` text, marks chosen states.
- `#1D6FF4` reaches 4.5:1 as text only on white. The app keeps screens and sheets white; the website writes blue text in the deep blue.
- Stop red `#E5383B` and the logo's colours do not change.

## Alternatives

- **`#2373F4` as asked:** fails WCAG AA for the white text of every button.
- **The deep blue `#1B4EF5` for buttons:** passes easily (6.1), but is darker than the colour the maintainer asked for.
- **Keeping tinted screens and sheets:** blue text on them falls to 4.3:1.

## Consequences

- The app and the website share one set of colour roles again, now checked at 4.5:1 for every pair that carries text.
- The [Brand Book](../BRAND_BOOK.md), requested on the same day, describes the palette and its rules.
- Sign-in and the intro lose their tinted background, so all screens are white.
