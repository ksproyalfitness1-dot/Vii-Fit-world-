# VII — Global Verified Fitness Professional Network

## Web-first visual rebuild
This package upgrades the public VII website and the visual system used by the existing Client, Professional/Trainer and Admin workspaces. It adds image-led service cards, stronger typography, premium dark surfaces, distinct role colours and responsive layouts.

## Files to deploy
Upload the contents of this folder to the repository root. Required files: `index.html`, `styles.css`, `app.js`, `config.js`, and `vercel.json`. Keep `config.js` from your existing project so the current Supabase URL and browser-safe publishable key remain in use.

## Supabase safety
**No Supabase SQL is required for this visual rebuild. Do not run `supabase-schema.sql` or `supabase-application-identity-fix.sql`.** They are retained as reference files only. No database, policy, storage bucket, authentication or function changes are part of this package. Never add a service-role key to browser code.

## Before production
1. Back up the current GitHub repository.
2. Deploy this package to a staging branch or preview deployment first.
3. Confirm the Supabase project in `config.js` is the existing project.
4. Test client, trainer and admin login, role routing, profile editing, directory, application review and existing data.
5. Check the browser console and mobile layout.
6. Promote the deployment only after those checks pass.

## Feature status
The existing application workflows are carried forward; this package does not claim that every future VII module (messaging, payments, internationalisation, advanced reporting or mobile apps) is implemented. The new photography uses externally hosted Unsplash image URLs and therefore requires an internet connection.
