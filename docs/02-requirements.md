# Requirements

## Functional Requirements

### FR-1 Authentication and Access

- users must authenticate with role-based access
- supported roles for Phase 1 are headmistress, finance admin, academic admin, welfare admin, teacher, and parent
- form master is a scoped capability under teacher role in Phase 1
- users must only see modules and records permitted by role
- sessions should continue in limited offline mode after prior successful login
- one app package must serve all roles with dynamic dashboard rendering after login
- students do not have direct login in Phase 1

### FR-1A Staff Verification and Delegation

- newly created staff accounts must default to pending verification
- headmistress is final verifier for all staff accounts
- delegated staff creation may be permitted, but activation requires headmistress verification
- verification records must store approver, timestamp, and actor metadata

### FR-1B Enrollment and Promotion Governance

- form masters can create student records only during admission windows and only for assigned forms
- annual promotion must be a bulk action by academic admin or headmistress
- post-promotion, class or form access must update automatically to remove previous form master access
- parent account access must be deactivated automatically when student status becomes transferred or inactive

### FR-2 Academic Operations

- teachers must record attendance per class and date
- teachers must enter SBA scores and comments
- academic admin must review academic submissions
- parents must view a simplified ward academic status summary

### FR-3 Parent Ward Hub

- parents must see only their linked ward or wards
- the hub must show a simple traffic-light status for academics and welfare
- the hub must display school-approved voice notes and summaries
- the hub must show last sync time for transparency
- parent onboarding must support invitation code flow sent to verified phone numbers

### FR-4 Boarding and Welfare

- welfare staff must log dorm inspections
- welfare staff must log feeding observations
- welfare staff must log basic health incidents and clinic referrals
- concern reports for bullying, harassment, or fighting must be captured and routed to welfare admin and headmistress
- concern reports must support anonymous submission mode in user-facing flows while preserving internal audit accountability

### FR-5 Communication

- staff must be able to send short school-approved updates to parents
- emergency broadcast messages must be available to the headmistress
- SMS alerts must be triggered for important ward status events, including illness and urgent welfare concerns
- notification delivery state must be tracked for queued, sent, and failed outcomes

### FR-6 Prospectus and Voluntary Contributions

- the system must display the approved GES harmonised prospectus items
- the system must prevent non-approved items from being published to parents
- the system must support voluntary contributions only after approval by the headmistress or delegated authority
- every contribution must have a status, receipt reference, and audit record

### FR-7 Exports and Reporting

- school admins must export attendance, SBA, voluntary contribution logs, feeding summaries, and audit logs
- exports should be spreadsheet-friendly for manual reporting workflows

### FR-8 Audit and Accountability

- enrollment and verification actions must be auditable with actor, device context where available, and time
- student creation, promotion, transfer, and deactivation must be traceable end to end
- parent invite generation and redemption must be auditable without storing plain invite codes

## Non-Functional Requirements

### NFR-1 Offline-First

- core staff workflows must function without active internet
- local writes must queue safely for later sync

### NFR-2 Security

- all server data access must be enforced through row-level security
- parents must never access another parent's ward records
- sensitive actions must be auditable

### NFR-3 Performance

- the app must remain usable on low-cost Android devices common in Ghana
- dashboard screens should load quickly over slow mobile data connections

### NFR-4 Usability

- workflows must be short and understandable for non-technical staff
- important statuses should use plain labels and color cues

### NFR-5 Compliance

- system workflows must comply with Free SHS policy boundaries
- core government-covered fees must not be collected in the app

## Acceptance Criteria by Sprint

### Sprint 1

- each test user can log in and sees only their allowed dashboard
- parents cannot access staff tools
- staff can use the app after connectivity drops if they already signed in

### Sprint 2

- teacher attendance and SBA entries appear in parent ward summaries after sync
- academic reminders and timetable display correctly

### Sprint 3

- feeding, dorm, and health logs sync correctly
- urgent health event sends or queues a parent alert
- anonymous concern report reaches the correct reviewers

### Sprint 4

- approved prospectus list is visible to parents
- voluntary payment records create receipts and audit entries
- export files are generated successfully
