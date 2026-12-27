-- VII fresh foundation schema (additive; does not drop or overwrite existing tables)
-- Run in Supabase SQL Editor on the target project.
create extension if not exists pgcrypto;

create sequence if not exists public.vii_next_trainer_id_seq start with 1001 increment by 1;

create table if not exists public.vii_next_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text not null default '',
  role text not null default 'client' check (role in ('client','trainer','admin')),
  phone text,
  fitness_goal text,
  country text default 'India',
  city text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vii_next_trainer_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  phone text,
  country text,
  city text,
  biography text,
  qualification text,
  certifications text,
  experience_years numeric(4,1) default 0,
  specialisations text[] not null default '{}',
  certificate_url text,
  status text not null default 'pending' check (status in ('pending','under_review','approved','rejected','changes_requested')),
  admin_notes text,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  submitted_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Compatibility for the existing VII application table created before this package.
-- The website uses the singular column name `qualification`; preserve existing values.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='vii_next_trainer_applications' and column_name='qualifications'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='vii_next_trainer_applications' and column_name='qualification'
  ) then
    alter table public.vii_next_trainer_applications rename column qualifications to qualification;
  end if;
end $$;

create table if not exists public.vii_next_trainer_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  full_name text not null default '',
  vii_id text unique not null,
  biography text,
  qualification text,
  certifications text,
  experience_years numeric(4,1) default 0,
  specialisations text[] not null default '{}',
  country text,
  city text,
  current_workplace text,
  profile_photo_url text,
  verification_status text not null default 'verified' check (verification_status in ('pending','verified','suspended','revoked')),
  is_public boolean not null default true,
  total_clients integer not null default 0,
  total_sessions integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Carry the existing legacy trainer identity into the new VII workspace when its
-- user is also present in Supabase Auth. Keep the exact existing public VII ID.
insert into public.vii_next_trainer_profiles (
  user_id, full_name, vii_id, biography, experience_years, specialisations,
  country, city, current_workplace, profile_photo_url, verification_status,
  is_public, total_clients, total_sessions, created_at, updated_at
)
select
  old.user_id, coalesce(old.full_name, ''), old.vii_id,
  coalesce(old.biography, old.bio), old.experience_years,
  coalesce(old.specialisations, old.specializations, '{}'::text[]),
  old.country, old.city, old.current_gym, old.profile_photo,
  coalesce(old.verification_status, 'pending'),
  coalesce(old.is_public, false), coalesce(old.total_clients, 0),
  coalesce(old.total_sessions, 0), coalesce(old.created_at, now()), coalesce(old.updated_at, now())
from public.trainer_profiles old
where exists (select 1 from auth.users au where au.id = old.user_id)
on conflict (user_id) do nothing;

-- Keep short VII IDs sequential across the existing legacy trainer table and the new network.
select setval(
  'public.vii_next_trainer_id_seq',
  greatest(
    1000,
    coalesce((select max(substring(vii_id from 5)::bigint) from public.trainer_profiles where vii_id ~ '^VII-[0-9]+$'), 1000),
    coalesce((select max(substring(vii_id from 5)::bigint) from public.vii_next_trainer_profiles where vii_id ~ '^VII-[0-9]+$'), 1000)
  ),
  true
);

create table if not exists public.vii_next_career_history (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  organisation text not null,
  role_title text not null,
  start_date date,
  end_date date,
  is_current boolean not null default false,
  description text,
  created_at timestamptz not null default now(),
  check (end_date is null or start_date is null or end_date>=start_date)
);

