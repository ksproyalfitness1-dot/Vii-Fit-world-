# VII — Updated complete website package

This folder is based on the repository ZIP supplied on 28 December 2026. It keeps the existing VII public site, login, member/trainer/admin workspaces, Supabase browser configuration, and visual assets.

## Included updates

- Trainer applications now resolve the authenticated trainer to the matching `public.users.id` using `vii_current_legacy_user_id()` before loading or submitting an application. This matches the live database where `vii_next_trainer_applications.user_id` references `public.users(id)`.
- The admin approval SQL translates the application’s legacy VII user ID back to the Supabase Auth UID before creating/updating the Auth-linked trainer workspace profile. It also carries legacy trainer profile records into the Auth-linked workspace while preserving their existing VII IDs.
- Added a public Privacy Policy page and footer link, tailored to account, trainer verification, public directory, member fitness/BMI/progress, photos, connections and platform infrastructure.
- Added a subtle lemon accent to the home hero and the footer credit “Creator & Founder — Raghav”. The dark navy / cyan theme remains dominant.

## Deployment steps

1. Back up your current GitHub repository and Supabase database first.
2. Create a staging branch/repository. Do not overwrite the live site until you have tested it.
3. Upload the files in this folder to the repository root, replacing the matching root files (`index.html`, `styles.css`, `app.js`, `README-INSTALL.md`). Keep `config.js` pointing to your existing Supabase project; do not replace it with `config.example.js`.
4. In Supabase SQL Editor, run **`supabase-application-identity-fix.sql` once**. This is an additive migration for the database structure discussed in this project. It does not drop tables or disable RLS. Review the result and stop if Supabase reports an error.
5. Deploy the staging website and test with a trainer account: log in, open Application status, submit an application, then verify that the row appears in the admin verification queue. Test with an existing trainer and a newly registered trainer.
6. Test admin approval and confirm the trainer workspace profile uses the correct Auth UID and preserves an existing VII ID when one is already in the new trainer profile table.
7. Test member login, trainer login, admin login, public trainer directory, connection workflows, BMI/90-day features and the Privacy Policy on desktop and mobile.
8. Only after those tests pass, deploy to production.

## Important

- Do **not** run `supabase-schema.sql` again on a database that already has the VII tables and policies. This package includes a separate focused migration for the current application-ID mismatch.
- Never place a Supabase service-role key in `config.js`. The existing browser key is publishable and relies on RLS.
- The Privacy Policy is a product-specific draft, not legal advice. Publish a monitored privacy contact address and obtain legal review for the countries where VII operates before public launch.
- Do not claim a feature is live until it has been tested against your Supabase project.
