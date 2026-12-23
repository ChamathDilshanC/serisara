# Brand guide

A short guide to the Serisara logo, colours and type. The maintainer chose the logo on 2026-12-21, and on 2026-12-23 the Material 3 look with Plus Jakarta Sans and Inter. The files are in [brand/](../brand).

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

Since 2026-12-23 the app and the website follow Material 3 ([ADR 0013](ADR/0013-material-3.md)). Their colour roles are made from the brand blue and have the same values in both: `scheme` in the app's `src/theme/tokens.js`, and `theme/scheme.ts` of the website, which also exposes them as CSS variables `--md-*`.

| Role | Value | Use |
| --- | --- | --- |
| Primary | `#1E5FBF` | The brand blue: filled buttons, links, selected states, focus rings |
| Primary container, on primary container | `#D8E2FF`, `#004494` | Avatars, icon circles, tonal highlights |
| Secondary container, on secondary container | `#DBE2F9`, `#3F4759` | Selected chips and the indicator of the navigation bar |
| Tertiary, tertiary container | `#146C3B`, `#A1F5B7` | Success and ratings |
| Error, error container | `#BA1A1A`, `#FFDAD6` | Errors and deleting |
| Surface | `#F9F9FF` | The background of the screens and pages |
| Surface containers, lowest to highest | `#FFFFFF`, `#F3F3FA`, `#EEEDF4`, `#E8E7EF`, `#E2E2E9` | Cards, panels, fields, sheets, the navigation bar |
| On surface, on surface variant | `#1A1B20`, `#44474F` | Text, and secondary text |
| Outline, outline variant | `#75777F`, `#C4C6D0` | Borders of buttons and fields, dividers |
| Inverse surface | `#2F3036` | The download band of the website |
| Stop red | `#E5383B` | The dot of the logo and the destination of a trip, nothing else |

The logo keeps its own colours: road black `#1B1B1B`, white and stop red.

Stop red has a contrast of 4.2 on white: enough for shapes, never for text. Primary reaches 6.1 on white, on surface variant 8.9 on the surface, error 6.2 and outline 4.3, which is enough for borders.

### Weather

The weather shows a flat colour behind it, with white text and dark panels (`rgba(9, 24, 48, 0.26)` with a white edge at 22 %):

| Weather | Colour |
| --- | --- |
| Clear, by day | `#1E5FBF` |
| Cloudy, fog | `#56616E` |
| Rain, showers, storms | `#364353` |
| Night | `#18285A` |

White text stays at 4.5 or more on each. Cards rest on Material 3's first level of elevation; there is no glass and no blur.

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
| `social-share.png` | Preview of a shared link, 1200 × 630: the logo and "Plan your trip around Sri Lanka, stop by stop." on the day sky |

Each PNG is drawn from the SVG of the same name. Change the SVG first, then draw the PNG again.
