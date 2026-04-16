# Risk Register

| ID | Risk | Impact | Likelihood | Mitigation |
| --- | --- | --- | --- | --- |
| R1 | Unclear school policy interpretation for voluntary items | High | Medium | Require headmistress approval workflow and keep item types explicit |
| R2 | Weak or unstable network prevents real-time use | High | High | Build offline-first queue and sync status from the start |
| R3 | Staff adoption is low due to workflow complexity | High | Medium | Keep forms short, dashboards role-specific, and training practical |
| R4 | Parent data linkage errors expose wrong ward information | Critical | Medium | Validate parent-student links before launch and restrict by RLS |
| R5 | Device limitations on low-cost Android phones | Medium | High | Optimize screens, reduce heavy media use, and test on target devices |
| R6 | Payment integration adds compliance or support burden | High | Medium | Limit scope to approved voluntary flows and launch payments last |
| R7 | Audio notes increase storage or playback failures | Medium | Medium | Use short clips, compressed formats, and fallback text summaries |
| R8 | Concern reports are mishandled or ignored | High | Medium | Route urgent reports to welfare admin and headmistress with audit trail |
| R9 | Scope grows beyond MVP before pilot launch | High | High | Enforce sprint scope and defer advanced modules |
| R10 | School expects full EMIS automation too early | Medium | Medium | Provide spreadsheet export only in Phase 1 and document limits |

## Top Pre-Implementation Decisions

1. Confirm exact school approval workflow for voluntary contribution types.
2. Confirm whether chaplain is a separate role or part of welfare admin for Phase 1.
3. Confirm parent authentication method: password, OTP, or hybrid.
4. Confirm whether one parent can link to multiple wards in the pilot.
5. Confirm the exact official prospectus source document for the school year.
