-- VII platform extension: trainer verification, client enrolments and reviews.
-- Run this in Supabase SQL Editor AFTER backing up your project.
-- It does not drop or reset any existing VII tables.

create extension if not exists pgcrypto;

-- Mark whether a signup is a client or trainer applicant without granting trainer verification.
alter table public.profiles add column if not exists account_type text not null default 'client';
update public.profiles set account_type = 'trainer' where role = 'trainer' or id in (select user_id from public.trainer_applications);
alter table public.profiles enable row level security;
alter table public.trainer_profiles enable row level security;
alter table public.trainer_applications enable row level security;
alter table public.clients enable row level security;

-- Ensure newly registered Auth users have a profiles row.
create or replace function public.vii_handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email, role, account_type, created_at, updated_at)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email,
    'client',
    case when new.raw_user_meta_data->>'account_type' = 'trainer' then 'trainer' else 'client' end,
    now(), now()
  )
  on conflict (id) do update
    set email = excluded.email,
        full_name = coalesce(nullif(public.profiles.full_name, ''), excluded.full_name),
        account_type = case when new.raw_user_meta_data->>'account_type' = 'trainer' then 'trainer' else public.profiles.account_type end,
        updated_at = now();
  return new;
end;
$$;

drop trigger if exists vii_auth_user_profile on auth.users;
create trigger vii_auth_user_profile
  after insert on auth.users
  for each row execute function public.vii_handle_new_auth_user();

-- Supporting certificate reference on existing applications.
alter table public.trainer_applications
  add column if not exists certificate_path text;

