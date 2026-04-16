# ADR-001 Platform Stack

## Status

Accepted for Phase 1 planning.

## Context

The product must launch with minimal cost, work in a low-connectivity Ghana school environment, and support both mobile-first operations and basic web administration.

## Decision

Use the following stack for the Phase 1 MVP:

- Flutter for the shared app codebase
- Supabase for auth, Postgres, storage, and row-level security
- Hive for local storage
- WorkManager for background sync
- MTN MoMo sandbox for voluntary contribution testing only
- SMS provider integration for alerts

## Rationale

- Flutter reduces delivery cost across Android and web
- Supabase provides a practical free-tier backend with strong RBAC capabilities through row-level security
- Hive and WorkManager support offline-first workflows needed for weak network areas
- MTN MoMo matches local payment behavior while still allowing a strict policy boundary

## Consequences

### Positive

- low operational cost for pilot
- fast MVP path
- straightforward RBAC architecture
- suitable for low-end Android deployment

### Negative

- mobile and web UX still require role-aware design discipline
- sync complexity must be handled carefully
- payment integrations may need phased rollout and support overhead

## Revisit Conditions

Revisit this decision if:

- the pilot expands to multiple schools quickly
- free-tier backend limits are reached
- the school requires advanced reporting or deep government integration
- offline sync requirements become more complex than the chosen stack comfortably supports
