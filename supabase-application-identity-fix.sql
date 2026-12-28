-- VII trainer application identity bridge
-- Run this migration ONCE in Supabase SQL Editor after taking a database backup.
-- It preserves the existing public.users IDs and maps them to Supabase Auth IDs.
-- It does not disable RLS or delete existing records.

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS auth_user_id uuid REFERENCES auth.users(id);

CREATE UNIQUE INDEX IF NOT EXISTS users_auth_user_id_unique
  ON public.users(auth_user_id)
  WHERE auth_user_id IS NOT NULL;

-- Backfill trainer links for accounts that existed before the registration trigger fix.
UPDATE public.users u
SET auth_user_id = p.id,
    email = COALESCE(u.email, p.email),
    full_name = COALESCE(NULLIF(u.full_name, ''), p.full_name),
    updated_at = now()
FROM public.vii_next_profiles p
WHERE p.role = 'trainer'
  AND LOWER(u.email) = LOWER(p.email)
  AND u.role = 'trainer'
  AND u.auth_user_id IS NULL
  AND NOT EXISTS (SELECT 1 FROM public.users x WHERE x.auth_user_id = p.id);

INSERT INTO public.users (auth_user_id, role, full_name, phone_number, email, city, is_active)
SELECT p.id, 'trainer', COALESCE(NULLIF(p.full_name,''),'VII Trainer'), COALESCE(p.phone,''), p.email, p.city, true
FROM public.vii_next_profiles p
JOIN auth.users a ON a.id = p.id
WHERE p.role = 'trainer'
  AND NOT EXISTS (SELECT 1 FROM public.users u WHERE u.auth_user_id = p.id)
ON CONFLICT (auth_user_id) WHERE auth_user_id IS NOT NULL DO NOTHING;

-- Carry existing legacy trainer profiles into the Auth-linked workspace while
-- preserving the original VII ID from public.trainer_profiles. JSON extraction
-- keeps this migration tolerant of older optional column-name variations.
CREATE SEQUENCE IF NOT EXISTS public.vii_next_trainer_id_seq START WITH 1001 INCREMENT BY 1;

INSERT INTO public.vii_next_trainer_profiles (
  user_id, full_name, vii_id, biography, qualification, certifications,
  experience_years, specialisations, country, city, current_workplace,
  profile_photo_url, verification_status, is_public, total_clients,
  total_sessions, created_at, updated_at
)
SELECT
  u.auth_user_id,
  COALESCE(NULLIF(to_jsonb(tp)->>'full_name',''), u.full_name, ''),
  COALESCE(NULLIF(to_jsonb(tp)->>'vii_id',''), 'VII-' || nextval('public.vii_next_trainer_id_seq')::text),
  COALESCE(to_jsonb(tp)->>'biography', to_jsonb(tp)->>'bio'),
  to_jsonb(tp)->>'qualification',
  to_jsonb(tp)->>'certifications',
  COALESCE(NULLIF(to_jsonb(tp)->>'experience_years','')::numeric, 0),
  CASE
    WHEN jsonb_typeof(COALESCE(to_jsonb(tp)->'specialisations', to_jsonb(tp)->'specializations')) = 'array'
    THEN ARRAY(SELECT jsonb_array_elements_text(COALESCE(to_jsonb(tp)->'specialisations', to_jsonb(tp)->'specializations')))
    ELSE '{}'::text[]
  END,
  to_jsonb(tp)->>'country',
  COALESCE(to_jsonb(tp)->>'city', u.city),
  COALESCE(to_jsonb(tp)->>'current_workplace', to_jsonb(tp)->>'current_gym'),
  COALESCE(to_jsonb(tp)->>'profile_photo_url', to_jsonb(tp)->>'profile_photo'),
  COALESCE(NULLIF(to_jsonb(tp)->>'verification_status',''), 'pending'),
  COALESCE(NULLIF(to_jsonb(tp)->>'is_public','')::boolean, false),
  COALESCE(NULLIF(to_jsonb(tp)->>'total_clients','')::integer, 0),
  COALESCE(NULLIF(to_jsonb(tp)->>'total_sessions','')::integer, 0),
  COALESCE(NULLIF(to_jsonb(tp)->>'created_at','')::timestamptz, now()),
  COALESCE(NULLIF(to_jsonb(tp)->>'updated_at','')::timestamptz, now())
FROM public.trainer_profiles tp
JOIN public.users u ON u.id = tp.user_id
WHERE u.auth_user_id IS NOT NULL
  AND u.role = 'trainer'
ON CONFLICT (user_id) DO UPDATE SET
  full_name = COALESCE(NULLIF(EXCLUDED.full_name,''), public.vii_next_trainer_profiles.full_name),
  vii_id = EXCLUDED.vii_id,
  verification_status = EXCLUDED.verification_status,
  is_public = EXCLUDED.is_public,
  updated_at = now();

-- Keep the next generated VII number above all IDs already in either table.
SELECT setval(
  'public.vii_next_trainer_id_seq',
  GREATEST(
    1000,
    COALESCE((SELECT MAX(SUBSTRING(vii_id FROM 5)::bigint) FROM public.trainer_profiles WHERE vii_id ~ '^VII-[0-9]+$'), 1000),
    COALESCE((SELECT MAX(SUBSTRING(vii_id FROM 5)::bigint) FROM public.vii_next_trainer_profiles WHERE vii_id ~ '^VII-[0-9]+$'), 1000)
  ),
  true
);

