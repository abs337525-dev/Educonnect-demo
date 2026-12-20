# EduConnect implementation audit — 20 December 2026

## Verified environment
- GitHub repository: `abs337525-dev/Educonnect-demo`; default branch: `main`.
- Work is isolated on `audit/educonnect-baseline-2026-12-20`; no changes have been made to `main`.
- Supabase project `thubidaozrfnsgzftyiu` is `ACTIVE_HEALTHY`.
- Supabase reports 25 applied migrations.
- The live public schema includes institute, membership, student, attendance, fee, admission, notice, homework, timetable, assessment, course-store, and student-portal tables. The app has a Supabase Auth sign-in/sign-up flow and institute-scoped data queries.
- One Auth user exists and the institute-scoped business tables currently report zero rows in the inspected metadata.

## Gaps confirmed
1. The current single-page app has one shared staff navigation. It does not yet provide a separate platform-owner console or distinct admin and teacher experiences.
2. The membership role constraint currently permits `owner`, `admin`, and `teacher`; there is no verified platform-wide owner role or platform-owner authorization path.
3. The student/parent portal is partially present through invite/link tables and a portal view; end-to-end student and guardian workflows still require testing.
4. Payment/order tables and database-side payment verification foundations exist, but a production payment gateway and verified webhook deployment were not confirmed.
5. The checked-in root SQL file and README are stale relative to the live database migration history. Do not treat the root SQL file as the complete current schema.
6. Supabase security advisor reports leaked-password protection disabled.
7. Supabase's advisor also flagged RLS disabled on `private.student_portal_invites`. Because this is in a private schema, verify schema exposure and function access before changing it; do not blindly enable RLS without reviewing the invite RPC access path.

## Safety rules for implementation
- Preserve `main`; work on this branch and use additive migrations.
- Never expose a Supabase service-role/secret key in browser code.
- Do not add a platform-owner bypass based on editable user metadata.
- Do not launch with real student data until role authorization and cross-institute isolation tests pass.
- Do not claim production readiness until payment webhooks, auth settings, backups, mobile UX, and end-to-end tests are verified.

## Next implementation sequence
1. Reconcile checked-in migrations with the live schema and update setup documentation.
2. Design a secure platform-owner identity/authorization model separate from institute owner/admin/teacher memberships.
3. Add platform-owner console and institute-level admin/teacher navigation with server-enforced authorization.
4. Finish student/parent portal workflows and validate tenant isolation with two test institutes.
5. Verify payment gateway webhook signatures and payment-to-course-access flow.
6. Resolve security advisor findings, run regression tests, then deploy to a production host.
