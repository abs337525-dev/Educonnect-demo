# EduConnect test and release checklist

This checklist is the minimum validation plan before using EduConnect with real institutes or real student/guardian data.

## Current automated/static checks

- [x] Expanded GitHub Actions static checks cover staged membership, composite-FK, logo-storage, and student-portal-branding guardrail markers; latest run passed: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50063443302.


- [x] All 18 public base tables have RLS enabled.
- [x] The main HTML contains one inline JavaScript bundle; a JavaScript syntax parse completed successfully during static review.
- [x] The browser bundle contains the student portal invite and redemption RPC calls.
- [x] No Supabase service-role key marker was found in the inspected browser HTML. Keep all service-role credentials server-side; the browser may use only the publishable/anon key with RLS.
- [x] Relationship-specific portal notice SELECT policy applied and verified in `pg_policies`; old broad portal policy removed.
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
- [x] Applied `0002_notice_audience_rls.sql`; verified the old broad portal policy is absent and the relationship-specific policy exists. Account-level behavior testing remains required.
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
1. Functional checks pass, especially cross-tenant and portal-access tests.
2. Database policies and SECURITY DEFINER RPCs receive a security review; the current Supabase advisor has two warnings for the invite RPCs.
3. A real browser-based test run is completed and recorded.
4. Backups, recovery, privacy notice, retention/deletion process, and support ownership are defined.
5. Payment checkout is integrated only through a compliant provider with server-side webhook verification. Never mark an order paid from browser code.
6. Any institute-specific branded subdomain feature is implemented and tested; it is not currently available.


### Read-only database audit (17 Dec 2026)

- [x] Inspected the live project's foreign-key and unique-constraint metadata without changing data or schema.
- [x] Confirmed the scoped parent tables used by migration 0004 have the required institute-scoped unique keys proposed by that migration (students, assessments, courses, course_orders, and course_lessons).
- [x] Confirmed the corresponding child tables currently retain their original single-column foreign keys; the composite constraints in migration 0004 are therefore still only proposed, not active.
- [x] Read-only row counts returned zero for students, attendance, fee_records, assessment_results, course_enrollments, course_orders, course_access_grants, course_lesson_progress, and student_portal_links. This means there are no live sample records with which to demonstrate cross-tenant isolation.
- [ ] No disposable Supabase project or separate authenticated owner/admin/student/parent test accounts are currently available in this workflow. Do not create fake accounts or records in the live project. Role-based API tests remain blocked until a dedicated test project and test identities are provided.
- [ ] The successful GitHub Actions workflow validates JavaScript syntax and static migration guardrails only; it does not execute SQL migrations, authenticate as different roles, or prove tenant isolation.

**Important:** The zero-row audit is not proof that cross-tenant access is secure. It only establishes that the inspected tables are empty at the time of the read-only check. Keep migrations 0003–0006 unapplied to the live project until they have passed on a disposable project.

## Current status

The notice audience policy correction has been applied and its metadata verified. This is not an end-to-end test and does not establish production readiness. Keep using fictional/demo data until the remaining release blockers are cleared.

### Membership role escalation regression tests

- [ ] As an institute admin, attempt to insert an `owner` membership for a second account; it must be denied.
- [ ] As an institute admin, attempt to promote a teacher to `admin` or `owner`; it must be denied.
- [ ] As an institute admin, attempt to demote or delete another admin membership; it must be denied.
- [ ] As an institute admin or owner, attempt to update or delete an existing owner membership; it must be denied by these policies.
- [ ] As an institute owner, add a teacher and promote a member to admin/owner as permitted by the product's policy.
- [ ] Attempt to delete any owner membership; it must be denied. Ownership transfer/removal is intentionally not supported by this migration.
- [ ] Repeat these tests through the Supabase Data API using separate authenticated test accounts, not only through the UI.

The proposed membership guard migration is staged but not applied. Run these tests against a disposable test project before applying it to the connected project.

### Cross-institute data integrity tests

- [ ] Attempt to attach a student from Institute A to attendance/fees/results/enrollment records belonging to Institute B; the API must reject it.
- [ ] Attempt to link a portal account to a student while supplying a different institute ID; the API must reject it.
- [ ] Verify course, lesson, order, grant, and progress records cannot cross institute boundaries.
- [ ] Test two institute memberships on one account; the workspace selector should switch only among the signed-in user's authorized memberships.

