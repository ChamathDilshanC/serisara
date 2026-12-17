# Design system

No user interface exists. Part A is **Proposed** direction for the mobile app, not approved brand identity. Part B covers the developer-facing interface of the API.

## Part A: mobile app (Proposed)

### Principles

1. **The map leads.** Controls sit in a bottom sheet within thumb reach.
2. **Time first.** Arrival time and traffic delay are the most prominent values on a route.
3. **Honest data.** Show when a route was last updated, when traffic data is limited, and when the app is offline.
4. **Readable in three languages.** Layouts allow for longer Sinhala and Tamil text and taller line heights.

### Tokens

Implement as semantic NativeWind (Tailwind) tokens with light and dark values. Components use the role, never a raw colour. Final colour values are an **Open Question**; only their roles are defined.

| Role | Use |
| --- | --- |
| `background`, `surface`, `surface-raised` | Screen, card, sheet |
| `text`, `text-muted`, `text-inverse` | Content |
| `primary`, `on-primary` | Main action, selected route |
| `border`, `focus` | Dividers, focus ring |
| `success`, `warning`, `danger`, `info` | Feedback |
| `traffic-normal`, `traffic-slow`, `traffic-jam` | Route line: green, amber, red |

Traffic colour is always paired with text, such as the delay in minutes, because colour alone is not accessible.

| Scale | Values |
| --- | --- |
| Spacing | 4, 8, 12, 16, 24, 32, 48 |
| Radius | 8 (controls), 16 (cards), 24 (sheets), full (chips) |
| Type | 12 caption, 14 secondary, 16 body, 20 section, 24 title, 32 ETA |
| Elevation | none, card, sheet |
| Touch target | At least 48 × 48 dp |

The app is phone-first. Below 360 dp, route cards stack; on tablets, the sheet becomes a side panel.

Fonts must cover Latin, Sinhala and Tamil (Noto Sans families are a candidate). The choice is an **Open Question**.

### Navigation and screens

Tabs: Map, Discover, Trips, Profile.

| Screen | Content |
| --- | --- |
| Map home | Map, search bar, bottom sheet |
| Trip planner | Draggable stops, options, compute |
| Route result | Alternative cards with time, distance and delay; coloured line; steps |
| Place details | Photos, tips, reviews, add to trip |
| Discover | Categories, hidden places |
| Trips | Saved trips with offline state |
| Profile and sign-in | Language, theme, account |

### Components and states

Button, Card, Sheet, Chip, Skeleton, RouteCard, StopRow, PlaceCard, OfflineBanner, Toast.

| State | Rule |
| --- | --- |
| Loading | Skeleton in the shape of the content |
| Empty | One sentence and one action |
| Error | What happened and how to recover; offer retry only if it can help |
| Rate limited | "Try again in N seconds" from `Retry-After`; no automatic loop |
| Offline | Persistent banner; stale values show "last updated at" |
| Disabled | Visibly disabled, with the reason available |

Forms validate on blur and on submit, and keep the user's input after an error. Drag to reorder always has a non-drag alternative (move up, move down).

### Motion and accessibility

Motion lasts 150 to 300 ms and explains a change of state. With reduced motion enabled, replace movement with a fade. Target WCAG 2.2 AA contrast, support text scaling to 200 percent, label every icon button, and provide the route as a text step list as well as a map line.

### Consistency checklist

- [ ] Semantic tokens only, checked in light and dark
- [ ] All states designed
- [ ] Longest translation fits
- [ ] Touch targets and labels present
- [ ] Reduced motion respected

There is no Brand Book. Creating one needs an explicit request ([AGENTS.md](../AGENTS.md#brand-book-strictly-opt-in)).

## Part B: API interface conventions

Detailed behaviour belongs to the backend's API specification.

- JSON fields are `snake_case`, and units are in the name: `distance_m`, `duration_s`, `dwell_minutes`.
- Times are ISO 8601 with an offset. ETAs use Asia/Colombo.
- Enumerations from a provider keep upper case (`DRIVE`, `TRAFFIC_JAM`); our own labels are lower case (`fastest`).
- Errors use one shape and carry a stable machine-readable `type` and a `request_id` that a user can quote to support.
- User-facing text is the app's job. API `detail` strings are for developers and are in English.
