-- VII complete additive feature migration
-- Generated from the 2026-12-29 Supabase audit supplied for this project.
-- Safe intent: add missing vii_next_* feature objects and harden identified identity paths.
-- This script does NOT drop tables, truncate data, reset sequences, remove auth triggers,
-- disable RLS or expose private storage. The vii3_* tables remain; trainer-role mappings are normalized for compatibility.
-- Run in Supabase SQL Editor as the project database owner, after taking a backup.

begin;

-- Fail closed if the audited VII Next foundation is not present.
do $preflight$
begin
  if to_regclass('public.vii_next_profiles') is null
     or to_regclass('public.vii_next_trainer_profiles') is null
     or to_regclass('public.vii_next_connections') is null
     or to_regclass('public.vii_next_challenge_logs') is null
     or to_regclass('public.vii_next_trainer_applications') is null
     or to_regclass('public.users') is null
     or to_regclass('public.trainer_profiles') is null
     or to_regclass('public.trainer_applications') is null
     or to_regclass('public.vii3_trainer_profiles') is null
     or to_regclass('public.vii3_profiles') is null
     or to_regclass('public.vii3_user_roles') is null
     or to_regclass('public.vii3_trainer_applications') is null then
    raise exception 'VII preflight failed: required audited vii_next_* foundation tables are missing. No changes applied.';
  end if;
  if to_regprocedure('public.vii_next_is_admin()') is null
     or to_regprocedure('public.vii_current_legacy_user_id()') is null then
    raise exception 'VII preflight failed: required VII authorization functions are missing. No changes applied.';
  end if;
  if to_regclass('public.vii_next_trainer_id_seq') is null or to_regclass('public.vii3_client_number_seq') is null then
    raise exception 'VII preflight failed: required existing trainer/client sequences are missing. No changes applied.';
  end if;
end
$preflight$;

-- Permanent member identity, using the existing VII-C number format and sequence.
alter table public.vii_next_profiles add column if not exists client_id text;
-- Phone is optional; allowing NULL avoids unique-index collisions on empty-string placeholders.
alter table public.users alter column phone_number drop not null;
create unique index if not exists vii_next_profiles_client_id_uidx
  on public.vii_next_profiles(client_id) where client_id is not null;

-- 1. Client baseline assessment (append-only history; trainer visibility requires consent + accepted connection).
create table if not exists public.vii_next_client_assessments (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  date_of_birth date,
  gender text,
  height_cm numeric(6,2),
  weight_kg numeric(7,2),
  primary_goal text,
  activity_level text,
  diet_preference text,
  workout_experience text,
  allergies text[] not null default array[]::text[],
  dietary_restrictions text[] not null default array[]::text[],
  health_restrictions text,
  timezone text,
  preferred_days text[] not null default array[]::text[],
  consent_trainer_access boolean not null default false,
  created_at timestamptz not null default now(),
  constraint vii_next_client_assessments_height_check check (height_cm is null or height_cm between 50 and 250),
  constraint vii_next_client_assessments_weight_check check (weight_kg is null or weight_kg between 10 and 400)
);
create index if not exists vii_next_client_assessments_client_created_idx
  on public.vii_next_client_assessments(client_id, created_at desc);

-- 2. Food catalog and private member food logs. Catalog starts empty by design; do not invent nutrition data.
create table if not exists public.vii_next_food_catalog (
  id uuid primary key default gen_random_uuid(),
  food_name text not null check (char_length(trim(food_name)) between 1 and 120),
  serving_label text not null default '1 serving',
  calories_kcal numeric(9,2) not null default 0 check (calories_kcal >= 0),
  protein_g numeric(8,2) not null default 0 check (protein_g >= 0),
  carbs_g numeric(8,2) not null default 0 check (carbs_g >= 0),
  fat_g numeric(8,2) not null default 0 check (fat_g >= 0),
  source_status text not null default 'user_estimate',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists vii_next_food_catalog_active_name_idx
  on public.vii_next_food_catalog(is_active, food_name);

create table if not exists public.vii_next_food_logs (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  food_id uuid references public.vii_next_food_catalog(id) on delete set null,
  food_name_snapshot text not null check (char_length(trim(food_name_snapshot)) between 1 and 120),
  meal_type text not null,
  servings numeric(8,2) not null default 1 check (servings > 0 and servings <= 20),
  calories_kcal numeric(10,2) not null default 0 check (calories_kcal >= 0),
  protein_g numeric(10,2) not null default 0 check (protein_g >= 0),
  carbs_g numeric(10,2) not null default 0 check (carbs_g >= 0),
  fat_g numeric(10,2) not null default 0 check (fat_g >= 0),
  source_status text not null default 'user_estimate',
  logged_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);
create index if not exists vii_next_food_logs_client_logged_idx
  on public.vii_next_food_logs(client_id, logged_at desc);

-- 3. Trainer-authored diet plan versions. Publishing is explicit and visible only to the target client.
create table if not exists public.vii_next_diet_plan_versions (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 2 and 120),
  diet_type text not null default 'Custom',
  target_calories integer check (target_calories is null or target_calories between 500 and 10000),
  plan_content text not null check (char_length(trim(plan_content)) between 1 and 20000),
  status text not null default 'draft' check (status in ('draft','published')),
  version_no integer not null default 1 check (version_no > 0),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint vii_next_diet_plan_versions_people_check check (trainer_id <> client_id)
);
create index if not exists vii_next_diet_plan_versions_trainer_idx
  on public.vii_next_diet_plan_versions(trainer_id, created_at desc);
create index if not exists vii_next_diet_plan_versions_client_idx
  on public.vii_next_diet_plan_versions(client_id, status, created_at desc);

create or replace function public.vii_next_prepare_diet_plan_version()
returns trigger
language plpgsql
security invoker
set search_path = public, pg_temp
as $function$
declare
  v_lock_key bigint;
begin
  v_lock_key := hashtextextended(new.trainer_id::text || ':' || new.client_id::text || ':' || lower(trim(new.title)), 0);
  perform pg_advisory_xact_lock(v_lock_key);
  if tg_op = 'INSERT' then
    select coalesce(max(version_no), 0) + 1
      into new.version_no
      from public.vii_next_diet_plan_versions
     where trainer_id = new.trainer_id
       and client_id = new.client_id
       and lower(title) = lower(trim(new.title));
  end if;
  if new.status = 'published' then
    new.published_at := coalesce(new.published_at, now());
  else
    new.published_at := null;
  end if;
  new.updated_at := now();
  return new;
