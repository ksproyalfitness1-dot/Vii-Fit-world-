-- VII Global release: additive location fields and correct trainer self-registration.
-- This migration preserves existing rows and does not drop or recreate application tables.

alter table public.vii_next_profiles
  add column if not exists region text;

alter table public.vii_next_trainer_applications
  add column if not exists region text;

alter table public.vii_next_trainer_profiles
  add column if not exists region text;

create index if not exists vii_next_profiles_location_idx
  on public.vii_next_profiles (country, region, city);

create index if not exists vii_next_trainer_profiles_location_idx
  on public.vii_next_trainer_profiles (country, region, city)
  where is_public = true and verification_status = 'verified';

-- New trainer accounts must be allowed to create their own trainer-role profile.
-- Admin role is deliberately excluded from self-registration.
drop policy if exists vii_next_profile_insert on public.vii_next_profiles;
create policy vii_next_profile_insert
  on public.vii_next_profiles
  for insert to authenticated
  with check (id = auth.uid() and role in ('client', 'trainer'));

-- Trainer applications are keyed to auth.users.id. The browser must never need
-- a legacy public.users ID for this new table; existing application rows remain intact.

-- Tables used by the portfolio, service catalogue and private message screens.
create table if not exists public.vii_next_portfolio_items (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  category text not null default 'Achievement',
  description text,
  media_url text,
  visibility text not null default 'private' check (visibility in ('private','public')),
  sort_order integer not null default 10,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vii_next_service_offerings (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  service_type text not null,
  delivery_mode text not null,
  duration_weeks integer not null default 4 check (duration_weeks between 1 and 104),
  price_amount numeric(12,2),
  currency text not null default 'INR',
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vii_next_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 3000),
  created_at timestamptz not null default now(),
  read_at timestamptz,
  constraint vii_next_messages_distinct_people check (sender_id <> recipient_id)
);

create index if not exists vii_next_portfolio_trainer_idx
  on public.vii_next_portfolio_items (trainer_id, sort_order, created_at desc);
create index if not exists vii_next_offerings_trainer_idx
  on public.vii_next_service_offerings (trainer_id, created_at desc);
create index if not exists vii_next_messages_pair_idx
  on public.vii_next_messages (sender_id, recipient_id, created_at desc);

alter table public.vii_next_portfolio_items enable row level security;
alter table public.vii_next_service_offerings enable row level security;
alter table public.vii_next_messages enable row level security;

drop policy if exists vii_next_portfolio_read on public.vii_next_portfolio_items;
create policy vii_next_portfolio_read on public.vii_next_portfolio_items
  for select to anon, authenticated
  using (
    trainer_id = auth.uid()
    or public.vii_next_is_admin()
    or (visibility = 'public' and exists (
      select 1 from public.vii_next_trainer_profiles t
      where t.user_id = vii_next_portfolio_items.trainer_id
        and t.verification_status = 'verified' and t.is_public = true
    ))
  );
drop policy if exists vii_next_portfolio_write on public.vii_next_portfolio_items;
create policy vii_next_portfolio_write on public.vii_next_portfolio_items
  for all to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin())
  with check (trainer_id = auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_offerings_read on public.vii_next_service_offerings;
create policy vii_next_offerings_read on public.vii_next_service_offerings
  for select to anon, authenticated
  using (
    trainer_id = auth.uid()
    or public.vii_next_is_admin()
    or (is_active = true and exists (
      select 1 from public.vii_next_trainer_profiles t
      where t.user_id = vii_next_service_offerings.trainer_id
        and t.verification_status = 'verified' and t.is_public = true
    ))
  );
drop policy if exists vii_next_offerings_write on public.vii_next_service_offerings;
create policy vii_next_offerings_write on public.vii_next_service_offerings
  for all to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin())
  with check (trainer_id = auth.uid() or public.vii_next_is_admin());

drop policy if exists vii_next_messages_read on public.vii_next_messages;
create policy vii_next_messages_read on public.vii_next_messages
  for select to authenticated
  using (sender_id = auth.uid() or recipient_id = auth.uid());
drop policy if exists vii_next_messages_insert on public.vii_next_messages;
create policy vii_next_messages_insert on public.vii_next_messages
  for insert to authenticated
  with check (
    sender_id = auth.uid()
    and exists (
      select 1 from public.vii_next_connections c
      where c.status = 'accepted'
        and ((c.client_id = auth.uid() and c.trainer_id = recipient_id)
          or (c.trainer_id = auth.uid() and c.client_id = recipient_id))
    )
  );

-- Keep region and the reviewed application details when admin approval creates
-- or refreshes a trainer profile. Existing VII IDs remain unchanged on conflict.
create or replace function public.vii_next_approve_trainer_application(
  p_application_id uuid,
  p_decision text,
  p_admin_notes text default null
)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  a public.vii_next_trainer_applications%rowtype;
  v_id text;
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
    v_id := 'VII-' || nextval('public.vii_next_trainer_id_seq')::text;
    insert into public.vii_next_trainer_profiles(
      user_id, full_name, vii_id, biography, qualification, certifications,
      experience_years, specialisations, country, region, city,
      verification_status, is_public
    ) values (
      a.user_id, a.full_name, v_id, a.biography, a.qualification, a.certifications,
      a.experience_years, a.specialisations, a.country, a.region, a.city,
      'verified', true
    )
    on conflict (user_id) do update set
      full_name = excluded.full_name,
      biography = excluded.biography,
      qualification = excluded.qualification,
      certifications = excluded.certifications,
      experience_years = excluded.experience_years,
      specialisations = excluded.specialisations,
      country = excluded.country,
      region = excluded.region,
      city = excluded.city,
      verification_status = 'verified',
      is_public = true,
      updated_at = now();

    update public.vii_next_profiles
    set role = 'trainer', updated_at = now()
    where id = a.user_id;

    return coalesce(
      (select vii_id from public.vii_next_trainer_profiles where user_id = a.user_id),
      v_id
    );
  end if;
  return p_decision;
end;
$$;

-- Explicit column/table privileges complement the RLS policies above.
grant update (region) on public.vii_next_profiles to authenticated;
grant update (region) on public.vii_next_trainer_applications to authenticated;
grant update (region) on public.vii_next_trainer_profiles to authenticated;
grant select on public.vii_next_portfolio_items, public.vii_next_service_offerings to anon, authenticated;
grant insert, update, delete on public.vii_next_portfolio_items, public.vii_next_service_offerings to authenticated;
grant select, insert on public.vii_next_messages to authenticated;
grant execute on function public.vii_next_approve_trainer_application(uuid,text,text) to authenticated;
