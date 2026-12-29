# VII implementation and static test report

## Changes in this staging pass

- Used the supplied Supabase audit CSV rather than assuming the database schema.
- Added permanent VII-C client IDs using the existing sequence and copied existing IDs from `vii3_profiles`; made the legacy phone field nullable to support accounts without a phone value.
- Added the missing tables called by the frontend: client assessments, food catalog/logs, diet-plan versions, availability slots and leaderboard opt-ins.
- Added RLS policies and indexes for those tables, plus a server-side consistency leaderboard RPC.
- Fixed the trainer approval UUID mismatch: application rows point to `public.users.id`; trainer profiles point to `auth.users.id`. The approval RPC now resolves `public.users.auth_user_id` before creating/updating the verified profile.
- Added a collision-safe VII ID allocator that uses the existing sequence without resetting it and checks all three trainer-profile generations before assigning a new ID.
- Added an additive compatibility bridge for existing trainer roles, profiles and applications where a valid Auth/legacy-user mapping exists. Original source rows are not deleted.
- Hardened trainer application review fields, account roles, trainer verification/public identity fields, connection participant IDs, BMI review fields and review eligibility.
- Added connected-participant basic profile reads; assessment and food-log access remains gated by the latest explicit client consent and an accepted verified trainer connection.
- Made rejected trainer applications resubmittable as a new application; approved/in-review applications no longer show a misleading editable form.
- Added consented baseline details to the trainer's connected-client view.
- Added close/reopen/delete controls and future-time/timezone validation to trainer availability.
- Expanded the homepage trainer preview to six profiles, replaced generic gym stock photos with abstract global-network visuals, and removed unreferenced duplicate CSS/JS/image files.

## Static checks run

- `node --check app.js`, `locations.js`, `config.js` — passed.
- HTML parser — 50 unique IDs; no duplicate IDs.
- Local HTML/CSS asset scan — all references resolve; CSS braces balanced.
- Frontend database references — 22 table references and 6 RPC references resolve against the supplied audit and this migration.
- SQL structural/safety scan — transaction and dollar-quote structure balanced; no `DROP TABLE`, `TRUNCATE`, `DELETE`, `setval` or RLS disabling.
- Existing Supabase project URL retained; no service-role key present in browser config.
- SQL was reviewed against the supplied audit schema and designed as one transaction with a preflight guard. It has not been parsed/executed by a PostgreSQL server or run against the live Supabase database in this environment.

## Not tested / not claimed

- No live Supabase SQL execution, authentication, RLS, Storage upload, multi-account or real-time browser test was possible from this environment.
- No live Vercel deployment was performed by the assistant.
- Food catalog values are not seeded; custom values are labelled estimates until a licensed/trusted nutrition source is connected.
- Automated booking, payment processing, message attachments, public review moderation and advanced timezone-overlap search are not part of this build.

**Release status: audited staging handoff; live acceptance tests are still required before production.**
