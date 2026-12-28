begin;

-- VII 2.0 additive feature migration
-- Safe-by-design: creates new tables and policies only. It does not drop, rename,
-- truncate or rewrite existing VII data, auth users, roles, tables or storage.
-- Review this file and run it only after taking a Supabase backup.

create table if not exists public.vii_next_portfolio_items (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 2 and 120),
  category text not null default 'Achievement',
  description text not null default '',
  media_url text,
  visibility text not null default 'private' check (visibility in ('private','public')),
  sort_order integer not null default 10,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists vii_next_portfolio_trainer_idx on public.vii_next_portfolio_items(trainer_id, sort_order, created_at desc);
alter table public.vii_next_portfolio_items enable row level security;
drop policy if exists vii_next_portfolio_read on public.vii_next_portfolio_items;
create policy vii_next_portfolio_read on public.vii_next_portfolio_items for select to anon, authenticated using (
  trainer_id = auth.uid() or public.vii_next_is_admin() or
  (visibility = 'public' and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = vii_next_portfolio_items.trainer_id
      and t.verification_status = 'verified' and t.is_public = true
  ))
);
drop policy if exists vii_next_portfolio_insert on public.vii_next_portfolio_items;
create policy vii_next_portfolio_insert on public.vii_next_portfolio_items for insert to authenticated
  with check (trainer_id = auth.uid() and exists (
    select 1 from public.vii_next_profiles p where p.id = auth.uid() and p.role = 'trainer'
  ));
drop policy if exists vii_next_portfolio_update on public.vii_next_portfolio_items;
create policy vii_next_portfolio_update on public.vii_next_portfolio_items for update to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin())
  with check (trainer_id = auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_portfolio_delete on public.vii_next_portfolio_items;
create policy vii_next_portfolio_delete on public.vii_next_portfolio_items for delete to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin());

grant select on public.vii_next_portfolio_items to anon, authenticated;
grant insert, update, delete on public.vii_next_portfolio_items to authenticated;

create table if not exists public.vii_next_service_offerings (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 2 and 120),
  service_type text not null default 'Personal training',
  delivery_mode text not null default 'In-person',
  duration_weeks integer not null default 4 check (duration_weeks between 1 and 104),
  price_amount numeric(12,2) check (price_amount is null or price_amount >= 0),
  currency text not null default 'INR' check (currency in ('INR','USD','GBP','EUR','AED','SGD')),
  description text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists vii_next_offerings_trainer_idx on public.vii_next_service_offerings(trainer_id, created_at desc);
alter table public.vii_next_service_offerings enable row level security;
drop policy if exists vii_next_offerings_read on public.vii_next_service_offerings;
create policy vii_next_offerings_read on public.vii_next_service_offerings for select to anon, authenticated using (
  trainer_id = auth.uid() or public.vii_next_is_admin() or
  (is_active = true and exists (
    select 1 from public.vii_next_trainer_profiles t
    where t.user_id = vii_next_service_offerings.trainer_id
      and t.verification_status = 'verified' and t.is_public = true
  ))
);
drop policy if exists vii_next_offerings_insert on public.vii_next_service_offerings;
create policy vii_next_offerings_insert on public.vii_next_service_offerings for insert to authenticated
  with check (trainer_id = auth.uid() and exists (
    select 1 from public.vii_next_profiles p where p.id = auth.uid() and p.role = 'trainer'
  ));
drop policy if exists vii_next_offerings_update on public.vii_next_service_offerings;
create policy vii_next_offerings_update on public.vii_next_service_offerings for update to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin())
  with check (trainer_id = auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_offerings_delete on public.vii_next_service_offerings;
create policy vii_next_offerings_delete on public.vii_next_service_offerings for delete to authenticated
  using (trainer_id = auth.uid() or public.vii_next_is_admin());

grant select on public.vii_next_service_offerings to anon, authenticated;
grant insert, update, delete on public.vii_next_service_offerings to authenticated;

create table if not exists public.vii_next_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references auth.users(id) on delete cascade,
  recipient_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 3000),
  created_at timestamptz not null default now(),
  constraint vii_next_messages_distinct_people check (sender_id <> recipient_id)
);
create index if not exists vii_next_messages_sender_idx on public.vii_next_messages(sender_id, created_at desc);
create index if not exists vii_next_messages_recipient_idx on public.vii_next_messages(recipient_id, created_at desc);
alter table public.vii_next_messages enable row level security;
drop policy if exists vii_next_messages_read on public.vii_next_messages;
create policy vii_next_messages_read on public.vii_next_messages for select to authenticated
  using (sender_id = auth.uid() or recipient_id = auth.uid() or public.vii_next_is_admin());
drop policy if exists vii_next_messages_insert on public.vii_next_messages;
create policy vii_next_messages_insert on public.vii_next_messages for insert to authenticated
  with check (
    sender_id = auth.uid() and exists (
      select 1 from public.vii_next_connections c
      where c.status = 'accepted' and (
        (c.client_id = sender_id and c.trainer_id = recipient_id) or
        (c.trainer_id = sender_id and c.client_id = recipient_id)
      )
    )
  );
grant select, insert on public.vii_next_messages to authenticated;

-- The existing VII role model remains client / trainer / admin. Gym organisations
-- are intentionally not enabled as login roles by this migration; that requires
-- a separately reviewed identity and permission design rather than widening a
-- live role constraint without checking the current deployment.

commit;
