# 0002: FastAPI on Vercel Functions

**Status:** Accepted. Nothing is deployed yet.

## Context

We need a thin backend that hides provider keys, verifies users, limits cost and publishes a typed contract for the app. One maintainer runs it.

## Decision

Use FastAPI on Python 3.12, hosted as a Vercel Function with Fluid compute in Singapore (`sin1`), next to the database and Redis. The service is stateless.

## Alternatives

- **Supabase Edge Functions:** one platform fewer, but Deno, and weaker tooling for this amount of logic.
- **A container host:** stable connections and no cold starts, at the cost of capacity management and an always-on bill.
- **Node.js on Vercel:** shares a language with the app, but FastAPI gives validation and OpenAPI from the same models.

## Consequences

- OpenAPI comes from the code, so the app's client can be generated.
- Shared state must live outside the process ([ADR 0005](0005-upstash-for-rate-limiting-and-cache.md)), and database connections must go through a pooler.
- Cold starts exist and must be measured.
- The Hobby plan is non-commercial. Production needs Pro.
