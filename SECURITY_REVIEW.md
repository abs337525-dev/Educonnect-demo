# EduConnect security review — 17 December 2026

## Scope

Read-only review of the connected Supabase project's public-schema RLS metadata, selected policies, portal invite RPC definitions, notice audience constraint, and the current browser application source.

No production database changes, test accounts, or student records were created. This is not a penetration test or a substitute for an independent security review.

## Positive findings

- Row Level Security is enabled on all 18 public base tables in the inspected project.
- The two student-portal invite RPCs are callable by `authenticated`, not `anon`.
- Both invite RPCs use `SECURITY DEFINER` with an empty `search_path`, and their function bodies qualify referenced schemas.
- Invite creation checks the signed-in user and verifies owner/admin role for the student's institute.
- Invite redemption checks authentication, token length, allowed relationship values, expiry and prior redemption; it locks the matching invite row before redeeming it.
- The browser bundle uses the Supabase publishable key pattern; no service-role key was detected in the inspected HTML.

## Finding: portal notice audience was not relationship-specific

The existing policy `linked users read published notices` allowed any linked portal account to read all published notices addressed to `all`, `students`, or `parents`. It did not compare the notice audience with the portal link's relationship.

The database constraint permits exactly `all`, `students`, `parents`, and `teachers`. The proposed migration `0002_notice_audience_rls.sql`:
- drops the old broad portal SELECT policy;
- allows student links to read `all` and `students` notices;
- allows parent/guardian links to read `all` and `parents` notices;
- leaves teacher notice access to the separate staff policy.

Important PostgreSQL detail: permissive policies are OR-combined. The old broad policy must be dropped or it would continue to grant access around the new relationship-specific policy.

**Status:** proposed SQL only; not applied to the live database. Review it, apply through the normal migration process, then verify with fictional accounts.

## Remaining warnings and limitations

- Supabase Security Advisor reports two WARN findings because authenticated users can execute the two SECURITY DEFINER invite RPCs. This is intentional for the invite flow; the functions have authentication/authorization checks and a hardened empty search path, but the warnings remain and should be tracked.
- No real browser-based E2E tests were run.
- No two-tenant adversarial test was run using separate authenticated accounts.
- No live test verified student, parent, and guardian data visibility.
- Payment checkout/webhook verification and branded institute subdomains remain unimplemented.

## Required before real student data

1. Review and apply the proposed notice policy migration.
2. Create dedicated fictional test accounts and test student, parent, and guardian visibility.
3. Test two institutes with separate accounts and attempt cross-institute reads/writes; verify denial at the database layer.
4. Review all RLS policy expressions and SECURITY DEFINER RPCs with a qualified reviewer.
5. Complete browser E2E tests, backups/recovery, privacy notice, data retention/deletion process, and incident response ownership.

Until these steps are complete, keep the app in demo mode and use fictional records only.