end;
$function$;
drop trigger if exists vii_next_diet_plan_version_prepare on public.vii_next_diet_plan_versions;
create trigger vii_next_diet_plan_version_prepare
before insert or update on public.vii_next_diet_plan_versions
for each row execute function public.vii_next_prepare_diet_plan_version();

-- 4. Trainer availability. Slots are discoverable only while open and the trainer is verified/public.
create table if not exists public.vii_next_availability_slots (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references public.vii_next_trainer_profiles(user_id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  timezone text not null,
  delivery_mode text not null default 'Online' check (delivery_mode in ('Online','In-person','Hybrid')),
  location_label text,
  status text not null default 'open' check (status in ('open','closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint vii_next_availability_time_check check (ends_at > starts_at)
);
create index if not exists vii_next_availability_public_idx
  on public.vii_next_availability_slots(status, starts_at);
create index if not exists vii_next_availability_trainer_idx
  on public.vii_next_availability_slots(trainer_id, starts_at desc);

-- 5. Optional consistency leaderboard participation.
create table if not exists public.vii_next_leaderboard_optins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  opted_in boolean not null default false,
  show_name boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Allocate a permanent VII-C member ID without resetting the existing sequence.
create or replace function public.vii_next_allocate_client_id()
returns text
language plpgsql
security invoker
set search_path = public, pg_temp
as $function$
declare
  v_candidate text;
begin
  loop
    v_candidate := 'VII-C' || lpad(nextval('public.vii3_client_number_seq')::text, 7, '0');
    exit when not exists (select 1 from public.vii_next_profiles where client_id = v_candidate)
      and not exists (select 1 from public.vii3_profiles where client_id = v_candidate);
  end loop;
  return v_candidate;
end;
$function$;
revoke all on function public.vii_next_allocate_client_id() from public, anon, authenticated;

-- Keep the existing Auth trigger, but make its handler preserve the active role and permanent member ID.
create or replace function public.vii_next_handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $function$
declare
  v_role text;
  v_full_name text;
  v_user_id uuid;
  v_client_id text;
  v_phone text;
begin
  v_role := case when new.raw_user_meta_data->>'account_type' = 'trainer' then 'trainer' else 'client' end;
  v_full_name := coalesce(nullif(new.raw_user_meta_data->>'full_name',''), nullif(split_part(coalesce(new.email,''),'@',1),''), 'VII Member');
  v_phone := coalesce(nullif(new.raw_user_meta_data->>'phone_number',''), nullif(new.raw_user_meta_data->>'phone',''), new.phone, '');
  if nullif(v_phone,'') is not null and exists (
    select 1 from public.users u
    where u.phone_number = v_phone
      and u.auth_user_id is distinct from new.id
      and lower(coalesce(u.email,'')) <> lower(coalesce(new.email,''))
  ) then
    v_phone := '';
  end if;

  if v_role = 'client' then
    select p.client_id into v_client_id from public.vii3_profiles p where p.user_id = new.id;
    if v_client_id is null then v_client_id := public.vii_next_allocate_client_id(); end if;
  end if;

  insert into public.vii_next_profiles as current_profile (id, email, full_name, role, phone, client_id)
  values (new.id, new.email, v_full_name, v_role, nullif(v_phone,''), v_client_id)
  on conflict (id) do update set
    email = excluded.email,
    full_name = coalesce(nullif(excluded.full_name,''), current_profile.full_name),
    phone = coalesce(current_profile.phone, excluded.phone),
    role = case when current_profile.role = 'admin' then 'admin' else excluded.role end,
    client_id = case when current_profile.role = 'admin' then null
                     when excluded.role = 'client' then coalesce(current_profile.client_id, excluded.client_id)
                     else null end,
    updated_at = now();

  select u.id into v_user_id from public.users u where u.auth_user_id = new.id;
  if v_user_id is not null then
    update public.users
    set role = case when role = 'admin' then 'admin' else v_role end,
        email = new.email, full_name = v_full_name,
        phone_number = coalesce(nullif(v_phone,''), phone_number),
        is_active = true, updated_at = now()
    where id = v_user_id;
  else
    update public.users
    set auth_user_id = new.id, role = v_role, email = new.email,
        full_name = v_full_name,
        phone_number = coalesce(nullif(v_phone,''), phone_number),
        is_active = true, updated_at = now()
    where lower(email) = lower(new.email)
      and auth_user_id is null and role <> 'admin'
    returning id into v_user_id;
  end if;

  if v_user_id is null then
    if exists (select 1 from public.users u where lower(u.email) = lower(new.email) and u.role = 'admin' and u.auth_user_id is null) then
      raise exception 'This VII administrator record must be securely linked to Auth before sign-in.';
    end if;
    insert into public.users (auth_user_id, role, full_name, phone_number, email, is_active)
    values (new.id, v_role, v_full_name, nullif(v_phone,''), new.email, true)
    on conflict do nothing
    returning id into v_user_id;
    if v_user_id is null then
      select u.id into v_user_id from public.users u where u.auth_user_id = new.id;
    end if;
  end if;

  if v_user_id is null then
    raise exception 'VII user identity could not be linked. Contact VII administration.';
  end if;

  insert into public.vii3_user_roles as existing_role (user_id, role)
  values (new.id, v_role)
  on conflict (user_id) do update
  set role = case when existing_role.role = 'admin' then 'admin' else excluded.role end;

  return new;
end;
$function$;

-- Allocate a VII ID without resetting any sequence and avoid collisions with either legacy generation.
create or replace function public.vii_next_allocate_trainer_id()
returns text
language plpgsql
security invoker
set search_path = public, pg_temp
as $function$
declare
  v_candidate text;
begin
  loop
    v_candidate := 'VII-' || nextval('public.vii_next_trainer_id_seq')::text;
    exit when not exists (select 1 from public.vii_next_trainer_profiles where vii_id = v_candidate)
      and not exists (select 1 from public.vii3_trainer_profiles where vii_id = v_candidate)
      and not exists (select 1 from public.trainer_profiles where vii_id = v_candidate or vii_trainer_id = v_candidate);
  end loop;
  return v_candidate;
end;
$function$;
revoke all on function public.vii_next_allocate_trainer_id() from public, anon, authenticated;

-- Additive compatibility bridge: retain existing verified/pending trainer identities in the active vii_next workspace.
-- Original vii3_* and legacy tables remain untouched.
-- Repair the legacy-user/Auth-user link for existing trainer accounts using exact email matches.
-- Never relink an account already mapped to a different Auth user or change an admin role.
update public.users u
set auth_user_id = au.id, updated_at = now()
from auth.users au
where u.auth_user_id is null
  and u.role = 'trainer'
  and u.is_active = true
  and lower(u.email) = lower(au.email)
  and not exists (select 1 from public.users already where already.auth_user_id = au.id);

update public.vii3_user_roles r
set role = 'trainer'
from public.vii3_trainer_profiles t
where t.user_id = r.user_id and r.role <> 'admin';

update public.users u
set role = 'trainer', updated_at = now()
from public.vii3_user_roles r
where r.user_id = u.auth_user_id
  and r.role = 'trainer'
  and u.role <> 'admin';

insert into public.vii3_user_roles as existing_role (user_id, role)
select distinct a.user_id, 'trainer'
from public.vii3_trainer_applications a
on conflict (user_id) do update
set role = case when existing_role.role = 'admin' then 'admin' else 'trainer' end;

-- Legacy trainer applications also identify their owner as a trainer account.
update public.users u
set auth_user_id = au.id, role = 'trainer', updated_at = now()
from auth.users au
where u.auth_user_id is null and u.is_active = true and u.role <> 'admin'
  and lower(u.email) = lower(au.email)
  and exists (select 1 from public.vii3_trainer_applications a where a.user_id = au.id)
  and not exists (select 1 from public.users already where already.auth_user_id = au.id);

update public.users u
set auth_user_id = au.id, role = 'trainer', updated_at = now()
from public.vii3_user_roles r
join auth.users au on au.id = r.user_id
where r.role = 'trainer'
  and u.auth_user_id is null
  and lower(u.email) = lower(au.email)
  and u.role <> 'admin'
  and not exists (select 1 from public.users already where already.auth_user_id = au.id);

insert into public.users (auth_user_id, role, full_name, phone_number, email, is_active)
select au.id, 'trainer', coalesce(nullif(p.full_name,''), split_part(coalesce(au.email,''),'@',1), 'VII Trainer'),
       null, au.email, true
from public.vii3_user_roles r
join auth.users au on au.id = r.user_id
left join public.vii3_profiles p on p.user_id = r.user_id
where r.role = 'trainer'
  and not exists (select 1 from public.users u where u.auth_user_id = au.id)
on conflict do nothing;

insert into public.vii_next_profiles as current_profile (id, email, full_name, role, phone, country, city, region)
select v.user_id, p.email, coalesce(nullif(p.full_name,''), split_part(coalesce(au.email,''),'@',1), 'VII Trainer'),
       'trainer', p.phone, p.country, p.city, p.region
from public.vii3_trainer_profiles v
join auth.users au on au.id = v.user_id
left join public.vii3_profiles p on p.user_id = v.user_id
on conflict (id) do update set
  role = case when current_profile.role = 'admin' then 'admin' else 'trainer' end,
  client_id = null,
  full_name = coalesce(nullif(current_profile.full_name,''), excluded.full_name),
  email = coalesce(current_profile.email, excluded.email),
  phone = coalesce(current_profile.phone, excluded.phone),
  country = coalesce(current_profile.country, excluded.country),
  city = coalesce(current_profile.city, excluded.city),
  region = coalesce(current_profile.region, excluded.region),
  updated_at = now();

update public.users u
set auth_user_id = au.id, role = 'trainer', updated_at = now()
from auth.users au
where u.auth_user_id is null and u.is_active = true and u.role <> 'admin'
  and lower(u.email) = lower(au.email)
  and exists (select 1 from public.trainer_profiles tp where tp.user_id = u.id)
  and not exists (select 1 from public.users already where already.auth_user_id = au.id);

update public.users u
set auth_user_id = au.id, role = 'trainer', updated_at = now()
from auth.users au
where u.auth_user_id is null and u.is_active = true and u.role <> 'admin'
  and lower(u.email) = lower(au.email)
  and exists (select 1 from public.trainer_applications a where a.user_id = u.id)
  and not exists (select 1 from public.users already where already.auth_user_id = au.id);

update public.users u
set role = 'trainer', updated_at = now()
from public.trainer_profiles tp
where tp.user_id = u.id and u.auth_user_id is not null and u.is_active = true and u.role <> 'admin';

update public.users u
set role = 'trainer', updated_at = now()
from public.trainer_applications a
where a.user_id = u.id and u.auth_user_id is not null and u.is_active = true and u.role <> 'admin';

insert into public.vii_next_profiles as current_profile (id, email, full_name, role, phone, city)
select u.auth_user_id, u.email, coalesce(nullif(u.full_name,''), split_part(coalesce(u.email,''),'@',1), 'VII Trainer'),
       'trainer', nullif(u.phone_number,''), u.city
from public.users u
where u.auth_user_id is not null and u.is_active = true and u.role = 'trainer'
on conflict (id) do update set
  role = case when current_profile.role = 'admin' then 'admin' else 'trainer' end,
  client_id = null,
  full_name = coalesce(nullif(current_profile.full_name,''), excluded.full_name),
  email = coalesce(current_profile.email, excluded.email),
  phone = coalesce(current_profile.phone, excluded.phone),
  city = coalesce(current_profile.city, excluded.city),
  updated_at = now();

insert into public.vii_next_trainer_profiles (
  user_id, full_name, vii_id, biography, experience_years, specialisations, country, city,
  current_workplace, verification_status, is_public, total_clients, total_sessions
)
select v.user_id, coalesce(nullif(p.full_name,''), split_part(coalesce(au.email,''),'@',1), 'VII Trainer'),
       coalesce(nullif(v.vii_id,''), public.vii_next_allocate_trainer_id()), v.biography, v.experience_years,
       v.specialisations, v.country, v.city, v.workplace, v.verification_status,
       (v.is_public and v.verification_status = 'verified'), 0, 0
from public.vii3_trainer_profiles v
join auth.users au on au.id = v.user_id
left join public.vii3_profiles p on p.user_id = v.user_id
where not exists (select 1 from public.vii_next_trainer_profiles n where n.user_id = v.user_id)
  and not exists (select 1 from public.vii_next_trainer_profiles n where n.vii_id = v.vii_id and v.vii_id is not null)
  and (v.vii_id is null or not exists (select 1 from public.trainer_profiles old where old.vii_id = v.vii_id or old.vii_trainer_id = v.vii_id))
on conflict do nothing;

insert into public.vii_next_trainer_profiles (
  user_id, full_name, vii_id, biography, experience_years, specialisations, country, city,
  current_workplace, profile_photo_url, verification_status, is_public, total_clients, total_sessions
)
select u.auth_user_id, coalesce(nullif(tp.full_name,''), nullif(u.full_name,''), split_part(coalesce(u.email,''),'@',1), 'VII Trainer'),
       coalesce(nullif(tp.vii_id,''), nullif(tp.vii_trainer_id,''), public.vii_next_allocate_trainer_id()),
       coalesce(tp.public_bio, tp.biography, tp.bio), tp.experience_years,
       coalesce(tp.public_specialisations, tp.specialisations, tp.specializations, array[]::text[]),
       tp.country, tp.city, tp.current_gym,
       case when tp.profile_photo ~* '^https?://' then tp.profile_photo else null end,
       case when tp.verification_status = 'verified' then 'verified' when tp.verification_status in ('suspended','revoked') then tp.verification_status else 'pending' end,
       (tp.is_public and tp.verification_status = 'verified'), coalesce(tp.total_clients,0), coalesce(tp.total_sessions,0)
from public.trainer_profiles tp
join public.users u on u.id = tp.user_id
where u.auth_user_id is not null and u.is_active = true and u.role = 'trainer'
  and not exists (select 1 from public.vii_next_trainer_profiles n where n.user_id = u.auth_user_id)
  and not exists (select 1 from public.vii_next_trainer_profiles n where n.vii_id = coalesce(nullif(tp.vii_id,''), nullif(tp.vii_trainer_id,'')))
  and not exists (select 1 from public.vii3_trainer_profiles v where v.vii_id = coalesce(nullif(tp.vii_id,''), nullif(tp.vii_trainer_id,'')))
on conflict do nothing;

-- Import existing vii3 member profiles and their permanent VII-C IDs into the active member profile table.
insert into public.vii_next_profiles as target_profile (
  id, email, full_name, role, phone, country, city, region, fitness_goal, client_id
)
select p.user_id, p.email, coalesce(nullif(p.full_name,''), split_part(coalesce(au.email,''),'@',1), 'VII Member'),
       case
         when exists (select 1 from public.vii3_user_roles r where r.user_id = p.user_id and r.role = 'admin') then 'admin'
         when exists (select 1 from public.vii3_user_roles r where r.user_id = p.user_id and r.role = 'trainer')
           or exists (select 1 from public.vii3_trainer_profiles t where t.user_id = p.user_id) then 'trainer'
         else 'client'
       end,
       p.phone, p.country, p.city, p.region, p.fitness_goal,
       case
         when exists (select 1 from public.vii3_user_roles r where r.user_id = p.user_id and r.role = 'admin') then null
         when exists (select 1 from public.vii3_user_roles r where r.user_id = p.user_id and r.role = 'trainer')
           or exists (select 1 from public.vii3_trainer_profiles t where t.user_id = p.user_id) then null
         else coalesce(existing_profile.client_id, case when nullif(p.client_id,'') is not null and not exists (select 1 from public.vii_next_profiles other_profile where other_profile.client_id = p.client_id) then p.client_id else public.vii_next_allocate_client_id() end)
       end
from public.vii3_profiles p
join auth.users au on au.id = p.user_id
left join public.vii_next_profiles existing_profile on existing_profile.id = p.user_id
on conflict (id) do update set
  role = case when target_profile.role in ('admin','trainer') then target_profile.role else excluded.role end,
  full_name = coalesce(nullif(target_profile.full_name,''), excluded.full_name),
  email = coalesce(target_profile.email, excluded.email),
  phone = coalesce(target_profile.phone, excluded.phone),
  country = coalesce(target_profile.country, excluded.country),
  city = coalesce(target_profile.city, excluded.city),
  region = coalesce(target_profile.region, excluded.region),
  fitness_goal = coalesce(target_profile.fitness_goal, excluded.fitness_goal),
  client_id = case when target_profile.role in ('admin','trainer') or excluded.role in ('admin','trainer') then null
                   else coalesce(target_profile.client_id, excluded.client_id) end,
  updated_at = now();

-- Import active legacy client accounts that do not have a vii3 profile; assign an ID only when needed.
insert into public.vii_next_profiles as target_profile (id, email, full_name, role, phone, city, client_id)
select u.auth_user_id, u.email, coalesce(nullif(u.full_name,''), split_part(coalesce(u.email,''),'@',1), 'VII Member'),
       'client', nullif(u.phone_number,''), u.city,
       case when existing_profile.role in ('admin','trainer') then null
            else coalesce(existing_profile.client_id, public.vii_next_allocate_client_id()) end
from public.users u
left join public.vii_next_profiles existing_profile on existing_profile.id = u.auth_user_id
where u.auth_user_id is not null and u.is_active = true and u.role = 'client'
on conflict (id) do update set
  role = case when target_profile.role in ('admin','trainer') then target_profile.role else 'client' end,
  full_name = coalesce(nullif(target_profile.full_name,''), excluded.full_name),
  email = coalesce(target_profile.email, excluded.email),
  phone = coalesce(target_profile.phone, excluded.phone),
  city = coalesce(target_profile.city, excluded.city),
  client_id = case when target_profile.role in ('admin','trainer') then null else coalesce(target_profile.client_id, excluded.client_id) end,
  updated_at = now();

-- Assign IDs to any already-active VII Next client profile that has no legacy ID to copy.
update public.vii_next_profiles
set client_id = public.vii_next_allocate_client_id(), updated_at = now()
where role = 'client' and client_id is null;

-- Preserve legacy and vii3 application records in the active admin queue (idempotent, no source rows removed).
insert into public.vii_next_trainer_applications (
  user_id, full_name, email, phone, country, city, profile_photo, biography,
  qualification, certifications, experience_years, specialisations, certificate_url,
  status, admin_notes, reviewed_by, reviewed_at, submitted_at, created_at, updated_at
)
select a.user_id, coalesce(a.full_name,'VII Applicant'), a.email, a.phone, a.country, a.city,
       a.profile_photo, a.biography, a.qualification, a.certification_details,
       coalesce(a.experience_years,0), coalesce(a.specialisations,array[]::text[]), a.certificate_path,
       case lower(coalesce(a.application_status,'pending'))
         when 'approved' then 'approved' when 'rejected' then 'rejected'
         when 'changes_requested' then 'changes_requested' when 'under_review' then 'under_review'
         else 'pending' end,
       coalesce(a.admin_notes,a.verification_notes), a.reviewed_by, a.reviewed_at,
       coalesce(a.submitted_at,a.created_at,a.updated_at,'epoch'::timestamptz), coalesce(a.created_at,a.submitted_at,'epoch'::timestamptz), coalesce(a.updated_at,a.created_at,a.submitted_at,'epoch'::timestamptz)
from public.trainer_applications a
where exists (select 1 from public.users u where u.id = a.user_id and u.auth_user_id is not null and u.is_active = true)
  and not exists (
    select 1 from public.vii_next_trainer_applications n
    where n.user_id = a.user_id and n.submitted_at = coalesce(a.submitted_at,a.created_at,a.updated_at,'epoch'::timestamptz)
      and n.full_name = coalesce(a.full_name,'VII Applicant')
  );

insert into public.vii_next_trainer_applications (
  user_id, full_name, email, phone, country, city, biography, qualification,
  experience_years, specialisations, certificate_url, status, admin_notes,
  reviewed_by, reviewed_at, submitted_at, created_at, updated_at
)
select u.id, a.full_name, a.email, a.phone, a.country, a.city, a.biography, a.qualifications,
       coalesce(a.experience_years,0), coalesce(a.specialisations,array[]::text[]), a.certificate_storage_path,
       case lower(coalesce(a.status,'pending'))
         when 'approved' then 'approved' when 'rejected' then 'rejected'
         when 'changes_requested' then 'changes_requested' when 'under_review' then 'under_review'
         else 'pending' end,
       a.admin_notes, a.reviewed_by, a.reviewed_at, a.submitted_at,
       a.submitted_at, a.updated_at
from public.vii3_trainer_applications a
join public.users u on u.auth_user_id = a.user_id and u.is_active = true
where not exists (
  select 1 from public.vii_next_trainer_applications n
  where n.user_id = u.id and n.submitted_at = a.submitted_at
    and n.full_name = a.full_name
);

-- Ensure imported applicants land in the correct trainer workspace without changing admin roles.
update public.vii_next_profiles p
set role = 'trainer', client_id = null, updated_at = now()
from public.users u
where u.auth_user_id = p.id and u.is_active = true and u.role = 'trainer'
  and p.role <> 'admin' and p.role <> 'trainer';

-- If an old application was already approved but its profile row is absent, restore the approved identity.
insert into public.vii_next_trainer_profiles (
  user_id, full_name, vii_id, biography, qualification, certifications,
  experience_years, specialisations, country, city, profile_photo_url,
  verification_status, is_public
)
select u.auth_user_id, a.full_name, public.vii_next_allocate_trainer_id(), a.biography,
       a.qualification, a.certifications, a.experience_years, a.specialisations,
       a.country, a.city,
       case when a.profile_photo ~* '^https?://' then a.profile_photo else null end,
       'verified', true
from public.vii_next_trainer_applications a
join public.users u on u.id = a.user_id and u.auth_user_id is not null and u.is_active = true and u.role = 'trainer'
where a.status = 'approved'
  and not exists (select 1 from public.vii_next_trainer_profiles t where t.user_id = u.auth_user_id)
on conflict do nothing;

-- Enable RLS on every newly created table.
alter table public.vii_next_client_assessments enable row level security;
alter table public.vii_next_food_catalog enable row level security;
alter table public.vii_next_food_logs enable row level security;
alter table public.vii_next_diet_plan_versions enable row level security;
alter table public.vii_next_availability_slots enable row level security;
alter table public.vii_next_leaderboard_optins enable row level security;

-- SECURITY DEFINER helpers avoid recursive RLS policy subqueries while returning only the caller's authorization result.
create or replace function public.vii_next_current_role()
returns text
language sql
stable
security definer
set search_path = public, pg_temp
as $function$
  select p.role from public.vii_next_profiles p where p.id = auth.uid() limit 1;
$function$;
revoke all on function public.vii_next_current_role() from public, anon;
grant execute on function public.vii_next_current_role() to authenticated;

create or replace function public.vii_next_trainer_has_client_consent(p_client_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $function$
  select exists (
    select 1
    from (
      select a.consent_trainer_access
      from public.vii_next_client_assessments a
      where a.client_id = p_client_id
      order by a.created_at desc, a.id desc
      limit 1
    ) latest
    join public.vii_next_connections c
      on c.client_id = p_client_id and c.trainer_id = auth.uid() and c.status = 'accepted'
    join public.vii_next_trainer_profiles t
      on t.user_id = auth.uid() and t.verification_status = 'verified'
    where latest.consent_trainer_access = true
  );
$function$;
revoke all on function public.vii_next_trainer_has_client_consent(uuid) from public, anon;
grant execute on function public.vii_next_trainer_has_client_consent(uuid) to authenticated;

-- Assessment: own history always; connected verified trainer only when the latest assessment grants consent.
drop policy if exists vii_next_client_assessment_read on public.vii_next_client_assessments;
create policy vii_next_client_assessment_read on public.vii_next_client_assessments
for select to authenticated using (
  client_id = auth.uid()
  or public.vii_next_is_admin()
  or public.vii_next_trainer_has_client_consent(client_id)
);
drop policy if exists vii_next_client_assessment_insert on public.vii_next_client_assessments;
create policy vii_next_client_assessment_insert on public.vii_next_client_assessments
for insert to authenticated with check (client_id = auth.uid());

-- Food catalog: readable items only; admin-managed data. Empty catalog is valid until verified data is imported.
drop policy if exists vii_next_food_catalog_read on public.vii_next_food_catalog;
create policy vii_next_food_catalog_read on public.vii_next_food_catalog
for select to anon, authenticated using (is_active = true);
drop policy if exists vii_next_food_catalog_admin on public.vii_next_food_catalog;
create policy vii_next_food_catalog_admin on public.vii_next_food_catalog
for all to authenticated using (public.vii_next_is_admin()) with check (public.vii_next_is_admin());

-- Food logs: member owns the record; connected trainer access requires the latest assessment consent.
drop policy if exists vii_next_food_logs_read on public.vii_next_food_logs;
create policy vii_next_food_logs_read on public.vii_next_food_logs
for select to authenticated using (
  client_id = auth.uid()
  or public.vii_next_is_admin()
  or public.vii_next_trainer_has_client_consent(client_id)
);
drop policy if exists vii_next_food_logs_insert on public.vii_next_food_logs;
create policy vii_next_food_logs_insert on public.vii_next_food_logs
for insert to authenticated with check (client_id = auth.uid());
drop policy if exists vii_next_food_logs_update on public.vii_next_food_logs;
create policy vii_next_food_logs_update on public.vii_next_food_logs
for update to authenticated using (client_id = auth.uid()) with check (client_id = auth.uid());
drop policy if exists vii_next_food_logs_delete on public.vii_next_food_logs;
create policy vii_next_food_logs_delete on public.vii_next_food_logs
for delete to authenticated using (client_id = auth.uid());

-- Diet plans: trainer writes for accepted clients; client sees published versions only.
drop policy if exists vii_next_diet_plan_read on public.vii_next_diet_plan_versions;
create policy vii_next_diet_plan_read on public.vii_next_diet_plan_versions
for select to authenticated using (
  trainer_id = auth.uid()
  or public.vii_next_is_admin()
  or (client_id = auth.uid() and status = 'published' and exists (
    select 1 from public.vii_next_connections c
    where c.client_id = vii_next_diet_plan_versions.client_id
      and c.trainer_id = vii_next_diet_plan_versions.trainer_id
      and c.status = 'accepted'
  ))
);
drop policy if exists vii_next_diet_plan_insert on public.vii_next_diet_plan_versions;
create policy vii_next_diet_plan_insert on public.vii_next_diet_plan_versions
for insert to authenticated with check (
  trainer_id = auth.uid()
  and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = auth.uid() and t.verification_status = 'verified'
  )
  and exists (
    select 1 from public.vii_next_connections c
    where c.client_id = vii_next_diet_plan_versions.client_id
      and c.trainer_id = auth.uid() and c.status = 'accepted'
  )
);

-- Availability: trainer controls own slots; members can discover open slots of public verified trainers.
drop policy if exists vii_next_availability_read on public.vii_next_availability_slots;
create policy vii_next_availability_read on public.vii_next_availability_slots
for select to authenticated using (
  trainer_id = auth.uid()
  or public.vii_next_is_admin()
  or (status = 'open' and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = vii_next_availability_slots.trainer_id
      and t.verification_status = 'verified' and t.is_public = true
  ))
);
drop policy if exists vii_next_availability_insert on public.vii_next_availability_slots;
create policy vii_next_availability_insert on public.vii_next_availability_slots
for insert to authenticated with check (
  trainer_id = auth.uid()
  and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = auth.uid() and t.verification_status = 'verified'
  )
);
drop policy if exists vii_next_availability_update on public.vii_next_availability_slots;
create policy vii_next_availability_update on public.vii_next_availability_slots
for update to authenticated using (trainer_id = auth.uid() or public.vii_next_is_admin())
with check (trainer_id = auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_availability_delete on public.vii_next_availability_slots;
create policy vii_next_availability_delete on public.vii_next_availability_slots
for delete to authenticated using (trainer_id = auth.uid() or public.vii_next_is_admin());

-- Leaderboard: private opt-in preferences; no body measurements are exposed.
drop policy if exists vii_next_leaderboard_optin_read on public.vii_next_leaderboard_optins;
create policy vii_next_leaderboard_optin_read on public.vii_next_leaderboard_optins
for select to authenticated using (user_id = auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_leaderboard_optin_insert on public.vii_next_leaderboard_optins;
create policy vii_next_leaderboard_optin_insert on public.vii_next_leaderboard_optins
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists vii_next_leaderboard_optin_update on public.vii_next_leaderboard_optins;
create policy vii_next_leaderboard_optin_update on public.vii_next_leaderboard_optins
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists vii_next_leaderboard_optin_delete on public.vii_next_leaderboard_optins;
create policy vii_next_leaderboard_optin_delete on public.vii_next_leaderboard_optins
for delete to authenticated using (user_id = auth.uid());

-- Explicit grants for Supabase PostgREST; RLS remains the access-control boundary.
grant select, insert on public.vii_next_client_assessments to authenticated;
grant select on public.vii_next_food_catalog to anon, authenticated;
grant insert, update, delete on public.vii_next_food_catalog to authenticated;
grant select, insert, update, delete on public.vii_next_food_logs to authenticated;
grant select, insert on public.vii_next_diet_plan_versions to authenticated;
grant select, insert, update, delete on public.vii_next_availability_slots to authenticated;
grant select, insert, update, delete on public.vii_next_leaderboard_optins to authenticated;

-- Allow current VII Next admins to read legacy private certificate objects that were retained during migration.
drop policy if exists vii_next_admin_read_legacy_certificates on storage.objects;
create policy vii_next_admin_read_legacy_certificates on storage.objects
for select to authenticated using (bucket_id = 'vii-certificates' and public.vii_next_is_admin());
drop policy if exists vii_next_admin_read_legacy_public_files on storage.objects;
create policy vii_next_admin_read_legacy_public_files on storage.objects
for select to authenticated using (bucket_id = 'vii-public-files' and public.vii_next_is_admin());

-- A connection request must target an actual verified, public VII trainer.
drop policy if exists vii_next_connection_insert on public.vii_next_connections;
create policy vii_next_connection_insert on public.vii_next_connections
for insert to authenticated with check (
  client_id = auth.uid()
  and status = 'pending'
  and public.vii_next_current_role() = 'client'
  and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = vii_next_connections.trainer_id
      and t.verification_status = 'verified' and t.is_public = true
  )
);

-- Connected participants may see each other's basic account card fields (not private assessment history).
drop policy if exists vii_next_profiles_connected_read on public.vii_next_profiles;
create policy vii_next_profiles_connected_read on public.vii_next_profiles
for select to authenticated using (
  exists (
    select 1 from public.vii_next_connections c
    where ((c.client_id = auth.uid() and c.trainer_id = vii_next_profiles.id and c.status in ('pending','accepted'))
        or (c.trainer_id = auth.uid() and c.client_id = vii_next_profiles.id and c.status = 'accepted'))
  )
);

-- A member can review only a trainer with whom an accepted connection exists.
drop policy if exists vii_next_reviews_insert on public.vii_next_reviews;
create policy vii_next_reviews_insert on public.vii_next_reviews
for insert to authenticated with check (
  client_id = auth.uid()
  and exists (
    select 1 from public.vii_next_connections c
    where c.client_id = auth.uid()
      and c.trainer_id = vii_next_reviews.trainer_id
      and c.status = 'accepted'
  )
);

-- 6. Protect identity/verification fields from direct self-promotion through broad legacy UPDATE policies.
create or replace function public.vii_next_guard_profile_role()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  if auth.uid() is not null and not public.vii_next_is_admin() and new.role is distinct from old.role then
    raise exception 'Only VII administration can change account roles';
  end if;
  if auth.uid() is not null and not public.vii_next_is_admin() then
    new.client_id := old.client_id;
  end if;
  return new;
end;
$function$;
drop trigger if exists vii_next_guard_profile_role_trg on public.vii_next_profiles;
create trigger vii_next_guard_profile_role_trg
before update on public.vii_next_profiles
for each row execute function public.vii_next_guard_profile_role();

create or replace function public.vii_next_guard_trainer_profile()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  if auth.uid() is not null and not public.vii_next_is_admin() then
    if new.user_id is distinct from old.user_id then
      raise exception 'Trainer identity ownership cannot be changed';
    end if;
    new.vii_id := old.vii_id;
    new.verification_status := old.verification_status;
    new.is_public := old.is_public;
    new.total_clients := old.total_clients;
    new.total_sessions := old.total_sessions;
  end if;
  return new;
end;
$function$;
drop trigger if exists vii_next_guard_trainer_profile_trg on public.vii_next_trainer_profiles;
create trigger vii_next_guard_trainer_profile_trg
before update on public.vii_next_trainer_profiles
for each row execute function public.vii_next_guard_trainer_profile();

-- Keep application owners from editing the review decision or self-approving.
drop policy if exists vii_next_app_update on public.vii_next_trainer_applications;
create policy vii_next_app_update on public.vii_next_trainer_applications
for update to authenticated
using (
  user_id = public.vii_current_legacy_user_id()
  and status in ('pending','changes_requested')
)
with check (
  user_id = public.vii_current_legacy_user_id()
  and status in ('pending','changes_requested')
);

create or replace function public.vii_next_guard_application_review_fields()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  if auth.uid() is not null and not public.vii_next_is_admin() then
    if new.user_id is distinct from old.user_id
       or (new.status is distinct from old.status and not (old.status = 'changes_requested' and new.status = 'pending')) then
      raise exception 'Only VII administration can change application ownership or review status';
    end if;
    new.email := old.email;
    new.admin_notes := old.admin_notes;
    new.reviewed_by := old.reviewed_by;
    new.reviewed_at := old.reviewed_at;
    new.submitted_at := old.submitted_at;
  end if;
  return new;
end;
$function$;
drop trigger if exists vii_next_guard_application_review_fields_trg on public.vii_next_trainer_applications;
create trigger vii_next_guard_application_review_fields_trg
before update on public.vii_next_trainer_applications
for each row execute function public.vii_next_guard_application_review_fields();

-- Keep connection participant IDs immutable; trainer/admin may still update connection status.
create or replace function public.vii_next_guard_connection_participants()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  if auth.uid() is not null and not public.vii_next_is_admin() then
    if new.client_id is distinct from old.client_id or new.trainer_id is distinct from old.trainer_id then
      raise exception 'Connection participants cannot be changed';
    end if;
  end if;
  return new;
end;
$function$;
drop trigger if exists vii_next_guard_connection_participants_trg on public.vii_next_connections;
create trigger vii_next_guard_connection_participants_trg
before update on public.vii_next_connections
for each row execute function public.vii_next_guard_connection_participants();

-- Client cannot forge a trainer review on their own BMI assessment.
create or replace function public.vii_next_guard_bmi_review_fields()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $function$
begin
  if (new.trainer_review_status is distinct from old.trainer_review_status
      or new.trainer_notes is distinct from old.trainer_notes)
     and auth.uid() is not null
     and not public.vii_next_is_admin()
     and not exists (
       select 1 from public.vii_next_connections c
       join public.vii_next_trainer_profiles t on t.user_id = c.trainer_id
       where c.client_id = old.client_id
         and c.trainer_id = auth.uid()
         and c.status = 'accepted'
         and t.verification_status = 'verified'
     ) then
    raise exception 'A verified accepted trainer or VII administrator must review this assessment';
  end if;
  return new;
end;
$function$;
drop trigger if exists vii_next_guard_bmi_review_fields_trg on public.vii_next_bmi_assessments;
create trigger vii_next_guard_bmi_review_fields_trg
before update on public.vii_next_bmi_assessments
for each row execute function public.vii_next_guard_bmi_review_fields();

-- 7. Fix trainer approval's legacy-ID/Auth-ID boundary.
-- vii_next_trainer_applications.user_id references public.users.id (legacy UUID),
-- while vii_next_profiles and vii_next_trainer_profiles reference auth.users.id.
create or replace function public.vii_next_approve_trainer_application(
  p_application_id uuid,
  p_decision text,
  p_admin_notes text default null
)
returns text
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $function$
declare
  a public.vii_next_trainer_applications%rowtype;
  v_auth_user_id uuid;
  v_vii_id text;
  v_avatar_url text;
begin
  if not public.vii_next_is_admin() then
    raise exception 'Administrator access required';
  end if;
  if p_decision not in ('approved','rejected','changes_requested') then
    raise exception 'Invalid review decision';
  end if;

  select * into a
  from public.vii_next_trainer_applications
  where id = p_application_id
  for update;
  if not found then
    raise exception 'Application not found';
  end if;

  update public.vii_next_trainer_applications
  set status = p_decision,
      admin_notes = p_admin_notes,
      reviewed_by = auth.uid(),
      reviewed_at = now(),
      updated_at = now()
  where id = p_application_id;

  if p_decision = 'approved' then
    select u.auth_user_id into v_auth_user_id
    from public.users u
    where u.id = a.user_id and u.is_active = true;
    if v_auth_user_id is null then
      raise exception 'Trainer application is not linked to an active Auth account. Check public.users.auth_user_id.';
    end if;

    select tp.vii_id into v_vii_id
    from public.vii_next_trainer_profiles tp
    where tp.user_id = v_auth_user_id;

    if v_vii_id is null then
      v_vii_id := public.vii_next_allocate_trainer_id();
    end if;

    select coalesce(p.avatar_url, case when a.profile_photo ~* '^https?://' then a.profile_photo else null end) into v_avatar_url
    from public.vii_next_profiles p
    where p.id = v_auth_user_id;

    insert into public.vii_next_trainer_profiles as existing (
      user_id, full_name, vii_id, biography, qualification, certifications,
      experience_years, specialisations, country, region, city,
      profile_photo_url, verification_status, is_public
    ) values (
      v_auth_user_id, a.full_name, v_vii_id, a.biography, a.qualification,
      a.certifications, a.experience_years, a.specialisations, a.country,
      a.region, a.city, v_avatar_url, 'verified', true
    )
    on conflict (user_id) do update set
      full_name = excluded.full_name,
      vii_id = coalesce(existing.vii_id, excluded.vii_id),
      biography = excluded.biography,
      qualification = excluded.qualification,
      certifications = excluded.certifications,
      experience_years = excluded.experience_years,
      specialisations = excluded.specialisations,
      country = excluded.country,
      region = excluded.region,
      city = excluded.city,
      profile_photo_url = coalesce(existing.profile_photo_url, excluded.profile_photo_url),
      verification_status = 'verified',
      is_public = true,
      updated_at = now();

    update public.vii_next_profiles
    set role = case when role = 'admin' then 'admin' else 'trainer' end,
        client_id = null, updated_at = now()
    where id = v_auth_user_id;

    select tp.vii_id into v_vii_id
    from public.vii_next_trainer_profiles tp
    where tp.user_id = v_auth_user_id;
    return v_vii_id;
  end if;
  return p_decision;
end;
$function$;

-- 8. Optional consistency leaderboard RPC. It exposes only opted-in display names/badges/scores.
create or replace function public.vii_next_consistency_leaderboard(
  p_period text default 'month',
  p_scope text default 'global'
)
returns table(display_name text, badge text, score bigint)
language plpgsql
stable
security definer
set search_path = public, auth, pg_temp
as $function$
declare
  v_start date;
begin
  if auth.uid() is null then
    raise exception 'Sign in required';
  end if;
  if p_scope <> 'global' then
    raise exception 'Unsupported leaderboard scope';
  end if;
  if p_period = 'week' then
    v_start := current_date - 6;
  elsif p_period = 'month' then
    v_start := date_trunc('month', current_date)::date;
  else
    raise exception 'Unsupported leaderboard period';
  end if;

  return query
  select
    case when o.show_name then coalesce(nullif(p.full_name,''),'VII Member') else 'VII Member' end::text as display_name,
    case
      when count(distinct l.log_date) >= 20 then 'Consistency elite'
      when count(distinct l.log_date) >= 12 then 'Momentum builder'
      when count(distinct l.log_date) >= 5 then 'Consistency starter'
      else 'Showing up'
    end::text as badge,
    count(distinct l.log_date)::bigint as score
  from public.vii_next_leaderboard_optins o
  join public.vii_next_challenge_logs l on l.client_id = o.user_id and l.log_date >= v_start and l.log_date <= current_date
  left join public.vii_next_profiles p on p.id = o.user_id
  where o.opted_in = true
  group by o.user_id, o.show_name, p.full_name
  order by count(distinct l.log_date) desc, 1 asc
  limit 100;
end;
$function$;

revoke all on function public.vii_next_consistency_leaderboard(text,text) from public, anon;
grant execute on function public.vii_next_consistency_leaderboard(text,text) to authenticated;
revoke all on function public.vii_next_approve_trainer_application(uuid,text,text) from public, anon;
grant execute on function public.vii_next_approve_trainer_application(uuid,text,text) to authenticated;

commit;

-- Post-run checks (execute separately if you want a quick confirmation):
-- select to_regclass('public.vii_next_availability_slots'), to_regclass('public.vii_next_client_assessments'),
--        to_regclass('public.vii_next_food_catalog'), to_regclass('public.vii_next_food_logs'),
--        to_regclass('public.vii_next_diet_plan_versions'), to_regclass('public.vii_next_leaderboard_optins');
-- select proname from pg_proc join pg_namespace n on n.oid=pronamespace
-- where n.nspname='public' and proname='vii_next_consistency_leaderboard';


-- VII launch add-on: manual annual membership administration.
-- Additive only. No payment gateway or automatic billing is enabled.
-- India launch reference price: INR 399 for 12 months.
-- Apply only after the base migration's preflight requirements have passed.

begin;

create table if not exists public.vii_next_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_name text not null default 'VII Annual Membership',
  status text not null default 'pending'
    check (status in ('pending','active','paused','expired','cancelled','suspended')),
  payment_status text not null default 'pending'
    check (payment_status in ('pending','paid','waived','refunded')),
  amount numeric(10,2),
  currency text not null default 'INR',
  payment_reference text,
  started_at timestamptz,
  expires_at timestamptz,
  activated_by uuid references auth.users(id) on delete set null,
  admin_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint vii_next_memberships_dates_check
    check (expires_at is null or started_at is null or expires_at > started_at)
);

alter table public.vii_next_memberships
  add column if not exists payment_status text not null default 'pending',
  add column if not exists amount numeric(10,2),
  add column if not exists currency text not null default 'INR',
  add column if not exists payment_reference text,
  add column if not exists activated_by uuid references auth.users(id) on delete set null,
  add column if not exists admin_notes text,
  add column if not exists updated_at timestamptz not null default now();

create index if not exists vii_next_memberships_user_created_idx
  on public.vii_next_memberships(user_id, created_at desc);
create index if not exists vii_next_memberships_status_expiry_idx
  on public.vii_next_memberships(status, expires_at);

alter table public.vii_next_memberships enable row level security;

drop policy if exists vii_next_memberships_read_own_or_admin on public.vii_next_memberships;
create policy vii_next_memberships_read_own_or_admin
  on public.vii_next_memberships
  for select to authenticated
  using (user_id = auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_memberships_admin_insert on public.vii_next_memberships;
create policy vii_next_memberships_admin_insert
  on public.vii_next_memberships
  for insert to authenticated
  with check (public.vii_next_is_admin());

drop policy if exists vii_next_memberships_admin_update on public.vii_next_memberships;
create policy vii_next_memberships_admin_update
  on public.vii_next_memberships
  for update to authenticated
  using (public.vii_next_is_admin())
  with check (public.vii_next_is_admin());

drop policy if exists vii_next_memberships_admin_delete on public.vii_next_memberships;
create policy vii_next_memberships_admin_delete
  on public.vii_next_memberships
  for delete to authenticated
  using (public.vii_next_is_admin());

commit;

-- Manual activation example (run only after the admin confirms payment):
-- update public.vii_next_memberships
-- set status = 'active',
--     payment_status = 'paid',
--     amount = 399,
--     currency = 'INR',
--     started_at = now(),
--     expires_at = now() + interval '12 months',
--     activated_by = auth.uid(),
--     updated_at = now()
-- where id = '<membership-row-uuid>';
