-- EduConnect: scope published notices to the linked account relationship.
-- Review before applying to the live Supabase project.
-- Students receive "all" and student notices.
-- Parent and guardian accounts receive "all" and parent notices.
-- Teacher-only notices remain unavailable to student-portal accounts.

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
          notices.audience in ('students', 'student')
          and l.relationship = 'student'
        )
        or (
          notices.audience in ('parents', 'parent')
          and l.relationship in ('parent', 'guardian')
        )
      )
  )
);

-- Rollback:
-- drop policy if exists "linked users read notices for their relationship" on public.notices;
-- create policy "linked users read published notices"
-- on public.notices for select to authenticated
-- using (
--   is_published = true
--   and audience = any (array['all','students','parents','student','parent'])
--   and exists (
--     select 1 from public.student_portal_links l
--     where l.institute_id = notices.institute_id
--       and l.user_id = (select auth.uid())
--   )
-- );
