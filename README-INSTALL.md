# VII — Global Verified Fitness Professional Network

This is the complete frontend project based on the latest VII ZIP supplied on 28 December 2026. The root `app.js` has been restored from the nested JavaScript archive so the script referenced by `index.html` is present in the repository root.

## What this package includes
- Existing VII public website, authentication, client, trainer and admin workspaces.
- Existing trainer directory, trainer application and admin review workflows.
- Existing BMI, 90-day challenge, progress, plans, sessions, client and membership modules.
- Modern responsive profile editor with image preview and square WebP processing before upload.
- Role-coloured profile presentation and subtle interface animations.
- Existing Supabase configuration preserved.

## Important: database is intentionally unchanged
No SQL has been executed or modified as part of this frontend package. Do not run `supabase-schema.sql` or `supabase-application-identity-fix.sql` just because they are present. They are retained as project reference files only. Existing tables, policies, RPCs, Auth and Storage configuration are assumed to remain as they are.

The profile-photo editor uses the existing `vii-next-public` storage bucket and the existing profile fields (`avatar_url` and trainer `profile_photo_url`). If your current bucket policy does not permit the signed-in user to upload to their own user-ID folder, the upload will fail safely and show the Supabase error. I have not changed any policy.

## GitHub update
1. Back up the current repository or create a new branch.
2. Upload all files from this folder to the repository root.
3. Replace matching frontend files: `index.html`, `styles.css`, `app.js`, `config.js`, and `vii-modern-experience.css`. Keep `config.js` connected to the existing Supabase project.
4. Do not upload any service-role key. The browser must use only the publishable/anon key.
5. Deploy to a staging URL first.

## Test before production
- Client login, profile details and profile-photo upload.
- Trainer login, profile details, photo propagation to trainer profile, application status and professional identity.
- Admin login and trainer verification.
- Directory visibility, connections, BMI, 90-day challenge, progress and plans.
- Desktop and mobile layouts.

Static JavaScript syntax validation is not a live Supabase end-to-end test. Confirm all workflows using test accounts before production release.
