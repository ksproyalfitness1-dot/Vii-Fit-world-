# VII Global Platform — Premium Workspace Build

This package contains the VII web application source with a premium visual system layered over the existing Supabase-backed application.

## Included
- `index.html` — public website, authentication modal, privacy policy and workspace shell.
- `app.js` — application logic for Supabase authentication, role routing, public trainer discovery, client features, trainer workspace and admin operations.
- `config.js` — existing project configuration. Keep this file private; never publish service-role credentials.
- `styles.css` and `vii-premium-overhaul.css` — existing styles plus the new responsive premium design layer.
- Existing supporting CSS, documentation and SQL reference files are retained from the source package.

## Deploy
1. Back up the currently deployed GitHub repository first.
2. Replace the repository files with the contents of this folder. Keep `config.js` containing your existing Supabase URL and anon/public key.
3. Do not replace the Supabase URL/key with placeholders. Never put a Supabase service-role key in browser code.
4. Deploy the repository using the same Vercel project and settings.
5. Test login separately with an existing client, trainer and admin account. Confirm each opens its correct workspace.

## Database safety
This build does not require running a new SQL migration to apply the visual update. Existing schema and SQL reference files are retained for reference only. Do not run `supabase-schema.sql` or identity-fix SQL against a live project as a routine deployment step. Existing user data, roles, RLS policies and storage must be preserved. Any future schema change should be reviewed against the live database first and delivered as a separate additive migration.

## Important verification
The source was checked for JavaScript syntax and package integrity. A live end-to-end test against your Supabase project cannot be claimed from this offline build environment. After deployment, test the core flows: sign in/out, role routing, trainer application, admin review, profile photo, trainer directory, client-trainer connection, BMI/progress, plans, sessions and messages. Some screens depend on the matching existing tables, columns, policies and storage bucket being present.
