# 0003: Supabase Postgres with PostGIS

**Status:** Accepted.

## Context

We need relational data (trips, stops, reviews), geographic queries ("near me", "along this route"), sign-in with email codes and Google, and photo storage.

## Decision

Use Supabase: Postgres with PostGIS `geography` columns and GiST indexes, Supabase Auth, and Storage. Row level security is enabled on every table. Schema changes are SQL migrations run by the Supabase CLI and stored in the backend repository.

## Alternatives

- **Firebase:** strong offline sync, but weak geographic and relational queries.
- **Managed Postgres plus a separate auth provider:** more control, and more parts to operate.

## Consequences

- The app may read its own rows directly under row level security. Anything that costs money or applies business rules goes through the API.
- The backend connects with a role that bypasses row level security, so it must check ownership itself.
- The backend verifies tokens with the project's public keys and never holds a signing secret. Projects must use asymmetric JWT signing keys.
- Serverless instances use the transaction pooler, which rules out cached prepared statements.
