-- VII secure trainer profile photo storage
-- Creates a private bucket. Existing tables, users, trainer IDs and policies are untouched.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('vii-trainer-photos', 'vii-trainer-photos', false, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = false,
  file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

-- A user may upload only inside their own UUID folder.
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='VII trainer photos insert own') then
    create policy "VII trainer photos insert own" on storage.objects
      for insert to authenticated
      with check (bucket_id='vii-trainer-photos' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;
end $$;

-- Owners can read their own private photos. Anonymous/public directory reads are allowed only
-- when the associated trainer profile is verified AND explicitly marked public.
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='VII trainer photos read own or public verified') then
    create policy "VII trainer photos read own or public verified" on storage.objects
      for select to anon, authenticated
      using (
        bucket_id='vii-trainer-photos'
        and (
          (storage.foldername(name))[1] = auth.uid()::text
          or exists (
            select 1 from public.trainer_profiles tp
            where tp.user_id::text = (storage.foldername(name))[1]
              and tp.verification_status = 'verified'
              and tp.is_public = true
          )
        )
      );
  end if;
end $$;

-- Owners may replace or remove only objects in their own folder.
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='VII trainer photos update own') then
    create policy "VII trainer photos update own" on storage.objects
      for update to authenticated
      using (bucket_id='vii-trainer-photos' and (storage.foldername(name))[1] = auth.uid()::text)
      with check (bucket_id='vii-trainer-photos' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='storage' and tablename='objects' and policyname='VII trainer photos delete own') then
    create policy "VII trainer photos delete own" on storage.objects
      for delete to authenticated
      using (bucket_id='vii-trainer-photos' and (storage.foldername(name))[1] = auth.uid()::text);
  end if;
end $$;
