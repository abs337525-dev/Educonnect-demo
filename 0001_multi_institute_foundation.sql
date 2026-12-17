-- EduConnect multi-institute foundation for Supabase/Postgres.
-- Review before applying. This is a starting point, not a production security certification.
create extension if not exists pgcrypto;

create table if not exists public.institutes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique check (slug ~ '^[a-z0-9][a-z0-9-]{1,38}[a-z0-9]$'),
  logo_url text,
  theme jsonb not null default '{}'::jsonb,
  status text not null default 'active' check (status in ('active','paused')),
  created_at timestamptz not null default now()
);

create table if not exists public.institute_memberships (
  institute_id uuid not null references public.institutes(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','admin','teacher')),
  created_at timestamptz not null default now(),
  primary key (institute_id, user_id)
);

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  institute_id uuid not null references public.institutes(id) on delete cascade,
  full_name text not null,
  student_code text,
  class_name text,
  guardian_name text,
  guardian_contact text,
  status text not null default 'active' check (status in ('active','inactive')),
  created_at timestamptz not null default now(),
  unique (institute_id, student_code)
);

create table if not exists public.courses (
  id uuid primary key default gen_random_uuid(),
  institute_id uuid not null references public.institutes(id) on delete cascade,
  title text not null,
  description text not null default '',
  display_price numeric(10,2),
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  institute_id uuid not null references public.institutes(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  attendance_date date not null default current_date,
  status text not null check (status in ('present','absent','late','leave')),
  marked_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  unique (student_id, attendance_date)
);

create table if not exists public.assessments (
  id uuid primary key default gen_random_uuid(),
  institute_id uuid not null references public.institutes(id) on delete cascade,
  title text not null,
  class_name text,
  assessment_date date,
  max_marks numeric(8,2),
  created_at timestamptz not null default now()
);

create table if not exists public.assessment_results (
  id uuid primary key default gen_random_uuid(),
  institute_id uuid not null references public.institutes(id) on delete cascade,
  assessment_id uuid not null references public.assessments(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  marks numeric(8,2) not null,
  created_at timestamptz not null default now(),
  unique (assessment_id, student_id)
);

create index if not exists memberships_user_idx on public.institute_memberships(user_id);
create index if not exists students_institute_idx on public.students(institute_id);
create index if not exists courses_institute_idx on public.courses(institute_id);
create index if not exists attendance_institute_date_idx on public.attendance(institute_id, attendance_date);
create index if not exists assessments_institute_idx on public.assessments(institute_id);

create or replace function public.has_institute_role(target_institute uuid, allowed_roles text[])
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.institute_memberships m
    where m.institute_id = target_institute
      and m.user_id = auth.uid()
      and m.role = any(allowed_roles)
  );
$$;

revoke all on function public.has_institute_role(uuid, text[]) from public;
grant execute on function public.has_institute_role(uuid, text[]) to authenticated;

alter table public.institutes enable row level security;
alter table public.institute_memberships enable row level security;
alter table public.students enable row level security;
alter table public.courses enable row level security;
alter table public.attendance enable row level security;
alter table public.assessments enable row level security;
alter table public.assessment_results enable row level security;

create policy "members read own institute" on public.institutes
for select to authenticated
using (public.has_institute_role(id, array['owner','admin','teacher']));

create policy "owners admins update institute" on public.institutes
for update to authenticated
using (public.has_institute_role(id, array['owner','admin']))
with check (public.has_institute_role(id, array['owner','admin']));

create policy "members read memberships" on public.institute_memberships
for select to authenticated
using (user_id = auth.uid() or public.has_institute_role(institute_id, array['owner','admin']));

create policy "owners admins manage memberships" on public.institute_memberships
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin']))
with check (public.has_institute_role(institute_id, array['owner','admin']));

create policy "institute staff read students" on public.students
for select to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']));
create policy "institute admins write students" on public.students
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin']))
with check (public.has_institute_role(institute_id, array['owner','admin']));

create policy "institute members read courses" on public.courses
for select to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']));
create policy "institute admins manage courses" on public.courses
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin']))
with check (public.has_institute_role(institute_id, array['owner','admin']));

create policy "staff read attendance" on public.attendance
for select to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']));
create policy "staff manage attendance" on public.attendance
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']))
with check (
  public.has_institute_role(institute_id, array['owner','admin','teacher'])
  and exists (select 1 from public.students s where s.id = student_id and s.institute_id = attendance.institute_id)
);

create policy "staff read assessments" on public.assessments
for select to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']));
create policy "admins manage assessments" on public.assessments
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin']))
with check (public.has_institute_role(institute_id, array['owner','admin']));

create policy "staff read results" on public.assessment_results
for select to authenticated
using (public.has_institute_role(institute_id, array['owner','admin','teacher']));
create policy "admins manage results" on public.assessment_results
for all to authenticated
using (public.has_institute_role(institute_id, array['owner','admin']))
with check (
  public.has_institute_role(institute_id, array['owner','admin'])
  and exists (select 1 from public.students s where s.id = student_id and s.institute_id = assessment_results.institute_id)
  and exists (select 1 from public.assessments a where a.id = assessment_id and a.institute_id = assessment_results.institute_id)
);

-- No anonymous access, no public institute signup, and no payment collection policies.
-- Bootstrap institute + first owner membership only from a trusted admin process.
