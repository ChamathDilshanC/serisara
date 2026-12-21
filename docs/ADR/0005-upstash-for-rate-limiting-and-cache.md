# 0005: Upstash Redis for rate limiting and cache

**Status:** Accepted. Caching provider calls, one of its reasons, was given up in [ADR 0006](0006-no-stored-google-content.md) and is back since [ADR 0008](0008-geoapify-for-places-and-routes.md). Redis holds rate limits, the daily credit budget, idempotency records, and caches of nearby curated places and provider answers.

## Context

Vercel runs many short-lived instances. In-memory counters and caches would give each instance its own view, so limits would not hold and paid calls would repeat.

## Decision

Use Upstash Redis in Singapore for both, through `upstash-redis` and `upstash-ratelimit`. They speak HTTP, so instances hold no TCP connections.

## Alternatives

- **In-memory:** free and fast, but incorrect with more than one instance.
- **Postgres counters:** no new service, but adds writes and latency to every request.
- **Redis over TCP:** lower latency per command, but connection churn from serverless instances.

## Consequences

- Each limited request adds a network round trip, so region placement matters.
- The service must define what happens when Redis is down. That rule is an ADR in the backend repository.
- Local development needs an Upstash database or an HTTP proxy in front of a local Redis.
