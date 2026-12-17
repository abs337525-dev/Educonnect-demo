-- Guard institute membership role escalation.
-- Admins may manage teacher memberships only.
-- Only owners may grant owner/admin roles.
-- Existing owner rows cannot be updated or deleted; ownership transfer/removal
-- should be implemented later through a dedicated, tested owner-management RPC.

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
  (
    role = 'teacher'
    and private.has_institute_role(institute_id, array['owner','admin'])
  )
  or
  (
    role = 'admin'
    and private.has_institute_role(institute_id, array['owner'])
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
  (
    role = 'teacher'
    and private.has_institute_role(institute_id, array['owner','admin'])
  )
  or
  (
    role = 'admin'
    and private.has_institute_role(institute_id, array['owner'])
  )
);
