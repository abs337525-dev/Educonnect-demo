-- Safely expose only the branding for a student linked to the signed-in account.
-- This avoids granting parent/student accounts broad SELECT access to institutes.

create or replace function public.get_linked_student_branding(p_student_id uuid)
returns table (
  name text,
  logo_url text,
  brand_color text
)
language sql
stable
security definer
set search_path = ''
as $$
  select i.name, i.logo_url, i.theme ->> 'primary' as brand_color
  from public.students s
  join public.institutes i on i.id = s.institute_id
  where s.id = p_student_id
    and auth.uid() is not null
    and exists (
      select 1
      from public.student_portal_links l
      where l.student_id = s.id
        and l.user_id = auth.uid()
    )
  limit 1;
$$;

revoke all on function public.get_linked_student_branding(uuid) from public;
revoke all on function public.get_linked_student_branding(uuid) from anon;
grant execute on function public.get_linked_student_branding(uuid) to authenticated;
