# Tech Stack and Implementation Advice

## Final Phase 1 Stack

| Layer | Choice | Why It Fits Larteh |
| --- | --- | --- |
| App | Flutter single codebase | One APK distribution and role-based UX from one build |
| Backend | Supabase | Managed Postgres, auth, storage, and RLS in one platform |
| Database | PostgreSQL | Strong relational model for school, student, and audit data |
| Auth | Supabase Auth | Fast setup with secure tokens and user management |
| Access Control | Supabase RLS | Enforces parent and staff boundaries at data layer |
| Offline Cache | Hive | Lightweight local persistence for low-cost Android devices |
| Background Sync | WorkManager | Reliable deferred sync when connectivity returns |
| Payments | MTN MoMo API | Familiar local channel for approved voluntary flows only |
| SMS | BulkSMS Ghana or MTN SMS | Reliable parent communication for critical alerts |
| Web Access | Flutter web on Netlify or Vercel | Low-cost headmistress or admin browser access |

## Engineering Advice

1. Build one app with role feature flags, not separate binaries.
2. Treat RLS as the main security boundary and test it before UI polish.
3. Keep enrollment writes append-friendly to reduce sync conflicts.
4. Queue all offline writes with idempotency keys to avoid duplicates.
5. Keep forms short and operational, especially for teachers and welfare staff.

## Product Advice

1. Make verification and approval states visible on every relevant screen.
2. Show parents plain language labels for voluntary vs non-payable items.
3. Surface last sync and pending actions so users trust the app behavior.
4. Keep parent onboarding to phone and code only in pilot to reduce friction.
5. Add Twi-ready labels progressively, starting with onboarding and alerts.

## Operations Advice

1. Run a three-day pilot with a small staff cohort before full rollout.
2. Maintain a daily sync-failure review ritual in week one.
3. Track adoption by role rather than total installs.
4. Freeze scope during pilot and defer advanced modules until stability is proven.
5. Record every policy-sensitive change in audit logs and review weekly.

## Security and Compliance Advice

1. Never expose contribution items without explicit approval metadata.
2. Disable any language that implies payment of government-covered core fees.
3. Enforce parent-student linkage through join tables, not free text matching.
4. Require headmistress verification for all privileged staff activation.
5. Add alerting for unusual actions such as mass record edits outside approved workflows.
