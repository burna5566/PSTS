# PSTS - PRESTECH Student Transparency System

Documentation-first foundation for the Larteh Presbyterian SHS Phase 1 MVP.

This repository starts with the documents needed to align product, school policy, technical design, operations, and rollout before implementation begins.

## Project Summary

PSTS is a Ghana-ready school operations and parent transparency platform designed for Larteh Presbyterian SHS under the 2026 Free SHS policy environment.

Phase 1 focuses on:

- role-based access for school staff and parents
- academic updates and parent ward visibility
- boarding and welfare transparency
- Free SHS compliant prospectus visibility
- voluntary payment support only
- offline-first operation for unstable network conditions

## Principles

- No collection of tuition, feeding, boarding, or any other government-covered core fees
- Only approved prospectus and voluntary contributions can appear in the system
- Parents see only their own ward's data
- School leadership has full audit visibility
- Teachers and welfare staff must be able to work offline
- One single app build (one APK) with role-based dashboards after login
- No direct student login in Phase 1

## Document Index

- [docs/01-product-charter.md](docs/01-product-charter.md)
- [docs/02-requirements.md](docs/02-requirements.md)
- [docs/03-role-permission-matrix.md](docs/03-role-permission-matrix.md)
- [docs/04-architecture.md](docs/04-architecture.md)
- [docs/05-data-model.md](docs/05-data-model.md)
- [docs/06-offline-sync.md](docs/06-offline-sync.md)
- [docs/07-free-shs-compliance-payments.md](docs/07-free-shs-compliance-payments.md)
- [docs/08-delivery-plan.md](docs/08-delivery-plan.md)
- [docs/09-wireframes.md](docs/09-wireframes.md)
- [docs/10-training-rollout.md](docs/10-training-rollout.md)
- [docs/11-risk-register.md](docs/11-risk-register.md)
- [docs/12-headmistress-meeting-pack.md](docs/12-headmistress-meeting-pack.md)
- [docs/13-open-questions.md](docs/13-open-questions.md)
- [docs/14-enrollment-identity-flow.md](docs/14-enrollment-identity-flow.md)
- [docs/15-tech-stack-advice.md](docs/15-tech-stack-advice.md)
- [docs/16-role-class-ownership-signoff.md](docs/16-role-class-ownership-signoff.md)
- [docs/17-larteh-handover-script.md](docs/17-larteh-handover-script.md)
- [docs/decisions/ADR-001-platform-stack.md](docs/decisions/ADR-001-platform-stack.md)

## Recommended Next Implementation Order

1. Approve the document pack.
2. Finalize and sign off exact user roles and class ownership rules with the school using [docs/16-role-class-ownership-signoff.md](docs/16-role-class-ownership-signoff.md).
3. Create the Supabase project and baseline schema.
4. Scaffold the Flutter app with role-aware navigation.
5. Build Sprint 1 auth and RBAC first.

## Supabase Migrations

- [supabase/migrations/0001_initial_schema.sql](supabase/migrations/0001_initial_schema.sql)
- [supabase/migrations/0002_rls_and_policies.sql](supabase/migrations/0002_rls_and_policies.sql)
- [supabase/migrations/0003_security_hardening.sql](supabase/migrations/0003_security_hardening.sql)

Security note: apply all migrations in order. The hardening migration remediates critical access-control and governance gaps identified during review.

## Phase 1 Environment Setup

Current default profile is development-testing only.

- paid SMS is disabled
- live MoMo charging is disabled
- mock payment and mock SMS flows are enabled
- Supabase sandbox development is supported

Minimum tools:

- Flutter 3.41+
- Dart 3.11+
- Node.js 20+
- Docker Desktop / Docker Engine

Quick start:

1. Run the local environment check script:

```bash
./scripts/phase1_env_check.sh
```

2. Create local environment file from template:

```bash
cp .env.example .env
```

Confirm these values in `.env` for dev-test mode:

```dotenv
APP_ENV=development
PSTS_MODE=dev_test
ENABLE_SMS=false
ENABLE_MOMO=false
USE_MOCK_PAYMENTS=true
USE_MOCK_SMS=true
MTN_MOMO_ENV=sandbox
```

3. Authenticate and link Supabase CLI (via npx, no global install required):

```bash
npx --yes supabase@latest login
npx --yes supabase@latest link --project-ref <your-project-ref>
```

4. Push migrations in order:

```bash
npx --yes supabase@latest db push
```

5. Bootstrap first school admin (headmistress) in Supabase SQL editor:

```sql
select public.bootstrap_headmistress(
	p_school_name => 'Larteh Presbyterian SHS',
	p_full_name => 'Headmistress Name',
	p_phone => '+233XXXXXXXXX',
	p_email => 'headmistress@example.edu.gh'
);
```

6. Start Flutter Phase 1 app scaffolding (when app directory is added):

```bash
flutter create app
```

Optional helper: run a guided setup helper script before Supabase login.

```bash
./scripts/phase1_setup.sh
```