### Multi-institute workspace selector

- [ ] Sign in with an account that has exactly one institute membership; the selector should remain hidden.
- [ ] Sign in with an account that has two or more institute memberships; a workspace selector should appear in the header.
- [ ] Switch between institutes; verify the header, logo, role label, share link, dashboard counts, and all loaded records change to the selected institute.
- [ ] Open the app with `?institute=<slug>`; verify it selects only a workspace to which the signed-in user already belongs.
- [ ] Change the URL to another institute's slug; verify the app falls back to the user's first authorized membership and does not grant access.
- [ ] Confirm a user with no staff membership still sees only the Student / Parent portal.

### Composite foreign-key migration validation

- [ ] Apply `0004_cross_institute_composite_foreign_keys.sql` on a disposable Supabase project with representative records.
- [ ] Confirm valid same-institute student, course, lesson, assessment, order, and portal-link relationships still insert successfully.
- [ ] Attempt cross-institute student references in attendance, fees, results, enrollments, and portal links; each must fail at the database constraint.
- [ ] Attempt a lesson-progress row where the lesson belongs to a different course in the same institute; it must fail.
- [ ] Attempt cross-institute course/order references in access grants; each must fail.
- [ ] Verify nullable `course_access_grants.order_id` remains allowed when no order is associated.
- [ ] Delete a linked course order in the disposable project; verify only `order_id` becomes NULL on its access grant and `institute_id` remains intact.
- [ ] Delete a student/course/lesson in the disposable project and confirm the original CASCADE/RESTRICT behavior is preserved.
- [ ] Confirm existing single-column foreign keys and application queries continue to work.
- [ ] Check migration duration, locks, and rollback behavior before considering production application.



### Institute white-label branding

- [ ] Apply `0005_institute_logo_storage.sql` on a disposable Supabase project first.
- [ ] As an institute owner/admin, upload a PNG, JPG, and WebP logo under 2 MB; verify the image appears in the workspace header.
- [ ] Verify invalid MIME types and files over 2 MB are rejected before upload.
- [ ] Verify a teacher cannot upload, replace, or delete institute logos.
- [ ] Verify an owner/admin from Institute A cannot upload into Institute B's UUID folder.
- [ ] Set a brand colour and verify only the active institute workspace adopts it.
- [ ] Switch between two institute memberships and verify each workspace restores its own logo and colour.
- [ ] Verify public logo URLs display without exposing private course content.
- [ ] Confirm branding updates do not alter student, parent, or guardian data permissions.

The logo upload UI and per-institute primary colour are staged in the draft PR. The dedicated public logo bucket and owner/admin-only write policies are proposed in migration `0005_institute_logo_storage.sql`; this migration has not been applied to the connected project.

- [ ] Verify logo storage accepts only the exact object path `<institute-uuid>/logo.(png|jpg|webp)`; nested folders and extra path segments must be rejected.
- [ ] Verify the storage bucket enforces the 2 MiB limit and allowed MIME types independently of browser-side validation.
- [ ] Verify a signed-in teacher and a member of another institute cannot overwrite, move, or delete the logo object.
- [ ] Verify the portal branding RPC returns the `brand_color` field and a safe default is used when no valid six-digit hex colour is stored.



### Student and parent portal institute branding

- [ ] Apply `0006_student_portal_branding_rpc.sql` on a disposable Supabase project.
- [ ] Link a student account and a parent/guardian account; open the linked student's dashboard and verify institute name, logo, and primary brand colour appear.
- [ ] Link a second student from a different institute and verify its own branding appears after switching student dashboards.
- [ ] Call the branding RPC for an unlinked student ID and verify it returns no rows.
- [ ] Verify anon cannot execute the RPC and authenticated users cannot retrieve branding for unrelated students.
- [ ] Verify a linked account still cannot read institute membership or other institute administration records.


### Latest membership-policy and migration-history recheck

