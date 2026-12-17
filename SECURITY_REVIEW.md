# EduConnect security review — 17 December 2026

## Scope

Read-only review of the connected Supabase project's public-schema RLS metadata, selected policies, portal invite RPC definitions, notice audience constraint, and current browser application source. One targeted notice-policy migration was subsequently applied and verified.

This is not a penetration test or a substitute for an independent security review.

## Latest live metadata check — 17 December 2026

A fresh read-only check of the connected project confirmed:
- 18 public base tables; RLS is enabled on all 18.
- 70 public-schema RLS policies were listed at the time of the check.
- The two policies available to the `anon` role are SELECT-only: published courses and preview lessons belonging to published courses. No anonymous write policy was found in this policy listing.
- The table listing returned zero rows for each of the 18 public tables at the time checked. This indicates the demo database was empty at that moment; it is not proof that future writes or access paths are safe.
- Security Advisor reports three WARN findings: the two invite SECURITY DEFINER RPC warnings described above, plus leaked-password protection disabled.

These are metadata/configuration checks only. They do not prove tenant isolation or portal visibility behavior for authenticated accounts.


## Positive findings

- Row Level Security is enabled on all 18 public base tables in the inspected project.
- The two student-portal invite RPCs are callable by `authenticated`, not `anon`.
- Both invite RPCs use `SECURITY DEFINER` with an empty `search_path`, and their function bodies qualify referenced schemas.
- Invite creation checks the signed-in user and verifies owner/admin role for the student's institute.
- Invite redemption checks authentication, token length, allowed relationship values, expiry and prior redemption; it locks the matching invite row before redeeming it.
- The browser bundle uses the Supabase publishable key pattern; no service-role key was detected in the inspected HTML.

## Finding fixed: portal notice audience was not relationship-specific

The old policy `linked users read published notices` allowed any linked portal account to read published notices addressed to `all`, `students`, or `parents`, without comparing audience with the portal relationship.

The database constraint permits exactly `all`, `students`, `parents`, and `teachers`. The migration `0002_notice_audience_rls.sql`:
- drops the old broad portal SELECT policy;
- allows student links to read `all` and `students` notices;
- allows parent/guardian links to read `all` and `parents` notices;
- leaves teacher notice access to the separate staff policy.

**Status: applied to the connected Supabase project and verified.** A fresh `pg_policies` query confirmed the old broad policy is absent and the relationship-specific policy is present. Staff SELECT policy remains present. This verifies policy metadata, not the behavior using actual signed-in student/parent accounts.

## Remaining warnings and limitations

- Supabase Security Advisor currently reports three WARN findings: two because authenticated users can execute the SECURITY DEFINER invite RPCs, and one because leaked-password protection is disabled. The RPC warnings are intentional for the invite flow; the functions have authentication/authorization checks and a hardened empty search path, but the warnings remain and should be tracked. Enable leaked-password protection in Supabase Auth password/security settings before production use.
- No real browser-based E2E tests were run.
- No two-tenant adversarial test was run using separate authenticated accounts.
- No live test verified student, parent, and guardian data visibility.
- Payment checkout/webhook verification and branded institute subdomains remain unimplemented.

## Required before real student data

1. Create dedicated fictional test accounts and test student, parent, and guardian visibility.
2. Test two institutes with separate accounts and attempt cross-institute reads/writes; verify denial at the database layer.
3. Review all RLS policy expressions and SECURITY DEFINER RPCs with a qualified reviewer.
4. Complete browser E2E tests, backups/recovery, privacy notice, data retention/deletion process, and incident response ownership.

Until these steps are complete, keep the app in demo mode and use fictional records only.

## Additional exposure checks — 17 December 2026

- Checked all functions in the exposed `public` schema: no function was executable by the `anon` role at the time of the check.
- Checked the two portal invitation RPC ACLs directly: both are executable by `authenticated`, not `anon`; their ACLs do not grant execution to `PUBLIC`.
- Checked `public` and `private` schemas for ordinary views: none were returned.
- A static scan of the current frontend found no use of `user_metadata` or `raw_user_meta_data` for authorization decisions. This is a source scan, not runtime verification.
- The frontend uses a small HTML-escaping helper in several dynamic UI areas; dynamic HTML generation still requires a complete context-by-context review.

No schema or production data was changed during these checks.

- Inspected `private.has_institute_role(uuid,text[])`: it is `SECURITY DEFINER` with an empty search path, checks membership against `auth.uid()`, and is executable by `authenticated` but not `anon`. It lives in the non-exposed `private` schema rather than the public API schema. Its owner and function body should remain restricted to the reviewed implementation.

