# VII Professional Workspace Upgrade — 28 December 2026

This is an additive frontend upgrade based on the latest VII Global Complete Release. Existing Supabase URL/key, authentication, role routing, tables and policies are retained.

## Included in this update
- Portfolio records can now be edited in place (title, category, description, media URL, visibility and sort order).
- Service/package records can now be edited in place (name, service type, delivery, duration, price, currency and description).
- Private messages now refresh automatically every 12 seconds while the messaging screen is open.
- Switching contacts updates the selected conversation without reloading the whole workspace.
- Message sending has a disabled/loading state, safely renders message text, and scrolls to the latest message.
- Added responsive styles for inline editors and message threads, preserving the existing VII navy/cyan/violet theme.

## Existing backend dependencies
- `vii_next_portfolio_items`
- `vii_next_service_offerings`
- `vii_next_messages`
- `vii_next_connections`
- `vii_next_profiles`

No SQL migration is required for these frontend improvements. The code uses the existing columns and current row-level security rules. It does not add attachments, read receipts or a realtime publication dependency.

## Deployment
Upload the complete contents of this ZIP to the root of the existing GitHub project, replacing files with the same names. Keep `config.js` unchanged so the existing Supabase project remains connected. Do not run the older `supabase-schema.sql` or re-run migrations for this frontend-only upgrade.

## Validation performed
- `node --check app.js` passed.
- HTML parsing passed.
- Required local stylesheet/script references were checked.
- ZIP archive integrity passed.

A live Supabase login, database write, and two-account messaging test still needs to be performed in the deployed environment; those cannot be simulated from this source package.