- [x] Re-read live `institute_memberships` policies: owner/admin INSERT, UPDATE and DELETE authorization remains broad; proposed migration 0003 has not been applied.
- [x] Confirmed live migration history ends at `notice_audience_relationship_rls`; proposed migrations 0003–0006 are not applied.
- [x] Confirmed `course_access_grants.order_id` is nullable, matching the intended optional order relationship in migration 0004.
- [x] Checked for existing Supabase development branches: none exist. No branch was created because branching may incur paid-plan/hourly costs and requires a safe test environment.
- [ ] Run migrations 0003–0006 on a disposable project/branch and execute authenticated role, tenant-isolation, storage and portal tests before any production migration.


### Logo storage SQL repair and parser test

- [x] Replaced malformed/duplicated draft SQL in `0005_institute_logo_storage.sql` with four clean policies and guarded UUID conversion.
- [x] Added a PostgreSQL grammar parse step for migrations 0003–0006 using `pglast` in GitHub Actions.
- [x] Added regression checks for exactly four storage policies, four safe UUID-cast fallbacks, and absence of the malformed fragment.
- [ ] Await the latest workflow result; SQL parsing is not database execution or authorization testing.
- [ ] Do not apply migration 0005 to the live project until the parser and disposable-project tests pass.


- [x] Latest GitHub Actions run #20 parsed migrations 0003–0006 and passed all static security guardrails, including owner-only admin-row changes and four exact logo filename checks: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50071127976.

### Latest draft validation and frontend review — 17 December 2026

- [x] Latest PR-head workflow run #24 completed successfully for commit `1ed2c2f76fc06d989b07fdccd6e4c7c4d00d162a`: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50077374558.
- [x] The run passed the configured static checks. Treat this as JavaScript syntax, PostgreSQL grammar parsing, and source-level guardrails only; it is not SQL execution, browser testing, or proof of authorization behavior.
- [x] Targeted frontend review confirmed that the shared `esc(value)` helper encodes ampersand, angle brackets, quotes, and apostrophes, and that reviewed database-derived text in student, fee, admissions, course, notice, assessment, and portal UI paths is escaped before HTML interpolation.
- [x] Workspace selector options use DOM-created option elements and `textContent`; portal brand colour is checked against a six-digit hex pattern before being applied.
- [ ] Complete a full review of every dynamic `innerHTML` interpolation and modal template. The targeted review is not a complete XSS audit.
- [ ] Replace remaining inline event-handler interpolation with event listeners/data attributes where practical; UUID-only values were observed in reviewed handlers, but this remains a hardening opportunity.
- [ ] Run real browser tests on Android Chrome for sign-up/sign-in/session refresh, institute switching, student/parent/guardian portal, course content access, branding upload, and mobile layout.
- [ ] Run authenticated owner/admin/student/parent/guardian and two-institute isolation tests against a disposable database before applying migrations 0003–0006 to the connected project.

**Release status:** PR #2 remains a draft and is not deployed to the live GitHub Pages app. The connected production database has not received migrations 0003–0006. Do not interpret the successful static workflow as approval to merge, deploy, or onboard real student data.


### New-institute and portal invitation routing — 17 December 2026

- [x] Source review confirmed the invitation URL uses the `portal_invite` query parameter and the portal redemption screen reads that same parameter.
- [x] Source review confirmed the `setup` screen exists and the no-membership branch now routes a new signed-in account there when it has no portal invitation or existing portal link.
- [x] Source review confirmed an account arriving with a portal invitation token or an existing student portal link is routed to the Student / Parent portal.
- [x] GitHub Actions static validation run #26 passed for the application-code commit `3ac67300d1cce7f75a3be8f3c9b106fb74e7a75a`: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50079543630. The later checklist-only commit `d7631615c8744535d3168bd03a631cab2c80124e` has not yet reported a separate workflow run.
- [ ] Browser-test a newly confirmed account with no memberships and verify it can create its first institute.
- [ ] Browser-test a fresh student/parent invitation and verify the token is prefilled and redemption succeeds.
- [ ] Browser-test an already-linked portal account with no institute membership and verify its linked student list loads.
- [ ] Confirm the live app remains unchanged until this draft PR is reviewed, approved, merged, and deployed.

**Scope note:** The routing fix is committed only to draft PR #2. The successful workflow checks JavaScript syntax, PostgreSQL grammar, and static guardrails; it does not run a browser or authenticate test users.

### Workspace deep-link selection fix — 17 December 2026

