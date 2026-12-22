# Brand guide

A short guide to the Serisara logo, colours and type. The maintainer chose the logo on 2026-12-21 and approved the redesign with Montserrat and Inter on 2026-12-22. The files are in [brand/](../brand).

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

The brand uses the colours of the app, so nothing new has to be learnt. The names of the tokens are those in the app's `src/theme/tokens.js`.

| Name | Value | Token | Use |
| --- | --- | --- | --- |
| Road black | `#1B1B1B` | `ink-strong` | Logo, titles, dark buttons |
| Text | `#1F252B` | `ink` | Running text in the app |
| White | `#FFFFFF` | `surface` | Background, logo on dark |
| Stop red | `#E5383B` | `accent` | The dot, and one small highlight per view |
| Action blue | `#1E5FBF` | `action` | Links, selected states, focus rings |
| Mist | `#E6F0FA` | `mist` | The pale sky at the top of the screens |
| Soft blue grey | `#F2F6FA` | `surface-soft` | Panels |
| Line | `#D3DFEA` | `line` | Borders and dividers |
| Muted | `#56616B` | `muted` | Secondary text |
| Hill sky | `#A9CBEA` | `sky-day` | Large calm areas, sparingly |

Stop red has a contrast of 4.2 on white and 4.1 on road black. That is enough for shapes and large text, not for body text: never use it for text. White on stop red is for large text only. Action blue reaches 6.1 on white and muted 6.3.

### Skies and glass

The screens lie on a pale sky that fades to white (`#E6F0FA` → `#F4F8FC` → white; the welcome, sign-in and intro have a little more sky, from `#CFE3F7`). The weather has its own sky, from top to bottom:

| Weather | Colours | Use |
| --- | --- | --- |
| Clear | `#1257B4` → `#2B73CF` → `#4E8FDB` | Day, sunny or partly cloudy |
| Cloudy | `#44505F` → `#5F6C7A` → `#76828E` | Overcast and fog |
| Rain | `#1F2935` → `#364353` → `#4E5A68` | Rain, showers, storms |
| Night | `#0A1330` → `#18285A` → `#2E3F7A` | After sunset; also the download band of the website |

Panels on the light sky are frosted white glass (white at 72 % with a white edge); on the weather skies they are dark glass (`rgba(9, 24, 48, 0.26)` with a white edge at 22 %). On Android, where blur costs too much, the glass is the same colour without blur. White text stays at 4.5 or more on the middle colour of each sky. The one shadow is soft and blue: `0 12px 30px rgba(28, 58, 92, 0.12)`.

## Type

| Font | Weights | Use |
| --- | --- | --- |
| Montserrat | 600, 700 | Titles, headings and the name in the logo |
| Inter | 400, 500, 600 (700 on the web) | Everything else |
| Noto Sans Sinhala, Noto Sans Tamil | 400 to 700 | Sinhala and Tamil. They replace both fonts above in those languages, in the app and on the website |

All four fonts are from Google Fonts under the SIL Open Font License, so they can be bundled with the app and served by the website. Only the weights above are included.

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
