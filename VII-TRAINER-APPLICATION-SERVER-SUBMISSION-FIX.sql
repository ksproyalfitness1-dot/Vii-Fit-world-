-- VII trainer application submission repair
-- Additive and narrowly scoped: keeps table RLS enabled and does not alter existing rows.
-- Apply after the existing VII launch/additive migration.

create or replace function public.vii_next_submit_trainer_application(
  p_application jsonb,
  p_application_id uuid default null
)
returns public.vii_next_trainer_applications
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $function$
declare
  v_auth_id uuid := auth.uid();
  v_legacy_id uuid;
  v_profile_role text;
  v_saved public.vii_next_trainer_applications%rowtype;
  v_experience numeric;
  v_specialisations text[];
begin
  if v_auth_id is null then
    raise exception 'Authentication required to submit a trainer application.' using errcode = '28000';
  end if;

  select lower(p.role) into v_profile_role
  from public.vii_next_profiles p
  where p.id = v_auth_id;

  if v_profile_role is distinct from 'trainer' then
    raise exception 'Your VII account is not registered as a trainer. Please sign in with your trainer account.' using errcode = '42501';
  end if;

  -- Resolve the legacy application owner from the verified Auth UID, never from browser input.
  select u.id into v_legacy_id
  from public.users u
  where u.auth_user_id = v_auth_id
    and lower(u.role) = 'trainer'
    and u.is_active = true
  limit 1;

  if v_legacy_id is null then
    raise exception 'Your trainer account is not linked to an active VII professional record. Contact VII administration.' using errcode = '42501';
  end if;

  if nullif(trim(coalesce(p_application->>'full_name','')), '') is null then
    raise exception 'Please enter your full name.' using errcode = '22023';
  end if;
  if nullif(trim(coalesce(p_application->>'biography','')), '') is null then
    raise exception 'Please enter your professional biography.' using errcode = '22023';
  end if;

  v_experience := greatest(0, least(60, coalesce(nullif(p_application->>'experience_years','')::numeric, 0)));
  select coalesce(array_agg(trim(value)), array[]::text[])
    into v_specialisations
  from jsonb_array_elements_text(coalesce(p_application->'specialisations','[]'::jsonb)) as item(value)
  where trim(value) <> '';

  if p_application_id is not null then
    select * into v_saved
    from public.vii_next_trainer_applications a
    where a.id = p_application_id
      and a.user_id = v_legacy_id
    for update;

    if not found then
      raise exception 'The application was not found under your trainer account.' using errcode = '42501';
    end if;
    if v_saved.status not in ('pending','changes_requested') then
      raise exception 'This application is already under a final review decision. Contact VII administration for assistance.' using errcode = '42501';
    end if;

    update public.vii_next_trainer_applications a
    set full_name = trim(p_application->>'full_name'),
        phone = nullif(trim(p_application->>'phone'),''),
        country = nullif(trim(p_application->>'country'),''),
        region = nullif(trim(p_application->>'region'),''),
        city = nullif(trim(p_application->>'city'),''),
        postal_code = nullif(trim(p_application->>'postal_code'),''),
        experience_years = v_experience,
        qualification = nullif(trim(p_application->>'qualification'),''),
        certifications = nullif(trim(p_application->>'certifications'),''),
        biography = trim(p_application->>'biography'),
        specialisations = v_specialisations,
        certificate_url = nullif(trim(p_application->>'certificate_url'),''),
        status = 'pending',
        updated_at = now()
    where a.id = p_application_id
    returning * into v_saved;
  else
    insert into public.vii_next_trainer_applications (
      user_id, full_name, email, phone, country, region, city, postal_code,
      experience_years, qualification, certifications, biography,
      specialisations, certificate_url, status, submitted_at, created_at, updated_at
    ) values (
      v_legacy_id, trim(p_application->>'full_name'),
      coalesce(nullif(trim(p_application->>'email'),''), (select au.email from auth.users au where au.id = v_auth_id)),
      nullif(trim(p_application->>'phone'),''),
      nullif(trim(p_application->>'country'),''),
      nullif(trim(p_application->>'region'),''),
      nullif(trim(p_application->>'city'),''),
      nullif(trim(p_application->>'postal_code'),''),
      v_experience,
      nullif(trim(p_application->>'qualification'),''),
      nullif(trim(p_application->>'certifications'),''),
      trim(p_application->>'biography'),
      v_specialisations,
      nullif(trim(p_application->>'certificate_url'),''),
      'pending', now(), now(), now()
    ) returning * into v_saved;
  end if;

  return v_saved;
end;
$function$;

revoke all on function public.vii_next_submit_trainer_application(jsonb, uuid) from public, anon;
grant execute on function public.vii_next_submit_trainer_application(jsonb, uuid) to authenticated;

comment on function public.vii_next_submit_trainer_application(jsonb, uuid) is
'Authenticated trainer-only submission endpoint. Resolves legacy owner from auth.uid(), validates VII trainer role, and inserts/updates only that trainer application.';
