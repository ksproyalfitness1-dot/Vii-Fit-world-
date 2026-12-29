# VII — Global Verified Fitness Professional Network

A responsive static web application for VII, connected to the existing Supabase V3 foundation. The release keeps the existing VII Supabase project and browser-safe publishable key in `config.js`; it does not contain a service-role key.

## Important before deployment

- The confirmed V3 foundation (`vii3_*` tables) was already created in the existing Supabase project. **Do not run the foundation SQL again.** A copy is kept only in `docs/REFERENCE-DO-NOT-RUN/` for reference.
- The richer previous staging frontend used `vii_next_*` database objects. This rebuild uses the V3 `vii3_*` contract instead.
- `supabase/optional-sql/0002_vii3_extended_platform.sql` is a separate additive migration for the additional VII modules. Review the live schema/policies first and run it only once if those objects/columns are not already present. It does not drop, rename, truncate or reset existing records.
- No live Supabase connection, role, storage policy or end-to-end browser test has been performed from this build environment. Do not treat the package as production-certified until the QA checklist is completed against the real project.

## Run locally

This is a static site. Open it through a local static server (recommended) rather than `file://`:

```bash
python -m http.server 4173
```

Then open `http://localhost:4173`.

## Supabase configuration

`config.js` is configured with the existing VII project URL and browser-safe publishable key supplied in the previous project files. A publishable/anon key is expected to be visible in browser source; security must come from correct RLS policies. Never put a Supabase `service_role` key in this file or any frontend file.

## Deploy safely

1. Create a new branch in the existing VII GitHub repository, e.g. `vii-v3-complete-staging`.
2. Upload the contents of this folder to the Vercel project root on that branch. Keep the current production branch untouched.
3. Let Vercel create a Preview Deployment.
4. Complete `docs/QA-CHECKLIST.md` on the preview and with test accounts for client, applicant/trainer and admin.
5. Promote to production only after schema, RLS, storage, authentication, and all key flows pass.

## Workspace routing

- Client/member accounts: member workspace.
- New users who select the trainer path: applicant workspace with trainer application only.
- Approved trainer role: trainer Career HQ.
- Admin role: global administration workspace.
- Public signup never grants admin or verified trainer privileges.

## Main files

- `index.html` — public website, auth modal, workspace shell and footer.
- `styles.css` — premium dark navy/cyan glass design, responsive layouts and role accents.
- `app.js` — UI, Supabase reads/writes, role routing, workflows and safe error handling.
- `config.js` — existing Supabase URL and publishable key.
- `supabase/optional-sql/0002_vii3_extended_platform.sql` — additive feature migration; see warning above.
- `docs/` — feature matrix, deployment notes, audit query and QA checklist.
- `legacy-reference/` — prior staging source preserved for reference only; not loaded by the new application.

## Known integration boundaries

- Nutrition logging accepts user-entered values and labels manual estimates. No third-party food database/API is connected in this release; VII does not fabricate macros or food values.
- Diet/workout plans support trainer-authored items, macros and version snapshots. Automatic meal-combination generation and licensed nutrition-provider integration remain a separate integration stage.
- Search supports verified public trainers, specialisation/name, country, city, delivery mode, experience, public service price, public rating and next available slot. Postal-code/radius, home-visit routing and sophisticated timezone-overlap matching need additional location/availability data and tests.
- Revenue, retention and booking conversion are not fabricated or displayed without verified source data.
- BMI is adult screening only. The interface avoids applying adult categories to users under 18; pediatric percentile interpretation is not provided.
- Progress photo access is private and consent-gated. The client upload and trainer signed-view path must be tested with actual Storage policies.
- Payments are intentionally not included. Payment gateway integration remains deferred until hosting and core workflows are stable.

## Security principles

- Keep RLS enabled. Never fix a permission error by disabling RLS.
- Admin assignment must be performed privately in Supabase after confirming the intended admin auth UUID.
- Certificates are stored in a private bucket. Public trainer profiles do not expose certificates.
- Public trainer visibility requires verified status and deliberate publication.
- Client fitness information is private by default; trainers receive only the categories the client has consented to share.
