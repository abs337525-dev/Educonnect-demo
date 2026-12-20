# EduConnect

EduConnect is a mobile-first institute-management web app backed by Supabase. The current repository contains a single-page frontend prototype with Supabase Auth and institute-scoped data flows.

## Current capabilities in the frontend
- Email sign-up and sign-in
- Institute workspace setup and branding
- Student records and attendance
- Fee records and admissions
- Courses and course lessons
- Notices, homework and timetable
- Assessments and results
- Student/parent invitation and portal entry flow

## Important limitations
- The frontend currently uses a shared staff interface; distinct platform-owner, institute-admin and teacher dashboards are not complete.
- Student/parent workflows need end-to-end verification.
- Payment/order database foundations exist, but production gateway/webhook readiness has not been verified.
- Do not enter real student or payment data until authorization and tenant-isolation tests pass.
- The root SQL file is an early foundation snapshot, not the complete current schema. The connected Supabase project has a later migration history. Reconcile migrations before using SQL snapshots to recreate a database.

## Development
The frontend is a static HTML/PWA application. It can be served from a static host. The Supabase project URL and publishable key are configured in the client; never place a service-role or secret key in browser code.

## Verified audit
See [docs/IMPLEMENTATION_AUDIT.md](docs/IMPLEMENTATION_AUDIT.md) for the verified state, security warnings, and remaining implementation sequence.