## Finding under remediation: membership role escalation

The live `institute_memberships` policies were inspected. The current INSERT policy permits an existing owner **or admin** to insert a membership row, while the table's role constraint accepts `owner`, `admin`, and `teacher`. The current UPDATE policy likewise permits an owner/admin to set any allowed role. This means an institute admin can potentially grant another account the owner role through the database API, bypassing an owner-only role assignment expectation. The current DELETE policy also permits admins to delete owner membership rows, potentially removing an institute's owner.

**Status: confirmed policy-design risk; not yet changed in the live database.**

A proposed migration, `0003_membership_role_escalation_guard.sql`, is staged in this draft PR. It changes the intended model to:
- Admins may add, update, or delete teacher memberships only.
- Only owners may grant owner/admin roles.
- Existing owner membership rows cannot be updated or deleted by these policies. A future ownership-transfer workflow should use a dedicated, tested RPC.

The migration has not been applied to Supabase and has not been executed against a test database. Review the intended role model and test with separate owner/admin accounts before applying. The database policy semantics were reviewed statically; no live exploit test was performed.

## Cross-institute relationship integrity review

A read-only foreign-key inventory found that several child-to-parent relationships are enforced by single-column IDs rather than composite `(institute_id, parent_id)` foreign keys. Examples include attendance/student, fee_records/student, assessment_results/student and assessment, course_enrollments/course and student, course_lessons/course, course_orders/course, and student_portal_links/student. Existing RLS write policies were observed to add institute-match checks for several of these paths (including attendance, fees, results, enrollments, lessons, and course progress), but not every relationship has been exercised through authenticated API tests.

**Recommendation:** add composite unique keys and composite foreign keys for institute-scoped relationships in a separately reviewed migration. This provides database-level protection even if a future RLS policy is weakened. Do not apply an automated migration until the intended constraints and delete behavior have been tested on a disposable database.

The frontend now includes a multi-institute workspace selector on the draft PR branch. It restricts selection to memberships returned for the signed-in user; browser end-to-end behavior remains unverified and the change is not deployed to `main`.

## Proposed composite foreign-key hardening

A read-only mismatch scan was run for 13 institute-scoped relationships across attendance, fee records, assessment results, course lessons, enrollments, orders, access grants, lesson progress, and student portal links. All 13 mismatch counts were zero at the time of the scan. The project had no user-created rows in the earlier table audit, so this is a clean baseline rather than proof from populated production data.

A proposed migration, `0004_cross_institute_composite_foreign_keys.sql`, adds composite unique keys on parent records and composite foreign keys that include `institute_id`. Lesson progress also verifies that the lesson belongs to the same course. The migration is staged only; it has not been applied or executed. It uses a single transaction and validates each new foreign key before commit. A follow-up review compared the new constraints with the existing foreign-key delete actions and updated the proposal to preserve CASCADE, RESTRICT, and the optional order-link SET NULL behavior (clearing only `order_id`, supported by the connected PostgreSQL 17 server). Review runtime/locking impact and test with populated sample data on a disposable project first.

This hardening complements, but does not replace, RLS. Authenticated cross-tenant tests remain a release blocker.



## Proposed institute white-label logo storage

The draft application now provides a logo file upload (PNG/JPG/WebP, maximum 2 MiB) and a per-institute primary brand colour stored in the existing `institutes.logo_url` and `institutes.theme` fields. The workspace activation code applies the active institute's colour and logo.

A new proposed migration, `0005_institute_logo_storage.sql`, creates a public-read `institute-logos` bucket and restricts insert/update/delete operations to authenticated owner/admin members of the institute identified by the first object-path segment. The expected object path is `<institute-uuid>/logo.(png|jpg|webp)`. Public read is intentional because institute logos are public-facing brand assets; course content remains in its separate private bucket.

**Status: staged only.** The UI and storage migration are in the draft PR; the migration has not been applied to the connected Supabase project. Test on a disposable project, including cross-institute upload attempts and teacher-role denial, before production use. The browser-side 2 MiB/MIME checks are usability checks; bucket limits and storage policies are the enforcement boundary.


## Expanded static validation — 17 December 2026

The GitHub Actions static-validation workflow was expanded to check for the staged logo storage bucket restrictions, exact logo filename allowlist, owner/admin-only storage writes, portal branding RPC authenticated-link check, anon execution revocation, portal brand-colour frontend field, composite-FK validation statements, and preservation of the nullable order-link delete behavior. The inline JavaScript syntax check also ran.

Latest run: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50063443302 — completed successfully. These are source-level string/structure guardrails only; they do not execute SQL or replace authenticated API, storage, or browser tests.


