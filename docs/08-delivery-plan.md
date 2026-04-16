# Delivery Plan

## Timeline

Target Phase 1 MVP duration: 4 to 6 weeks.

## Sprint 1 - Auth and RBAC

### Scope

- Supabase auth setup
- user roles and school ownership model
- row-level security baseline
- Flutter app shell with role-based dashboards
- cached session support for limited offline access
- headmistress verification flow for all staff activation
- invitation code model for parent onboarding

### Deliverable

Test users can sign in and see only the modules allowed for their role.

Staff activation requires headmistress verification and parent invitation works in one app.

## Sprint 2 - Academic Basics and Parent Ward Hub

### Scope

- attendance entry workflow
- SBA entry workflow
- academic calendar and reminders
- timetable view
- parent ward hub summary with status indicators
- weekly summary and voice note visibility
- form master admission workflow for student creation in assigned forms

### Deliverable

Teacher updates are reflected in the parent ward hub after sync.

Parents can complete invite-link flow and view only linked wards.

## Sprint 3 - Boarding, Welfare, and Safeguarding Lite

### Scope

- dorm inspection logs
- feeding observation logs
- basic health incident records and alerts
- chaplain voice notes
- anonymous concern report flow

### Deliverable

Welfare and dorm issues can be recorded and surfaced to the right parent and admin audience.

## Sprint 4 - Compliance Finance Lite, Exports, and Deployment

### Scope

- approved prospectus display
- voluntary contribution workflow with receipt records
- headmistress emergency broadcast
- spreadsheet exports
- Android APK packaging and pilot testing
- launch training and support materials
- end-of-year bulk promotion action for academic admin and headmistress

### Deliverable

Pilot-ready release deployed to Larteh with controlled voluntary payments and admin exports.

## Milestones

1. Requirements sign-off
2. Schema and RLS sign-off
3. Design sign-off for role dashboards
4. Pilot UAT with staff group
5. Production launch at school

## Definition of Done

- feature works on common Android hardware
- offline scenario tested where relevant
- permissions verified with test accounts
- audit logging included for sensitive actions
- user-facing copy reviewed for policy compliance
