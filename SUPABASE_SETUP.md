# EduConnect — Supabase and deployment notes

## Current deployed project

- Supabase project: `thubidaozrfnsgzftyiu`
- Supabase region: `eu-west-1`
- Frontend: https://abs337525-dev.github.io/Educonnect-demo/
- Source branch: `main`
- The frontend initializes Supabase using the project URL and a publishable key. A service-role/secret key must never be added to browser code.

The app has a live Supabase connection in its current code. The earlier description of the frontend as localStorage-only is outdated.

## Implemented modules

- Email/password authentication
- Institute and membership workspace
- Students, attendance and fee records
- Admissions and course catalogue/lessons
- Notices, homework and timetable
- Assessments and results
- Institute branding
- Student/parent/guardian portal invitations and linked-student dashboard
- Learner course progress

All current public base tables have Row Level Security enabled. The portal invitation flow uses two SECURITY DEFINER RPC functions. The functions check the signed-in user and authorization conditions. Security Advisor reports the two SECURITY DEFINER RPCs because authenticated users can execute them; this grant is required by the current invitation workflow and should not be removed without replacing that workflow. A separate warning reports leaked-password protection disabled. The available setting may depend on the Supabase plan; do not assume it is available on the current Free plan or upgrade solely for this setting. Use strong passwords and keep the warning documented until the setting is available and can be enabled.

## Student / parent / guardian invitation flow

1. An institute admin opens the student list and creates an invitation.
2. The app generates a one-time invitation link valid for 72 hours.
3. The student or parent/guardian signs in or creates an account.
4. The recipient redeems the invitation and selects the relationship.
5. The linked account can view only the student data permitted by the portal RLS policies.

Do not share an invitation link publicly. Treat it as a private, single-use credential.

## Android installation

1. Open the live demo in Chrome on Android.
2. Open the browser menu and select **Install app** or **Add to Home screen**.
3. Start EduConnect from the home screen.

This installs the PWA. It does not publish an APK or a Play Store listing.

## Not implemented / not verified

- Payment gateway, online checkout and verified payment webhooks
- Push notifications
- Institute-specific branded subdomains and wildcard-domain routing
- Full browser end-to-end tests for sign-up, login, institute setup, student portal invitations and learner access
- Cross-institute tenant-isolation tests using separate real test accounts
- Production security review and operational monitoring

The GitHub Actions workflow performs static JavaScript checks, logo-helper assertions, SQL grammar parsing and source-level guardrails. It does not execute migrations, authenticate users, prove RLS behavior or run browser tests. Use fictional data only until testing and review are complete.

## Fresh-project / migration warning

`0001_multi_institute_foundation.sql` is the original schema foundation, not a complete export of the current live database. Do not assume running only that file will reproduce the current app schema. A complete, versioned migration set and a clean-project bootstrap procedure still need to be prepared and tested before creating another production Supabase project.

## Multi-institute URL model

The current deployment is a shared app URL. Per-institute slugs may be used in application data, but separate branded subdomains (for example, `school.example.com`) are not configured. That requires a domain, DNS, SSL and host-based routing.

## Email confirmation and sign-in troubleshooting

The current frontend sends the GitHub Pages app URL as the email confirmation redirect. In the Supabase Dashboard, open **Authentication → URL Configuration** and confirm:

- **Site URL:** `https://abs337525-dev.github.io/Educonnect-demo/`
- **Redirect URL allow-list:** include `https://abs337525-dev.github.io/Educonnect-demo/**`

If a confirmation link opens `localhost`, check the Site URL and allow-list above. Request a new confirmation email only after correcting the configuration; an older link may still point to the old URL.

If the page reports `otp_expired`, the link is expired or has already been used. Return to the app and request one fresh confirmation link.

If Supabase reports `Email rate limit exceeded`, stop repeated sign-up/resend attempts and wait for the provider's rate-limit window to reset. The frontend redirect setting does not reset email throttling. After the cooldown, request one new email. For sustained real-institute use, configure an authorized SMTP provider in Supabase rather than repeatedly retrying the built-in email service.

Never share confirmation links, passwords, invitation tokens, or secret/service-role keys. Keep using fictional test records until the authentication and portal flows have been tested end-to-end.



## Safe migration rollout gate

The current live database is already in use by the deployed demo. Migrations 0003–0006 are staged in the open draft pull request and have **not** been applied to the live project.

Before any production migration:
1. Create or obtain a separate disposable Supabase project with no real student or guardian data.
2. Prepare and verify a complete schema bootstrap for that project; migration 0001 alone is not a complete current-schema export.
3. Apply the staged migrations in order (0003, 0004, 0005, 0006) only after the base schema is confirmed.
4. Test owner, admin and teacher membership changes; cross-institute foreign-key rejection; logo upload/replace/delete; and student/parent/guardian portal branding with separate fictional accounts.
5. Test sign-in, invitations, course file access and signed URL expiry in a real browser on Android and desktop.
6. Record the test evidence and review the rollback plan before separately approving any live change.

Do not apply these migrations to the current production project as a substitute for a disposable test. Keep real student, parent, fee and assessment data out of the test environment.
