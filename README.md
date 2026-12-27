# VII — Global Verified Fitness Professional Network

## Included
- `index.html` — website structure and role dashboards
- `app.js` — Supabase authentication, directory, client/trainer/admin workflows
- `style.css` — responsive styling and restrained dashboard animations
- `SUPABASE_SETUP.sql` — secure private trainer-photo storage bucket and policies

## Deploy
1. Upload these files to the same project/repository, keeping the filenames exactly as shown.
2. Run `SUPABASE_SETUP.sql` in Supabase SQL Editor. It creates a **private** `vii-trainer-photos` bucket and owner/public-profile storage policies.
3. Confirm the existing `vii-certificates` bucket remains configured; this package does not replace it.
4. Deploy the static site (for example, Vercel) with `index.html`, `app.js`, and `style.css` in the site root.
5. Test with separate client, trainer, and admin accounts.

## Important
- The existing Supabase project URL and publishable key are retained in `app.js`. No service-role key is used or included.
- Existing database tables, records, trainer IDs, auth users, and RLS policies are not reset or dropped.
- Trainer photos are stored as private object paths. A signed URL is created for display; public directory visibility is limited by the storage policy to trainers whose profile is both `verified` and `is_public`.
- Client accounts do not see the Trainer Application tab. A trainer account must be created using the Trainer account type.
- Dashboard animations are intentionally lightweight and respect `prefers-reduced-motion`.
- The code expects the existing tables and RPCs documented in the project notes. This is a frontend rebuild plus the isolated photo-storage setup; it does not silently migrate unrelated application data.

## First test checklist
- Client login: confirm no Trainer Application, Clients, PT Sessions, or Admin Centre tabs.
- Trainer login: confirm full name appears in the dashboard welcome area; upload a photo; save; refresh; confirm photo remains.
- Verified + public trainer: confirm profile appears in Find Trainers with photo.
- Pending/unverified trainer: confirm profile is not publicly listed.
- Admin login: confirm Admin Centre and application review are available.
