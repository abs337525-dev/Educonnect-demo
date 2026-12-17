-- Public institute logos with institute-scoped owner/admin write access.
-- Object path format: <institute-uuid>/logo.(png|jpg|webp)
-- Public read is intentional: institute logos are public branding assets.
-- Writes are limited to an institute owner/admin and the exact one-folder path.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'institute-logos',
  'institute-logos',
  true,
  2097152,
  array['image/png', 'image/jpeg', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "public read institute logos" on storage.objects;
create policy "public read institute logos"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'institute-logos');

drop policy if exists "institute owners upload institute logos" on storage.objects;
create policy "institute owners upload institute logos"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\.(png|jpg|webp)
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners update institute logos" on storage.objects;
create policy "institute owners update institute logos"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
)
with check (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners delete institute logos" on storage.objects;
create policy "institute owners delete institute logos"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners update institute logos" on storage.objects;
create policy "institute owners update institute logos"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\.(png|jpg|webp)
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
)
with check (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners delete institute logos" on storage.objects;
create policy "institute owners delete institute logos"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
)
with check (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\.(png|jpg|webp)
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners delete institute logos" on storage.objects;
create policy "institute owners delete institute logos"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\\.(png|jpg|webp)$'
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

drop policy if exists "institute owners delete institute logos" on storage.objects;
create policy "institute owners delete institute logos"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'institute-logos'
  and cardinality(storage.foldername(name)) = 1
  and (storage.filename(name)) ~* '^logo\.(png|jpg|webp)
  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);

  and private.has_institute_role(
    case
      when (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then ((storage.foldername(name))[1])::uuid
      else null
    end,
    array['owner', 'admin']
  )
);