- [x] Fixed the workspace deep-link lookup so `?institute=<slug>` matches the signed-in user's authorized membership by institute slug; UUID membership IDs remain accepted for compatibility.
- [x] Confirmed the change is limited to selecting among memberships already returned for the authenticated user. The URL parameter does not grant membership or bypass database RLS.
- [ ] Re-run the PR-head static workflow for commit `bc6349edbad1e22ee57e8fb55d91d5cf197db941` and confirm JavaScript syntax validation passes.
- [ ] Browser-test two memberships on one account: open each institute slug directly, switch using the selector, refresh, and confirm the correct name/logo/colour/data remain selected.

**Scope:** This fix is staged in draft PR #2 only. It is not deployed to GitHub Pages and has not been browser-tested.
- [x] Added a CI source guard requiring institute deep-link selection to match a slug only inside the authenticated user's already-loaded membership list. This is a regression guard, not a substitute for browser or RLS tests.


### Trusted institute-logo URL rendering — 17 December 2026

- [x] Frontend review found that institute logo URLs from the database were escaped for HTML attributes but were not restricted to the project's own logo bucket.
- [x] Added `safeInstituteLogo()` to accept only HTTPS URLs whose origin is this Supabase project and whose path matches the expected institute UUID and `logo.(png|jpg|webp)` object.
- [x] Applied the same URL validation to the institute workspace header and the student/parent portal logo.
- [x] Added a GitHub Actions regression guard requiring the trusted-logo helper in both rendering paths.
- [ ] Confirm the new regression guard passes on the latest PR head.
- [ ] Browser-test existing institute logos, missing logos, malformed URLs, and valid uploaded PNG/JPG/WebP logos. This source-level check does not replace browser testing or storage-policy tests.


### Logo URL allowlist behavior tests — 17 December 2026

- [x] Logo URL validation now compares normalized HTTPS origins, rejects embedded URL credentials, and restricts the path to this project's institute logo bucket.
- [x] CI extracts the actual `safeInstituteLogo()` implementation from `index.html` and runs Node assertions for a valid cached PNG URL and rejected external-host, HTTP, credentialed, wrong-bucket, malformed-folder, unsupported-extension, and invalid-URL inputs.
- [ ] Confirm the latest GitHub Actions run passes both syntax and behavior tests.
- [ ] Browser-test real logo upload and display after migration 0005 is applied to a disposable test project; migration remains staged only.


### Final institute branding input validation — 17 December 2026

- [x] Tightened the logo path allowlist to require a structurally valid UUID (including version and variant positions), not merely 36 hexadecimal/hyphen characters.
- [x] Added a regression case for a 36-character malformed UUID-like folder name.
- [x] Branding form now rejects an institute name that is empty after trimming whitespace.
- [x] Latest PR-head workflow run #47 passed after the branding UUID/name validation update.


### Course sales readiness clarification — 17 December 2026

- [x] Course prices are explicitly labelled as display-only until checkout is integrated.
- [x] Course page warns that online checkout, verified payment webhooks and automatic paid-course access are not connected.
- [x] Course dashboard uses “Learners with active access” for the count of unique user accounts with a current, non-revoked grant; this is not a verified-payment count.
- [ ] Before enabling sales: implement provider checkout on a server-side trusted endpoint, verify signed payment webhooks, make fulfillment idempotent, and test refunds/charge failures before granting access.


### Latest PR-head validation — 17 December 2026

