-- VII additive review + connected-profile access migration
-- Safe to run more than once. Does not modify or delete existing review rows,
-- authentication records, trainer profiles, connections, or existing RLS policies.

begin;

-- Trainers can submit a separate professional review for a connected client.
-- Client-to-trainer reviews remain in public.vii_next_reviews unchanged.
create table if not exists public.vii_next_trainer_client_reviews (
  id uuid primary key default gen_random_uuid(),
  trainer_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid not null references auth.users(id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  review_text text not null,
  created_at timestamptz not null default now(),
  constraint vii_next_trainer_client_reviews_pair_key unique (trainer_id, client_id),
  constraint vii_next_trainer_client_reviews_not_self check (trainer_id <> client_id)
);

create index if not exists vii_next_trainer_client_reviews_trainer_created_idx
  on public.vii_next_trainer_client_reviews (trainer_id, created_at desc);
create index if not exists vii_next_trainer_client_reviews_client_created_idx
  on public.vii_next_trainer_client_reviews (client_id, created_at desc);

alter table public.vii_next_trainer_client_reviews enable row level security;

-- A connected trainer/client can see their own two-way review record; admins
-- can moderate/read it through the existing VII admin helper.
drop policy if exists vii_next_trainer_client_reviews_read
  on public.vii_next_trainer_client_reviews;
create policy vii_next_trainer_client_reviews_read
  on public.vii_next_trainer_client_reviews
  for select to authenticated
  using (
    trainer_id = auth.uid()
    or client_id = auth.uid()
    or public.vii_next_is_admin()
  );

-- Only a trainer-role account may write a review, and only for a currently
-- accepted connection in which that account is the trainer.
drop policy if exists vii_next_trainer_client_reviews_insert
  on public.vii_next_trainer_client_reviews;
create policy vii_next_trainer_client_reviews_insert
  on public.vii_next_trainer_client_reviews
  for insert to authenticated
  with check (
    trainer_id = auth.uid()
    and exists (
      select 1
      from public.vii_next_profiles p
      where p.id = auth.uid()
        and p.role = 'trainer'
    )
    and exists (
      select 1
      from public.vii_next_connections c
      where c.trainer_id = auth.uid()
        and c.client_id = vii_next_trainer_client_reviews.client_id
        and c.status = 'accepted'
    )
  );

grant select, insert on public.vii_next_trainer_client_reviews to authenticated;

-- Allow each side of an accepted connection to see the other person's basic
-- VII profile name/email for relationship and review screens. This is additive;
-- the existing owner/admin profile policy remains in place.
drop policy if exists vii_next_profiles_connected_read
  on public.vii_next_profiles;
create policy vii_next_profiles_connected_read
  on public.vii_next_profiles
  for select to authenticated
  using (
    exists (
      select 1
      from public.vii_next_connections c
      where c.status = 'accepted'
        and (
          (c.client_id = auth.uid() and c.trainer_id = vii_next_profiles.id)
          or
          (c.trainer_id = auth.uid() and c.client_id = vii_next_profiles.id)
        )
    )
  );

commit;

-- Post-migration verification:
-- select to_regclass('public.vii_next_trainer_client_reviews') as trainer_client_reviews_table;
-- select policyname, cmd from pg_policies
-- where schemaname='public'
--   and tablename in ('vii_next_trainer_client_reviews','vii_next_profiles')
-- order by tablename, policyname;
