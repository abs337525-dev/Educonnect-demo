# EduConnect

EduConnect is a mobile-first Progressive Web App (PWA) for schools and coaching institutes. The current app is connected to the Supabase project configured in `index.html` and is deployed through GitHub Pages.

## Live demo

https://abs337525-dev.github.io/Educonnect-demo/

## Current modules

- Supabase email/password sign-up, sign-in and sign-out
- Institute workspace and role-based institute memberships
- Student records, attendance and fee records
- Admissions, courses and lesson management
- Notices, homework and timetable
- Assessments and marks/results
- Institute branding
- Course lesson access and learner progress reporting
- Student / parent / guardian portal using one-time invitation links

## Student and guardian portal

An institute administrator can create an invitation from a student's record. The invitation link is single-use and expires after 72 hours. The student or parent/guardian signs in or creates an account, redeems the invitation, and can view the linked student's permitted information.

## Install on Android

1. Open the live demo in Chrome on Android.
2. Open Chrome's menu.
3. Choose **Install app** or **Add to Home screen** (wording varies).
4. Launch EduConnect from the home screen.

This is a PWA, not a Play Store app/APK.

## Current limitations

- Online course checkout and payment-provider/webhook integration are not implemented.
- Automated push notifications are not implemented.
- Each institute does not yet have its own branded subdomain; the current demo uses one shared app URL.
- Live browser end-to-end testing, separate institute-account isolation testing, and real student/guardian login testing are still pending.
- A successful GitHub Pages deployment and JavaScript syntax check do not certify the app as production-ready.

## Security and test data

The public frontend contains only the Supabase project URL and publishable key. Never put a Supabase service-role/secret key in browser code. Public tables have Row Level Security enabled; invitation RPCs are privileged functions with authorization checks and are intentionally callable by signed-in users. Supabase Security Advisor reports the two SECURITY DEFINER invitation RPCs because authenticated users can execute them; this grant is required by the current invite flow and must not be removed blindly. A separate warning reports leaked-password protection disabled; availability may depend on the Supabase plan, so do not assume it is included in the current Free plan.

Use fictional test data only until browser testing, tenant-isolation testing and a security review are complete. Do not enter real student, guardian, fee or other sensitive information into this demo.

## Repository notes

- `index.html`: PWA frontend
- `manifest.webmanifest`: install metadata
- `sw.js`: service worker and offline shell cache
- `icon.svg`: app icon
- `0001_multi_institute_foundation.sql`: original schema foundation; it is not a complete current-schema backup/migration for a fresh project
- `SUPABASE_SETUP.md`: current deployment, database and testing notes
