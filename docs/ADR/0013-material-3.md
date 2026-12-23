# 0013: Material 3 with MUI on the website and React Native Paper in the app

**Status:** Accepted on 2026-12-23. Implemented in `serisara-mobile` and `serisara-web`. Replaces the frosted glass and skies approved on 2026-12-22, and the UI library of [ADR 0012](0012-product-website.md). Its colour roles were replaced on the same day by [ADR 0014](0014-brand-palette.md).

## Context

The maintainer found that the fonts and the look of the app and the website did not feel like a professional product, and asked for well-matched, plain fonts and a modern UI with [MUI](https://mui.com/material-ui/). MUI renders HTML with Emotion, so it runs on the website but not in React Native.

## Decision

Both products follow **Material 3** with one set of colour roles, made from the brand blue `#1E5FBF`: the primary and its containers from that hue, secondary, error and the surfaces as a tonal spot, and tertiary from a green. Stop red `#E5383B` stays for the dot of the logo and the destination, never for text.

- **Website:** MUI 9 with Emotion replaces Tailwind CSS and shadcn/ui. The theme lives in `theme/`, and the colour roles are also CSS variables (`--md-*`), so server components use them without client code. The pages stay prerendered and complete without JavaScript; the questions keep the native `<details>`.
- **App:** React Native Paper 5 supplies the theme, the touchable with a ripple, the switch and the outlined text field. NativeWind stays for layout and tokens. Shared components are built on Paper's touchable, so they keep the accessibility roles that their tests check.
- **Fonts:** Plus Jakarta Sans (600, 700) for titles and Inter for text, with Noto Sans Sinhala and Noto Sans Tamil in those languages. Montserrat stays only in the outlines of the logo.

## Alternatives

- **MUI in both:** not possible in React Native. React Native Paper is the Material 3 library of the React Native community and uses the same colour roles.
- **Keep the glass and change only the fonts:** smaller, but the maintainer chose the Material 3 look.
- **Material 3 drawn with NativeWind alone:** no new library, but the theme, the ripple, the switch and the text field would be written and kept up by us.

## Consequences

- One look across the app, the website and the documents, with contrast checked by the tests of the app and axe on the website.
- The app drops `expo-blur`, and the website drops Tailwind CSS and shadcn/ui. The app's browser build needs `darkMode: 'class'` in Tailwind, because the app has a light theme only.
- All fonts are under the SIL Open Font License and are bundled with the app or served by the website.
- The pictures of the app on the website still show the glass design until they are taken again.
