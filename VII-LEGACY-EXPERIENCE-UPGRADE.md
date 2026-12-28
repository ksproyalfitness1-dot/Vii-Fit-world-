# VII Global Legacy Experience Upgrade

This package is an additive front-end upgrade to the existing VII project.

## What changed
- Preserved the existing VII logo, homepage navigation, trainer discovery, public policy pages and global trainer-legacy positioning.
- Refined the homepage's glass surfaces, border treatment, colour grading, gym-inspired SVG icons, quote styling and responsive details.
- Added a shared premium glass visual layer for the client, trainer and admin workspaces.
- Added SVG metric icons and motion/reveal treatments with reduced-motion support.
- Added a client habit-rhythm chart using the client's existing latest challenge-log records.
- Added an admin network-composition chart using the existing profile and application data.
- Preserved the trainer command centre's existing session momentum and completion charts.
- Preserved the existing profile, trainer application, portfolio, service, messaging, session, membership, privacy and terms flows.

## Important protection notes
- No Supabase SQL, schema, table, RLS policy, storage bucket, auth configuration or data was changed.
- `config.js` and `locations.js` are unchanged from the supplied source package.
- Existing SQL files are included only as unchanged project files. **Do not run SQL for this front-end upgrade.**
- No fake trainer profiles, IDs, counts, ratings or verification claims were added.

## Deploy
1. Back up the current GitHub repository.
2. Extract this ZIP and upload its project files to the existing repository, replacing matching front-end files and adding `vii-global-experience-upgrade.css`.
3. Keep the existing `config.js` values and Supabase project unchanged.
4. Commit and push to the existing Vercel-connected branch.
5. No SQL execution is required.

## Verification performed
- JavaScript syntax check (`node --check app.js`).
- HTML structure and required page/link checks.
- CSS brace-balance checks.
- ZIP integrity check.
- Confirmed original `config.js`, `locations.js`, and SQL files remain byte-for-byte unchanged.

The live Vercel deployment and live Supabase session flows were not exercised from this build environment.
