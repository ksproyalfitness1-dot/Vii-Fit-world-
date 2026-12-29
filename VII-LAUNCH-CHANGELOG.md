# VII launch package — change notes

This package is based on the supplied VII GitHub source archive. Existing pages, dashboards, authentication flow, Supabase client configuration, assets and existing stylesheets are retained.

## Included refinements
- Updated Find Trainers search layout with country, state/region, city and PIN/postal-code filters.
- Country/state/city filters are populated from the existing `locations.js` location catalog.
- Trainer directory filtering supports exact country/state/city and partial PIN/postal-code matching.
- Trainer registration/application and account profile forms include a required PIN/postal-code field.
- Trainer public cards display the submitted PIN/postal code when present.
- Admin trainer listing includes the PIN/postal code.
- Trainer directory navigation receives a custom search/locator icon treatment and active/hover animation.
- Trainer profile photos are larger in directory cards, with responsive card layout.
- Founder credit remains `Raghavendra A N`.

## Deployment order
1. Back up the current Supabase project and export the current database schema.
2. In Supabase SQL Editor, run the existing `VII-LAUNCH-REQUIRED-ADDITIVE-SQL.sql` only if it has not already been applied and after reviewing its prerequisites.
3. Run `VII-LAUNCH-POSTAL-CODE-MIGRATION.sql`. It adds nullable columns and an approval-sync trigger; it does not drop tables or delete records.
4. Upload the contents of this folder to the existing GitHub repository, preserving `config.js` values and existing Vercel environment/configuration.
5. Deploy through the existing Vercel project.
6. Test trainer application, approval, trainer profile update, public directory PIN filter, and admin trainer listing.

## Important compatibility note
The new browser code selects `postal_code` from `vii_next_trainer_profiles` and writes it to the profile/application tables. Run the postal-code migration before deploying this code. Existing trainer records are not automatically assigned a postal code; trainers can add it from their profile or application form.

## Verification performed in this package
- JavaScript syntax check (`node --check`) for `app.js` and `locations.js`.
- ZIP archive integrity check performed after packaging.

This package has not been connected to your live Supabase project or deployed to Vercel from this chat. Live authentication, RLS, approval RPC and production behaviour still need the deployment tests above.

- Fixed trainer verification submission for existing and newly registered trainers: the browser now verifies the live Auth session and calls a narrowly scoped server-side RPC that resolves the legacy owner from `auth.uid()`, validates trainer roles, and performs owner-only insert/update without opening table RLS. Apply `VII-TRAINER-APPLICATION-SERVER-SUBMISSION-FIX.sql` before deploying this source.


## 29 December 2026 — Trainer application RPC deployment
- Trainer application form submits through `vii_next_submit_trainer_application` RPC; it does not directly insert into `vii_next_trainer_applications`.
- `index.html` uses a versioned `app.js` URL to prevent browsers/CDNs from reusing the pre-RPC script after deployment.
- Apply `VII-TRAINER-APPLICATION-SERVER-SUBMISSION-FIX.sql` before deploying this source package.
