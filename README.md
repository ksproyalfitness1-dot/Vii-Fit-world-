# VII — The Global Verified Fitness Professional Network

VII is a professional identity and trainer-client network. This staging build keeps the existing Supabase project and uses the audited `vii_next_*` schema as the active application data layer. The older `vii3_*` and legacy tables are retained; the supplied additive SQL bridges existing trainer identities/applications into the active layer without deleting source records.

## Included workspaces and workflows

- **Public VII:** global homepage, public verified-trainer directory, About, Privacy Policy and Terms.
- **Authentication:** Supabase email/password signup, login, password reset, session restore and logout.
- **Client workspace:** permanent VII-C member ID, profile/photo, membership record, trainer discovery, connection requests, BMI and printable goal sheet, baseline assessment with explicit trainer consent, 90-day challenge, progress history/photos, plans, messages, reviews, food log, diet plans, reports, leaderboard opt-in and trainer availability discovery.
- **Trainer workspace:** VII identity, career history, profile/photo, verification application and certificate upload, client requests, private progress view, BMI review, sessions, workout plans, portfolio, service offers, messages, client feedback, diet plans, reports and availability management.
- **Admin workspace:** trainer application queue, approval/rejection/change requests, verified trainer visibility/status, members, membership records and platform activity.

## Important feature boundaries

- Payments are intentionally deferred. Membership records do not collect money.
- Availability is published and discoverable; automated booking/payment is not included in this build.
- Food logging works with user-entered values marked as estimates. The catalog is deliberately empty until verified nutrition data/provider licensing and serving conversions are configured. No nutrition values are fabricated.
- Messaging is text-only; file attachments are not enabled.
- Reviews are private to the member and trainer in this release; public review moderation/ratings are not enabled.

## Deployment sequence

1. **Use staging only.** Keep the current production deployment untouched.
2. Download the separate `VII-COMPLETE-ADDITIVE-FEATURES.sql` file from the handoff and run it in the staging Supabase SQL Editor. It is designed for the audited database shape and fails closed if its required tables/functions are missing.
3. Keep `config.js` connected to the existing Supabase project. It contains only the browser-safe publishable/anon key. Never place a service-role key in browser files.
4. Upload the contents of this project folder to the root of your staging GitHub branch (not the ZIP itself).
5. Deploy the Vercel Preview for that branch.
6. Run the acceptance checks in `QA-CHECKLIST.md` before merging or deploying to production.

## Database safety

The SQL is additive. It creates the missing feature tables, enables RLS, adds narrowly scoped policies/functions, protects role/verification fields, repairs trainer Auth/legacy-user links, and copies existing client/trainer profiles and trainer applications into `vii_next_*` where a safe mapping exists. Original `vii3_*` and legacy rows are retained. It does not drop tables, truncate data, reset sequences, remove Auth triggers, disable RLS or make private buckets public.

The migration also preserves the permanent `VII-C` member ID format using the existing client sequence, copies IDs from `vii3_profiles`, and assigns IDs to existing active clients who lack one. It makes `public.users.phone_number` nullable so accounts without a phone number do not collide on the unique phone index; duplicate phone values are not forced onto another account. Existing trainer-role rows in `vii3_user_roles` are normalized where a trainer profile/application proves the account type.

The trainer-approval function fixes an important ID boundary: `vii_next_trainer_applications.user_id` stores `public.users.id`, while trainer profiles use the matching `public.users.auth_user_id` (the Auth UUID). Approval now resolves and uses the Auth UUID and preserves existing VII IDs. Sequence values are advanced normally only when needed; no sequence is reset.

## Verification status

Static source checks are included in `IMPLEMENTATION-TEST-REPORT.md`. This environment cannot execute SQL against your live Supabase project or sign in as your client/trainer/admin accounts. Therefore the handoff is a staging build, not a claim of completed live end-to-end certification.
