# VII 2.0 — project notes

This is the upgraded project based on the latest supplied VII archive. It preserves the existing Supabase browser configuration and established authentication/profile/workspace logic while adding a stronger professional identity experience.

## Main additions

- Redesigned trainer professional identity page with VII ID, verification state, profile photo, career timeline, professional standing and portfolio previews.
- Portfolio management with public/private visibility and delete controls.
- Trainer service/package catalogue with delivery mode, duration, currency and indicative price.
- Private database-backed messaging between accepted trainer-client connections.
- Public directory cards can show approved public portfolio highlights and active service offers.
- Premium workspace styling, responsive layouts and custom inline SVG navigation icons.

## Database

Run `VII-2.0-Additive-Migration.sql` only after backing up the database and confirming the existing VII foundation tables/functions are present. This migration creates the new portfolio, service-offering and message tables with RLS. It does not replace the earlier application identity fix. Do not rerun `supabase-schema.sql` blindly on a live database.

## Preserved product constraints

- Existing auth accounts and roles remain in place.
- No service-role key is used in the browser.
- No online payment processing is included.
- Realtime chat, push notifications, a full gym-owner login workspace and native mobile apps remain future phases.