-- Private enrolment requests: client requests a trainer; trainer accepts or rejects.
create table if not exists public.vii_client_enrolment_requests (
  id uuid primary key default gen_random_uuid(),
  client_user_id uuid not null references auth.users(id) on delete cascade,
  trainer_user_id uuid not null references auth.users(id) on delete cascade,
  trainer_profile_id uuid references public.trainer_profiles(id) on delete set null,
  client_name text,
  client_email text,
  message text,
  status text not null default 'pending' check (status in ('pending','accepted','rejected','cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (client_user_id, trainer_user_id)
);
alter table public.vii_client_enrolment_requests add column if not exists client_name text;
alter table public.vii_client_enrolment_requests add column if not exists client_email text;
create index if not exists vii_enrolments_trainer_idx on public.vii_client_enrolment_requests(trainer_user_id, status, created_at desc);
create index if not exists vii_enrolments_client_idx on public.vii_client_enrolment_requests(client_user_id, created_at desc);

create or replace function public.vii_fill_enrolment_client_details()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  select p.full_name, p.email into new.client_name, new.client_email
  from public.profiles p where p.id = new.client_user_id;
  return new;
end;
$$;
drop trigger if exists vii_enrolment_client_details on public.vii_client_enrolment_requests;
create trigger vii_enrolment_client_details
before insert on public.vii_client_enrolment_requests
for each row execute function public.vii_fill_enrolment_client_details();
alter table public.vii_client_enrolment_requests enable row level security;

create or replace function public.vii_is_public_verified_trainer(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.trainer_profiles tp
    where tp.user_id = p_user_id and tp.is_public = true and tp.verification_status = 'verified'
  );
$$;
revoke all on function public.vii_is_public_verified_trainer(uuid) from public;
grant execute on function public.vii_is_public_verified_trainer(uuid) to authenticated;

drop policy if exists vii_enrolment_client_read on public.vii_client_enrolment_requests;
create policy vii_enrolment_client_read on public.vii_client_enrolment_requests
for select to authenticated using (client_user_id = (select auth.uid()));
drop policy if exists vii_enrolment_client_insert on public.vii_client_enrolment_requests;
create policy vii_enrolment_client_insert on public.vii_client_enrolment_requests
for insert to authenticated with check (
  client_user_id = (select auth.uid()) and status = 'pending' and public.vii_is_public_verified_trainer(trainer_user_id)
);
drop policy if exists vii_enrolment_trainer_read on public.vii_client_enrolment_requests;
create policy vii_enrolment_trainer_read on public.vii_client_enrolment_requests
for select to authenticated using (trainer_user_id = (select auth.uid()));
drop policy if exists vii_enrolment_admin_read on public.vii_client_enrolment_requests;
create policy vii_enrolment_admin_read on public.vii_client_enrolment_requests
for select to authenticated using (public.is_vii_admin());
grant select, insert on public.vii_client_enrolment_requests to authenticated;

-- Client-submitted reviews are private until admin moderation approves them.
create table if not exists public.vii_client_reviews (
  id uuid primary key default gen_random_uuid(),
  client_user_id uuid not null references auth.users(id) on delete cascade,
  trainer_user_id uuid not null references auth.users(id) on delete cascade,
  enrolment_id uuid references public.vii_client_enrolment_requests(id) on delete set null,
  rating integer not null check (rating between 1 and 5),
  review_text text not null,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  admin_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz
);
create index if not exists vii_client_reviews_trainer_idx on public.vii_client_reviews(trainer_user_id, status, created_at desc);
alter table public.vii_client_reviews enable row level security;
drop policy if exists vii_reviews_client_read on public.vii_client_reviews;
create policy vii_reviews_client_read on public.vii_client_reviews
for select to authenticated using (client_user_id = (select auth.uid()));
drop policy if exists vii_reviews_client_insert on public.vii_client_reviews;
create policy vii_reviews_client_insert on public.vii_client_reviews
for insert to authenticated with check (
  client_user_id = (select auth.uid()) and status = 'pending'
  and exists (
    select 1 from public.vii_client_enrolment_requests er
    where er.client_user_id = (select auth.uid())
      and er.trainer_user_id = vii_client_reviews.trainer_user_id
      and er.status = 'accepted'
  )
);
drop policy if exists vii_reviews_trainer_read on public.vii_client_reviews;
create policy vii_reviews_trainer_read on public.vii_client_reviews
for select to authenticated using (trainer_user_id = (select auth.uid()) and status = 'approved');
drop policy if exists vii_reviews_admin_all on public.vii_client_reviews;
create policy vii_reviews_admin_all on public.vii_client_reviews
for all to authenticated using (public.is_vii_admin()) with check (public.is_vii_admin());
grant select, insert on public.vii_client_reviews to authenticated;
grant update on public.vii_client_reviews to authenticated;

-- Admin-only review RPC. A permanent ID is issued only after an explicit approval.
create or replace function public.vii_admin_review_trainer_application(
  p_application_id uuid,
  p_decision text,
  p_admin_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_app public.trainer_applications%rowtype;
  v_trainer_id uuid;
  v_next bigint;
  v_vii_id text;
  v_profile_id uuid;
begin
  if not public.is_vii_admin() then
    raise exception 'Admin permission required';
  end if;
  if p_decision not in ('approved','rejected','pending') then
    raise exception 'Decision must be approved, rejected or pending';
  end if;
  select * into v_app from public.trainer_applications where id = p_application_id for update;
  if not found then raise exception 'Trainer application not found'; end if;

  if p_decision = 'approved' then
    perform pg_advisory_xact_lock(hashtext('vii-permanent-trainer-id'));
    select id, coalesce(vii_id, vii_trainer_id) into v_profile_id, v_vii_id
      from public.trainer_profiles where user_id = v_app.user_id limit 1;
    if v_vii_id is null then
      select coalesce(max((regexp_match(coalesce(vii_id, vii_trainer_id, ''), '([0-9]+)$'))[1]::bigint), 0) + 1
        into v_next from public.trainer_profiles;
      v_vii_id := 'VII-' || lpad(v_next::text, 8, '0');
    end if;
    if v_profile_id is null then
      insert into public.trainer_profiles (
        user_id, vii_id, vii_trainer_id, full_name, biography, bio, profile_photo,
        country, city, specialisations, specializations, experience_years,
        verification_status, is_id_verified, is_public, membership_status, approved_at
      ) values (
        v_app.user_id, v_vii_id, v_vii_id, v_app.full_name, v_app.biography, v_app.biography,
        v_app.profile_photo, v_app.country, v_app.city, v_app.specialisations, v_app.specialisations,
        v_app.experience_years, 'verified', true, false, 'inactive', now()
      ) returning id into v_profile_id;
    else
      update public.trainer_profiles set
        vii_id = coalesce(vii_id, v_vii_id),
        vii_trainer_id = coalesce(vii_trainer_id, v_vii_id),
        full_name = v_app.full_name,
        biography = v_app.biography,
        bio = v_app.biography,
        profile_photo = coalesce(v_app.profile_photo, profile_photo),
        country = v_app.country,
        city = v_app.city,
        specialisations = v_app.specialisations,
        specializations = v_app.specialisations,
        experience_years = v_app.experience_years,
        verification_status = 'verified',
        is_id_verified = true,
        is_public = false,
        membership_status = coalesce(membership_status, 'inactive'),
        approved_at = now(), updated_at = now()
      where id = v_profile_id;
    end if;
    update public.profiles set role = 'trainer', account_type = 'trainer', updated_at = now() where id = v_app.user_id;
  end if;

  update public.trainer_applications set
    application_status = p_decision,
    admin_notes = p_admin_notes,
    reviewed_by = auth.uid(), reviewed_at = now(), updated_at = now()
  where id = p_application_id;

  return jsonb_build_object('success', true, 'decision', p_decision,
    'vii_id', case when p_decision = 'approved' then v_vii_id else null end,
    'trainer_profile_id', v_profile_id);
end;
$$;
revoke all on function public.vii_admin_review_trainer_application(uuid,text,text) from public;
grant execute on function public.vii_admin_review_trainer_application(uuid,text,text) to authenticated;

-- Trainer accepts or rejects an enrolment. Acceptance creates the trainer's client record.
create or replace function public.vii_trainer_process_enrolment(
  p_request_id uuid,
  p_decision text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_req public.vii_client_enrolment_requests%rowtype;
  v_client public.profiles%rowtype;
  v_client_id uuid;
begin
  if p_decision not in ('accepted','rejected') then raise exception 'Invalid decision'; end if;
  select * into v_req from public.vii_client_enrolment_requests
    where id = p_request_id and trainer_user_id = auth.uid() for update;
  if not found then raise exception 'Enrolment request not found for this trainer'; end if;
  if p_decision = 'accepted' then
    if not exists (select 1 from public.trainer_profiles tp where tp.user_id = auth.uid() and tp.verification_status = 'verified') then
      raise exception 'Only verified trainers can accept client enrolments';
    end if;
    select * into v_client from public.profiles where id = v_req.client_user_id;
    select id into v_client_id from public.clients
      where trainer_id = auth.uid() and user_id = v_req.client_user_id limit 1;
    if v_client_id is null then
      insert into public.clients (trainer_id, user_id, full_name, email, phone, start_date, client_status)
      values (auth.uid(), v_req.client_user_id, coalesce(v_client.full_name,'VII Client'), v_client.email, v_client.phone, current_date, 'active')
      returning id into v_client_id;
    end if;
  end if;
  update public.vii_client_enrolment_requests set status = p_decision, updated_at = now() where id = p_request_id;
  return jsonb_build_object('success', true, 'status', p_decision, 'client_id', v_client_id);
end;
$$;
revoke all on function public.vii_trainer_process_enrolment(uuid,text) from public;
grant execute on function public.vii_trainer_process_enrolment(uuid,text) to authenticated;

-- Private certificate bucket. Each trainer can upload only inside their own UUID folder.
insert into storage.buckets (id, name, public)
values ('vii-certificates', 'vii-certificates', false)
on conflict (id) do update set public = false;
drop policy if exists vii_certificates_upload_own on storage.objects;
create policy vii_certificates_upload_own on storage.objects
for insert to authenticated with check (
  bucket_id = 'vii-certificates' and (storage.foldername(name))[1] = (select auth.uid())::text
);
drop policy if exists vii_certificates_read_own_or_admin on storage.objects;
create policy vii_certificates_read_own_or_admin on storage.objects
for select to authenticated using (
  bucket_id = 'vii-certificates' and (
    (storage.foldername(name))[1] = (select auth.uid())::text or public.is_vii_admin()
  )
);

-- Admin access to the platform records. Existing owner-specific policies remain in place.
drop policy if exists vii_admin_read_profiles on public.profiles;
create policy vii_admin_read_profiles on public.profiles for select to authenticated using (public.is_vii_admin());
drop policy if exists vii_admin_read_clients on public.clients;
create policy vii_admin_read_clients on public.clients for select to authenticated using (public.is_vii_admin());
drop policy if exists vii_admin_read_applications on public.trainer_applications;
create policy vii_admin_read_applications on public.trainer_applications for select to authenticated using (public.is_vii_admin());
drop policy if exists vii_admin_read_trainer_profiles on public.trainer_profiles;
create policy vii_admin_read_trainer_profiles on public.trainer_profiles for select to authenticated using (public.is_vii_admin());

grant select on public.profiles, public.clients, public.trainer_applications, public.trainer_profiles to authenticated;

-- Admin summary numbers (read-only, admin-only).
create or replace function public.vii_admin_dashboard_summary()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v jsonb;
begin
  if not public.is_vii_admin() then raise exception 'Admin permission required'; end if;
  select jsonb_build_object(
    'registered_accounts', (select count(*) from public.profiles),
    'trainer_applications', (select count(*) from public.trainer_applications),
    'pending_applications', (select count(*) from public.trainer_applications where application_status = 'pending'),
    'verified_trainers', (select count(*) from public.trainer_profiles where verification_status = 'verified'),
    'clients', (select count(*) from public.profiles p where p.account_type = 'client' and p.role = 'client'),
    'client_records', (select count(*) from public.clients),
    'enrolment_requests', (select count(*) from public.vii_client_enrolment_requests),
    'pending_enrolments', (select count(*) from public.vii_client_enrolment_requests where status = 'pending'),
    'reviews', (select count(*) from public.vii_client_reviews),
    'pending_reviews', (select count(*) from public.vii_client_reviews where status = 'pending')
  ) into v;
  return v;
end;
$$;
revoke all on function public.vii_admin_dashboard_summary() from public;
grant execute on function public.vii_admin_dashboard_summary() to authenticated;

-- Allow authenticated users to read their own trainer application; admin can read all.
drop policy if exists vii_application_owner_read on public.trainer_applications;
create policy vii_application_owner_read on public.trainer_applications
for select to authenticated using (user_id = (select auth.uid()) or public.is_vii_admin());
drop policy if exists vii_application_owner_insert on public.trainer_applications;
create policy vii_application_owner_insert on public.trainer_applications
for insert to authenticated with check (user_id = (select auth.uid()) and application_status = 'pending');
grant insert, select on public.trainer_applications to authenticated;

-- IMPORTANT: keep profiles.role admin-only. Do not expose a role field in signup forms.

-- Public directory view exposes only fields intended for public trainer discovery.
create or replace view public.vii_public_trainers_v2 as
select id, user_id, vii_id, vii_trainer_id, full_name, profile_photo, country, city,
       experience_years, specialisations, specializations, verification_status,
       is_public, public_bio, bio, public_specialisations, public_profile_slug,
       total_clients, avg_rating, total_reviews
from public.trainer_profiles
where is_public = true and verification_status = 'verified';
grant select on public.vii_public_trainers_v2 to anon, authenticated;

-- Admin-only client listing excludes people who have applied as trainers.
create or replace view public.vii_admin_client_accounts with (security_invoker = true) as
select p.id, p.full_name, p.email, p.phone, p.country, p.city, p.created_at, p.role
from public.profiles p
where p.role = 'client' and p.account_type = 'client';
grant select on public.vii_admin_client_accounts to authenticated;

alter table public.profiles add column if not exists account_type text not null default 'client';