-- Return the legacy public.users ID for the currently authenticated trainer.
CREATE OR REPLACE FUNCTION public.vii_current_legacy_user_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT id
  FROM public.users
  WHERE auth_user_id = auth.uid()
    AND role = 'trainer'
    AND is_active = true
  LIMIT 1;
$$;
GRANT EXECUTE ON FUNCTION public.vii_current_legacy_user_id() TO authenticated;

-- Keep application ownership on public.users.id, matching this live database's FK.
ALTER TABLE public.vii_next_trainer_applications ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS vii_next_app_insert ON public.vii_next_trainer_applications;
DROP POLICY IF EXISTS vii_next_application_insert ON public.vii_next_trainer_applications;
DROP POLICY IF EXISTS vii_next_app_select ON public.vii_next_trainer_applications;
DROP POLICY IF EXISTS vii_next_application_select ON public.vii_next_trainer_applications;
DROP POLICY IF EXISTS vii_next_app_update ON public.vii_next_trainer_applications;
DROP POLICY IF EXISTS vii_next_application_update ON public.vii_next_trainer_applications;

CREATE POLICY vii_next_app_insert
ON public.vii_next_trainer_applications
FOR INSERT TO authenticated
WITH CHECK (
  user_id = public.vii_current_legacy_user_id()
  AND status = 'pending'
);

CREATE POLICY vii_next_app_select
ON public.vii_next_trainer_applications
FOR SELECT TO authenticated
USING (
  user_id = public.vii_current_legacy_user_id()
  OR public.vii_next_is_admin()
);

CREATE POLICY vii_next_app_update
ON public.vii_next_trainer_applications
FOR UPDATE TO authenticated
USING (
  user_id = public.vii_current_legacy_user_id()
  OR public.vii_next_is_admin()
)
WITH CHECK (
  user_id = public.vii_current_legacy_user_id()
  OR public.vii_next_is_admin()
);

-- The application stores the legacy VII user ID. Approval must translate it
-- back to the Auth UID before writing Auth-linked VII workspace tables.
CREATE OR REPLACE FUNCTION public.vii_next_approve_trainer_application(
  p_application_id uuid,
  p_decision text,
  p_admin_notes text DEFAULT NULL
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  a public.vii_next_trainer_applications%ROWTYPE;
  v_auth_user_id uuid;
  v_id text;
BEGIN
  IF NOT public.vii_next_is_admin() THEN
    RAISE EXCEPTION 'Administrator access required';
  END IF;
  IF p_decision NOT IN ('approved','rejected','changes_requested') THEN
    RAISE EXCEPTION 'Invalid review decision';
  END IF;

  SELECT * INTO a
  FROM public.vii_next_trainer_applications
  WHERE id = p_application_id
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Application not found';
  END IF;

  SELECT u.auth_user_id INTO v_auth_user_id
  FROM public.users u
  WHERE u.id = a.user_id
    AND u.role = 'trainer'
    AND u.is_active = true;
  IF v_auth_user_id IS NULL THEN
    RAISE EXCEPTION 'Trainer Auth account is not linked to the VII user record';
  END IF;

  UPDATE public.vii_next_trainer_applications
  SET status = p_decision,
      admin_notes = p_admin_notes,
      reviewed_by = auth.uid(),
      reviewed_at = now(),
      updated_at = now()
  WHERE id = p_application_id;

  IF p_decision = 'approved' THEN
    SELECT vii_id INTO v_id
    FROM public.vii_next_trainer_profiles
    WHERE user_id = v_auth_user_id;

    IF v_id IS NULL THEN
      v_id := 'VII-' || nextval('public.vii_next_trainer_id_seq')::text;
    END IF;

    INSERT INTO public.vii_next_trainer_profiles (
      user_id, full_name, vii_id, biography, qualification, certifications,
      experience_years, specialisations, country, city, verification_status, is_public
    ) VALUES (
      v_auth_user_id, a.full_name, v_id, a.biography, a.qualification,
      a.certifications, a.experience_years, a.specialisations, a.country,
      a.city, 'verified', true
    )
    ON CONFLICT (user_id) DO UPDATE SET
      full_name = EXCLUDED.full_name,
      biography = EXCLUDED.biography,
      qualification = EXCLUDED.qualification,
      certifications = EXCLUDED.certifications,
      experience_years = EXCLUDED.experience_years,
      specialisations = EXCLUDED.specialisations,
      country = EXCLUDED.country,
      city = EXCLUDED.city,
      verification_status = 'verified',
      is_public = true,
      updated_at = now();

    UPDATE public.vii_next_profiles
    SET role = 'trainer', updated_at = now()
    WHERE id = v_auth_user_id;

    SELECT vii_id INTO v_id
    FROM public.vii_next_trainer_profiles
    WHERE user_id = v_auth_user_id;
    RETURN v_id;
  END IF;

  RETURN p_decision;
END;
$$;

GRANT EXECUTE ON FUNCTION public.vii_next_approve_trainer_application(uuid,text,text) TO authenticated;

-- Restrict application writes to the applicant-editable fields; status and review
-- metadata remain controlled by the approval function and administrators.
REVOKE UPDATE ON public.vii_next_trainer_applications FROM authenticated;
GRANT SELECT, INSERT ON public.vii_next_trainer_applications TO authenticated;
GRANT UPDATE (
  full_name, phone, country, city, biography, qualification, certifications,
  experience_years, specialisations, certificate_url, updated_at
) ON public.vii_next_trainer_applications TO authenticated;
