-- Prevent institute admins from granting or changing privileged owner/admin roles.
-- Institute owners retain full membership-management authority.
-- Admins may add/update teacher memberships only.
--
-- Apply only after reviewing the product's intended role-management model.

drop policy if exists "owners admins insert memberships" on public.institute_memberships;

create policy "owners admins insert memberships"
on public.institute_memberships
for insert
to authenticated
with check (
  (
    role = 'teacher'
    and private.has_institute_role(institute_id, array['owner','admin'])
  )
  or
  (
    role in ('owner','admin')
    and private.has_institute_role(institute_id, array['owner'])
  )
);

drop policy if exists "owners admins update memberships" on public.institute_memberships;

create policy "owners admins update memberships"
on public.institute_memberships
for update
to authenticated
using (
  private.has_institute_role(institute_id, array['owner','admin'])
  and (
    role <> 'owner'
    or private.has_institute_role(institute_id, array['owner'])
  )
)
with check (
  (
    role = 'teacher'
    and private.has_institute_role(institute_id, array['owner','admin'])
  )
  or
  (
    role in ('owner','admin')
    and private.has_institute_role(institute_id, array['owner'])
  )
);

drop policy if exists "owners admins delete memberships" on public.institute_memberships;

create policy "owners admins delete memberships"
on public.institute_memberships
for delete
to authenticated
using (
  private.has_institute_role(institute_id, array['owner','admin'])
  and (
    role <> 'owner'
    or (
      private.has_institute_role(institute_id, array['owner'])
      and exists (
        select 1
        from public.institute_memberships other_owner
        where other_owner.institute_id = institute_memberships.institute_id
          and other_owner.role = 'owner'
          and other_owner.user_id <> institute_memberships.user_id
      )
    )
  )
);
