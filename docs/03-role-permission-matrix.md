# Role Permission Matrix

## Roles

- headmistress
- finance_admin
- academic_admin
- welfare_admin
- teacher
- parent

## Role Notes

- form master is modeled as a scoped teacher assignment, not a separate global platform role in Phase 1
- HOD can be added as a delegated management capability in a future iteration without changing parent or student access rules
- final school-approved ownership decisions are recorded in `docs/16-role-class-ownership-signoff.md`

## Permission Table

| Capability | Headmistress | Finance Admin | Academic Admin | Welfare Admin | Teacher | Parent |
| --- | --- | --- | --- | --- | --- | --- |
| View all users | Yes | Limited | Limited | Limited | No | No |
| Create staff accounts | Yes | Delegated if permitted | Delegated if permitted | No | No | No |
| Verify staff accounts | Final approver | No | No | No | No | No |
| Manage role assignments | Yes | No | No | No | No | No |
| View all students | Yes | Limited | Yes | Yes | Class-only | Own ward only |
| Create students at admission | Yes | No | No | No | Form master scope only | No |
| Bulk promote students | Yes | No | Yes | No | No | No |
| Deactivate or transfer student | Yes | No | Yes | No | No | No |
| Record attendance | Optional | No | Review only | No | Yes | No |
| Record SBA | Optional | No | Review only | No | Yes | No |
| View academic analytics | Yes | No | Yes | Limited | Class-only | Own ward summary |
| Log dorm inspections | Yes | No | No | Yes | No | No |
| Log feeding observations | Yes | No | No | Yes | No | No |
| Log health incidents | Yes | No | No | Yes | Limited referral notes | Own ward alerts only |
| Create concern reports | Yes | No | No | Yes | Yes | No |
| Review concern reports | Yes | No | No | Yes | No | No |
| Publish voice notes | Yes | No | Limited | Yes | Limited | View only |
| Manage prospectus items | Approve | Draft/manage | No | No | No | View only |
| Approve voluntary contributions | Yes | Prepare only | No | No | No | Initiate or pay |
| View transactions | Yes | Yes | No | No | No | Own ward only |
| Broadcast emergency message | Yes | No | No | Limited if delegated | No | Receive only |
| Export reports | Yes | Yes | Yes | Yes | Limited class export | No |
| View audit logs | Yes | Limited finance scope | Limited academic scope | Limited welfare scope | No | No |

## Data Ownership Rules

- parents can only see records tied to their linked student records
- teachers can only create or edit records for classes and students assigned to them
- form master student creation is limited to assigned form during active admission period
- academic admin can review academic records across the school but should not manage finance workflows
- welfare admin can manage boarding, feeding, health, chaplain, and safeguarding records
- headmistress has full read access and approval authority

## Class Ownership Enforcement Rules

- `teacher_class_assignments` is the source of truth for class ownership and form master scope
- inactive or expired assignments must immediately block write operations
- student promotion is an admin workflow and never a teacher-level action
- transferred or inactive students must no longer appear in active class write workflows

## Policy Notes

- finance workflows must be restricted to approved voluntary items only
- any future PTA or alumni contribution type must have an approval flag and approval metadata
- anonymous safeguarding reports must still preserve internal accountability through audit records
