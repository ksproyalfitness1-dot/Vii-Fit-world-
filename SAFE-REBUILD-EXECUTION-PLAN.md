# VII Safe Rebuild — Execution & Acceptance Plan

## Chosen approach

- Keep the existing Supabase project and its Auth users, data, roles, sequences and Storage.
- Keep the existing Vercel project/deployment target.
- Use this repository as the staging/release candidate. Do not delete or reset the current production project.
- Keep browser configuration limited to the Supabase URL and publishable/anon key. Never place a service-role key in frontend files.

## Existing source baseline

This package is the uploaded 29 Dec 2026 VII source archive, retained in place. It includes `index.html`, `app.js`, `config.js`, the existing styles/assets, and three SQL files. It is not represented as a new implementation from scratch; existing workflows are preserved as the baseline pending live acceptance testing.

## Database compatibility gate — mandatory

The frontend references `vii_next_*` objects. The recent sequence audit confirmed these sequences exist:

- `public.vii3_client_number_seq`
- `public.vii3_trainer_number_seq`
- `public.vii_next_trainer_id_seq`

Sequence existence does not prove that required tables, columns, functions, foreign keys, RLS policies, triggers or Storage policies are compatible. The main migration has a fail-closed preflight requiring both `vii_next_*` and `vii3_*` foundations. Do not remove this preflight and do not run a migration until the full read-only schema audit results have been reviewed.

## SQL files and intended order

1. `VII-SUPABASE-READONLY-AUDIT.sql` (provided separately with the audit handoff): run first; read-only only.
2. Review actual tables/columns, constraints, functions, triggers, RLS and Storage results. Compare against `app.js` and migration preflight.
3. `VII-LAUNCH-REQUIRED-ADDITIVE-SQL.sql`: candidate additive feature migration; run only if every preflight prerequisite matches the live database. Run in Supabase SQL Editor as database owner after a backup.
4. `VII-LAUNCH-POSTAL-CODE-MIGRATION.sql`: review and run only after confirming its exact table/column prerequisites against live schema.
5. `VII-TRAINER-APPLICATION-SERVER-SUBMISSION-FIX.sql`: review and run only after confirming the current trainer application schema, identity mapping and admin function signatures. This fix must not block legitimate new trainer applicants who do not yet have a legacy `public.users` row.

Never run all SQL files blindly as a batch. Never drop/reset tables, Auth users, sequences, roles, buckets or existing data as a shortcut.

## Frontend static baseline

- `node --check app.js` must pass.
- HTML parser must pass; duplicate static IDs must be zero.
- Every local script/style/image reference must resolve.
- Keep `config.js` browser-safe; verify no service-role/secret key is present.
- Current `index.html` loads a large stack of CSS files. This is a high-priority visual regression area: inspect desktop/mobile at 360px, 390px, 768px, 1024px and 1440px, especially nav, tabs, drawers, modals, cards and sticky headers. Do not remove styles without comparing every workspace.

## Manual end-to-end acceptance matrix

Use separate existing test accounts for client, trainer and admin. Do not use a production admin account for destructive tests.

### Authentication and role routing
- Sign up/sign in, sign out, refresh session, expired session and password reset.
- Confirm client lands in client workspace, trainer in trainer workspace, admin in admin workspace.
- Confirm no client fallback for an admin/trainer role and no privilege escalation by editing browser state.

### Public platform
- Homepage, privacy policy, terms, directory, public profile links.
- Search by country, city and postal/PIN code; verify no false distance claims if radius ranking is not implemented.
- Only verified and public trainers appear; private/pending trainers remain hidden.

### Client
- Profile update; BMI calculation and history; assessment and consent.
- Challenge start, daily log, progress history, trainer connection request/acceptance.
- Food log calculations and explicit estimate/source labels; diet plan visible only after trainer publishes it.
- Client must not read another client's private data or messages.

### Trainer
- New application by an account with and without an existing legacy user mapping.
- Profile, photo upload/display, postal code, experience, specialisations, career history and public/private settings.
- Admin approval/rejection; verified public directory visibility.
- Client connections, sessions, availability/timezone, diet plan draft/publish, messages and reports.
- Trainer must not access another trainer's private clients, applications or records.

### Admin
- Admin-only route and server-side authorization.
- Application list, detail, approve/reject, status changes and trainer management.
- Verify all admin RPCs reject client/trainer callers.

### Responsive and interaction QA
- Check all nav tabs at the above viewport widths; no horizontal page overflow, clipped tabs, overlapping labels, unreachable controls or hidden modal actions.
- Keyboard focus, labels, contrast, loading/empty/error/success states.
- Browser console and network: no uncaught errors, failed required requests, missing assets or unexpected 401/403/404/500 responses.

### Supabase security tests
- For each private table, test owner read/write and cross-user denial using two separate accounts.
- Test anonymous access to public directory only; ensure private columns are not exposed.
- Verify RLS is enabled and policies are not permissive `true` policies on private tables.
- Verify Storage upload/read/update/delete ownership and public-photo policy boundaries.
- Verify SECURITY DEFINER functions have safe `search_path`, explicit authorization and restricted execute grants.
- Verify sequences are not reset and generated IDs remain unique.

## Release decision

Release only when all critical tests pass on Vercel Preview and live Supabase. If a test cannot be run, mark it NOT VERIFIED; do not mark the project complete. Keep the current production deployment available for rollback until acceptance is signed off.

## Known release boundaries from the supplied source report

Nutrition provider credentials/licensing, postal-radius distance ranking, advanced DST overlap ranking, completed-booking-only review enforcement and payment processing are not certified by this source package. Payments remain deferred by the agreed scope. Do not advertise unimplemented integrations as working.
