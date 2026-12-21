# 0007: Version 1 is free

**Status:** Accepted on 2026-12-17 by the maintainer. Answers OQ-001. What it says about the cost of Google Maps was replaced by [ADR 0008](0008-geoapify-for-places-and-routes.md).

## Context

It was open whether Serisara is free, paid for by advertising, or sold. The answer decides what the stores need to know, what the privacy policy says, and how tightly paid map calls must be limited.

## Decision

Version 1 is free for everyone. It has no advertisements, no in-app purchases and no subscriptions.

## Alternatives

- **Advertising:** brings income only with many users, adds trackers to the app, and makes the privacy policy and the store forms longer.
- **Subscription or purchases:** needs store billing, receipts and support, before it is known which functions people value.

## Consequences

- There is no income to set against the cost of Google Maps. Five things control that cost: rate limits, daily limits per user, field masks, session tokens, and quotas with budget alerts in Google Cloud. Caching is not one of them, because Google's terms forbid it ([ADR 0006](0006-no-stored-google-content.md)).
- The daily limits per user are set so that a small number of users stays within Google's free monthly usage. The values are **Proposed** and configurable. They and the calculation are in the backend's `docs/PERFORMANCE.md`.
- Limits per user do not stop many accounts together. Only Google's own quotas per day do, so they must be set before the key is used.
- If the app becomes popular, people will reach the limits. Then the choice is to pay more, lower the limits, or revisit this decision.
- The app contains no text about prices, and store listings say "free, no ads".
- Vercel's Hobby plan is for personal, non-commercial use. **Open Question:** whether a free app without income qualifies. Until Vercel confirms it, the plan stays to use Pro.
- A later paid version needs a new ADR, new terms of use and new store forms.
