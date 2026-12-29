# VII Global — Premium Workspace Rebuild

This release continues the existing VII Supabase-backed application and applies a premium global visual system, improved form alignment, and a targeted trainer-registration/RLS correction.

## Included workspaces
- Public VII homepage and verified trainer directory
- Client workspace: profile, trainer discovery/connections, BMI & transformation, 90-day challenge, progress, plans, membership and reviews
- Trainer workspace: VII identity, application status, client relationships, sessions, coaching plans, portfolio, services/packages, messages and reviews
- Admin workspace: platform overview, trainer verification, verified trainer management, members, memberships and activity

## Important technical correction
The `vii_next_trainer_applications.user_id` column references `auth.users(id)`, and its RLS policy compares it with `auth.uid()`. The previous frontend attempted to use a legacy `public.users` ID and required a legacy-user RPC before a trainer could apply. This release uses the authenticated Supabase UUID for the new application table and allows self-registration as either `client` or `trainer` (never `admin`). This should remove the unnecessary dependency on a legacy user link for trainer applications.

## Location fields
Country is a selector. State/region and city are searchable suggestion fields that remain editable, so the form supports both common locations and locations not yet in the built-in suggestion catalog. Selected country changes the available region suggestions; selected region changes city suggestions. The same location values are stored on profiles and trainer records.

## Supabase migration
1. Back up the Supabase project and deploy this release to a staging branch first.
2. Confirm the `vii_next_profiles`, `vii_next_trainer_applications`, and `vii_next_trainer_profiles` tables already exist.
3. Run `VII-Global-Additive-Fix.sql` in Supabase SQL Editor. It adds nullable `region` columns, creates location indexes, replaces the profile self-insert policy to allow `client` and `trainer` roles, creates the missing portfolio/service-offering/private-message tables with RLS, and updates the trainer approval RPC to copy region data. It does not delete or rewrite existing rows.
4. Do not rerun `supabase-schema.sql` if the VII `vii_next_*` foundation is already installed. Do not run a database reset.
5. Keep the existing Supabase URL and browser-safe publishable key in `config.js`. Never put a service-role key in browser code.

## Deployment
Upload the files in this folder to the root of the staging GitHub repository. Vercel can deploy the static project without a build command. Confirm that `index.html`, `styles.css`, `app.js`, `config.js`, `locations.js`, and all referenced CSS files are at repository root.

## QA checklist before production
- [ ] Client signup creates a client profile and opens the client workspace.
- [ ] Trainer signup creates a trainer profile and opens the trainer workspace.
- [ ] Trainer application saves with the authenticated user ID, without requiring a legacy-user RPC.
- [ ] Admin login opens the admin workspace and can review a trainer application.
- [ ] Approval creates the verified trainer identity and VII ID using the existing admin RPC.
- [ ] Public directory shows only verified and public trainers.
- [ ] Profile photo, certificate and private progress-photo uploads work with the configured Storage buckets and RLS.
- [ ] Client challenge, BMI, progress, connections and plans save and reload.
- [ ] Trainer sessions, plans, services, portfolio, messaging and reviews save and reload.
- [ ] Admin member, membership and activity views load under admin RLS.
- [ ] Test all pages on mobile, tablet and desktop.

## Testing boundary
JavaScript syntax and package structure are checked before delivery. A live end-to-end Supabase test requires access to the deployed staging project and test accounts; do not treat static checks as proof that production policies, Storage buckets, RPCs or data are correctly configured.

## Security and privacy
Keep RLS enabled. Do not expose private client measurements, certificates, or progress photos publicly. Only share client transformation media with explicit consent. Admin role assignment remains private and must never be offered in public signup.
