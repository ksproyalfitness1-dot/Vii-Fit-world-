# VII — Final integrated staging handoff

This package extends the supplied VII application in place. It is not a separate demo application. Existing Supabase URL/key configuration, authentication flow, role routing, public homepage, trainer identity/application, client profile, connections, BMI, 90-day challenge, progress, plans, messaging, portfolio, service offers and admin pages are retained.

## Added in this build

- Client fitness assessment with goals, activity, diet preference, allergies, restrictions, schedule and optional explicit trainer-access consent.
- Food tracker with meal categories, serving quantities, macro/calorie arithmetic, daily totals and history. Existing catalog items carry source status; user-entered values are explicitly labelled estimates.
- Trainer diet-plan authoring with client assignment, diet preference, calorie target, version number and draft/published status. Clients see published versions only.
- Trainer availability slots with explicit IANA timezone, start/end validation and online/in-person/hybrid mode. Client view renders open slots in device timezone.
- Client and trainer reports based on actual stored progress, food logs, challenge entries, sessions, plans and reviews.
- Opt-in consistency leaderboard. It ranks habit check-ins only; no body metrics are exposed or ranked.
- Additive SQL migration for the supporting tables, RLS policies, indexes and server-side leaderboard function.
- Responsive mobile refinements and clearer food/diet/assessment/report visuals.

## Important release boundary

This is a **staging implementation**, not a verified live production deployment. The supplied app's current data adapter uses `vii_next_*` tables. The user's more recent database work also includes a separate `vii3_*` schema. These schemas are not interchangeable. Do not apply the included `VII-FINAL-ADDITIVE-MIGRATION.sql` until the live schema preflight confirms the required `vii_next_*` foundation tables and `vii_next_is_admin()` function exist. If the live project is `vii3_*` only, an explicit compatibility adapter/migration is required before deployment.

The food catalog intentionally contains no invented nutrition records. A licensed global/Indian nutrition provider, API credentials, attribution and validated serving conversion data are still required before food autocomplete or generated meal combinations can be described as verified. The current custom food entry is user-estimated and labelled accordingly.

Postal-code radius search, geographic distance calculations, DST-aware availability overlap ranking, fully automated booking/payment processing, verified-completed-booking review enforcement, exports and comprehensive browser/device QA remain release gates. Payments remain deferred as previously decided.

## Deployment sequence

1. Keep the current production deployment untouched.
2. Create/use the staging branch and upload the GitHub project ZIP contents at repository root (not the ZIP itself).
3. Deploy a Vercel Preview and test with separate client, trainer and admin accounts.
4. Run the Supabase read-only preflight first. Review actual table names, columns, RLS and Storage policies.
5. Only apply the additive migration if its prerequisites match the live project. Never reset the database or replace Auth/roles/data.
6. Verify food logs, consent, diet visibility, availability, leaderboard opt-in and all RLS boundaries before production.

## Configuration

`config.js` is retained from the uploaded source and uses the existing browser-safe Supabase configuration. Never place a Supabase service-role key in browser files.
