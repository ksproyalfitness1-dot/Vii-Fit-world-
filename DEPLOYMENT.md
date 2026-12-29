# VII staging deployment

1. Confirm you are working on the intended staging GitHub branch.
2. Back up the staging Supabase project.
3. Open Supabase SQL Editor and run `VII-COMPLETE-ADDITIVE-FEATURES.sql` from this package. If preflight fails, stop and share the exact error; do not remove the guard.
4. Upload the extracted project files to the repository root. Do not upload the ZIP itself.
5. Keep the existing `config.js` and Supabase project URL/publishable key unchanged.
6. Commit to the staging branch and let Vercel create the Preview deployment.
7. Test client, trainer and admin accounts using `QA-CHECKLIST.md`.
8. Only merge/deploy to production after all checks pass.

Never put a service-role key in `config.js`, `app.js` or any browser asset.