- [x] Latest PR-head commit `413897863ecc1d714c7ff3f9de91d446d9e01974` passed GitHub Actions run [#46](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50085337896).
- [x] Run #46 passed inline JavaScript syntax, extracted `safeInstituteLogo()` behavior assertions, PostgreSQL grammar parsing for migrations 0003–0006, and configured source-level guardrails.
- [ ] Continue to treat database execution, authenticated role/tenant-isolation checks, real logo upload, and browser end-to-end testing as outstanding; run #46 does not cover those behaviors.


### Documentation commit validation — 17 December 2026

- [x] Documentation-only commit `afeec8ac357586873f29aa54bb9d5f125a7eed04` passed GitHub Actions run [#47](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50085748001).
- [ ] Runtime validation remains outstanding: no disposable Supabase project, separate authenticated test identities, or browser end-to-end run is available in this workflow.
- [ ] Live `institute_memberships` role-escalation policies remain unchanged until migration 0003 is tested and deliberately applied. Do not onboard real institutes or real student data before this is resolved.


### Latest CI verification — 17 December 2026

- [x] Documentation commit `22289b2993d53722ae74072724aa2bfd3c6a83cc` passed GitHub Actions run [#48](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50085927376).
- [x] All steps in the `static-validation` job succeeded: JavaScript syntax, trusted institute-logo URL behavior assertions, PostgreSQL grammar parsing for migrations 0003–0006, and configured source-level security guardrails.
- [ ] This run did not execute migrations against PostgreSQL, authenticate as owner/admin/student/parent accounts, test tenant isolation, upload real logos, or run a browser end-to-end session.
- [ ] The live membership role-escalation policies remain unchanged; migration 0003 is staged only. Do not use real student data until the database and browser release blockers are cleared.


### Course access and database-version read-only audit — 17 December 2026

- [x] Read-only query confirmed the connected Supabase database runs PostgreSQL 17.12; migration 0004's column-list `ON DELETE SET NULL (order_id)` syntax is compatible with this engine version. This confirms version compatibility only, not successful execution of the migration.
- [x] Read-only inspection of live `pg_policies` found `course_access_grants` has a SELECT policy for institute staff or the matching learner, and no authenticated INSERT, UPDATE, or DELETE policy. Browser-side authenticated clients therefore cannot directly create or modify access grants through the current RLS policies.
- [x] Live `course_enrollments` INSERT policy is restricted to institute owners/admins and verifies that both the course and student belong to the supplied institute.
- [x] Live `course_lesson_progress` INSERT policy requires the signed-in user to have a current, non-revoked, non-expired course access grant and requires the lesson to belong to the same course and institute.
- [ ] Test these rules using separate authenticated accounts in a disposable project, including direct Data API attempts and storage signed-URL access. Policy metadata inspection is not a substitute for role-based execution tests.
- [ ] Keep paid course sales disabled until server-side checkout, signed webhook verification, idempotent grant fulfillment, and refund/charge-failure handling are implemented and tested.


### Latest PR-head CI verification — 17 December 2026

- [x] Commit `ae484077bee38f297a65fd381d8d7677792d9856` passed GitHub Actions run [#49](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50086206206).
- [x] The `static-validation` job completed successfully, including JavaScript syntax, actual logo URL helper behavior assertions, PostgreSQL grammar parsing for migrations 0003–0006, and configured source-level security guardrails.
- [ ] This run did not execute migrations, authenticate test users, test RLS behavior, or run the app in a browser.


### Student portal HTML-rendering hardening — 17 December 2026

- [x] Reviewed the portal invite, linked-student list, student dashboard, institute branding, attendance, fee and assessment render paths in the draft frontend.
- [x] Confirmed reviewed database-derived text values in these portal render paths are passed through the shared HTML escaping helper before insertion into HTML.
- [x] Added CI source guardrails for escaping the invitation token, linked student name, student name, institute name, logo URL, fee note, assessment title, marks and maximum marks.
- [ ] The CI guard checks expected source expressions only; it is not a complete XSS audit and does not test browser DOM behavior.
- [ ] Continue reviewing all dynamic HTML interpolation and replace inline event-handler interpolation with event listeners/data attributes where practical.
- [ ] Complete browser-based portal tests using fictional student, parent and guardian accounts before release.


### Institute dashboard HTML-rendering review — 17 December 2026

- [x] Reviewed remaining dashboard `innerHTML` render paths for notices, student lists, attendance, fee records, admission enquiries, course lists and course lesson management.
- [x] Confirmed reviewed database-derived display strings in those paths use the shared `esc()` helper before HTML interpolation. UUID values used in inline handlers are database UUID-typed identifiers; replacing inline handlers with event listeners remains a hardening opportunity.
- [x] Added CI source guardrails for representative escaped notice, student, guardian contact, attendance, fee, admission, course and lesson fields.
- [ ] The source guard checks expected escaping expressions, not every possible HTML sink or runtime DOM behavior; a full XSS audit and browser tests remain outstanding.
- [ ] Continue migrating inline `onclick` handlers to event listeners/data attributes and run browser-based functional tests before release.


### Live course-file storage policy audit — 17 December 2026

- [x] Read-only inspection confirmed `course-content` is a private bucket with a 100 MiB size limit and allowlisted MP4, PDF, JPEG, PNG and WebP MIME types.
- [x] Read-only policy inspection confirmed upload/update/delete for `course-content` require authenticated institute owner/admin/teacher membership and UUID-shaped institute/course folders.
- [x] Read-only inspection confirmed content SELECT is limited to institute staff or a signed-in user with a matching current, non-revoked, non-expired `course_access_grants` row for the institute/course encoded in the storage path.
- [x] Read-only inspection confirmed `course-thumbnails` is a separate public bucket with a 5 MiB limit and image MIME allowlist. Its public read policy is intentionally different from private lesson content.
- [ ] No storage objects or authenticated test users were used to prove these rules end-to-end. Test cross-institute reads, direct object access and signed URL behavior using a disposable project and fictional accounts.
- [ ] The planned `institute-logos` bucket is not present in the live project yet; it remains part of staged migration 0005.


### Live foreign-key delete-semantics comparison — 17 December 2026

- [x] Compared the live foreign-key delete rules for attendance, fee records, assessment results, course lessons, enrollments, orders, access grants and lesson progress with staged migration 0004.
- [x] Existing student/course/assessment child relationships use CASCADE, matching the staged composite constraints.
- [x] Existing course-order-to-course relationship uses RESTRICT, matching the staged composite constraint.
- [x] Existing access-grant-to-order relationship uses SET NULL; staged composite FK uses PostgreSQL 17's column-list form `ON DELETE SET NULL (order_id)` so the institute key is preserved.
- [x] Live membership policy inventory contains one SELECT policy and the three write policies replaced by migration 0003. No additional live membership write policy was found in this inspection.
- [ ] These are schema-metadata comparisons only. No migration was applied and no authenticated role/tenant behavior was executed.
- [ ] Apply migrations only on a disposable test project first; verify owner/admin/teacher role transitions, cross-institute foreign-key rejection and delete behavior with fictional test data before production.


### Course-file frontend safeguards review — 17 December 2026

- [x] Reviewed the course lesson upload path: files are placed under institute/course folders in the private `course-content` bucket.
- [x] Frontend checks the allowed MIME types (MP4, PDF, JPEG, PNG, WebP) and enforces a 100 MiB upload limit before upload. Server-side bucket limits and storage policies remain the actual security boundary.
- [x] Lesson content is opened using a short-lived 30-minute signed URL; external lesson links are opened only when HTTPS.
- [x] If lesson-row insertion fails after a successful file upload, frontend attempts to remove the uploaded object.
- [x] Added CI source guardrails for these course-file handling expectations.
- [ ] Client-side MIME checks are not authoritative. Verify bucket MIME/size enforcement, signed URL expiry, cross-institute access denial and orphan-file cleanup with real authenticated tests on a disposable project.

### Latest PR-head check — 17 December 2026

- [x] Draft PR head `5ea6495fcf117546a1e1377e4b66eded4c6bbed6` completed GitHub Actions run #62 successfully: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50089175194.
- [x] Run #62 passed the configured static-validation workflow.
- [ ] This workflow does not execute the staged SQL against a database, run authenticated role/tenant-isolation tests, or perform Android/browser end-to-end testing.
- [ ] PR #2 remains open and in draft; its changes are not deployed. Migrations 0003–0006 remain unapplied to the connected production database.
- [ ] Next release gate: obtain a disposable test Supabase project and run the migration + fictional-account test matrix before any production change.


### Latest PR-head static validation — 17 December 2026

- [x] Draft PR head `28db1ed5e286076bf39e056fdca2d34a812ca427` completed GitHub Actions run [#63](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50090400780) successfully.
- [x] All configured static-validation steps passed: inline JavaScript syntax, extracted trusted institute-logo URL behavior assertions, PostgreSQL grammar parsing for migrations 0003–0006, and configured source-level security guardrails.
- [ ] Run #63 does not execute migrations against PostgreSQL, authenticate owner/admin/student/parent/guardian accounts, test cross-institute isolation, or run Android/browser end-to-end tests.
- [ ] PR #2 remains draft and unmerged; migrations 0003–0006 remain unapplied to the connected production database. Continue to use fictional demo data only until the runtime release gates are completed.


### Follow-up verification — latest documentation commit — 17 December 2026

- [x] Documentation commit `f388900e8f6568853cef579bc9e104c92c885f92` passed GitHub Actions run [#64](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50090863108).
- [x] The `static-validation` job completed every configured step successfully: inline JavaScript syntax, trusted institute-logo URL allowlist behavior assertions, PostgreSQL grammar parsing for staged migrations 0003–0006, and configured source-level security guardrails.
- [ ] This is static validation only. It does not apply migrations, execute RLS policies as authenticated roles, test cross-institute data isolation, or launch Android/browser end-to-end tests.
- [ ] PR #2 is still open, draft, and unmerged. The connected production database still has the known membership role-escalation policy risk until migration 0003 is safely tested and deliberately applied.
- [ ] No disposable Supabase project/branch is available in the current workflow. Do not run staged migrations against production as a substitute for a test environment.


### Latest PR-head validation and role-test matrix — 17 December 2026

- [x] Draft PR head `69c47729cfd3e53812f74f64bc3441172c94e421` passed GitHub Actions run [#65](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50091003785).
- [x] Every configured static-validation step succeeded: inline JavaScript syntax, trusted logo URL behavior assertions, PostgreSQL grammar parsing for migrations 0003–0006, and source-level migration guardrails.
- [ ] Static validation is not runtime authorization evidence. The following role matrix must be executed against a disposable Supabase project with fictional accounts before production release:
  - [ ] Owner: can add/remove teacher and admin memberships; cannot accidentally delete/demote the last owner through ordinary membership writes.
  - [ ] Admin: can manage teacher memberships only; attempts to create/promote/delete an owner or admin membership are denied.
  - [ ] Teacher: cannot manage institute memberships or access another institute's records.
  - [ ] Student: can read only their linked profile and permitted student-facing records; cannot read another student's fees, attendance, marks, notices or course files.
  - [ ] Parent/guardian: can read only explicitly linked student records; test a guardian linked to multiple students and a parent linked to students across different institutes.
  - [ ] Unlinked authenticated account and anonymous visitor: cannot call the linked-student branding RPC for unrelated students or access private course content.
  - [ ] Cross-institute writes: attempt mismatched institute/student/course/lesson/order IDs and confirm composite constraints reject them.
  - [ ] Storage: verify logo writes are institute-scoped, course content is private, signed URLs expire, and unauthorized direct object reads fail.
- [ ] PR #2 remains draft and unmerged. Migrations 0003–0006 remain unapplied to the connected production database. No real student data should be entered until the role matrix and Android/browser E2E checks pass.


### Latest static validation and frontend event-handler inventory — 17 December 2026

- [x] Draft PR head `9f03a9b342ae96e93fe4b65d6b726063fab30a34` passed GitHub Actions run [#66](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50091153774).
- [x] All configured static-validation steps completed successfully.
- [x] Read-only source inventory of `index.html` found inline event-handler attributes / handler assignments across the app (31 matching source lines in this inventory). The count is a search inventory, not 31 confirmed vulnerabilities.
- [x] The reviewed dashboard render paths continue to use `esc()` for the displayed database-derived strings previously audited.
- [ ] Inline event handlers remain a maintainability and hardening concern. Migrate them incrementally to `addEventListener` and stable data attributes, then test modal, navigation, search, forms and portal actions in a real browser. Avoid a broad mechanical rewrite without browser tests.
- [ ] Dynamic HTML sinks still require full context-aware review; escaping text alone does not validate URLs, attributes, or event-handler contexts.
- [ ] PR #2 remains draft and unmerged; migrations 0003–0006 remain unapplied to production. Runtime role/tenant and Android/browser tests are still release blockers.


### Latest draft validation — 17 December 2026

- [x] Draft PR head `fcee29bcc2e75ac20d4e8bee77132732d6d7745f` passed GitHub Actions run [#67](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50091404659).
- [x] The `static-validation` job passed all configured steps: inline JavaScript syntax, trusted institute-logo URL behavior assertions, PostgreSQL grammar parsing for staged migrations 0003–0006, and configured source-level security guardrails.
- [ ] Run #67 is static validation only. It did not execute migrations against a database, authenticate as separate roles, test tenant isolation, or run Android/browser end-to-end flows.
- [ ] PR #2 remains open, draft and unmerged. Migrations 0003–0006 remain unapplied to the connected production database. Do not use real institute/student data until runtime security and browser tests pass.
