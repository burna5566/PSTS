# Architecture

## Target Stack

- Frontend app: Flutter single codebase and single app package model for all roles
- Backend: Supabase
- Database: PostgreSQL via Supabase
- Auth: Supabase Auth
- File and audio storage: Supabase Storage
- Local offline data: Hive
- Background sync: WorkManager
- Web hosting: Netlify or Vercel for admin-facing web build
- SMS: BulkSMS Ghana or MTN messaging integration
- Payments: MTN MoMo API sandbox first, production later

## Single App Strategy

- distribute one APK for pilot users through school-approved channels
- role-aware dashboards are resolved after authentication
- security is enforced server-side through RLS, not only hidden UI
- no separate parent or teacher app is required in Phase 1

## High-Level Architecture

1. Staff and parents use the same Flutter app build.
2. The app stores a local cache and offline action queue in Hive.
3. When connectivity is available, sync workers push queued actions to Supabase.
4. Supabase enforces RBAC through row-level security policies.
5. Storage is used for receipts, exports, and voice notes.
6. Event hooks or server-side functions can trigger SMS notifications and audit processing.

## Identity and Enrollment Flow

1. Headmistress is bootstrapped as first verified account.
2. Staff records are created by permitted actors, but remain pending until headmistress verification.
3. Form masters create student records during admission periods for assigned forms only.
4. Parents receive invitation codes and link to wards in the same app.
5. Academic admin or headmistress performs bulk promotion at year transition.
6. Transfer or deactivation actions revoke parent visibility for inactive ward links.

## Module Boundaries

### Mobile or App Layer

- authentication and session handling
- role-aware navigation
- attendance and SBA forms
- ward hub and parent summaries
- welfare logging forms
- prospectus and contribution views
- offline queue and sync status UI

### Backend Layer

- relational school data model
- row-level security
- approval workflows
- audit trail persistence
- notification orchestration
- reporting and export generation

## Deployment Model

- one Supabase project for the Larteh pilot
- one production mobile app build for staff and parents with role-based UX
- one lightweight web dashboard build for headmistress and admin use on laptop or tablet

## Security Model

- all app data access goes through authenticated Supabase requests
- row-level security is the main enforcement boundary
- no client-only trust for role restrictions
- approval and financial actions require audit metadata

## Observability

- sync failures must be logged locally and server-side where possible
- audit logs should capture actor, action, record type, record id, timestamp, and result
- notification delivery state should be stored for traceability
- notification outbox records should include queued, retry, sent, and failed transitions

## Scaling Path

- Phase 1 supports one pilot school
- future multi-school scaling should introduce tenant-safe school partitioning and admin tooling
- future analytics and advanced modules should build on the existing student, staff, welfare, and transaction foundations rather than replacing them
