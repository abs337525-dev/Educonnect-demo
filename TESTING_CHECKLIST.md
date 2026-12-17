# EduConnect test and release checklist

This checklist is the minimum validation plan before using EduConnect with real institutes or real student/guardian data.

## Current automated/static checks

- [x] The current `main` branch contains the PWA manifest and service-worker files.
- [x] The main HTML contains one inline JavaScript bundle; a JavaScript syntax parse completed successfully during the latest static review.
- [x] The browser bundle contains the student portal invite and redemption RPC calls.
- [x] No Supabase service-role key marker was found in the current browser HTML. Keep all service-role credentials server-side; the browser may use only the publishable/anon key with RLS.
- [ ] A real browser-based end-to-end run has not yet been completed.
- [ ] Authentication, email delivery, and student/parent/guardian flows have not yet been tested with dedicated test accounts.
- [ ] Tenant-isolation tests have not yet been completed.
- [ ] Payment checkout and server-side payment verification/webhooks are not implemented.

## Required test accounts and safe data

Use a dedicated test institute and fictional records only. Create separate accounts for:
- Institute owner/admin
- Staff member (if staff permissions are enabled)
- Student
- Parent
- Guardian
- Unauthenticated visitor

Do not use real student names, phone numbers, addresses, marks, fee details, or identity documents in test runs.

## Functional test plan

### Authentication and institute setup
- [ ] Sign up, sign in, sign out, and refresh a signed-in session.
- [ ] Verify an unauthenticated visitor cannot access private institute records.
- [ ] Create a test institute and confirm the owner sees only that institute's workspace.
- [ ] Verify a user with no membership cannot read or modify the institute's records.

### Institute data and role boundaries
- [ ] Create, edit, and delete fictional students, admissions, attendance, fee records, homework, notices, timetable entries, assessments, and results as permitted by the role.
- [ ] Verify staff permissions are narrower than owner/admin permissions wherever intended.
- [ ] Create two test institutes and confirm every list, detail view, and write operation is scoped to the active institute.
- [ ] Attempt cross-institute reads and writes using the second institute's IDs; they must be denied by database RLS, not merely hidden by the UI.

### Student / parent / guardian portal
- [ ] Admin creates a single-use invite for each relationship type.
- [ ] A student redeems a student invite and sees only their linked records.
- [ ] A parent can be linked to more than one fictional student where intended.
- [ ] Multiple guardians can be linked to the same fictional student where intended.
- [ ] A redeemed invite cannot be reused.
- [ ] An expired invite cannot be redeemed.
- [ ] A malformed token or unsupported relationship is rejected.
- [ ] A linked user cannot view another student's profile, attendance, fees, homework, notices, timetable, or results.
- [ ] Student accounts can read only `all` and student-targeted notices; parent/guardian accounts can read only `all` and parent-targeted notices; teacher-only notices remain private to institute staff.
- [ ] Review and apply `0002_notice_audience_rls.sql` through the normal database change process before relying on relationship-specific notice visibility.
- [ ] Removing a portal link immediately removes access on the next database request/session refresh.

### Courses and content access
- [ ] Published courses are visible to visitors only as intended.
- [ ] Preview lessons are visible without enrollment only where configured.
- [ ] Enrolled learners can access permitted lessons and progress records.
- [ ] A non-enrolled user cannot access paid/restricted lesson content by directly requesting its record.
- [ ] Do not treat a client-side order status as proof of payment.

### PWA and deployment
- [ ] Open the deployed URL on Android Chrome and confirm the app loads over HTTPS.
- [ ] Install from Chrome's browser menu and confirm standalone launch.
- [ ] Check refresh, offline fallback, and service-worker update behavior.
- [ ] Verify the manifest name, icons, theme color, and start URL.
- [ ] Confirm the deployed build corresponds to the intended `main` commit.

## Release blockers

Do not onboard real institutes or process real student data until:
1. The functional checks above pass, especially cross-tenant and portal-access tests.
2. Database policies and SECURITY DEFINER RPCs receive a security review; the current Supabase advisor has two warnings for the invite RPCs.
3. A real browser-based test run is completed and recorded.
4. Backups, recovery, privacy notice, retention/deletion process, and support ownership are defined.
5. Payment checkout is integrated only through a compliant provider with server-side webhook verification. Never mark an order paid from browser code.
6. Any institute-specific branded subdomain feature is implemented and tested; it is not currently available.

## Current status

The latest static syntax check passed. A policy review identified that the existing portal-notice SELECT rule does not distinguish student, parent, and guardian relationships. A proposed replacement is included in `0002_notice_audience_rls.sql`; it first drops the old broad portal policy because PostgreSQL combines permissive policies with OR. It uses the database's actual allowed audience values (`all`, `students`, `parents`, `teachers`) and has **not** been applied to the live database. Review and apply it through the normal migration process, then test each relationship with fictional accounts. This static review is not an end-to-end test and does not establish production readiness. Keep using fictional/demo data until the release blockers are cleared.
