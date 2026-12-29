# Deployment and Supabase rollout

## Stage 1 — preserve production

- Use a new Git branch and Vercel preview deployment.
- Do not replace the production branch or remove the previous site until the preview is verified.
- Do not run `docs/REFERENCE-DO-NOT-RUN/0001_vii3_foundation.sql`; it is a reference copy of the V3 foundation already reported as successfully created.

## Stage 2 — inspect current schema

Run `SUPABASE-V3-AUDIT.sql` in Supabase SQL Editor. Confirm the base tables, RLS flags, policy counts, RPCs and Storage buckets. Keep the output for the rollout record.

## Stage 3 — extended migration

`supabase/optional-sql/0002_vii3_extended_platform.sql` adds profile fields, trainer identity fields, career/portfolio/services, plan/version tables, reviews/replies, challenge tables/badges, messaging, consent-aware progress photo storage and helper functions. It uses `IF NOT EXISTS`, `CREATE OR REPLACE`, and named policy replacement. It is additive, but should still be reviewed against the live schema before running.

Run it once only after confirming the foundation is installed and the objects/columns it adds are not already present. If any base object is missing or has a different definition, stop and reconcile rather than disabling RLS or forcing the script.

## Stage 4 — first admin

The first VII admin must already have a Supabase Auth user. In SQL Editor, identify the exact intended Auth UUID and assign it privately in `vii3_user_roles` with role `admin`. Never expose this operation in public signup or frontend code. Verify the account routes to Global Administration after signing in again.

## Stage 5 — storage

The extended migration creates:
- `vii3-public-profiles` — public trainer profile images only.
- `vii3-private-certificates` — private application certificates, readable by the owner and admin.
- `vii3-private-progress-photos` — private client progress images, trainer-readable only with active photo consent.

Test each bucket with separate client, trainer and admin accounts. Do not make certificates or progress photos public.

## Stage 6 — preview validation

Follow `QA-CHECKLIST.md`. A deployment is not production-ready until all required flows pass against the real Supabase project and mobile layouts are checked.
