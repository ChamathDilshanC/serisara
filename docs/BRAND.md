# Brand guide

A short guide to the Serisara logo, colours and type. The maintainer chose the logo on 2026-12-21, and on 2026-12-23 the Material 3 look with Plus Jakarta Sans and Inter and the brand palette. The complete reference is the [Brand Book](BRAND_BOOK.md). The files are in [brand/](../brand).

## The logo

The mark is an S drawn as a hill road with two hairpin bends. The red dot is the next stop. The name is set in Montserrat Bold, tracked by −0.02 em, and stands beside the mark at its height.

![Serisara logo](../brand/logo/logo-light.svg)

| Version | Use it for | Files |
| --- | --- | --- |
| Logo: mark and name | The first choice wherever there is room | `brand/logo/logo-*.svg` |
| Mark | App icon, favicon, and where the name is already written nearby | `brand/logo/mark-*.svg` |
| Wordmark | Wide, low spaces. The dot of the i is red, because the mark is not beside it | `brand/logo/wordmark-*.svg` |

`-light` is for light backgrounds, `-dark` for dark ones. `-mono-black` and `-mono-white` are for print or engraving in one colour. All letters are outlines, so no file needs the font.

- **Clear space:** at least the width of the red dot on every side.
- **Smallest size:** logo 80 pixels wide, mark 16 pixels.
- **Backgrounds:** white, the light day sky (`#CFE3F7` to white), or near-black. On a photo or a strong sky, put the logo on a plain panel.
- **Never** change the colours, stretch, tilt or outline the logo, add a shadow, or move the dot.

## Colours

Since 2026-12-23 the app and the website use the brand palette on white ([ADR 0014](ADR/0014-brand-palette.md)): deep blue `#1B4EF5`, blue `#3874FF`, sky `#5996FF` and blossom `#F4CEFF`, with buttons in `#1D6FF4`. The [Brand Book](BRAND_BOOK.md) explains every colour and its rules. The colour roles follow Material 3 ([ADR 0013](ADR/0013-material-3.md)) and have the same values in both: `scheme` in the app's `src/theme/tokens.js`, and `theme/scheme.ts` of the website, which also exposes them as CSS variables `--md-*`.

![The palette](../brand/palette.svg)

| Role | Value | Use |
| --- | --- | --- |
| Primary | `#1D6FF4` | Filled buttons, links on white, selected fields. White on it 4.5 |
| Primary container, on primary container | `#DDE7FF`, `#1B4EF5` | Avatars, icon circles; the deep blue is also blue text on tints |
| Secondary container, on secondary container | `#F4CEFF`, `#4A1460` | Chosen chips and the indicator of the navigation bar |
| Tertiary, tertiary container | `#146C3B`, `#A1F5B7` | Success |
| Error, error container | `#BA1A1A`, `#FFDAD6` | Errors and deleting |
| Surface | `#FFFFFF` | Screens, sheets and pages |
| Surface containers, lowest to highest | `#FFFFFF`, `#F7F9FF`, `#F0F4FF`, `#E9EEFC`, `#E2E8F8` | Cards, rows, fields, the navigation bar |
| On surface, on surface variant | `#171B26`, `#454B5B` | Text, and secondary text |
| Outline, outline variant | `#737A8C`, `#C9D0E0` | Borders of buttons and fields, dividers |
| Inverse surface | `#2C3040` | The download band of the website |
| Stop red | `#E5383B` | The dot of the logo and the destination of a trip, nothing else |

The logo keeps its own colours: road black `#1B1B1B`, white and stop red.

`#1D6FF4` reaches 4.5:1 as text only on white, so blue text on a tint uses the deep blue. Stop red has 4.2 on white: enough for shapes, never for text. Secondary text reaches 8.7 on white and outline 4.3, which is enough for borders.

### Weather

The weather shows a flat colour behind it, with white text and dark panels (`rgba(9, 24, 48, 0.26)` with a white edge at 22 %):

| Weather | Colour |
| --- | --- |
| Clear, by day | `#1B4EF5` |
| Cloudy, fog | `#56616E` |
| Rain, showers, storms | `#364353` |
| Night | `#18285A` |

White text stays at 4.5 or more on each. There is no glass and no blur.

## Type

| Font | Weights | Use |
| --- | --- | --- |
| Plus Jakarta Sans | 600, 700 | Titles and headings |
| Inter | 400, 500, 600 (700 on the web) | Everything else |
| Noto Sans Sinhala, Noto Sans Tamil | 400 to 700 | Sinhala and Tamil. They replace both fonts above in those languages, in the app and on the website |
| Montserrat | 700 | Only in the outlines of the logo's name, never as running text |

All fonts are from Google Fonts under the SIL Open Font License, so they can be bundled with the app and served by the website. Only the weights above are included.

## Icons and images

| File in `brand/` | For |
| --- | --- |
| `icons/ios-icon-1024.png` | App icon, iOS. No transparency, iOS rounds the corners |
| `icons/adaptive-foreground-1024.png`, `icons/adaptive-background-1024.png`, `icons/adaptive-monochrome-1024.png` | Android adaptive icon and themed icon |
| `icons/play-store-512.png` | Google Play |
| `icons/splash-light-1024.png`, `icons/splash-dark-1024.png` | Splash screen on a light or dark background |
| `icons/favicon.ico`, `icons/favicon.svg`, `icons/favicon-*.png`, `icons/apple-touch-icon-180.png`, `icons/icon-*.png`, `icons/maskable-512.png` | Browsers and home screens |
| `palette.svg` | The colours of the palette with their values, for documents |
| `social-share.png` | Preview of a shared link, 1200 × 630: the logo and "Plan your trip around Sri Lanka, stop by stop." on the day sky |

Each PNG is drawn from the SVG of the same name. Change the SVG first, then draw the PNG again.
