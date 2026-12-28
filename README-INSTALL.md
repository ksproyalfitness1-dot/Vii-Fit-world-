# VII — Installation note for the updated package

For the current live project discussed with ChatGPT, use `README-UPDATED.md` and run only `supabase-application-identity-fix.sql` after taking a backup. **Do not rerun `supabase-schema.sql`** on an already populated VII project.

# VII — Global Verified Fitness Professional Network

A clean, role-based VII web application with one public website and four connected experiences:

- Public website — global professional identity network, trainer discovery, About VII and 90-day journey overview.
- Client workspace — profile and fitness goal, verified trainer discovery, connection requests, BMI assessment with body-composition fields and printable goal sheet, 90-day daily check-ins, weekly badges/story card, private progress photos, progress history, coaching plans, membership records and reviews.
- Trainer workspace — permanent VII identity after approval, credential application and private certificate upload, career timeline across workplaces, accepted clients, sessions, workout/nutrition plans, BMI-plan review and reviews.
- Admin workspace — platform overview, credential verification, verified trainer visibility, member directory and platform activity.
- BMI & Transformation — a dedicated amber/gold client feature within the client workspace.

## Package contents

- `index.html` — public site, authentication modal and application shell.
- `styles.css` — responsive design system and the four workspace colour themes.
- `app.js` — Supabase authentication, role-aware navigation and application workflows.
- `config.js` — current Supabase project URL and browser-safe publishable key.
- `config.example.js` — configuration template.
- `supabase-schema.sql` — additive database schema, RLS policies, trainer approval/review functions, public avatar storage and private certificate/progress-photo storage.

## Important safety note

This is a new application foundation. The SQL creates new `vii_next_*` tables and does not drop or overwrite the existing VII tables. Do not run destructive SQL or delete your existing Supabase data. Keep your current production deployment available until the new build has been tested.

The key in `config.js` is a Supabase publishable/anon key. Never put a service-role key in browser code.

## Setup

1. Back up your current GitHub repository and Supabase project.
2. Create a separate GitHub branch or a new staging repository for this rebuild. Do not overwrite the live website yet.
3. In Supabase, open **SQL Editor** and run `supabase-schema.sql` once. Review any SQL error before continuing; do not run partial fragments blindly.
4. In Supabase Authentication, enable Email sign-in. Decide whether email confirmation is required for your launch.
5. Confirm `config.js` contains the intended Supabase project URL and publishable key.
6. Upload the package files to the repository root and deploy the staging site with Vercel.
7. Create or sign in to the administrator's existing Supabase Auth account using the normal login/sign-up form (choose a member account if creating a new account). The first login creates the new VII profile row. After the account exists and email is confirmed, run this one-time statement in Supabase SQL Editor, replacing the email:

   ```sql
   update public.vii_next_profiles
   set role = 'admin', updated_at = now()
   where email = 'YOUR_ADMIN_EMAIL';
   ```

8. Sign out and sign in again. The account should open the emerald Admin workspace.
9. Test a member registration, trainer registration, trainer application, admin approval, public trainer listing, member connection request, trainer acceptance, session/plan creation, BMI assessment and daily check-in.
10. Only after all tests pass should you point your production Vercel domain to this build.

## Role and verification rules

- New member registrations receive the `client` role.
- Trainer registrations receive the `trainer` workspace role but remain unverified until admin approval.
- Trainer applications are private to the applicant and administrators.
- Only admin approval creates/activates a verified trainer profile and permanent VII ID.
- Only verified and public trainer profiles appear in the public directory.
- Admin registration is not offered publicly. Admin role assignment is a private database operation.
- Members create connection requests. Trainers must accept them before trainer monitoring and coaching records can be created.

## Data and privacy

- Row Level Security is enabled for all `vii_next_*` application tables.
- Member progress, BMI assessments and challenge logs are private to the member, administrators, and trainers with an accepted connection.
- Public directory access is limited to profiles with `verification_status='verified'` and `is_public=true`.
- Public profile photos use the `vii-next-public` Storage bucket. Keep certificates in a separate private bucket before enabling certificate uploads.

## Current implementation notes

- BMI is an adult screening estimate, not a diagnosis. The app blocks the adult category interpretation when an entered age is below 18.
- The target-weight figure is a broad reference estimate, not a prescribed medical target.
- Daily check-ins are saved by date, with weekly habit badges and a downloadable VII story card. Members can upload private progress photos; only the member, an accepted verified trainer and VII admins can view them. Trainer certificate uploads are private and can be opened by administrators through short-lived signed links. Automated notifications, payment collection/renewal, trainer-client messaging, full meal-by-meal nutrition logging, and expanded reporting/analytics remain follow-on modules, not claimed as complete in this foundation build. The BMI goal sheet can be printed or saved as PDF through the browser print dialog.
- No live Supabase SQL has been executed by this package generator. You must run the included SQL in your Supabase project and test it in staging.

## Deployment

This is a static site and can be deployed on Vercel by importing the GitHub repository. No build command is required. The root directory should contain `index.html`, `styles.css`, `app.js`, and `config.js`.
