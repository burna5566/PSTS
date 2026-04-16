# Enrollment and Identity Flow

## Objective

Define a secure, low-friction enrollment and account verification process using one shared app package for all user groups.

## Core Rules

- one single Flutter app and one APK for all users
- dashboards are role-based after login
- no direct student login in Phase 1
- final staff verification authority remains with headmistress
- form masters create students only during admission windows
- promotion is handled by academic admin or headmistress with bulk action

## Process Table

| Step | Owner | Action | Verification | Offline Behavior |
| --- | --- | --- | --- | --- |
| 1. Headmistress bootstrap | Headmistress | First account setup and role initialization | One-time code and verified contact | Cached session after first success |
| 2. Staff account creation | Headmistress then delegated admin | Create staff identity and scoped role | Account remains pending until headmistress verify action | Create and queue; activation applies on sync |
| 3. Student creation | Form master | Create student records for assigned form during admission period | RLS blocks out-of-scope forms | Full local queue and deferred sync |
| 4. Parent invite and linking | System plus parent | Send SMS code and link parent to ward in same app | Parent is restricted to own linked ward records | Parent can begin registration and finalize at sync |
| 5. Bulk promotion | Academic admin or headmistress | Promote form cohorts and rebind assignments | Access updates automatically by policy | Queued action with server validation on sync |
| 6. Transfer or deactivation | Headmistress or academic admin | Mark student inactive or transferred | Parent read access is revoked for inactive links | Supported with deferred sync and audit |

## Why This Model Fits Larteh

- simple distribution through one APK link
- low training burden because everyone uses one interface pattern
- stronger governance with headmistress as final verifier
- eliminates repeated yearly student recreation by form masters
- supports weak signal and power interruptions

## Required Audit Fields

- actor_user_id
- action
- target_entity and target_id
- previous_state_json
- new_state_json
- device_identifier when available
- created_at