## Additional storage-policy hardening — 17 December 2026

Static review found that the logo storage policies validated the UUID folder segment with a regex and also cast that segment to UUID in the same boolean expression. SQL boolean evaluation order is not guaranteed, so a malformed folder string could cause a cast error even though the regex predicate is present. The staged migration now uses a guarded CASE expression for the UUID cast in all three write policies, returning NULL for a malformed folder segment. A workflow guardrail checks that the CASE guard remains present. This avoids relying on predicate evaluation order; it does not change live storage policies because migration 0005 remains unapplied.


## Full public foreign-key inventory — 17 December 2026

A read-only inventory of all foreign keys in the public schema was compared with the proposed composite-FK migration. The migration covers the cross-entity relationships present in the inventory: attendance/student; fee_records/student; assessment_results/assessment and student; course_lessons/course; course_enrollments/course and student; course_orders/course; course_access_grants/course and optional order; course_lesson_progress/course and lesson; and student_portal_links/student. The remaining institute-scoped tables in the inventory (including admissions, homework, notices, timetable_entries, and institute_memberships) have institute/user references but no additional institute-scoped parent-record foreign key in the inspected schema. This is a metadata coverage review only; it does not prove RLS authorization or runtime behavior.


## Fresh membership-policy and migration-history check — 17 December 2026

A fresh read-only inspection of the live project confirmed that the current INSERT, UPDATE, and DELETE policies on `public.institute_memberships` still authorize any existing owner or admin role through `private.has_institute_role(institute_id, ARRAY['owner','admin'])`. The live policies do not yet restrict admins to teacher-only changes. This confirms the role-escalation remediation in migration 0003 is still needed and is not live.

The live migration history currently ends with `20261217120027 notice_audience_relationship_rls`; proposed migrations 0003–0006 from the draft PR are not recorded as applied. The live `course_access_grants.order_id` column is nullable, consistent with the proposed composite-FK migration's optional order reference.

No Supabase development branches currently exist. Supabase documentation describes database branching as a paid-plan feature; branch creation can incur charges. No branch was created and no charge was initiated. The next safe migration test requires an explicitly approved disposable environment (or a separate test project) before running DDL.


## Logo-storage migration repair — 17 December 2026

A source review found that the staged `0005_institute_logo_storage.sql` had malformed fragments around the UUID-folder cast and duplicated policy text. The draft migration was replaced with a clean four-policy definition (public read; authenticated owner/admin insert, update, delete), exact one-folder path restriction, filename allowlist, and CASE-guarded UUID conversion. This is a source repair only; it has not been applied to the live database.

The GitHub Actions workflow now installs the PostgreSQL parser `pglast` and parses migrations 0003–0006, in addition to the inline JavaScript syntax check and static guardrail checks. A passing parser confirms SQL grammar only; it does not execute DDL, validate Supabase-specific policy behavior, or prove authorization correctness. Wait for the workflow result before treating this repair as statically validated.


### Parser and static guardrail result — latest

The repaired staged migrations 0003–0006 all passed PostgreSQL grammar parsing in GitHub Actions. The logo-storage regression checks also passed after correcting the filename-pattern assertion. Latest successful run: https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50070094195. This remains static validation only; no SQL was executed against the live project or a disposable database.


## Additional storage-policy source correction — 17 December 2026

A closer review of the staged logo-storage policy found the filename regular expression was over-escaped: it could match a literal backslash instead of the intended dot in `logo.png`, `logo.jpg`, or `logo.webp`. The draft migration now uses the exact regex `^logo\\.(png|jpg|webp)$` in all four policies, and CI checks for four exact occurrences. This is a source-level correction only; the storage migration remains unapplied and requires disposable-project upload/overwrite/delete tests.


### Membership policy scope refinement — 17 December 2026

A second static review tightened the staged membership guard: the UPDATE and DELETE `USING` predicates now allow admins to manage teacher rows only; existing admin rows can be modified or deleted only by an owner. The previous draft already blocked owner-row modification and restricted admin promotion, but its broader row predicate would have allowed an admin to demote/delete another admin. This correction remains staged and requires disposable-project owner/admin API tests before production use.


### Latest static validation — 17 December 2026

