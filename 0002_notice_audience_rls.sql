-- EduConnect: scope published notices to the linked account relationship.
-- Applied to the connected Supabase project on 17 Dec 2026; see SECURITY_REVIEW.md.
-- The existing broad portal SELECT policy MUST be dropped because permissive
-- PostgreSQL policies are OR-combined. Leaving it in place would bypass this rule.
-- Supported audience values are constrained to: all, students, parents, teachers.

drop policy if exists "linked users read published notices" on public.notices;

create policy "linked users read notices for their relationship"
on public.notices
for select
to authenticated
using (
  is_published = true
  and exists (
    select 1
    from public.student_portal_links as l
    where l.institute_id = notices.institute_id
      and l.user_id = (select auth.uid())
      and (
        notices.audience = 'all'
        or (
          notices.audience = 'students'
          and l.relationship = 'student'
        )
        or (
          notices.audience = 'parents'
          and l.relationship in ('parent', 'guardian')
        )
      )
  )
);

-- Staff continue to read notices through the separate "staff read notices" policy.
-- The notices_audience_check constraint allows only all/students/parents/teachers.
-- Teacher-targeted notices are therefore not visible to student/parent/guardian links.

-- Rollback:
-- drop policy if exists "linked users read notices for their relationship" on public.notices;
-- create policy "linked users read published notices"
-- on public.notices for select to authenticated
-- using (
--   is_published = true
--   and audience = any (array['all','students','parents'])
--   and exists (
--     select 1 from public.student_portal_links l
--     where l.institute_id = notices.institute_id
--       and l.user_id = (select auth.uid())
--   )
-- );
