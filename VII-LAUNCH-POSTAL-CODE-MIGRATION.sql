-- VII additive launch migration: trainer/client postal code support.
-- Safe, non-destructive: adds nullable columns only; does not drop or rewrite existing records.
DO $$
BEGIN
  IF to_regclass('public.vii_next_profiles') IS NOT NULL THEN
    ALTER TABLE public.vii_next_profiles ADD COLUMN IF NOT EXISTS postal_code text;
  END IF;
  IF to_regclass('public.vii_next_trainer_profiles') IS NOT NULL THEN
    ALTER TABLE public.vii_next_trainer_profiles ADD COLUMN IF NOT EXISTS postal_code text;
  END IF;
  IF to_regclass('public.vii_next_trainer_applications') IS NOT NULL THEN
    ALTER TABLE public.vii_next_trainer_applications ADD COLUMN IF NOT EXISTS postal_code text;
  END IF;
END $$;

-- When the existing approval RPC creates/updates a trainer profile, copy the
-- approved application's postal code across using the legacy-user/Auth-user link.
CREATE OR REPLACE FUNCTION public.vii_next_sync_approved_trainer_postal_code()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, pg_temp
AS $function$
BEGIN
  UPDATE public.vii_next_trainer_profiles tp
     SET postal_code = NEW.postal_code,
         updated_at = now()
    FROM public.users u
   WHERE u.auth_user_id = tp.user_id
     AND u.id = NEW.user_id
     AND NEW.status = 'approved'
     AND NULLIF(trim(NEW.postal_code), '') IS NOT NULL;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS vii_next_sync_approved_trainer_postal_code_trg
  ON public.vii_next_trainer_applications;
CREATE TRIGGER vii_next_sync_approved_trainer_postal_code_trg
AFTER INSERT OR UPDATE OF status, postal_code
ON public.vii_next_trainer_applications
FOR EACH ROW
WHEN (NEW.status = 'approved')
EXECUTE FUNCTION public.vii_next_sync_approved_trainer_postal_code();

-- The approval function writes the trainer profile after updating the application.
-- This AFTER INSERT trigger performs the complementary sync once that profile exists.
CREATE OR REPLACE FUNCTION public.vii_next_fill_trainer_postal_code_on_profile_create()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, pg_temp
AS $function$
BEGIN
  IF NULLIF(trim(NEW.postal_code), '') IS NULL THEN
    UPDATE public.vii_next_trainer_profiles tp
       SET postal_code = a.postal_code,
           updated_at = now()
      FROM public.users u
      JOIN public.vii_next_trainer_applications a ON a.user_id = u.id
     WHERE u.auth_user_id = NEW.user_id
       AND a.status = 'approved'
       AND NULLIF(trim(a.postal_code), '') IS NOT NULL
       AND tp.user_id = NEW.user_id;
  END IF;
  RETURN NEW;
END;
$function$;

DROP TRIGGER IF EXISTS vii_next_fill_trainer_postal_code_on_profile_create_trg
  ON public.vii_next_trainer_profiles;
CREATE TRIGGER vii_next_fill_trainer_postal_code_on_profile_create_trg
AFTER INSERT ON public.vii_next_trainer_profiles
FOR EACH ROW
EXECUTE FUNCTION public.vii_next_fill_trainer_postal_code_on_profile_create();

COMMENT ON COLUMN public.vii_next_profiles.postal_code IS 'User-provided PIN/postal code for location and trainer discovery.';
COMMENT ON COLUMN public.vii_next_trainer_profiles.postal_code IS 'Trainer service-area PIN/postal code; used by public directory filters.';
COMMENT ON COLUMN public.vii_next_trainer_applications.postal_code IS 'PIN/postal code submitted during trainer application.';