After the membership-policy scope refinement and full rebuild of the logo-storage migration, GitHub Actions run [#20](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50071127976) completed successfully. It passed inline JavaScript syntax, PostgreSQL grammar parsing for migrations 0003–0006, and static guardrails including owner-only admin-row changes and exactly four logo filename-policy matches. This does not execute migrations or prove runtime RLS/storage behavior. The connected production database remains unchanged by these staged migrations.

## Follow-up RPC ACL review — 17 December 2026

A fresh read-only inspection of the live function definitions and ACLs confirmed:
- `public.create_student_portal_invite(uuid, integer)` and `public.redeem_student_portal_invite(text, text)` are `SECURITY DEFINER` with an empty `search_path`.
- Both are executable by `authenticated`; neither is executable by `anon` or `PUBLIC`.
- Invite creation rejects unauthenticated calls, validates the requested lifetime, loads the target student, and checks that the caller is an owner/admin of that student's institute before creating a random one-time token whose hash is stored.
- Invite redemption rejects unauthenticated calls, validates token length and relationship, requires an unredeemed unexpired token, locks the invite row, creates the portal link, and marks the invite redeemed.

The Security Advisor warnings for these two functions are therefore expected from their authenticated EXECUTE grants; the grants are required by the current browser invite workflow. This source/metadata review is not a substitute for testing with separate owner, admin, student, parent, and unrelated accounts. Keep the warnings documented rather than blindly revoking EXECUTE and breaking the invite flow.

A fresh Security Advisor check still reports leaked-password protection disabled. No Auth setting was changed. The live membership role-escalation policies also remain unchanged until migration 0003 is tested and separately approved.

Latest GitHub Actions static-validation run [#21](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50071215934) passed inline JavaScript syntax, PostgreSQL grammar parsing for staged migrations 0003–0006, and static guardrail checks. It does not execute the migrations or prove runtime authorization behavior.

## Frontend dynamic HTML output review — 17 December 2026

A targeted source review checked the app's `innerHTML` rendering sites and modal templates. The shared `esc(value)` helper encodes ampersand, angle brackets, double quotes, and apostrophes. The reviewed database-derived text fields in student, fee, admissions, course, notice, assessment, and portal rendering paths are passed through this helper before HTML interpolation. Workspace selector options are created with DOM APIs and assign institute names through `textContent`. The portal brand colour is validated against a six-digit hex pattern before use in inline style construction.

This is a targeted static source review, not a complete XSS audit. Continue to review every new `innerHTML`/modal interpolation and avoid placing untrusted strings into HTML, attributes, URLs, CSS, or inline JavaScript. Database-generated UUIDs used in existing inline handlers are expected to be UUID values, but replacing inline handlers with event listeners and data attributes would further reduce risk.

The GitHub Actions static workflow now includes a guardrail that fails if the shared `esc(value)` helper is removed. This check confirms only that the helper declaration remains; it does not prove every interpolation is escaped or test browser behavior.


## Course access and sales readiness clarification — 17 December 2026

A source review of the draft course workflow confirmed that course prices are catalogue display values only. No checkout, provider signature verification, payment webhook, refund handling, or verified-payment fulfillment is implemented. Manual institute course enrollment and course access grants are separate concepts and must not be represented as evidence of a customer payment. The UI now labels the displayed price as display-only and describes the dashboard count as learners with active access (unique users with a non-revoked, non-expired grant).

Before online sales are enabled, implement server-side provider checkout creation, verify signed webhooks on a trusted server, enforce idempotent order fulfillment, and test failed/cancelled payments, refunds, replayed events, and cross-institute order isolation. Do not grant paid access based solely on a browser redirect or client-submitted payment status.

Static validation run #43 completed successfully for commit `5211c26`. Subsequent changes to the learner-count label and its workflow guard are newer than that run and require their own CI result. No live database changes or payment-provider connections were made.

## Course-content static checks — 17 December 2026

The latest draft commit adds CI source guardrails for the private course-content upload path, including the expected bucket, institute/course folder structure, MIME allowlist, 100 MiB client-side size cap, 30-minute signed-URL request, HTTPS-only external links, and cleanup attempt if lesson metadata insertion fails.

GitHub Actions run [#61](https://github.com/abs337525-dev/Educonnect-demo/actions/runs/50088969883) completed successfully on commit `297d5d2a0bb55c1fb4852cdfee945608b5aa6505`. The run passed inline JavaScript syntax, trusted institute-logo URL behavior tests, PostgreSQL grammar parsing for staged migrations 0003–0006, and static security/source guardrails.

These course-content checks inspect source text; they do not upload files, exercise Supabase Storage RLS, test signed URLs with real learner accounts, or verify cleanup behavior against a running backend. The 100 MiB browser check is a usability guard; the private bucket's server-side 100 MiB limit and MIME allowlist remain the enforcement boundary. Continue to require disposable-project tests for staff upload, cross-institute denial, learner access, expired/revoked grant denial, and unauthorized upload/delete attempts.

No production database changes, test accounts, payment connections, or deployments were made by this validation run.
