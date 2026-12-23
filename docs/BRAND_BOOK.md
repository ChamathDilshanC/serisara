# Serisara Brand Book

The complete reference for how Serisara looks, reads and moves, in the app, on the website and in everything made about it. The maintainer asked for it on 2026-12-23, together with the palette it describes.

Everything in this book is **Implemented** as of 2026-12-23 unless a section says otherwise. The code is the final authority: the app's `src/theme/tokens.js`, the website's `theme/scheme.ts` and `theme/theme.ts`, and the files in [brand/](../brand). The short [brand guide](BRAND.md) lists the logo files; the design systems of the [app](https://github.com/ChamathDilshanC/serisara-mobile/blob/main/docs/DESIGN_SYSTEM.md) and of this repository ([DESIGN_SYSTEM.md](DESIGN_SYSTEM.md)) describe components in detail. This book changes only on an explicit request ([AGENTS.md](../AGENTS.md#brand-book-strictly-opt-in)).

**Contents:** [Brand](#1-the-brand) · [Logo](#2-logo) · [Colour](#3-colour) · [Type](#4-type) · [Shape and space](#5-shape-space-and-depth) · [Components](#6-components) · [Photography](#7-photography) · [Icons](#8-icons) · [Motion](#9-motion) · [Voice](#10-voice-and-tone) · [Accessibility](#11-accessibility) · [Applications](#12-applications) · [Do and don't](#13-do-and-dont) · [Changing the brand](#14-changing-the-brand)

## 1. The brand

Serisara is a travel guide and route planner for Sri Lanka. It plans trips with several stops and an estimated arrival time at each, shows the weather at the places and stops, finds lesser-known places from a curated local list, and hands the drive to Google Maps or Waze. It works in English, Sinhala and Tamil, and saved trips and guides work without a connection.

**The line:** *Plan your trip around Sri Lanka, stop by stop.* It heads the website and the image of shared links.

**What the brand should feel like:** calm, clear and trustworthy, like a friend who knows the roads. Four principles from the [design system](DESIGN_SYSTEM.md#principles) carry it:

1. **Time first.** Arrival and travel times are the most prominent values on a route.
2. **Honest data.** Times are estimates without live traffic, a missing rating stays missing, and the app says when it is offline.
3. **Readable in three languages.** Layouts leave room for longer Sinhala and Tamil text.
4. **Colour is never the only signal.** Text or an icon always says the same.

## 2. Logo

![Serisara logo](../brand/logo/logo-light.svg)

The mark is an S drawn as a hill road with two hairpin bends; the red dot is the next stop. The name is set in Montserrat Bold, tracked by −0.02 em, beside the mark at its height. The letters are outlines, so no file needs the font.

| Version | Use | Files |
| --- | --- | --- |
| Logo: mark and name | The first choice wherever there is room | `brand/logo/logo-light.svg`, `logo-dark.svg`, `logo-mono-black.svg`, `logo-mono-white.svg` |
| Mark | App icon, favicon, and where the name is written nearby | `brand/logo/mark-*.svg` |
| Wordmark | Wide, low spaces. The dot of the i is red, because the mark is not beside it | `brand/logo/wordmark-*.svg` |

- **Colours of the logo:** road black `#1B1B1B`, white and stop red `#E5383B`. The logo does not take the palette below.
- **Clear space:** at least the width of the red dot on every side.
- **Smallest size:** logo 80 pixels wide, mark 16 pixels.
- **Backgrounds:** white, the light day sky (`#CFE3F7` to white) or near-black. On a photo or a strong colour, put the logo on a plain panel.
- **Never** recolour, stretch, tilt or outline the logo, add a shadow or effect, move the dot, or set the name in another font.

## 3. Colour

![The palette: deep blue, blue, sky and blossom, then the button blue, ink, muted text, stop red and white](../brand/palette.svg)

### Brand colours

The maintainer chose these four on 2026-12-23 ([ADR 0014](ADR/0014-brand-palette.md)). They sit on white.

| Name | Value | Role | White text on it |
| --- | --- | --- | --- |
| Deep blue | `#1B4EF5` | Blue text on tinted surfaces, icons in containers, the second role, the sunny sky | 6.1: any text |
| Blue | `#3874FF` | Accents and pictures | 4.1: large text only |
| Sky | `#5996FF` | The light end of the photo placeholder. Decoration | 2.9: never text |
| Blossom | `#F4CEFF` | Chosen chips, segments and tabs, the active tab, highlight bands | Use `#4A1460` text: 9.7 |

### Button blue

Buttons, links on white and selected states use **`#1D6FF4`**. The maintainer first asked for `#2373F4`, but white text on it reaches only 4.35:1, below the 4.5:1 of WCAG AA. `#1D6FF4` has the same hue and reaches 4.53:1; the maintainer chose it.

`#1D6FF4` passes as **text** only on pure white (4.3 on the lightest tint). Therefore:

- In the app, screens and sheets are white, and tinted containers hold only dark text.
- On the website, blue text (links, outlined buttons, small headings) uses the deep blue `#1B4EF5`.

### Colour roles

Material 3 roles, the same in the app and on the website:

| Role | Value | Use |
| --- | --- | --- |
| Primary, on primary | `#1D6FF4`, `#FFFFFF` | Filled buttons, links on white, the active field |
| Primary container, on primary container | `#DDE7FF`, `#1B4EF5` | Icon circles, the avatar, step numbers (4.9) |
| Secondary | `#1B4EF5` | Numbers of the stops between start and end |
| Secondary container, on secondary container | `#F4CEFF`, `#4A1460` | Chosen chips, segments and the tab indicator (9.7) |
| Tertiary, its container | `#146C3B`, `#A1F5B7` | Success, an accepted code |
| Error, its container | `#BA1A1A`, `#FFDAD6` | Errors, deleting the account (6.5 on white) |
| Surface | `#FFFFFF` | Screens, sheets and pages |
| Surface containers | `#FFFFFF`, `#F7F9FF`, `#F0F4FF`, `#E9EEFC`, `#E2E8F8` | Cards, rows, the search bar, the navigation bar, loading shapes |
| On surface, on surface variant | `#171B26`, `#454B5B` | Text (17.2) and secondary text (8.7) |
| Outline, outline variant | `#737A8C`, `#C9D0E0` | Borders of outlined buttons and chips (4.3), dividers |
| Inverse surface | `#2C3040` | The download band of the website, snackbars |
| Stop red | `#E5383B` | The dot of the logo and the destination of a trip. Never text (4.2) |

### Weather colours

The weather screen and card fill with one colour per sky, with white text and dark panels (`rgba(9, 24, 48, 0.26)` with a white edge at 22 %):

| Sky | Colour |
| --- | --- |
| Clear or partly cloudy, by day | `#1B4EF5` |
| Cloudy, fog | `#56616E` |
| Rain, storms | `#364353` |
| Clear night | `#18285A` |

### Proportion

White carries most of every screen. Blue marks what can be done: one filled button per view, links, icons. Blossom marks what has been chosen, and only that. Stop red appears once, at the destination.

## 4. Type

| Font | Weights | Use |
| --- | --- | --- |
| Plus Jakarta Sans | 600, 700 | Titles and headings |
| Inter | 400, 500, 600 (700 on the website) | Everything else, numbers included |
| Noto Sans Sinhala, Noto Sans Tamil | 400 to 700 | The whole interface in Sinhala and Tamil, Latin letters included |
| Montserrat | 700 | Only in the outlines of the logo's name |

All are under the SIL Open Font License, bundled with the app and served by the website.

**App sizes** (size / line height in points), made smaller on the maintainer's request on 2026-12-23:

| Style | Size | Use |
| --- | --- | --- |
| Display | 56 / 64 | The temperature on the weather screen |
| Large | 34 / 42 | The temperature on a weather card |
| Title | 24 / 32 | Greeting, screen titles |
| Heading | 18 / 26 | Section headings, place names |
| Body, label | 15 / 24, 15 / 22 | Text and inputs, buttons and chips |
| Caption | 13 / 19 | Secondary facts |
| Small | 12 / 17 | Credits and hints |

**Website sizes:** headline 1 from 2.5 to 3.56 rem, headline 2 from 2 to 2.81 rem (both fluid), headings 1.375 and 1.125 rem, body 1 rem, small 0.875 rem, overline 0.8125 rem in capitals with 0.08 em spacing.

**Rules:** sentence case everywhere ("Plan a trip", not "Plan A Trip"); capitals only for the website's overlines; text scales with the system setting up to 1.3 without clipping; names wrap rather than being cut.

## 5. Shape, space and depth

| Scale | Values |
| --- | --- |
| Radius | 8 fields and chips, 12 panels, 16 cards, 24 place cards, 28 sheets, pill for buttons |
| Spacing | A 4-point grid: 4, 8, 12, 16, 24, 32, 48. Screen margin 24 |
| Touch target | At least 44 × 44 |
| Depth | Tonal: surfaces differ by tone, not by shadow. Only place cards, the weather card and the route summary carry the first level of elevation |

## 6. Components

| Component | Look |
| --- | --- |
| Button | A pill. Filled in `#1D6FF4` for the main action, outlined for the second, red only for deleting the account. Disabled buttons turn grey |
| Main action of a screen | In a bar at the bottom, within reach of the thumb: centred at its own width on Trips, across the width in the planner |
| Chip | Outlined; chosen, it turns blossom with a check mark |
| Place card | A morphing card in a row that moves by itself: at rest a full photo with name, district and kind, the photo's credit and three facts; opened, an article with a photo frame, the heart, a description and a full-width button. Built after the reading-morph-card of 21st.dev |
| Sheet | White, rounded 28 at the top, with a drag handle and a close button |
| Navigation bar | Light blue tint, the active tab in a blossom pill |
| Empty and error states | An icon in a circle, one sentence and at most one action, centred in the free space |

## 7. Photography

**Sources.** Our own photos, and since 2026-12-23 freely licensed photos from Wikimedia Commons ([ADR 0015](ADR/0015-place-photos-from-wikimedia-commons.md)), copied once into our storage. Never content from Google, never the reference screenshots in the design folders, and never photos whose licence is unclear.

**Choosing a photo.** The place itself, in daylight where possible, wide rather than close. JPEG at least 1,000 pixels wide; CC0, CC BY, CC BY-SA or public domain. No maps, logos, flags, plans, menus, tickets, selfies, hotels, resorts, restaurants or cafés as the subject. The photo import applies these rules; a person curating by hand applies the same.

**Credit.** Every photo that is not ours names its author and licence wherever it is shown: "Photo: Dulmini Balasooriya · CC BY-SA 4.0", linking to the file's page, which states the licence in full. On a photo, the credit stands in white on a dark shade.

**Without a photo.** A gradient from sky `#5996FF` to deep blue `#1B4EF5`, never a grey box or a stock picture.

**Text on photos.** Always on a shade (`rgba(12, 24, 40, 0.68)` or the card's gradient), so that white text keeps 4.5:1 on any photo.

## 8. Icons

- **App:** [Lucide](https://lucide.dev) (ISC licence), outlined, 2-point stroke, usually 20 points. In a circle, an icon takes the primary container and the deep blue.
- **Weather:** animated [Meteocons](https://github.com/basmilius/meteocons) (MIT licence) in the app; still icons in a browser.
- **Website:** the Material icons of MUI, in their outlined form where one exists.
- Every icon button has a name for screen readers. Icons are never the only carrier of meaning.

## 9. Motion

- 150 to 300 ms, only to explain a change. The place card morphs in 520 ms; the weather colour fades over 600 ms.
- Pressed elements show the Material 3 ripple.
- Four things move without end: the pulse of a loading shape, the large weather icon, the picture of the intro page in view, and the row of popular places at 26 points a second, which stops on touch, while a card is open and off screen.
- With reduced motion, or a screen reader running, nothing moves by itself and every change happens at once.

## 10. Voice and tone

*Guideline, drawn from the texts of the app as they are on 2026-12-23.*

Serisara speaks plainly, briefly and honestly, like a local who has driven the road.

| Do | Example from the app |
| --- | --- |
| Say what happens next | "Add at least two stops. The first is the start, the last is the destination." |
| Be honest about limits | "Estimate without live traffic" |
| Help when something fails, without blame | "Nothing there? Look in your spam folder." |
| Give numbers with units | "Try again in 12 s", "20 min · 13 km" |
| Address the traveller as "you" | "You can plan without an account. Sign in for routes and to save a trip." |

**Avoid** exclamation marks, hype ("best", "amazing", "ultimate"), promises the data cannot keep, technical words such as "API" or "server", and humour in error messages. Write sentence case and full sentences; keep buttons to a verb and an object ("Show route", "Save trip").

**Three languages.** Every text exists in English, Sinhala and Tamil, written for each language rather than translated word for word. Place names keep their local names. The Sinhala and Tamil texts await a review by native speakers (**Open Question**: who reviews them).

## 11. Accessibility

- Text reaches 4.5:1 against its background, icons and borders 3:1. The app's tests calculate every pair; the website runs axe on every page.
- Touch targets are at least 44 × 44; text scales up to 1.3 times.
- States are spoken: checked, selected, expanded, busy.
- Reduced motion is honoured everywhere.

## 12. Applications

| Where | Files |
| --- | --- |
| App icon: iOS, Android adaptive and themed, Google Play | `brand/icons/ios-icon-1024.png`, `adaptive-*.png`, `play-store-512.png` |
| Splash screen | `brand/icons/splash-light-1024.png`, `splash-dark-1024.png` |
| Browsers and home screens | `brand/icons/favicon.*`, `apple-touch-icon-180.png`, `icon-*.png`, `maskable-512.png` |
| Shared links | `brand/social-share.png`, 1200 × 630: the logo and the line on the day sky |
| Website | White page with tinted bands, the app in three phones in the hero, a blossom band for the languages, a dark band for the download |
| Palette | `brand/palette.svg` |

Each PNG is drawn from the SVG of the same name: change the SVG first, then draw the PNG again.

## 13. Do and don't

| Do | Don't |
| --- | --- |
| Use `#1D6FF4` for the one main button of a view | Use `#2373F4`, or blue for two competing buttons |
| Put blue text on white, or use the deep blue on tints | Put `#1D6FF4` text on a tinted surface |
| Mark a chosen state with blossom and a check mark | Use blossom as decoration or behind long text |
| Keep stop red for the logo's dot and the destination | Use red for anything else but errors |
| Credit every photo from Commons with author and licence | Show a photo without its credit, or one from Google |
| Leave room for Sinhala and Tamil | Cut text off or fix widths for English |
| Say "estimate" for travel times | Promise exact times or live traffic |

## 14. Changing the brand

| What | Where | Also update |
| --- | --- | --- |
| Colours | `src/theme/tokens.js` (app) and `theme/scheme.ts` (website), always together | The app's contrast tests, axe on the website, [BRAND.md](BRAND.md), an ADR |
| Type | `src/theme/tokens.js`, `theme/theme.ts` | The app's font scope, the design systems |
| Logo and icons | `brand/` | Every PNG drawn from it, the app's assets, the website's icons |
| This book | Only on the maintainer's explicit request | |
