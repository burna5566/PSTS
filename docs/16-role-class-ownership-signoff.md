# PSTS Phase 1

## Role and Class Ownership Sign-Off

<p align="center">
	<img src="../assets/school-logo.png" alt="Larteh Presbyterian SHS Logo" width="150" />
</p>

<p align="center"><strong>Larteh Presbyterian SHS</strong></p>

School: Larteh Presbyterian SHS  
District: Akwapim North  
Document Version: 1.0  
Date: ____________________

---

## 1. Purpose

This sign-off document is the formal authority for:

- exact user roles used in Phase 1
- class and form ownership rules
- staff account creation and verification boundaries
- student admission, promotion, and deactivation responsibility

Implementation and rollout must not proceed until this document is approved by school leadership.

## 2. Final Phase 1 Roles

| Role | Core Responsibility | Can Create Accounts | Can Verify Staff | Can Create Students | Can Promote Students |
| --- | --- | --- | --- | --- | --- |
| Headmistress | Full school oversight and final approvals | Yes | Yes (final approver) | Yes | Yes |
| Finance Admin | Voluntary contribution and prospectus workflows | Delegated if approved | No | No | No |
| Academic Admin | Academic governance and promotion control | Delegated if approved | No | No | Yes |
| Welfare Admin | Boarding, feeding, health, and concern workflows | No | No | No | No |
| Teacher | Class operations for assigned classes | No | No | No | No |
| Teacher (Form Master scope) | Admission-period student creation for assigned form only | No | No | Yes (admission window only) | No |
| Parent | Ward visibility and approved voluntary contributions | No | No | No | No |

## 3. Staff Verification Rules

1. Every new staff account starts in pending state.
2. Only headmistress can mark staff as verified.
3. Unverified staff cannot access protected dashboards.
4. Verification must record verifier id and timestamp.

## 4. Class Ownership Rules

### 4.1 Source of Truth

- class and form ownership is controlled by teacher_class_assignments
- each assignment records teacher, class label, form level, academic year, active flag, and form master flag

### 4.2 Assignment Boundaries

1. Teachers can write attendance and SBA only for active assigned classes.
2. Form master is a scoped assignment, not a separate platform role.
3. Form masters can create students only during active admission windows.
4. Form masters cannot run promotion actions.

### 4.3 Year Transition

1. Academic admin or headmistress runs bulk promotion.
2. System updates student form level.
3. Class assignments are updated.
4. Previous class owners lose write access automatically.

### 4.4 Transfer and Deactivation

1. Academic admin or headmistress sets student status to transferred or inactive.
2. Parent links for that student are marked inactive.
3. Parent no longer sees new ward activity.

## 5. Delegation Policy (Select One)

- Option A: Only headmistress creates all staff accounts.
- Option B: Headmistress creates first-level admins, then delegated admin account creation is allowed, but headmistress verification remains mandatory.

Selected Option: ____________________

## 6. Required Data Before Go-Live

1. Official staff list with role mapping.
2. Teacher-to-class ownership list for current academic year.
3. Form master assignments by form.
4. Admission window dates.
5. Parent phone list for first invitation batch.

## 7. Validation Checklist (Must Pass)

1. Parent cannot read another parent's ward.
2. Teacher cannot write attendance for unassigned class.
3. Unverified staff cannot access protected role dashboard.
4. Form master cannot create students outside admission window.
5. Form master cannot run promotion action.
6. Academic admin can run bulk promotion.
7. Headmistress can verify staff accounts.
8. Transfer action removes parent active access.

---

## 8. Signatures

Headmistress Name: ________________________________  
Signature: _______________________________________  
Date: ____________________________________________

Academic Admin Name: _____________________________  
Signature: _______________________________________  
Date: ____________________________________________

Project Lead (PSTS) Name: ________________________  
Signature: _______________________________________  
Date: ____________________________________________

---

## 9. PDF Export Notes

- Keep this document as A4 portrait.
- Set print scale to fit width.
- Keep tables on one page where possible.
- Use the official logo file at `assets/school-logo.png`.
