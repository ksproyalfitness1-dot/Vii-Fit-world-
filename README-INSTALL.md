# VII 2.0 — Global Verified Fitness Professional Network

This package is a substantial frontend upgrade built on the latest supplied VII project. It keeps the existing Supabase browser configuration and the established `vii_next_*` authentication/data model as the foundation.

## Project files

- `index.html` — public VII homepage, trainer directory, 90-day journey, about, privacy policy, authentication modal and workspace shell.
- `styles.css` — main premium design system and responsive layouts, including the four workspace colour identities and trainer professional profile experience.
- `app.js` — authentication, role routing, existing client/trainer/admin workflows, directory, BMI, challenge, connections, sessions, plans, reviews, portfolio, service offers and private connected-member messaging.
- `config.js` — existing Supabase URL and browser publishable/anon key. Do not replace it unless you intentionally move projects.
- `VII-2.0-Additive-Migration.sql` — separate additive migration for portfolio, service offerings and private messaging.
- `supabase-schema.sql` and `supabase-application-identity-fix.sql` — retained reference files from the supplied project. They are not the VII 2.0 migration; do not rerun them blindly on a live database.
- `vercel.json` — Vercel static deployment configuration.

## Safe deployment sequence

1. Download and extract the ZIP.
2. Back up the current GitHub repository and keep a copy of the currently deployed version.
3. Replace the repository root files with the extracted project files. Keep the root `config.js` that points to the intended Supabase project.
4. In Supabase, take a database backup before applying any SQL.
5. Review and run **only** `VII-2.0-Additive-Migration.sql` after confirming the existing `vii_next_profiles`, `vii_next_trainer_profiles`, `vii_next_connections` tables and `vii_next_is_admin()` function exist. This migration creates new feature tables and RLS policies; it does not drop or rewrite existing records.
6. Deploy the GitHub update through the existing Vercel project.
7. Test login with separate client, trainer and admin accounts. Then test a trainer portfolio save, service offer save, accepted connection, and message exchange.

## What is included

### Public platform
- Premium global VII homepage and role entry points.
- Verified trainer directory with search, location fields, professional identity, career record, public portfolio highlights and active service offers.
- 90-day journey explainer, about and privacy policy pages.

### Client workspace
- Personal profile, trainer discovery and connection management.
- BMI and transformation assessment, progress tracking, 90-day challenge, plans, membership and reviews.
- Private messaging with an accepted trainer connection after the additive migration is applied.

### Trainer workspace
- Command centre with actual connection/session/plan counts from the database.
- Permanent VII identity, verification state, professional biography, qualifications, specialisations and career timeline.
- Portfolio highlights with public/private visibility.
- Service and package catalogue with delivery format, duration, currency and indicative price (no payment collection).
- Client requests, accepted-client progress, sessions, coaching plans, reviews and private connected-member messaging.

### Admin workspace
- Trainer application review, verified trainer visibility/status controls, member list, membership records and platform activity.

## Important boundaries

- This is a complete project package for the features above, not a claim that every future VII ambition is already implemented. A full gym-owner workspace, cross-border organisation management, real-time chat/push notifications, payment processing, mobile apps, automated credential verification and international compliance workflows remain separate product phases.
- Service prices are informational only. No payment gateway or automatic billing is connected.
- Messaging in this build is database-backed and refreshes after send; realtime subscriptions, file attachments and push notifications are not included.
- Portfolio images currently use a URL field. Do not publish a client image, transformation or personal story without documented consent.
- Trainer application approval and public visibility still depend on the existing database functions and RLS policies being correctly installed in the target Supabase project.
- Never put a Supabase `service_role` key in `config.js` or any browser file. The browser key must be the publishable/anon key with RLS enabled.

## Verification performed on this package

- JavaScript syntax check with Node.js.
- ZIP integrity test.
- Static checks that `index.html` loads `styles.css`, `config.js` and `app.js`.

Live authentication, storage permissions, SQL execution and account-specific workflows cannot be certified without testing against the user's Supabase project and test accounts.
