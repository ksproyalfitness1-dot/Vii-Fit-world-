# VII — Global Complete Web Project

This package combines the latest supplied VII project files with the current visual frontend rebuild.
It is a web-first frontend package for the existing VII Supabase project.

## Main files
- `index.html` — public website, authentication interface and workspace shell.
- `styles.css` — refreshed responsive design system and workspace visual styles.
- `app.js` — existing VII browser application workflows with visual icon/navigation enhancements.
- `config.js` — preserved from the supplied project. Keep this pointed at the existing VII Supabase project.
- `vercel.json` — preserved Vercel configuration.
- `style.css` and the `vii-*.css` files — preserved legacy/supporting styles from the supplied project. The current `index.html` loads `styles.css`.
- `supabase-schema.sql` and `supabase-application-identity-fix.sql` — preserved reference files only; do not run as part of this frontend update.
- README files — historical project notes retained for reference.

## Important limits
This is not a fully completed global VII product. The current app retains the workflows present in the supplied application source. Features such as full career-history management, messaging, payment processing, advanced internationalisation, independent credential checks, and mobile apps are not all implemented and end-to-end verified. Do not advertise them as live features until implemented and tested.

The workspace charts use values returned by existing application queries or show empty states. Do not treat illustrative design images as live data.

## Supabase safety
- No database changes are included or required for this visual frontend update.
- Do not run either SQL file in this ZIP.
- Preserve `config.js` from the existing repository if it is the working configuration for your current Supabase project.
- Never place a Supabase `service_role` key in frontend code.
- Existing database policies and permissions remain the security boundary.

## Deployment
1. Back up the current GitHub repository.
2. Upload the package contents to the repository root, preserving the directory structure if any folders are added later.
3. Replace `index.html`, `styles.css`, and `app.js` with these versions.
4. Keep the current working `config.js` and `vercel.json` if they already point to your live VII project.
5. Commit and wait for Vercel deployment.
6. Test client, trainer and admin login separately, then test each visible navigation item, data loading, profile editing, trainer application and mobile layout.

A syntax check and archive-integrity check do not replace live Supabase and browser testing.
