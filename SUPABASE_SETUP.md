# EduConnect Supabase foundation

This bundle prepares a tenant-aware database foundation. It does not yet connect the existing PWA frontend to Supabase or create working login screens.

## Included
- Institutes and unique institute slugs
- Owner/admin/teacher memberships
- Students, courses, attendance, assessments and results
- PostgreSQL Row Level Security (RLS) policies scoped by institute membership

## Setup
1. Create a Supabase project through an account that meets the service's age and terms requirements; involve a parent/guardian where required.
2. Review and run `supabase/migrations/0001_multi_institute_foundation.sql` in Supabase SQL Editor.
3. Create/invite an owner in Supabase Authentication.
4. Bootstrap the first institute and membership using the Auth user's UUID from a trusted admin-only SQL process.
5. Connect the app using only the Supabase project URL and publishable/anon key in the frontend environment. Never expose the service-role key.
6. Implement Auth, tenant routing, CRUD screens and test two separate institute accounts to verify data isolation before real data is used.

## URL approach
Until a domain is purchased, use shared-host paths such as `/i/demo-school`. True `school.educonnect.in` subdomains require an owned domain, wildcard DNS, SSL and host-based routing.

## Not production-ready
- Existing `index.html` still stores demo data in browser localStorage.
- No live Supabase connection, authentication UI, student/parent login, course checkout, payment gateway, file storage, notifications or certificates are implemented.
- This schema is a foundation and needs expert security review and end-to-end tenant-isolation tests.
- Use fictional demo data only until these steps are complete.
