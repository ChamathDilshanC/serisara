# Brand guide

A short guide to the Serisara logo, colours and type. The maintainer chose the logo on 2026-12-21. The files are in [brand/](../brand).

## The logo

The mark is an S drawn as a hill road with two hairpin bends. The red dot is the next stop.

![Serisara logo](../brand/logo/logo-light.svg)

| Version | Use it for | Files |
| --- | --- | --- |
| Logo: mark and name | The first choice wherever there is room | `brand/logo/logo-*.svg` |
| Mark | App icon, favicon, and where the name is already written nearby | `brand/logo/mark-*.svg` |
| Wordmark | Wide, low spaces. The dot of the i is red, because the mark is not beside it | `brand/logo/wordmark-*.svg` |

`-light` is for light backgrounds, `-dark` for dark ones. `-mono-black` and `-mono-white` are for print or engraving in one colour. All letters are outlines, so no file needs the font.

- **Clear space:** at least the width of the red dot on every side.
- **Smallest size:** logo 80 pixels wide, mark 16 pixels.
- **Backgrounds:** white, very light grey, or near-black. On a photo, put the logo on a plain panel.
- **Never** change the colours, stretch, tilt or outline the logo, add a shadow, or move the dot.

## Colours

The brand uses the colours of the app, so nothing new has to be learnt. The names of the tokens are those in the app's `src/theme/tokens.js`.

| Name | Value | Token | Use |
| --- | --- | --- | --- |
| Road black | `#1B1B1B` | `ink-strong` | Logo, titles, dark areas |
| White | `#FFFFFF` | `surface` | Background, logo on dark |
| Stop red | `#E5383B` | `accent` | The dot, and one small highlight per view |
| Soft grey | `#F6F6F6` | `surface-soft` | Panels |
| Text grey | `#6B6B6B` | `muted` | Secondary text on white |
| Hill sky | `#A9CBEA` | `sky-day` | Large calm areas, sparingly |

Stop red has a contrast of 4.2 on white and 4.1 on road black. That is enough for shapes and large text, not for body text. White on stop red is for large text only.

## Type

| Font | Use |
| --- | --- |
| Company | Titles and headings in Latin letters. One weight, so never make it bold or italic by software |
| Inter | Everything else |
| Fonts of the device | Sinhala and Tamil, because neither font above has these letters |

Company is a commercial font by SelarasWP. The maintainer confirmed a licence that allows embedding in the app and use on the web. The file is not free to pass on: keep it out of public repositories and downloads.

## Icons and images

| File in `brand/` | For |
| --- | --- |
| `icons/ios-icon-1024.png` | App icon, iOS. No transparency, iOS rounds the corners |
| `icons/adaptive-foreground-1024.png`, `icons/adaptive-background-1024.png`, `icons/adaptive-monochrome-1024.png` | Android adaptive icon and themed icon |
| `icons/play-store-512.png` | Google Play |
| `icons/splash-light-1024.png`, `icons/splash-dark-1024.png` | Splash screen on a light or dark background |
| `icons/favicon.ico`, `icons/favicon.svg`, `icons/favicon-*.png`, `icons/apple-touch-icon-180.png`, `icons/icon-*.png`, `icons/maskable-512.png` | Browsers and home screens |
| `social-share.png` | Preview of a shared link, 1200 × 630 |

Each PNG is drawn from the SVG of the same name. Change the SVG first, then draw the PNG again.