create table if not exists public.vii_next_connections (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  trainer_id uuid not null references auth.users(id) on delete cascade,
  message text,
  status text not null default 'pending' check (status in ('pending','accepted','declined','ended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(client_id,trainer_id)
);

create table if not exists public.vii_next_sessions (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid not null references auth.users(id) on delete cascade,
  session_date date not null default current_date,
  duration_minutes integer not null default 60,
  status text not null default 'scheduled' check (status in ('scheduled','completed','cancelled','missed')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.vii_next_plans (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid not null references auth.users(id) on delete cascade,
  plan_type text not null check (plan_type in ('workout','nutrition')),
  title text not null,
  description text,
  starts_on date default current_date,
  ends_on date,
  created_at timestamptz not null default now()
);

create table if not exists public.vii_next_progress (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  recorded_on date not null default current_date,
  weight_kg numeric(6,2),
  steps integer,
  calories integer,
  water_litres numeric(4,1),
  sleep_hours numeric(3,1),
  workout_completed boolean not null default false,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.vii_next_bmi_assessments (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  age integer,
  gender text,
  timeline_weeks integer,
  height_cm numeric(6,2) not null,
  weight_kg numeric(6,2) not null,
  waist_cm numeric(6,2),
  body_fat_percent numeric(5,2),
  muscle_mass_kg numeric(6,2),
  activity_level text,
  goal text,
  bmi numeric(5,2) not null,
  category text not null,
  target_weight_kg numeric(6,2),
  target_date date,
  trainer_review_status text not null default 'self_guided' check (trainer_review_status in ('self_guided','pending','approved','changes_requested')),
  trainer_notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.vii_next_challenge_entries (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null unique references auth.users(id) on delete cascade,
  start_date date not null default current_date,
  status text not null default 'active' check (status in ('active','completed','paused')),
  goal text,
  created_at timestamptz not null default now()
);

create table if not exists public.vii_next_challenge_logs (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  log_date date not null default current_date,
  workout_completed boolean not null default false,
  diet_followed boolean not null default false,
  steps integer default 0,
  water_litres numeric(4,1) default 0,
  sleep_hours numeric(3,1) default 0,
  calories integer,
  meals_notes text,
  progress_photo_path text,
  mood text,
  notes text,
  created_at timestamptz not null default now(),
  unique(client_id,log_date)
);

create table if not exists public.vii_next_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_name text not null default 'VII Member',
  status text not null default 'active' check (status in ('active','pending','expired','paused','cancelled')),
  started_at date default current_date,
  expires_at date,
  admin_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vii_next_reviews (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references auth.users(id) on delete cascade,
  trainer_id uuid not null references auth.users(id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  review_text text,
  created_at timestamptz not null default now(),
  unique(client_id,trainer_id)
);

create or replace function public.vii_next_is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.vii_next_profiles p where p.id=auth.uid() and p.role='admin'); $$;

create or replace function public.vii_next_handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.vii_next_profiles(id,email,full_name,role)
  values(new.id,new.email,coalesce(new.raw_user_meta_data->>'full_name',''),
    case when new.raw_user_meta_data->>'account_type'='trainer' then 'trainer' else 'client' end)
  on conflict(id) do update set email=excluded.email, full_name=coalesce(nullif(excluded.full_name,''),vii_next_profiles.full_name);
  return new;
end; $$;

drop trigger if exists vii_next_auth_user_created on auth.users;
create trigger vii_next_auth_user_created after insert on auth.users
for each row execute function public.vii_next_handle_new_user();

create or replace function public.vii_next_review_bmi(p_assessment_id uuid,p_status text,p_notes text default null)
returns void language plpgsql security definer set search_path=public
as $$
declare v_client uuid;
begin
  if p_status not in ('approved','changes_requested') then raise exception 'Invalid review status'; end if;
  select client_id into v_client from public.vii_next_bmi_assessments where id=p_assessment_id;
  if not found then raise exception 'Assessment not found'; end if;
  if not public.vii_next_is_admin() and not exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=v_client and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified') then raise exception 'Accepted trainer connection required'; end if;
  update public.vii_next_bmi_assessments set trainer_review_status=p_status,trainer_notes=p_notes where id=p_assessment_id;
end; $$;

create or replace function public.vii_next_set_trainer_status(p_trainer_profile_id uuid,p_status text)
returns void language plpgsql security definer set search_path=public
as $$ begin if not public.vii_next_is_admin() then raise exception 'Administrator access required'; end if; if p_status not in ('verified','suspended','revoked') then raise exception 'Invalid trainer status'; end if; update public.vii_next_trainer_profiles set verification_status=p_status,updated_at=now() where id=p_trainer_profile_id; end; $$;

create or replace function public.vii_next_set_trainer_public(p_trainer_profile_id uuid,p_is_public boolean)
returns void language plpgsql security definer set search_path=public
as $$ begin if not public.vii_next_is_admin() then raise exception 'Administrator access required'; end if; update public.vii_next_trainer_profiles set is_public=p_is_public,updated_at=now() where id=p_trainer_profile_id; end; $$;

create or replace function public.vii_next_approve_trainer_application(p_application_id uuid,p_decision text,p_admin_notes text default null)
returns text language plpgsql security definer set search_path=public
as $$
declare a public.vii_next_trainer_applications%rowtype; v_id text;
begin
  if not public.vii_next_is_admin() then raise exception 'Administrator access required'; end if;
  if p_decision not in ('approved','rejected','changes_requested') then raise exception 'Invalid review decision'; end if;
  select * into a from public.vii_next_trainer_applications where id=p_application_id for update;
  if not found then raise exception 'Application not found'; end if;
  update public.vii_next_trainer_applications set status=p_decision,admin_notes=p_admin_notes,reviewed_by=auth.uid(),reviewed_at=now(),updated_at=now() where id=p_application_id;
  if p_decision='approved' then
    v_id := 'VII-' || nextval('public.vii_next_trainer_id_seq')::text;
    insert into public.vii_next_trainer_profiles(user_id,full_name,vii_id,biography,qualification,certifications,experience_years,specialisations,country,city,verification_status,is_public)
    values(a.user_id,a.full_name,v_id,a.biography,a.qualification,a.certifications,a.experience_years,a.specialisations,a.country,a.city,'verified',true)
    on conflict(user_id) do update set verification_status='verified',is_public=true,updated_at=now();
    update public.vii_next_profiles set role='trainer',updated_at=now() where id=a.user_id;
    return coalesce((select vii_id from public.vii_next_trainer_profiles where user_id=a.user_id),v_id);
  end if;
  return p_decision;
end; $$;

alter table public.vii_next_profiles enable row level security;
alter table public.vii_next_trainer_applications enable row level security;
alter table public.vii_next_trainer_profiles enable row level security;
alter table public.vii_next_career_history enable row level security;
alter table public.vii_next_connections enable row level security;
alter table public.vii_next_sessions enable row level security;
alter table public.vii_next_plans enable row level security;
alter table public.vii_next_progress enable row level security;
alter table public.vii_next_bmi_assessments enable row level security;
alter table public.vii_next_challenge_logs enable row level security;
alter table public.vii_next_challenge_entries enable row level security;
alter table public.vii_next_reviews enable row level security;
alter table public.vii_next_memberships enable row level security;

-- Profiles: own record, plus admin oversight.
drop policy if exists vii_next_profile_read on public.vii_next_profiles;
create policy vii_next_profile_read on public.vii_next_profiles for select to authenticated using (id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_profiles.id and c.trainer_id=auth.uid() and c.status in ('pending','accepted') and t.verification_status='verified'));
drop policy if exists vii_next_profile_insert on public.vii_next_profiles;
create policy vii_next_profile_insert on public.vii_next_profiles for insert to authenticated with check (id=auth.uid() and role='client');
drop policy if exists vii_next_profile_update on public.vii_next_profiles;
create policy vii_next_profile_update on public.vii_next_profiles for update to authenticated using (id=auth.uid() or public.vii_next_is_admin()) with check ((id=auth.uid() and role in ('client','trainer')) or public.vii_next_is_admin());

-- Trainer applications: applicant sees/creates own; admin reviews all.
drop policy if exists vii_next_app_select on public.vii_next_trainer_applications;
create policy vii_next_app_select on public.vii_next_trainer_applications for select to authenticated using (user_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_app_insert on public.vii_next_trainer_applications;
create policy vii_next_app_insert on public.vii_next_trainer_applications for insert to authenticated with check (user_id=auth.uid() and status='pending');
drop policy if exists vii_next_app_update on public.vii_next_trainer_applications;
create policy vii_next_app_update on public.vii_next_trainer_applications for update to authenticated using (user_id=auth.uid() or public.vii_next_is_admin()) with check (user_id=auth.uid() or public.vii_next_is_admin());

-- Public directory only exposes approved and explicitly public trainer profiles.
drop policy if exists vii_next_trainer_public_read on public.vii_next_trainer_profiles;
create policy vii_next_trainer_public_read on public.vii_next_trainer_profiles for select to anon,authenticated using (is_public=true and verification_status='verified' or user_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_trainer_update on public.vii_next_trainer_profiles;
create policy vii_next_trainer_update on public.vii_next_trainer_profiles for update to authenticated using (user_id=auth.uid() or public.vii_next_is_admin()) with check (user_id=auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_career_read on public.vii_next_career_history;
create policy vii_next_career_read on public.vii_next_career_history for select to anon,authenticated using (
  trainer_id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_trainer_profiles t where t.user_id=vii_next_career_history.trainer_id and t.verification_status='verified' and t.is_public=true)
);
drop policy if exists vii_next_career_write on public.vii_next_career_history;
create policy vii_next_career_write on public.vii_next_career_history for all to authenticated using (trainer_id=auth.uid() or public.vii_next_is_admin()) with check (trainer_id=auth.uid() or public.vii_next_is_admin());

-- Connection requests are visible to their two participants and admins.
drop policy if exists vii_next_connection_read on public.vii_next_connections;
create policy vii_next_connection_read on public.vii_next_connections for select to authenticated using (client_id=auth.uid() or trainer_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_connection_insert on public.vii_next_connections;
create policy vii_next_connection_insert on public.vii_next_connections for insert to authenticated with check (client_id=auth.uid() and status='pending' and exists(select 1 from public.vii_next_profiles p where p.id=auth.uid() and p.role='client'));
drop policy if exists vii_next_connection_update on public.vii_next_connections;
create policy vii_next_connection_update on public.vii_next_connections for update to authenticated using (public.vii_next_is_admin() or (trainer_id=auth.uid() and exists(select 1 from public.vii_next_trainer_profiles t where t.user_id=auth.uid() and t.verification_status='verified'))) with check (public.vii_next_is_admin() or (trainer_id=auth.uid() and exists(select 1 from public.vii_next_trainer_profiles t where t.user_id=auth.uid() and t.verification_status='verified')));

-- Client/trainer-owned records. Trainers can access only records linked through accepted connections.
drop policy if exists vii_next_sessions_read on public.vii_next_sessions;
create policy vii_next_sessions_read on public.vii_next_sessions for select to authenticated using (trainer_id=auth.uid() or client_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_sessions_write on public.vii_next_sessions;
create policy vii_next_sessions_write on public.vii_next_sessions for all to authenticated using (trainer_id=auth.uid() or public.vii_next_is_admin()) with check (public.vii_next_is_admin() or (trainer_id=auth.uid() and exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_sessions.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified')));

drop policy if exists vii_next_plans_read on public.vii_next_plans;
create policy vii_next_plans_read on public.vii_next_plans for select to authenticated using (trainer_id=auth.uid() or client_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_plans_write on public.vii_next_plans;
create policy vii_next_plans_write on public.vii_next_plans for all to authenticated using (trainer_id=auth.uid() or public.vii_next_is_admin()) with check (public.vii_next_is_admin() or (trainer_id=auth.uid() and exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_plans.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified')));

drop policy if exists vii_next_progress_read on public.vii_next_progress;
create policy vii_next_progress_read on public.vii_next_progress for select to authenticated using (client_id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_progress.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified'));
drop policy if exists vii_next_progress_write on public.vii_next_progress;
create policy vii_next_progress_write on public.vii_next_progress for all to authenticated using (client_id=auth.uid() or public.vii_next_is_admin()) with check (client_id=auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_bmi_read on public.vii_next_bmi_assessments;
create policy vii_next_bmi_read on public.vii_next_bmi_assessments for select to authenticated using (client_id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_bmi_assessments.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified'));
drop policy if exists vii_next_bmi_write on public.vii_next_bmi_assessments;
create policy vii_next_bmi_write on public.vii_next_bmi_assessments for all to authenticated using (client_id=auth.uid() or public.vii_next_is_admin()) with check (client_id=auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_challenge_entry_read on public.vii_next_challenge_entries;
create policy vii_next_challenge_entry_read on public.vii_next_challenge_entries for select to authenticated using (client_id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_challenge_entries.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified'));
drop policy if exists vii_next_challenge_entry_insert on public.vii_next_challenge_entries;
create policy vii_next_challenge_entry_insert on public.vii_next_challenge_entries for insert to authenticated with check (client_id=auth.uid() and status='active');
drop policy if exists vii_next_challenge_entry_update on public.vii_next_challenge_entries;
create policy vii_next_challenge_entry_update on public.vii_next_challenge_entries for update to authenticated using (client_id=auth.uid() or public.vii_next_is_admin()) with check (client_id=auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_challenge_read on public.vii_next_challenge_logs;
create policy vii_next_challenge_read on public.vii_next_challenge_logs for select to authenticated using (client_id=auth.uid() or public.vii_next_is_admin() or exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id where c.client_id=vii_next_challenge_logs.client_id and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified'));
drop policy if exists vii_next_challenge_write on public.vii_next_challenge_logs;
create policy vii_next_challenge_write on public.vii_next_challenge_logs for all to authenticated using (client_id=auth.uid() or public.vii_next_is_admin()) with check (client_id=auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_reviews_read on public.vii_next_reviews;
create policy vii_next_reviews_read on public.vii_next_reviews for select to authenticated using (client_id=auth.uid() or trainer_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_reviews_insert on public.vii_next_reviews;
create policy vii_next_reviews_insert on public.vii_next_reviews for insert to authenticated with check (client_id=auth.uid());

drop policy if exists vii_next_membership_read on public.vii_next_memberships;
create policy vii_next_membership_read on public.vii_next_memberships for select to authenticated using (user_id=auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_membership_admin on public.vii_next_memberships;
create policy vii_next_membership_admin on public.vii_next_memberships for all to authenticated using (public.vii_next_is_admin()) with check (public.vii_next_is_admin());

-- Grants for browser roles.
grant usage on schema public to anon,authenticated;
grant select on public.vii_next_trainer_profiles to anon,authenticated;
revoke update on public.vii_next_profiles from authenticated;
grant select,insert on public.vii_next_profiles to authenticated;
grant update (full_name,phone,fitness_goal,country,city,avatar_url,updated_at) on public.vii_next_profiles to authenticated;
revoke update on public.vii_next_trainer_applications from authenticated;
grant select,insert on public.vii_next_trainer_applications to authenticated;
grant update (full_name,phone,country,city,biography,qualification,certifications,experience_years,specialisations,certificate_url,updated_at) on public.vii_next_trainer_applications to authenticated;
revoke update on public.vii_next_trainer_profiles from authenticated;
grant select on public.vii_next_trainer_profiles to authenticated;
grant select,insert,update,delete on public.vii_next_career_history to authenticated;
grant update (full_name,biography,qualification,certifications,experience_years,specialisations,country,city,current_workplace,profile_photo_url,updated_at) on public.vii_next_trainer_profiles to authenticated;
revoke update on public.vii_next_connections from authenticated;
grant select,insert on public.vii_next_connections to authenticated;
grant update (status,updated_at) on public.vii_next_connections to authenticated;
grant select,insert,update,delete on public.vii_next_sessions,public.vii_next_plans,public.vii_next_progress,public.vii_next_challenge_logs to authenticated;
grant select,insert on public.vii_next_bmi_assessments to authenticated;
grant select,insert,update on public.vii_next_challenge_entries to authenticated;
grant select,insert on public.vii_next_reviews to authenticated;
grant select,insert,update on public.vii_next_memberships to authenticated;
grant execute on function public.vii_next_is_admin() to authenticated;
grant execute on function public.vii_next_approve_trainer_application(uuid,text,text) to authenticated;
grant execute on function public.vii_next_set_trainer_public(uuid,boolean) to authenticated;
grant execute on function public.vii_next_set_trainer_status(uuid,text) to authenticated;
grant execute on function public.vii_next_review_bmi(uuid,text,text) to authenticated;

-- IMPORTANT: after creating your first VII admin account, promote it manually:
-- update public.vii_next_profiles set role='admin' where email='YOUR_ADMIN_EMAIL';


-- Public trainer avatars. The object path must begin with the authenticated user's UUID.
insert into storage.buckets(id,name,public) values('vii-next-public','vii-next-public',true)
on conflict(id) do update set public=true;
drop policy if exists vii_next_avatar_public_read on storage.objects;
create policy vii_next_avatar_public_read on storage.objects for select to anon,authenticated using (bucket_id='vii-next-public');
drop policy if exists vii_next_avatar_upload_own on storage.objects;
create policy vii_next_avatar_upload_own on storage.objects for insert to authenticated with check (bucket_id='vii-next-public' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists vii_next_avatar_update_own on storage.objects;
create policy vii_next_avatar_update_own on storage.objects for update to authenticated using (bucket_id='vii-next-public' and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='vii-next-public' and (storage.foldername(name))[1]=auth.uid()::text);


-- Private certificate files. Applicants can upload/read only their own folder; admins can review all.
insert into storage.buckets(id,name,public) values('vii-next-certificates','vii-next-certificates',false)
on conflict(id) do nothing;
drop policy if exists vii_next_certificate_read on storage.objects;
create policy vii_next_certificate_read on storage.objects for select to authenticated using (bucket_id='vii-next-certificates' and ((storage.foldername(name))[1]=auth.uid()::text or public.vii_next_is_admin()));
drop policy if exists vii_next_certificate_upload on storage.objects;
create policy vii_next_certificate_upload on storage.objects for insert to authenticated with check (bucket_id='vii-next-certificates' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists vii_next_certificate_update on storage.objects;
create policy vii_next_certificate_update on storage.objects for update to authenticated using (bucket_id='vii-next-certificates' and ((storage.foldername(name))[1]=auth.uid()::text or public.vii_next_is_admin())) with check (bucket_id='vii-next-certificates' and ((storage.foldername(name))[1]=auth.uid()::text or public.vii_next_is_admin()));

-- Helpful indexes for dashboard queries.
create index if not exists vii_next_career_trainer_date_idx on public.vii_next_career_history(trainer_id,start_date desc);
create index if not exists vii_next_connections_client_status_idx on public.vii_next_connections(client_id,status);
create index if not exists vii_next_connections_trainer_status_idx on public.vii_next_connections(trainer_id,status);
create index if not exists vii_next_sessions_trainer_date_idx on public.vii_next_sessions(trainer_id,session_date desc);
create index if not exists vii_next_progress_client_date_idx on public.vii_next_progress(client_id,recorded_on desc);
create index if not exists vii_next_challenge_client_date_idx on public.vii_next_challenge_logs(client_id,log_date desc);
create index if not exists vii_next_bmi_client_created_idx on public.vii_next_bmi_assessments(client_id,created_at desc);


-- Additive compatibility for a rerun after an interrupted first execution.
alter table public.vii_next_profiles add column if not exists fitness_goal text;
alter table public.vii_next_bmi_assessments add column if not exists gender text;
alter table public.vii_next_bmi_assessments add column if not exists timeline_weeks integer;
alter table public.vii_next_bmi_assessments add column if not exists waist_cm numeric(6,2);
alter table public.vii_next_bmi_assessments add column if not exists body_fat_percent numeric(5,2);
alter table public.vii_next_bmi_assessments add column if not exists muscle_mass_kg numeric(6,2);
alter table public.vii_next_challenge_logs add column if not exists meals_notes text;
alter table public.vii_next_challenge_logs add column if not exists progress_photo_path text;


-- Private transformation photos. Visible only to the owner, VII admins and the owner's accepted verified trainer.
insert into storage.buckets(id,name,public) values('vii-next-progress-private','vii-next-progress-private',false)
on conflict(id) do nothing;
drop policy if exists vii_next_progress_photo_read on storage.objects;
create policy vii_next_progress_photo_read on storage.objects for select to authenticated using (
  bucket_id='vii-next-progress-private' and (
    (storage.foldername(name))[1]=auth.uid()::text or public.vii_next_is_admin() or
    exists(select 1 from public.vii_next_connections c join public.vii_next_trainer_profiles t on t.user_id=c.trainer_id
      where c.client_id=((storage.foldername(name))[1])::uuid and c.trainer_id=auth.uid() and c.status='accepted' and t.verification_status='verified')
  )
);
drop policy if exists vii_next_progress_photo_upload on storage.objects;
create policy vii_next_progress_photo_upload on storage.objects for insert to authenticated with check (bucket_id='vii-next-progress-private' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists vii_next_progress_photo_update on storage.objects;
create policy vii_next_progress_photo_update on storage.objects for update to authenticated using (bucket_id='vii-next-progress-private' and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='vii-next-progress-private' and (storage.foldername(name))[1]=auth.uid()::text);
