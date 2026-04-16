# Offline and Sync Strategy

## Objective

Keep staff productive during power cuts, unstable signal, and intermittent mobile data while preserving data integrity.

## Offline-First Principles

- reads should use cached local data first where safe
- writes should be accepted locally and queued when the device is offline
- the UI must clearly show whether data is local-only, syncing, synced, or failed
- conflicts should be rare by design because ownership is narrow and forms are short

## Local Storage Plan

- Hive stores the authenticated session cache, reference data, and pending action queue
- locally cached sensitive records should be encrypted at rest using device-backed key material
- invite codes and credentials must never be stored in plaintext local logs
- each queued action should include:
  - local action id
  - entity type
  - intended operation
  - payload
  - actor id
  - created timestamp
  - retry count

## Sync Lifecycle

1. User submits a form.
2. App validates locally.
3. Record is written to local cache and queue.
4. UI shows pending sync state.
5. Background worker retries when connectivity returns.
6. Successful sync updates local state and audit metadata.
7. Failed sync remains visible for retry or support review.

## Conflict Approach

- use append-first patterns for logs and records where possible
- avoid collaborative editing of the same rich record in Phase 1
- for mutable records, prefer last approved server write with user-visible refresh
- if a conflict occurs, preserve the local draft and mark it for manual resolution

## Sync-Sensitive Data Types

### Safe for Queueing

- attendance submissions
- SBA submissions
- dorm inspections
- feeding observations
- health incident notes
- concern reports

### Require Careful Handling

- payment status updates
- approval actions
- prospectus changes
- role assignment changes

These records should rely on server confirmation before the UI shows them as final.

## Parent Transparency Rules

- parent views should display last sync timestamp
- urgent alerts may be queued if staff are offline, but the system should distinguish recorded time from sent time

## Failure Recovery

- retry with exponential backoff
- allow manual retry for stuck queue items
- keep a local error reason for support and debugging

## Device and PII Controls

- require device lock before app usage in staff onboarding guidance
- auto-redact sensitive values in client crash logs
- clear local session and queue data on explicit sign out or account deactivation
